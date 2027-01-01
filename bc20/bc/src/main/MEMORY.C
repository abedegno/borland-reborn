/* target: seg024 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 18 at 0000 */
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
#include "HANDLES.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "VIDEO.H"
#include "SCREEN.H"
#include "HEAPPOOL.H"
#include "EDITOR.H"
#include "IDEMEM.H"
#include "IDEMAIN.H"
#include "LOADPROG.H"
#include "NOTICE.H"
#include "USERSCR.H"
#include "IDEWIN.H"
#include "VECTORS.H"
#include "ERRORBOX.H"
#include "IDETEXT.H"
#include "EDBUFFER.H"
#include "COMPILER.H"
#include "NUMTEXT.H"
#include "DEBUGTAB.H"
#include "DEBUGGER.H"
#include "PROJFILE.H"

/* what the evaluator of expressions gets */
#ifdef TC101
#define FOR_EXPRESSIONS	0x400
#else
#define FOR_EXPRESSIONS	0x4000
#endif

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
#define HEAP_IS_FULL	0x1000
#define NO_NODE_LEFT	0x1001
#define NO_SWAP_FILE	0x1003
#define NO_WORD_LEFT	0x1005

/* a heap block that a pool or a handle holds */
typedef unsigned block;

/* the heap */
extern unsigned INIT_HEAP(unsigned from, unsigned to, unsigned handles, void (far *trouble)(int, int), char far *swapFile);
extern unsigned SHRINK_HEAP_TO(unsigned paragraphs);
extern void GROW_HEAP_TO(unsigned top);
#ifdef TC101
extern int largestOverlay(void);			/* its bytes */
#else
extern unsigned largestOverlay(void);			/* its bytes */
#endif
extern int CHANGE_HEAP_NODE_MODE(unsigned mask, unsigned mode, block far *, unsigned size);
extern int MOVE_HANDLE_OUT(block far *);
extern void CHANGE_TAG_NODES_MODE(unsigned mask, unsigned mode, int tag);
extern void START_SWAP_BANK(char far *file);
extern void SHUTDOWN_HEAP_BANKS(void);
extern void OVR_TOGGLE_TRAP(void);			/* puts INT 3Fh back, or in again */

/* vectors, keyboard, errors */
extern int dispatchInterrupt;
extern unsigned far HANDLER_TABLE[];
extern void C0_INT_DISPATCH_HANDLER(void);			/* C0.ASM: goes on by the table */


/* the compiler, the linker, the debugger, the windows */
extern int far HEAP_STATUS;
extern int beginEvaluation(void);
extern void noMemoryInLinker(void);

char swapDiskName[14] = "\0:\\TC000x.SWP";
static int okButton[] = { OK_BUTTON, NO_BUTTON };
static char couldNot[] = "Memory manager could not %s";
static char hasDetected[] = "Memory manager detected %s";
#ifdef TC101
static char far *textTroubles[5] = { lineTooLong, tooManyLines, outOfSwap, swapFull, 0 };
#else
static char far *textTroubles[7] = { lineTooLong, tooManyLines, outOfSwap, swapFull, readError, fileTooLarge, 0 };
#endif
static char okOnly[] = "\2", yesNoOnly[] = "\3";
static int leaving = 0;

char swapPath[PATH_SIZE];
int noMemoryMode;
char ideOwner;					/* the owner of the IDE's own blocks */
int poolsAreOpen;			/* the compiler's pools are open to evaluate an expression */
char keptOwner;				/* the owner of the blocks that stay while another program runs */
void interrupt (far *oldMathVector)();
long outerLimit;			/* the heap's limit before the evaluator, */
long wholeHeapLimit;			/* with all memory: at the start, and again before another program */
block savingRoom[3];

/* gets the compiler ready for expressions, until closeEvaluator(). Not 0: it was not possible, for want of memory */
int openEvaluator(void)
{
	int failed;

	if (poolsAreOpen) return 0;
	poolsAreOpen++;
	outerLimit = GET_MEMORY_LIMIT();
	SET_MEMORY_LIMIT(outerLimit + FOR_EXPRESSIONS);
	if ((failed = beginEvaluation()) != 0) SET_MEMORY_LIMIT(outerLimit);
	return failed;
}

void closeEvaluator(void)
{
	if (poolsAreOpen) {
		poolsAreOpen--;
		SET_MEMORY_LIMIT(outerLimit);
		endEvaluation();
	}
}

void installDispatchVector(void)
{
	int i;

	oldMathVector = RTL_GETVECT(dispatchInterrupt);
	for (i = 0; i < 128; i++)
		if (HANDLER_TABLE[i] != 0x9090) break;
	if (i < 128) RTL_SETVECT(dispatchInterrupt, (void interrupt (far *)())C0_INT_DISPATCH_HANDLER);
}

void restoreDispatchVector(void)
{
	if (oldMathVector) RTL_SETVECT(dispatchInterrupt, oldMathVector);
}

void leaveScreen(int toUserScreen)
{
	if (dualMonitor) {
		_AX = ideScreen.mode;
		VIDEO_CALL();
	}
	userScreenLost = 1;
	hideMouse();
	if (toUserScreen) {
		showUserScreen();
		restoreMouse(usersMouse);
	} else if (originalScreen.lastRow) {
		_AX = originalScreen.mode;
		VIDEO_CALL();
		if (mouseThere) {
			_AX = 0;
			mouseCall();
		}
	}
	dropPalettes();
}

void restoreSystem(void)
{
	releaseBreak(1);
	restoreErrorHandler();
	switchInt9();
	restoreDispatchVector();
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
			if (runningJob || !savingRoom[0]) {
				HEAP_STATUS = HEAP_IS_FULL;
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
		case HEAP_IS_FULL: case NO_NODE_LEFT: case NO_WORD_LEFT:
			if (!runningJob) {
				switch (noMemoryMode) {
					case 1:
						showBox(okButton, "Out of memory");
						if (catchDepth == -1 || catches[catchDepth].words[FRAME_SEGMENT] != -1)
							LONG_JUMP(&catches[catchDepth], 1);
					case 0:
						message = "Out of memory, terminating";
						break;
					case 2:
						return;
				}
			} else if (runningJob == LINK_JOB) noMemoryInLinker();
			else outOfMemoryInCompiler();
			break;
	}
	showBox(okButton, message);
	if (DEBUG_PROGRAM_STATE) {
		repairStandardHandles();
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
#ifdef TC101
	writeText("Disk full! Not enough swap space.");
#else
	writeText("Disk full! Not enough swap space.\n");
#endif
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
#ifdef TC101
	if (INIT_HEAP(HEAP_START_SEG, HEAP_END_SEG, 0x20, heapTrouble, swapPath)) {
#else
	if (INIT_HEAP(HEAP_START_SEG, haveExtended == 8 ? EXTENDER_HEAP_TOP : HEAP_END_SEG, 0x20, heapTrouble, swapPath)) {
#endif
		leaveIde(0);
#ifdef TC101
		writeText("Memory Manager cannot initialize");
#else
		writeText("Memory Manager cannot initialize.\n");
#endif
		C0_TERMINATE(400);
	}
#ifndef TC101
	wholeHeapLimit = GET_MEMORY_LIMIT();
#endif
	for (i = 0; i < 3; i++) {
		if (CHANGE_HEAP_NODE_MODE(SWAP_BLOCK, SWAP_BLOCK, &savingRoom[i], 0xF000)) noSwapSpace();
		if (MOVE_HANDLE_OUT(&savingRoom[i])) noSwapSpace();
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
	int pageTrouble;

	if (!leaving) {
		leaving = 1;
		programReset();
		pageTrouble = takePageError();
		catchDepth = -1;
		if (code || pageTrouble) {
			if (pageTrouble) {
				endAll();
				windowsOpen = 0;
			}
			clearIdeScreen();
			showFatal(internalError, 0L);
		}
#ifdef TC101
		if (pageTrouble || code) saveFilesAndDesktop(ASK_FOR_FILES | SAVE_DESKTOP);
#else
		if (pageTrouble || code) saveFilesAndDesktop(1, 1);
#endif
		leaveIde(1);
		if (pageTrouble || code) {
			writeText(exitError);
			numberText(code, number);
			writeText(number);
			writeText(windowError);
			numberText(pageTrouble, number);
			writeText(number);
			writeText("\n");
		}
	}
	C0_TERMINATE(code);
}

#ifdef TC101
/* The program's block in DOS now ends at paragraph top. Returns what DOS leaves in AX, which nobody uses. */
unsigned setProgramTop(unsigned top)
{
	_ES = PROGRAM_PSP;
	_BX = top - PROGRAM_PSP;
	_AX = 0x4A00;
	return DOS_CALL();
}
#else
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
#endif

/* The heap shrinks to size paragraphs, or to what must stay, and DOS gets the rest. */
void giveMemory(unsigned size, int flags)
{
	unsigned needed;

	wholeHeapLimit = GET_MEMORY_LIMIT();
	if (flags & GIVE_KEEP_OWNED) CHANGE_TAG_NODES_MODE(TAG_IN_MEMORY, TAG_IN_MEMORY, keptOwner);
	if (flags & GIVE_KEEP_OVERLAY) {
#ifdef TC101
		SET_MEMORY_LIMIT((unsigned long)((largestOverlay() + 15) / 16));
		if ((needed = (unsigned)((unsigned long)(HEAP_SPACE_BELOW_LIMIT() + 15) >> 4) + 0xF000) < size) size = needed;
#else
		if (!haveExtended) {
			SET_MEMORY_LIMIT((unsigned long)largestOverlay());
			if ((needed = (unsigned)((unsigned long)(HEAP_SPACE_BELOW_LIMIT() + 15) >> 4) + 0xF000) < size)
				size = needed;
		}
#endif
	} else SET_MEMORY_LIMIT(0L);
	setProgramTop(SHRINK_HEAP_TO(size));
}

void takeMemory(void)
{
	setProgramTop(HEAP_END_SEG);
	GROW_HEAP_TO(HEAP_END_SEG);
	SET_MEMORY_LIMIT(wholeHeapLimit);
	CHANGE_TAG_NODES_MODE(0, TAG_IN_MEMORY, keptOwner);
}

/* Runs program, with kilobytes of the heap kept.  Returns -1 when it could not be loaded.  With RUN_NOW it
   runs to its end, and startProgram()'s answer comes back; without, it runs under the debugger until it
   stops, is ended, and 0 comes back. */
int runProgram(char near *program, char near *arguments, int flags, int kilobytes)
{
	int result;
	sourceLine stopped;
	int line;
	int mouse;
	videoState now;
	int failed;

	if (flags & RUN_NOW) {
		saveMouse(savedMouse);
		if (mouseThere) {
			mouse = mousePlace();
			restoreMouse(mouseAtStart);
			setMousePlace((unsigned char)mouse, (unsigned char)((unsigned)mouse >> 8));
		}
		if (!(flags & SAME_SCREEN)) {
			if (dualMonitor) {
				_AX = ideScreen.mode;
				VIDEO_CALL();
			} else {
				if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) userScreenLost = 1;
				showUserScreen();
			}
			restoreMouse(usersMouse);
		}
		releaseBreak(!(flags & RUN_NOW) || flags & DOS_SHELL ? 1 : 0);
		restoreErrorHandler();
		switchInt9();
		restoreDispatchVector();
	} else {
		saveMouse(savedMouse);
		hideMouse();
		userScreenLost = 1;
		showUserScreen();
		restoreMouse(ideMouse);
	}
	if (flags & DOS_SHELL) writeText(howToReturn);
	if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) {
		programReset();
		endTracking(EDITED_WINDOW);
		giveMemory(kilobytes << 6, GIVE_KEEP_OWNED);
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
			SET_MEMORY_LIMIT(wholeHeapLimit);
		}
		installDispatchVector();
		switchInt9();
		installErrorHandler();
		catchBreak(flags & RUN_NOW && !(flags & DOS_SHELL) ? 1 : 0);
		if (!(flags & SAME_SCREEN)) {
			saveMouse(usersMouse);
			hideMouse();
			if (dualMonitor) {
				getScreenState(&now);
				if (now.adapter == userScreen.adapter) {
					RTL_MEMMOVE(&userScreen, &now, sizeof(now));
					if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED)
						RTL_MEMMOVE(&originalScreen, &userScreen, sizeof(now));
				}
				resetIdeScreen(1);
			} else {
				showIdeScreen();
				if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED)
					RTL_MEMMOVE(&originalScreen, &userScreen, sizeof(now));
			}
		}
		restoreMouse(savedMouse);
	} else {
		DEBUG_PROGRAM_STATE = 0;
		stopped = runUntilStop(0, 0, 2, &line);
		endProgram();
		DEBUG_PROGRAM_STATE = 0;
		if (programKept) takeMemory();
		exitCode = stopped.line;
		saveMouse(ideMouse);
		hideMouse();
		showIdeScreen();
		restoreMouse(savedMouse);
	}
	if (failed != -1) {
		repairStandardHandles();
		refreshOutput();
	}
#ifndef TC101
	else if (result == -4 && DEBUG_PROGRAM_STATE == PROGRAM_LOADED)
		showNoticeBox(NK_ERROR | NK_CANCEL, programTooBig, 0L);
#endif
	else
		reportStart(result, program);
	return failed;
}
