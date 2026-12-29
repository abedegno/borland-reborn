/* target: seg024 */
/* opts: -mm -p -Y -O -d -y */
/* MEMORY.C: the memory of the IDE.

   The start and the end of the program's memory: the heap with its swap file, the interrupt vectors that
   are put back at the end, and what happens when there is no room.  Around another program (runProgram)
   the heap is made as small as asked, the memory given back to DOS, and the screen and the mouse changed
   over to the user's.

   savingRoom[] has three heap blocks of F000h bytes that only wait here.  When the swap disk is full the IDE
   lets them go, tells the user to save, and so has room to do it. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "HEAP.H"
#include "CATCH.H"
#include "ROOM.H"
#include "EVALUATE.H"
#include "FILENAME.H"
#include "FILES.H"
#include "HEAPPOOL.H"
#include "EDITOR.H"
#include "IDEMEM.H"
#include "IDEMAIN.H"
#include "LOADPROG.H"

#define SWAP_BLOCK	0x820		/* the mode bits of the blocks in savingRoom */
#define TAG_IN_MEMORY	0x20

/* what the heap reports: negative numbers mean that the memory is lost */
#define NO_NODE		0		/* these five: the heap is not in order */
#define BAD_BANK	(int)0xF000
#define BAD_NODE	(int)0xF001
#define BAD_REQUEST	(int)0xF003
#define BAD_MODE	(int)0xF004
#define READ_FAILED	(int)0xE000
#define READ_SHORT	(int)0xF002
#define WRITE_FAILED	(int)0xE001
#define EMS_FAILED	(int)0xE010
#define EXTENDED_FAILED	(int)0xE020
#define SWAP_DISK_FULL	0x100
#define NO_MEMORY	0x1000
#define NO_NODE_LEFT	0x1001
#define NO_SWAP_FILE	0x1003
#define NO_HANDLE	0x1005

/* a heap block that a pool or a handle holds */
typedef unsigned block;

/* the heap */
extern unsigned INIT_HEAP(unsigned from, unsigned to, unsigned handles, void (far *trouble)(int, int), char far *swapFile);
extern unsigned SHRINK_HEAP_TO(unsigned paragraphs);
extern void GROW_HEAP_TO(unsigned top);
extern unsigned largestOverlay(void);			/* 0596:001D: its bytes */
extern int CHANGE_HEAP_NODE_MODE(unsigned mask, unsigned mode, block far *, unsigned size);
extern int RH_HANDLE_TRY_FLAG20(block far *);
extern void CHANGE_TAG_NODES_MODE(unsigned mask, unsigned mode, int tag);
extern void START_SWAP_BANK(char far *file);
extern void SHUTDOWN_HEAP_BANKS(void);			/* 0596:2DC1 */
extern void afterHeap(void);				/* 0596:44B2: does nothing */
extern void OVR_TOGGLE_TRAP(void);			/* 0596:48CD: puts INT 3Fh back, or in again */
extern void far C45_LONGJUMP(void far *, int);
extern void initHandles(long);				/* 0AC8:0002 */

/* vectors, keyboard, errors */
extern void interrupt (far *RTL_GETVECT(int))();
extern void RTL_SETVECT(int, void interrupt (far *)());
extern void INSTALL_BREAK_HANDLERS(int);
extern void RESTORE_BREAK_HANDLERS(int);
extern void installErrorHandler(void);			/* 0496:04EB: INT 24h */
extern void restoreErrorHandler(void);			/* 0496:050D */
extern void switchInt9(void);				/* 0043:0103 */
extern void installKeyboard(void);			/* 0043:021B */
extern void restoreKeyboard(void);			/* 0043:0244 */
extern unsigned char far sessionNumber;			/* 0043:0005: how many IDEs run under this one */
extern int emulatorInterrupt;				/* DS:00A2 */
extern unsigned far HANDLER_TABLE[];
extern void C0_INT_DISPATCH_HANDLER(void);			/* C0.ASM: goes on by the table */
extern void cdecl C0_TERMINATE(int);

/* the mouse */
extern int mouseThere;					/* DS:9F36 */
extern unsigned userMouse, firstMouse, ideMouse, currentMouse;	/* DS:9F3A 9F3C 9F3E 9F40: handles of saved states */
extern void MOUSE_CALL(void);				/* 056B:0006: INT 33h */
extern void saveMouse(unsigned);			/* 056B:003E */
extern void restoreMouse(unsigned);			/* 056B:008B */
extern int mousePlace(void);				/* 056B:010A */
extern void setMousePlace(int, int);			/* 056B:0126 */
extern void hideMouse(void);				/* 056B:015F */

/* the screens */
struct screenState { int mode; char other[0x4F]; unsigned char dosMode; char more[0x3A]; char changed; char rest[0x17]; };
extern struct screenState startScreen;			/* DS:A39C */
extern struct screenState userScreen;			/* DS:A440 */
extern unsigned char otherMode;				/* DS:A535 */
extern int userScreenLost;				/* DS:2AB6 */
extern void VIDEO_CALL(void);				/* 02C3:0091 */
extern void getScreenState(struct screenState far *);	/* 15DA:0000 */
extern void endScreen(void);				/* 0C25:0454 */
extern void clearIdeScreen(void);			/* 0C25:0695 */
extern void showIdeScreen(void);			/* 0C25:0787 */
extern void showUserScreen(void);			/* 0C25:086D */
extern void resetIdeScreen(int);			/* 0C25:09CA */

/* texts, names, boxes */
extern void showBox(char near *buttons, char far *text);	/* 0496:036B */
extern void numberText(int, char far *);		/* 0C06:00D0 */
extern char howToReturn[];				/* DS:0D26: "Type EXIT to return" */
extern char internalError[], exitError[], windowError[];	/* DS:0EEA 0F0E 0F1C */

/* the compiler, the linker, the debugger, the windows */
extern int COMPILER_USE;				/* DS:8C04: compared as a word here, elsewhere a byte */
extern int far HEAP_STATUS;
extern int beginEvaluation(void);			/* 1322:0000 */
extern void outOfMemoryInLinker(void);			/* 157A:B473 */
extern void outOfMemoryInCompiler(void);		/* 0EBC:0113 */
extern void far *runDebugger(int, long, int, int far *);	/* 11B2:0000 */
extern unsigned stoppedSegment;				/* DS:1FCE */
extern int programKept;					/* DS:921E */
extern void closeFiles(void);				/* 11B7:001A */
extern void closeEditorWindows(void);			/* 1190:059C */
extern void reportStart(int result, char near *program);	/* 11C2:0000 */
extern void restoreDebugger(void);			/* 11C2:04E8 */
extern void cdecl showNotice(int, char far *, long);	/* 1254:06D8 */
extern void showFatal(char far *, long);		/* 1254:005B */
extern char far programTooBig[];			/* 12A6:03C3 */
extern int closeWindowScreen(void);			/* 15B6:0272 */
extern void closeWindowPools(void);			/* 12C5:098D */
extern void saveDesktop(int, int);			/* 11A7:1A17 */
extern char windowsOpen;				/* DS:2240 */
extern void far *EDITED_WINDOW;				/* DS:21BE */
extern void initEditorFiles(void);			/* 1205:01CB */

char swapDiskName[14] = "\0:\\TC000x.SWP";
static char okButton[] = "\2", yesNoButtons[] = "\3";
static char couldNot[] = "Memory manager could not %s";
static char hasDetected[] = "Memory manager detected %s";
extern char lineTooLong[], tooManyLines[], outOfSwap[], swapFull[], readError[], fileTooLarge[];
static char far *textTroubles[7] = { lineTooLong, tooManyLines, outOfSwap, swapFull, readError, fileTooLarge, 0 };
static char okOnly[] = "\2", yesNoOnly[] = "\3";
static int leaving = 0;

char swapPath[80];
int noMemoryMode;
char ideOwner;					/* the owner of the IDE's own blocks */
int poolsAreOpen;			/* the compiler's pools are open to evaluate an expression */
char keptOwner;				/* the owner of the blocks that stay while another program runs */
void interrupt (far *oldMathVector)();
long outerLimit;			/* the heap's limit before the evaluator, */
long wholeHeapLimit;			/* with all memory: at the start, and again before another program */
block savingRoom[3];

int openEvaluator(void)
{
	int failed;

	if (poolsAreOpen) return 0;
	poolsAreOpen++;
	outerLimit = C31_MEMORY_LIMIT();
	C31_SET_MEMORY_LIMIT(outerLimit + 0x4000);
	if ((failed = beginEvaluation()) != 0) C31_SET_MEMORY_LIMIT(outerLimit);
	return failed;
}

void closeEvaluator(void)
{
	if (poolsAreOpen) {
		poolsAreOpen--;
		C31_SET_MEMORY_LIMIT(outerLimit);
		endEvaluation();
	}
}

void installEmulatorVector(void)
{
	int i;

	oldMathVector = RTL_GETVECT(emulatorInterrupt);
	for (i = 0; i < 128; i++)
		if (HANDLER_TABLE[i] != 0x9090) break;
	if (i < 128) RTL_SETVECT(emulatorInterrupt, (void interrupt (far *)())C0_INT_DISPATCH_HANDLER);
}

void restoreEmulatorVector(void)
{
	if (oldMathVector) RTL_SETVECT(emulatorInterrupt, oldMathVector);
}

void leaveScreen(int toUserScreen)
{
	if (dualMonitor) {
		_AX = otherMode;
		VIDEO_CALL();
	}
	userScreenLost = 1;
	hideMouse();
	if (toUserScreen) {
		showUserScreen();
		restoreMouse(userMouse);
	} else if (startScreen.changed) {
		_AX = startScreen.dosMode;
		VIDEO_CALL();
		if (mouseThere) {
			_AX = 0;
			MOUSE_CALL();
		}
	}
	endScreen();
}

void restoreSystem(void)
{
	RESTORE_BREAK_HANDLERS(1);
	restoreErrorHandler();
	switchInt9();
	restoreEmulatorVector();
	restoreKeyboard();
	SHUTDOWN_HEAP_BANKS();
	afterHeap();
}

void leaveIde(int toUserScreen)
{
	leaveScreen(toUserScreen);
	restoreSystem();
}

void heapTrouble(int domain, int status)
{
	char far *message;

	switch (status) {
		char text[80];
		int i;

		default:
			break;
		case NO_NODE: case BAD_BANK: case BAD_NODE: case BAD_REQUEST: case BAD_MODE:
			formatInto(text, "Internal Memory Manager Error (0x%04X)", status);
			message = text;
			break;
		case EMS_FAILED:
			formatInto(text, hasDetected, (char far *)"EMS problem");
			message = text;
			break;
		case EXTENDED_FAILED:
			formatInto(text, hasDetected, (char far *)"extended memory problem");
			message = text;
			break;
		case SWAP_DISK_FULL:
			if (COMPILER_USE || !savingRoom[0]) {
				HEAP_STATUS = NO_MEMORY;
				return;
			}
			showBox(okButton, "Swap disk full! Save files and exit.");
			for (i = 0; i < 3; i++) FREE_HANDLE_BLOCK(&savingRoom[i]);
			HEAP_STATUS = 0;
			return;
		case NO_SWAP_FILE:
			formatInto(text, couldNot, (char far *)"create swap file");
			message = text;
			break;
		case WRITE_FAILED:
			formatInto(text, couldNot, (char far *)"write to swap file");
			message = text;
			break;
		case READ_FAILED: case READ_SHORT:
			formatInto(text, couldNot, (char far *)"read from disk");
			message = text;
			break;
		case NO_MEMORY: case NO_NODE_LEFT: case NO_HANDLE:
			if (!COMPILER_USE) {
				switch (noMemoryMode) {
					case 1:
						showBox(okButton, "Out of memory");
						if (catchDepth == -1 || catches[catchDepth].words[3] != -1)
							C45_LONGJUMP(&catches[catchDepth], 1);
					case 0:
						message = "Out of memory, terminating";
						break;
					case 2:
						return;
				}
			} else if (COMPILER_USE == 2) outOfMemoryInLinker();
			else outOfMemoryInCompiler();
			break;
	}
	showBox(okButton, message);
	if (DEBUG_PROGRAM_STATE) {
		closeFiles();
		endProgram();
	}
	leaveIde(0);
}

/* troubles: a bit for each of the texts */
void showTextTroubles(int troubles)
{
	char far **text = textTroubles;

	while (troubles && *text) {
		if (troubles & 1) showBox(okOnly, *text);
		text++;
		troubles >>= 1;
	}
}

void noSwapSpace(void)
{
	leaveIde(0);
	writeText("Disk full! Not enough swap space.\n");
	C0_TERMINATE(400);
}

void initMemory(char far *program)
{
	int i;

	installKeyboard();
	currentDirectory(0, swapPath);
	/* started from a diskette in the current drive: the swap file goes to the program's place */
	if (swapPath[0] == 'A' || swapPath[0] == 'B') {
		splitName(program);
		STRING_APPEND(STRING_COPY(swapPath, pathDrive), pathDirectory);
	}
	STRING_APPEND(swapPath, "TC000x.SWP");
	swapPath[STRING_LENGTH(swapPath) - 5] = sessionNumber + 'A';
	if (INIT_HEAP(HEAP_START_SEG, haveExtended == 8 ? EXTENDER_HEAP_TOP : HEAP_END_SEG, 0x20, heapTrouble, swapPath)) {
		leaveIde(0);
		writeText("Memory Manager cannot initialize.\n");
		C0_TERMINATE(400);
	}
	wholeHeapLimit = C31_MEMORY_LIMIT();
	for (i = 0; i < 3; i++) {
		if (CHANGE_HEAP_NODE_MODE(SWAP_BLOCK, SWAP_BLOCK, &savingRoom[i], 0xF000)) noSwapSpace();
		if (RH_HANDLE_TRY_FLAG20(&savingRoom[i])) noSwapSpace();
	}
	if (swapDiskName[0]) {
		swapDiskName[STRING_LENGTH(swapDiskName) - 5] = sessionNumber + 'M';
		START_SWAP_BANK(swapDiskName);
	}
	ideOwner = ALLOCATE_OWNER_TAG() + 100;
	keptOwner = ALLOCATE_OWNER_TAG() + 100;
	SET_DEFAULT_OWNER_TAG(ideOwner);
	initHandles(0L);
	initEditorFiles();
}

/* code: for DOS; not 0 after an internal error */
void endIde(int code)
{
	char number[6];
	int windows;

	if (!leaving) {
		leaving = 1;
		restoreDebugger();
		windows = closeWindowScreen();
		catchDepth = -1;
		if (code || windows) {
			if (windows) {
				closeWindowPools();
				windowsOpen = 0;
			}
			clearIdeScreen();
			showFatal(internalError, 0L);
		}
		if (windows || code) saveDesktop(1, 1);
		leaveIde(1);
		if (windows || code) {
			writeText(exitError);
			numberText(code, number);
			writeText(number);
			writeText(windowError);
			numberText(windows, number);
			writeText(number);
			writeText("\n");
		}
	}
	C0_TERMINATE(code);
}

/* The program's block in DOS now ends at paragraph top.  Returns 0, or the paragraphs there can be. */
unsigned setProgramTop(unsigned top)
{
	unsigned possible;

	if (haveExtended != 8) {
		_ES = PROGRAM_PSP;
		_BX = top - PROGRAM_PSP;
		_AX = 0x4A00;
		asm push si
		asm push di
		geninterrupt(0x21);
		asm pop di
		asm pop si
		asm jnc done
		possible = _BX + PROGRAM_PSP;
		goto end;
	done:
		asm mov word ptr possible,0
	} else {
		asm mov dx,EXTENDER_BASE
		asm mov ax,top
		asm sub ax,dx
		asm xor dx,dx
		asm mov cx,16
		asm mul cx
		asm mov cx,dx
		asm mov dx,ax
		asm mov bx,EXTENDER_HEAP_TOP
		asm mov ax,0E905h
		asm push si
		asm push di
		geninterrupt(0x21);
		asm pop di
		asm pop si
		asm jnc extender_done
		asm shr cx,1
		asm rcr dx,1
		asm shr cx,1
		asm rcr dx,1
		asm shr cx,1
		asm rcr dx,1
		asm shr cx,1
		asm rcr dx,1
		possible = _DX;
		goto end;
	extender_done:
		asm mov word ptr possible,0
	}
end:
	return possible;
}

/* The heap shrinks to size paragraphs, or to what must stay, and DOS gets the rest. */
void giveMemory(unsigned size, int flags)
{
	unsigned needed;

	wholeHeapLimit = C31_MEMORY_LIMIT();
	if (flags & 2) CHANGE_TAG_NODES_MODE(TAG_IN_MEMORY, TAG_IN_MEMORY, keptOwner);
	if (flags & 1) {
		if (!haveExtended) {
			C31_SET_MEMORY_LIMIT((unsigned long)largestOverlay());
			if ((needed = (unsigned)((unsigned long)(HEAP_SPACE_BELOW_LIMIT() + 15) >> 4) + 0xF000) < size)
				size = needed;
		}
	} else C31_SET_MEMORY_LIMIT(0L);
	setProgramTop(SHRINK_HEAP_TO(size));
}

void takeMemory(void)
{
	setProgramTop(HEAP_END_SEG);
	GROW_HEAP_TO(HEAP_END_SEG);
	C31_SET_MEMORY_LIMIT(wholeHeapLimit);
	CHANGE_TAG_NODES_MODE(0, TAG_IN_MEMORY, keptOwner);
}

/* Runs program, with kilobytes of the heap kept.  Returns 0, or -1 when it could not be loaded; without
   RUN_NOW it is loaded for the debugger. */
int runProgram(char near *program, char near *arguments, int flags, int kilobytes)
{
	int result;
	void far *stopped;
	int line;
	int mouse;
	struct screenState now;
	int failed;

	if (flags & RUN_NOW) {
		saveMouse(currentMouse);
		if (mouseThere) {
			mouse = mousePlace();
			restoreMouse(firstMouse);
			setMousePlace((unsigned char)mouse, (unsigned char)((unsigned)mouse >> 8));
		}
		if (!(flags & SAME_SCREEN)) {
			if (dualMonitor) {
				_AX = otherMode;
				VIDEO_CALL();
			} else {
				if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) userScreenLost = 1;
				showUserScreen();
			}
			restoreMouse(userMouse);
		}
		RESTORE_BREAK_HANDLERS(!(flags & RUN_NOW) || flags & DOS_SHELL ? 1 : 0);
		restoreErrorHandler();
		switchInt9();
		restoreEmulatorVector();
	} else {
		saveMouse(currentMouse);
		hideMouse();
		userScreenLost = 1;
		showUserScreen();
		restoreMouse(ideMouse);
	}
	if (flags & DOS_SHELL) writeText(howToReturn);
	if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) {
		restoreDebugger();
		selectEditor(EDITED_WINDOW);
		giveMemory(kilobytes << 6, 2);
	}
	loadCommandLine(arguments);
	if (flags & RUN_NOW) {
		OVR_TOGGLE_TRAP();
		if ((failed = (result = loadProgram(program)) >= 0 ? 0 : -1) == 0) failed = startProgram();
		OVR_TOGGLE_TRAP();
	} else {
		if ((failed = loadProgram(program) >= 0 ? 0 : -1) == 0) startDebugging();
	}
	if (flags & RUN_NOW) {
		if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) {
			takeMemory();
			C31_SET_MEMORY_LIMIT(wholeHeapLimit);
		}
		installEmulatorVector();
		switchInt9();
		installErrorHandler();
		INSTALL_BREAK_HANDLERS(flags & RUN_NOW && !(flags & DOS_SHELL) ? 1 : 0);
		if (!(flags & SAME_SCREEN)) {
			saveMouse(userMouse);
			hideMouse();
			if (dualMonitor) {
				getScreenState(&now);
				if (now.mode == userScreen.mode) {
					RTL_MEMMOVE(&userScreen, &now, sizeof(now));
					if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED)
						RTL_MEMMOVE(&startScreen, &userScreen, sizeof(now));
				}
				resetIdeScreen(1);
			} else {
				showIdeScreen();
				if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED)
					RTL_MEMMOVE(&startScreen, &userScreen, sizeof(now));
			}
		}
		restoreMouse(currentMouse);
	} else {
		DEBUG_PROGRAM_STATE = 0;
		stopped = runDebugger(0, 0L, 2, &line);
		endProgram();
		DEBUG_PROGRAM_STATE = 0;
		if (programKept) takeMemory();
		stoppedSegment = FP_SEG(stopped);
		saveMouse(ideMouse);
		hideMouse();
		showIdeScreen();
		restoreMouse(currentMouse);
	}
	if (failed != -1) {
		closeFiles();
		closeEditorWindows();
	} else if (result == -4 && DEBUG_PROGRAM_STATE == PROGRAM_LOADED)
		showNotice(70, programTooBig, 0L);
	else
		reportStart(result, program);
	return failed;
}
