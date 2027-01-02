/* target: seg014 */
/* opts: -mm -p -Y -O -Z -d -y -DIDE */
/* in 3.0: 12 at 0307 */
/* opts in 3.0: -y */
/* IDEMAIN.C: the start of the IDE with its command line, and the commands that compile a file, make the
   program, or build it anew.

   With /m or /b the IDE makes or builds the project without showing its menus, writes the messages on
   the user's screen, and ends. */
#include <dos.h>
#include "NAMES30.H"
#include "RTL.H"
#include "DATA.H"
#include "HEAP.H"
#ifdef BC30
#include "IDEMAIN.H"
#endif
#include "IDE.H"
#include "CATCH.H"
#include "ROOM.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "FILES.H"
#include "SCREEN.H"
#include "EDITOR.H"
#include "PARSENUM.H"
#include "TRANSFER.H"
#include "PROJECT.H"
#include "SHORTNAM.H"
#include "MESSAGE.H"
#include "COMPRUN.H"
#include "PROGRESS.H"
#include "OPTIONS.H"
#include "IDETEXT.H"
#include "TEXTS.H"
#include "IDEMEM.H"
#include "BUILD.H"
#include "IDEMAIN.H"
#include "VECTORS.H"
#include "EDBUFFER.H"
#include "COMPILER.H"
#include "DEBUGGER.H"
#include "MENUS.H"
#include "NOTICE.H"
#include "PROJWIN.H"
#include "VIDEO.H"
#include "MOUSE.H"
#include "PROJFILE.H"
#include "STATLINE.H"
#include "KEYS.H"
#include "ERRORBOX.H"
#include "MAINLOOP.H"
#include "MSGWIN.H"
#include "WARNINGS.H"
#include "INPUTLIN.H"

/* with the option -S the user wants the assembler file (2.0 does not look) */
#ifdef BC30
extern char ASSEMBLY_OUTPUT;
#define SOURCE_MAY_GO	(!(int)ASSEMBLY_OUTPUT)
#else
#define SOURCE_MAY_GO	1
#endif

/* results of compileFile() and translateFile(): 0 good, 1 warnings, 2 errors, 3 fatal, and */
#define FOR_ASSEMBLER	4		/* there is an assembler file that must still be translated */
#define FAILED		(-1)

/* the options as the compiler wants them */
#ifndef BC30
extern signed char NAME_LIMIT;
#endif
extern unsigned char OPTION_OVERLAY_CODE, OPTION_WINDOWS_MODE, OPTION_FLAGS;
extern char far *OPTION_OUTPUT_DIR;
extern char far *OPTION_OBJECT_NAME;
extern char far *PCH_FILE_NAME;
extern char inOverlay;
extern signed char MEMORY_LIMIT_GIVEN;
struct warningSwitch { char name[3]; char on; };
#define WARNINGS	((struct warningSwitch *)WARNING_SWITCH_TABLE)

#ifdef BC30
extern char GLOBAL_SUBEXPRESSIONS, LOCAL_SUBEXPRESSIONS;
/* the buttons for both in the dialog Optimizations */
extern char far subexpressions;
#define SAME_IN_FUNCTION	0
#define SAME_IN_BLOCK		1
#define SAME_NOWHERE		2
#endif

/* the assembler run that the compiler has prepared */
extern char far *TASM_OBJECT_NAME;
extern char far *TASM_SOURCE_NAME;
extern char far *TASM_OPTIONS;
extern struct date CURRENT_DATE;
extern struct time CURRENT_TIME;
extern int COMPILE_ONE_FILE(char far *name);
extern void RTL_GETDATE(struct date far *);
extern void RTL_GETTIME(struct time far *);

/* start and end */
extern int memoryForEms, extendedReserve, extendedSize;
extern char far programPath[];
extern char far commandLineHelp[];
extern int startDesktop(void);			/* the first command */
#ifdef BC30
extern int readConfiguration(void);		/* TCCONFIG.TC from this directory or from that of BC.EXE. 0: there is none */
extern void cdecl catchExtender(void far *unused);	/* INT 2Fh */
extern unsigned long far REAL_HEAP_SIZE, far EXT_HEAP_SIZE;
extern long YOMINITEMSHEAP(unsigned, unsigned, unsigned pages);
#endif

int batchMode = 0;
int dualMonitor = 0;
char firstFile[PATH_SIZE] = " ";

struct date CURRENT_DATE;
struct time CURRENT_TIME;
unsigned commandArguments;
char givenFile[PATH_SIZE];
#ifndef BC30
char targetMade[PATH_SIZE];
#endif
long linesDone;
int linkState;
#ifdef BC30
unsigned outerFrame[10];			/* where an error goes that no command catches */
#else
unsigned outerFrame[7];			/* where an error goes that no command catches */
#endif
#ifdef BC30
#undef runningJob		/* the place among the others comes from the name, and with COMPILER_USE it would be another one */
#endif
int runningJob;
char currentFile[128];
unsigned messagesMade;
unsigned mistakesMade;
char systemPath[68];
#ifndef BC30
char objName[PATH_SIZE];
#endif

/* forgets all messages and draws the window empty; nothing happens when there are none */
int removeMessages(void)
{
	if (countedLines) {
		startMessages(0);
		drawMessages();
	}
	return DONE;
}

#ifdef TC101
/* takes the numbers out of the texts */
void takeOptions(void)
{
	checkByteInField((unsigned char *)&NAME_LIMIT, identifierText, 1, 32);
	checkByteInField(&OPTION_ERROR_LIMIT, errorsText, 0, 255);
	checkByteInField(&OPTION_WARNING_LIMIT, warningsText, 0, 255);

	/* the dialogs have one button for warnings of the same name */
	WARNINGS[WARN_LVC] = WARNINGS[WARN_LVC2] = WARNINGS[WARN_LVC3] = WARNINGS[WARN_LVC4];
	WARNINGS[WARN_PRO] = WARNINGS[WARN_PRO2];
	WARNINGS[WARN_NCF2] = WARNINGS[WARN_NCF];
}
#else
/* makes texts of the numbers, and the compiler's options of the buttons. A button in the bits 4 to 7 of its
   word, from an older configuration probably, moves four bits up; 3.0 does not do that any more. */
void takeOptions(void)
{
	formatInto(identifierText, "%d", NAME_LIMIT);
	formatInto(errorsText, "%d", OPTION_ERROR_LIMIT);
	formatInto(warningsText, "%d", OPTION_WARNING_LIMIT);
	formatInto(farThresholdText, "%u", FAR_DATA_THRESHOLD);
	formatInto(codePackSizeText, "%u", codePackSize);
	formatInto(segmentAlignText, "%u", segmentAlign);

	if (!prologKind) prologKind = PROLOG_DOS;
	if (!outputKind) outputKind = OUTPUT_DOS;
#ifndef BC30
	if (prologKind & 0xF0) prologKind <<= 4;
	if (outputKind & 0xF0) outputKind <<= 4;
#endif

	OPTION_OVERLAY_CODE = 0;
	OPTION_WINDOWS_MODE = 0;
	switch (prologKind) {
		case PROLOG_OVERLAY: OPTION_OVERLAY_CODE = 1; break;
		case PROLOG_WINDOWS_ALL: OPTION_WINDOWS_MODE = 1; break;
		case PROLOG_WINDOWS_EXPORTED: OPTION_WINDOWS_MODE = 3; break;
		case PROLOG_WINDOWS_SMART: OPTION_WINDOWS_MODE = 4; break;
		case PROLOG_DLL_ALL: OPTION_WINDOWS_MODE = 2; break;
		case PROLOG_DLL_EXPORTED: OPTION_WINDOWS_MODE = 5; break;
	}

	linkPlatform = linkFileKind = 0;
#ifdef BC30
	if (outputKind & (OUTPUT_DOS | OUTPUT_OVERLAID | OUTPUT_DUAL)) {
#else
	if (outputKind & (OUTPUT_DOS | OUTPUT_OVERLAID)) {
#endif
		linkFileKind = LINK_EXE;
		linkPlatform = LINK_FOR_DOS;
	} else if (outputKind & OUTPUT_WINDOWS) {
		linkFileKind = LINK_EXE;
		linkPlatform = LINK_FOR_WINDOWS;
	} else if (outputKind & OUTPUT_DLL) {
		linkFileKind = LINK_DLL;
		linkPlatform = LINK_FOR_WINDOWS;
	}

	OPTION_SS_EQUALS_DS = OPTION_DS_NOT_SS = 0;
	switch (assumeSsIsDs) {
		case SS_NEVER_DS: OPTION_DS_NOT_SS = 1; break;
		case SS_ALWAYS_DS: OPTION_SS_EQUALS_DS = 1; break;
	}

#ifdef BC30
	/* of the switches for the same subexpressions the dialog has only one group of buttons */
	if (GLOBAL_SUBEXPRESSIONS) subexpressions = SAME_IN_FUNCTION;
	else if (LOCAL_SUBEXPRESSIONS) subexpressions = SAME_IN_BLOCK;
	else subexpressions = SAME_NOWHERE;

	/* the dialogs have one button for warnings of the same name */
	WARNINGS[WARN_LVC2] = WARNINGS[WARN_LVC3] = WARNINGS[WARN_LVC4] = WARNINGS[WARN_LVC];
	WARNINGS[WARN_PRO2] = WARNINGS[WARN_PRO];
#else
	/* the dialogs have one button for warnings of the same name */
	WARNINGS[WARN_LVC] = WARNINGS[WARN_LVC2] = WARNINGS[WARN_LVC3] = WARNINGS[WARN_LVC4];
	WARNINGS[WARN_PRO] = WARNINGS[WARN_PRO2];
#endif
	WARNINGS[WARN_NCF2] = WARNINGS[WARN_NCF];
}
#endif

#ifdef BC30
#define EXTENDER	0xFB42		/* AX for a function of the DOS extender on interrupt 2Fh; BX has its number: */
#define FREE_MEMORY	0x1D		/* gives CX:DX */
#define KEEP_FREE	0x17		/* takes CX:DX */

/* how many bytes the extender has left */
unsigned long extenderRoom(void)
{
	_AX = EXTENDER;
	_BX = FREE_MEMORY;
	geninterrupt(0x2F);
	_AX = _DX;
	_DX = _CX;
}

/* tells the extender to have ROOM bytes again: the heaps give back what they have taken since */
void restoreExtenderRoom(unsigned long room)
{
	if (extenderRoom() != room) {
		_AX = EXTENDER;
		_BX = KEEP_FREE;
		_CX = FP_SEG(room);
		_DX = FP_OFF(room);
		geninterrupt(0x2F);
	}
}
#endif

/* Compiles one file with the options of its item in the project. The result stays STOPPED when an error
   ended the compile through the frame of CATCH_ERROR(). */
#ifdef BC30
int compileFile(char *name)
{
	unsigned long room;
	int mouse;
	char options[128];
	char object[84];
	int result = STOPPED;

	RTL_GETDATE(&CURRENT_DATE);
	RTL_GETTIME(&CURRENT_TIME);
	LINES_COMPILED = 0;
	if (!CATCH_ERROR()) {
		STRING_COPY(currentFile, name);
		makeRelative(currentFile);
		if (firstFile[0] == ' ') STRING_COPY(firstFile, currentFile);
		splitName(currentFile);
		OPTION_FLAGS = 1;
		if (!alwaysCpp && STRING_COMPARE(pathSuffix, cppExtension)) OPTION_FLAGS = 0;
		fetchCurrentOutput(object);
		removeCurrentParts();
		joinName(currentFile);
		showCurrentFile(currentFile);
		if (!(int)object[0]) {
			OPTION_OBJECT_NAME = 0;
			OPTION_OUTPUT_DIR = outputDirectory;
		} else {
			OPTION_OBJECT_NAME = object;
			OPTION_OUTPUT_DIR = 0;
		}
		WARNINGS[WARN_PRO].on = WARNINGS[WARN_PRO2].on;
		acceptAnyName = 1;
		dropResults(1);
		getLocalOptions(options);
		expandMacrosIn(options, CUT_MACROS | CUT_DEPENDENCIES | OF_PROJECT, 1);
		IDE_EXTRA_OPTIONS = options;
		PCH_FILE_NAME = pchFileName;
		if (currentFlagsOfItem() & ITEM_OVERLAY) inOverlay = 1;
		else inOverlay = 0;
		takeMouseAway();
		saveMouse(savedMouse);
		if ((mouse = mouseThere) != 0) {
			restoreMouse(mouseAtStart);
			mouseThere = 0;
		}
		room = extenderRoom();
		result = COMPILE_ONE_FILE(currentFile);
		restoreExtenderRoom(room);
		if ((mouseThere = mouse) != 0) {
			restoreMouse(savedMouse);
			bringMouseBack();
		}
		IDE_EXTRA_OPTIONS = 0;
		closeCompilation(result <= stopAfter ? 1 : 0);
		acceptAnyName = 0;
		RTL_MEMMOVE(ERROR_JUMP_BUFFER, outerFrame, sizeof outerFrame);
		linesDone += LINES_COMPILED;
		mistakesMade += ERROR_TOTAL;
		messagesMade += DIAGNOSTIC_COUNT;
		LINES_COMPILED = ERROR_TOTAL = DIAGNOSTIC_COUNT = 0;
	}
	catchDepth--;
	return result;
}
#else
int compileFile(char *name)
{
	char options[128];
#ifndef TC101
	char object[84];
#endif
	int result = STOPPED;

	RTL_GETDATE(&CURRENT_DATE);
	RTL_GETTIME(&CURRENT_TIME);
	LINES_COMPILED = 0;
	if (!CATCH_ERROR()) {
		fullPath(currentFile, name);
		if (firstFile[0] == ' ') copyText(firstFile, currentFile);
		splitName(currentFile);
		OPTION_FLAGS = 1;
		if (!alwaysCpp && compareTexts(pathSuffix, cppExtension)) OPTION_FLAGS = 0;
#ifndef TC101
		fetchCurrentOutput(object);
#endif
		removeCurrentParts();
		joinName(currentFile);
		showCurrentFile(currentFile);
#ifndef TC101
		if (!object[0]) {
			OPTION_OBJECT_NAME = 0;
			OPTION_OUTPUT_DIR = outputDirectory;
		} else {
			OPTION_OBJECT_NAME = object;
			OPTION_OUTPUT_DIR = 0;
		}
#endif
		WARNINGS[WARN_PRO].on = WARNINGS[WARN_PRO2].on;
		acceptAnyName = 1;
		dropResults(1);
		getLocalOptions(options);
#ifndef TC101
		expandMacrosIn(options, CUT_MACROS | CUT_DEPENDENCIES | OF_PROJECT, 1);
#endif
		IDE_EXTRA_OPTIONS = options;
#ifndef TC101
		PCH_FILE_NAME = pchFileName;
#endif
		if (currentFlagsOfItem() & ITEM_OVERLAY) inOverlay = 1;
		else inOverlay = 0;
		result = COMPILE_ONE_FILE(currentFile);
		IDE_EXTRA_OPTIONS = 0;
		closeCompilation(result <= stopAfter ? 1 : 0);
		acceptAnyName = 0;
		RTL_MEMMOVE(ERROR_JUMP_BUFFER, outerFrame, sizeof outerFrame);
		linesDone += LINES_COMPILED;
		mistakesMade += ERROR_TOTAL;
		messagesMade += DIAGNOSTIC_COUNT;
		LINES_COMPILED = ERROR_TOTAL = DIAGNOSTIC_COUNT = 0;
	}
	catchDepth--;
	return result;
}
#endif

#ifdef TC101
/* A file that does not go to the compiler goes to its item's program, whose window is the progress window */
int translateFile(char *name)
{
	int number;
	char title[80];
	char line[200];
	int result;

	translatorOfItem(title);
	if (title[0] == 0) {
		if ((result = compileFile(name)) == FOR_ASSEMBLER) {
			formatInto(line, "$NOSWAP $CAP MSG(TASM2MSG) %s %s,%s", TASM_OPTIONS, TASM_SOURCE_NAME, TASM_OBJECT_NAME);
			result = startTranslator("~Turbo Assembler", line) == 0 ? 0 : stopAfter + 1;
			progressReady = 0;
			prepareStatusWindow(TO_COMPILE);
			closeCompilation(result <= stopAfter ? 1 : 0);
			if (result) {
				deleteFile(TASM_OBJECT_NAME);
				mistakesMade++;
				messagesMade++;
			} else deleteFile(TASM_SOURCE_NAME);
		}
		return result;
	} else {
		getLocalOptions(line);
		if (line[0] == 0 && !(currentFlagsOfItem() & OWN_OPTIONS) && (number = numberByTitle(title)) != NOT_THERE)
			copyTranslatorsOptions(number, line);
		removeTitleTilde(title);
		showStatusWindow();
		clearPage();
		writeWithOptions(1, 3, "Running: ", 0);
		writeWithOptions(3, 4, title, 0);
		writeWithOptions(1, (cursorPlace() >> 8) + 1, "Command Line: ", 0);
		writeWithOptions(3, (cursorPlace() >> 8) + 1, line, 0);
		showHint(breakHint);
		result = startTranslator(title, line) == 0 ? 0 : stopAfter + 1;
		progressReady = 0;
		prepareStatusWindow(TO_COMPILE);
		closeCompilation(result <= stopAfter ? 1 : 0);
		if (result) {
			mistakesMade++;
			messagesMade++;
		}
		updateStatusWindow(0, 1);
	}
	return result;
}
#else
/* A file that does not go to the compiler goes to its item's program, or to the import librarian or the
   resource compiler, whose window is the progress window. In 3.0 WHY says which one. */
#ifdef BC30
int translateFile(char *name, int why)
#else
int translateFile(char *name)
#endif
{
	int number;
	char title[80];
	char line[200];
	char shown[200];
	int result, program;

	splitName(name);
#ifdef BC30
	switch (why) {
		case TO_TRANSLATE: translatorOfItem(title); break;
		case TO_IMPLIB: STRING_COPY(title, "~Import Librarian"); break;
		case TO_BIND: STRING_COPY(title, "R~esource Compiler"); break;
		case TO_LIBRARY: STRING_COPY(title, "Turbo ~Librarian"); break;
	}
#else
	if (STRING_COMPARE(pathSuffix, exeExtension) && STRING_COMPARE(pathSuffix, dllExtension)) translatorOfItem(title);
	else if (forImportLibrary) STRING_COPY(title, "~Import Librarian");
	else STRING_COPY(title, "R~esource Compiler");
#endif

	if (title[0] == 0) {
		if ((result = compileFile(name)) == FOR_ASSEMBLER) {
			formatInto(line, "$NOSWAP $CAP MSG(TASM2MSG) %s %s,%s", TASM_OPTIONS, TASM_SOURCE_NAME, TASM_OBJECT_NAME);
			if ((program = findATranslator("~Turbo Assembler", 1)) == NOT_THERE) {
				STRING_COPY(title, "~Turbo Assembler");
				removeTitleTilde(title);
				showFatal(translatorMissing, title);
				if (SOURCE_MAY_GO) deleteFile(TASM_SOURCE_NAME);
				result = FAILED;
			} else {
				result = startTranslator(program, line) == 0 ? 0 : stopAfter + 1;
				closeCompilation(result <= stopAfter ? 1 : 0);
				if (result) deleteFile(TASM_OBJECT_NAME);
				else if (SOURCE_MAY_GO) deleteFile(TASM_SOURCE_NAME);
			}
			progressReady = 0;
			prepareStatusWindow(TO_COMPILE);
			if (result) {
				mistakesMade++;
				messagesMade++;
			}
		}
		return result;
	} else {
		resourceWanted = STRING_COMPARE(pathSuffix, resourceExtension) == 0;
		if ((program = findATranslator(title, 1)) == NOT_THERE) {
			removeTitleTilde(title);
			showFatal(translatorMissing, title);
			result = FAILED;
		} else {
			getLocalOptions(line);
			if (line[0] == 0 && !(currentFlagsOfItem() & OWN_OPTIONS) && (number = numberByTitle(title)) != NOT_THERE)
				copyTranslatorsOptions(number, line);
			copyText(shown, line);
			expandMacrosIn(shown, CUT_MACROS | CUT_DEPENDENCIES | OF_PROJECT, 0);
			removeTitleTilde(title);
			showStatusWindow();
			clearPage();
			writeWithOptions(1, 3, "Running: ", 0);
			writeWithOptions(3, 4, title, 0);
			writeWithOptions(1, (cursorPlace() >> 8) + 1, "Command Line: ", 0);
			writeWithOptions(3, (cursorPlace() >> 8) + 1, shown, 0);
			showHint(breakHint);
			result = startTranslator(program, line) == 0 ? 0 : stopAfter + 1;
			closeCompilation(result <= stopAfter ? 1 : 0);
		}
		progressReady = 0;
		prepareStatusWindow(TO_COMPILE);
		if (result) {
			mistakesMade++;
			messagesMade++;
		}
		updateStatusWindow(0, 1);
		return result;
	}
}
#endif

#ifdef BC30
/* the whole name of the program that Make makes: the name comes from the project or from the file on top, the ending from what is to be made */
char *programSource(char *to)
{
	int number = -1;

	if (projectName[0]) {
		if (defaultProject) {
			if (findNextItem(&number) == -1) STRING_COPY(to, whichFile(findTopmost()));
			else STRING_COPY(to, ((struct projectItem far *)handleAddress(projectItems))[number].name);
		}
		else STRING_COPY(to, projectName);
	}
	else STRING_COPY(to, whichFile(findTopmost()));
	splitName(to);
	outputName(to, pathName, afterCompiling == RUN_LIBRARIAN ? libraryExtension : outputKind & OUTPUT_DLL ? dllExtension : exeExtension);
	fullPath(to, to);
	return to;
}

/* the file that the menu Compile means: where the message on the bar is, the one on the bar of the project window, or the one on top */
static char * near fileOnTop(void)
{
	if (areMessagesActive()) return fileOfMessage();
	if (isProjectActive()) return fileWithBar();
	return whichFile(findTopmost());
}
#else
/* the file that gives the program its name: of the project, or the one on top */
char *programSource(char *to)
{
	int number = -1;

	if (projectName[0]) {
		if (defaultProject) {
			if (findNextItem(&number) == -1) {	/* match: the same as after the if, so BCC joins the two */
				STRING_COPY(to, whichFile(findTopmost()));
				return to;
			}
			STRING_COPY(to, ((struct projectItem far *)handleAddress(projectItems))[number].name);
			return to;
		}
		STRING_COPY(to, projectName);
		return to;
	}
	STRING_COPY(to, whichFile(findTopmost()));
	return to;
}

static char * near fileOnTop(void)
{
	return whichFile(findTopmost());
}

/* the names of the program and of the object file for the menus: on the drive of the output directory, or on
   the current one */
void nameResults(void)
{
	char source[PATH_SIZE];

	if (outputDirectory[0] && outputDirectory[1] == ':') *(int *)targetMade = *(int *)outputDirectory;
	else {
		targetMade[0] = currentDrive();
		targetMade[1] = ':';
	}
	targetMade[0] = RTL_TOUPPER(targetMade[0]);
	programSource(source);
	if (source[0]) {
		splitName(source);
		joinText(copyText(targetMade + 2, pathName), exeExtension);
		*(int *)objName = *(int *)targetMade;
	} else targetMade[0] = 0;
	splitName(fileOnTop());
	if (pathName[0]) joinText(copyText(objName + 2, pathName), objectExtension);
	else objName[0] = 0;
	if (defaultProject) givenFile[0] = 0;
	else STRING_COPY(givenFile, projectName);
}
#endif

/* compiles all again: without the precompiled header, and without the times that make compares */
int buildAll(void)
{
	int result;

#ifndef TC101
	deleteFile(pchFileName);
	removeAllLists();
#endif
	programReset();
	closeMenus(-1);
	if ((result = buildProject()) == DONE) result = makeExe(result);
	return result;
}

int makeProgram(void)
{
	programReset();
	closeMenus(-1);
	return makeExe(TO_MAKE);
}

int linkProgram(void)
{
	programReset();
	closeMenus(-1);
	return makeExe(TO_LINK);
}

int compileOnTop(void)			/* the file of the editor on top */
{
#ifdef BC30
	char *name;
	int key;
	int result;

	name = fileOnTop();
	if (name == 0 || *name == 0) {
		showFatal(nothingToCompile, 0L);
		return DONE;
	}
#else
	int key;
	char *name;
	int result;

#endif
	if (CATCH_ERROR()) {
		catchDepth--;
		closeProgress(BROKEN_OFF);
		return DONE;
	}
	programReset();
	closeMenus(-1);
#ifndef BC30
	name = fileOnTop();
#endif
	progressReady = 0;
	openProgress(TO_COMPILE);
	prepareStatusWindow(TO_COMPILE);
	setCurrentItem(name);
#ifdef BC30
	result = translateFile(name, TO_TRANSLATE);
#else
	result = translateFile(name);
#endif
	showRoom();
	result = result == STOPPED ? BROKEN_OFF : COMPILED;
	key = closeProgress(result);
#ifndef TC101
	stopMaking();
#endif
	showProjectAgain();
	catchDepth--;
	return key;
}

int makeAndRun(int how)			/* and starts the program under the debugger */
{
	int result;

	programReset();
	if ((result = makeExe(TO_RUN)) == CAN_RUN) result = startOnly(how);
	return result;
}

#ifdef TC101
/* /x=r,n keeps r KB of extended memory for other programs and uses n KB for swapping; /en uses n KB of expanded memory. Another file than
   a project goes to an editor window */
int cdecl main(int count, char far * far *arguments)
{
	int length;
	int ems, reserve, size;
	int ok;
	unsigned at;
	int good;
	char *s;
	int i;

	length = 0;
	ems = memoryForEms;
	reserve = extendedReserve;
	size = extendedSize;
	askSwitchLetter();
	/* the swap disk must be known before there is a heap */
	for (i = 0; i < count; i++)
		if (arguments[i][0] == switchLetter && RTL_TOUPPER(arguments[i][1]) == 'R') {
			swapDiskName[0] = arguments[i][2];
			swapDiskName[2] = slash;
		}
	if (HEAP_END_SEG - HEAP_START_SEG < 0x2500) {
		writeText(notEnoughMemory);
		writeText("\n");
		C0_TERMINATE(1);
	}
	catchBreak(1);
	switchInt9();
	installErrorHandler();
	initMemory(arguments[0]);
	STRING_COPY(systemPath, programPath);
	splitName(systemPath);
	pathName[0] = 0;
	pathSuffix[0] = 0;
	joinName(systemPath);
	installDispatchVector();

	for (i = 1; i < count; i++) {
		STRING_COPY(currentFile, arguments[i]);
		s = currentFile;
		if (*s == switchLetter) {
			s++;
			switch (RTL_TOUPPER(*s++)) {
				case 'M': batchMode = MAKE_ONLY; break;
				case 'B': batchMode = BUILD_ONLY; break;
				case 'D': dualMonitor = 1; break;
				case 'L': lcdColours = 1; break;
				case 'P': restorePalette = 1; break;
				case 'S':
					if (*s != '-') MEMORY_LIMIT_GIVEN = 1;
					break;
				case 'X':
					reserve = 0;
					if (*s == '-') reserve = -1;
					else if (*s == '=') {
						reserve = parseWord(++s, &ok);
						if (!reserve && !ok) {
							reserve = -1;
							break;
						}
						if ((s = (char *)RTL_STRCHR(s, ',')) != 0) {
							size = parseWord(++s, &ok);
							if (!ok) reserve = -1;
						}
					}
					break;
				case 'E':
					ems = -1;
					if (*s == '-') ems = 0;
					else if (*s) {
						ems = parseWord(s, &ok);
						if (!ok) ems = 0;
					}
					break;
			}
		} else {
			at = length;
			acceptAnyName++;
			good = splitName(s);
			acceptAnyName--;
			if (good) {
				capitals(pathSuffix);
				if (!compareTexts(pathSuffix, ".PRJ")) STRING_COPY(givenFile, s);
				else {
					length = STRING_LENGTH(s) + length + 1;
					if (!commandArguments) commandArguments = allocHandle(length);
					else resizeHandle(commandArguments, length);
					STRING_COPY(farAddress(ADDRESS(commandArguments, at)), s);
				}
			}
		}
	}
	if (reserve != -1) extendedMemory = INIT_EXT_BANK((unsigned long)(unsigned)reserve << 10, (unsigned long)(unsigned)size << 10);
	if (ems) expandedMemory = INIT_EMS_BANK(0, 0, ems == -1 ? 0 : ems);

	if (SET_JUMP(outerFrame)) leaveForGood(3);
	else RTL_MEMMOVE(ERROR_JUMP_BUFFER, outerFrame, sizeof outerFrame);
	i = startDesktop();
	if (batchMode) {
		if (defaultProject && isSpecialWindow(EDITED_WINDOW)) {
			leaveIde(1);
			return 0;
		}
		showStatus(makingStatus);
		if (batchMode == MAKE_ONLY) makeProgram();
		else buildAll();
		if (autoSaveProject) saveProject();
		leaveScreen(1);
		for (i = 1; i <= countedLines; i++) {
			writeMessageAsText(i);
			writeText(TOKEN_TEXT_BUFFER);
			writeText("\n");
		}
		restoreSystem();
		return mistakesMade ? 1 : 0;
	}
	runMenusAndWindows(i);
	leaveForGood(0);
	return 0;
}
#elif defined(BC30)
/* The switches are those of the text at commandLineHelp, and /n, which it does not tell: a file name that goes to sourceDirectories. The first loop
   looks for those that must be known before there is a heap */
int cdecl main(int count, char far * far *arguments)
{
	int length, kilobytes, given;
	register int i, ems;

	given = 0;
	length = 0;
	STRING_COPY(systemPath, arguments[0]);
	splitName(systemPath);
	pathName[0] = 0;
	pathSuffix[0] = 0;
	joinName(systemPath);
	readConfiguration();
	ems = memoryForEms;
	kilobytes = extendedSize;
	askSwitchLetter();
	for (i = 0; i < count; i++) {
		int ok;

		if (arguments[i][0] == switchLetter && RTL_TOUPPER(arguments[i][1]) == 'R') {
			swapDiskName[0] = arguments[i][2];
			swapDiskName[2] = slash;
		}
		if (arguments[i][0] == switchLetter) {
			switch (RTL_TOUPPER(arguments[i][1])) {
				case 'X':
					kilobytes = ANY_MEMORY;
					if (arguments[i][2] == '-') kilobytes = 0;
					else if (arguments[i][2] == '=') {
						kilobytes = parseWord(arguments[i] + 3, &ok);
						if (!ok) kilobytes = ANY_MEMORY;
					}
					break;
				case '?':
				case 'H':
					printText(commandLineHelp);
					return 0;
			}
		}
	}
	catchBreak(1);
	switchInt9();
	installErrorHandler();
	catchExtender(0L);
	initMemory(arguments[0], kilobytes);
	STRING_COPY(systemPath, arguments[0]);
	splitName(systemPath);
	pathName[0] = 0;
	pathSuffix[0] = 0;
	joinName(systemPath);
	installDispatchVector();

	for (i = 1; i < count; i++) {
		char *s;
		int ok;
		unsigned at;
		int good;

		STRING_COPY(currentFile, arguments[i]);
		s = currentFile;
		if (*s == switchLetter) {
			s++;
			switch (RTL_TOUPPER(*s++)) {
				case 'N': given = i; break;
				case 'M': batchMode = MAKE_ONLY; break;
				case 'B': batchMode = BUILD_ONLY; break;
				case 'D': dualMonitor = 1; break;
				case 'L': lcdColours = 1; break;
				case 'P': restorePalette = 1; break;
				case 'S':
					if (*s != '-') MEMORY_LIMIT_GIVEN = 1;
					break;
				case 'E':
					ems = -1;
					if (*s == '-') {
						ems = 0;
						continue;
					}
					if (*s == '=') {
						ems = parseWord(++s, &ok);
						if (!ok) ems = 0;
					}
					break;
				case 'R':
				case 'X':
					break;
				default:
					printText(OVR_ENSURE_IMAGE_LOADED(commandLineHelp));
					restoreSystem();
					return 0;
			}
		} else {
			at = length;
			acceptAnyName++;
			s[80] = 0;
			capitals(s);
			good = splitName(s);
			acceptAnyName--;
			if (good) {
				if (!STRING_COMPARE(pathSuffix, ".PRJ")) STRING_COPY(givenFile, s);
				else {
					length += STRING_LENGTH(s) + 1;
					if (!commandArguments) commandArguments = allocHandle(length);
					else resizeHandle(commandArguments, length);
					STRING_COPY(farAddress(ADDRESS(commandArguments, at)), s);
				}
			}
		}
	}
	extendedMemory = EXT_HEAP_SIZE + REAL_HEAP_SIZE;
	if (ems) expandedMemory = YOMINITEMSHEAP(0, 0, ems == -1 ? 0 : ems);

	if (SET_JUMP(outerFrame)) leaveForGood(3);
	else RTL_MEMMOVE(ERROR_JUMP_BUFFER, outerFrame, sizeof outerFrame);
	i = startDesktop();
	if (given) {
		STRING_COPY(sourceDirectories, arguments[given] + 2);
		capitals(sourceDirectories);
	}
	if (batchMode) {
		if (defaultProject && isSpecialWindow(EDITED_WINDOW)) {
			leaveIde(1);
			return 0;
		}
		showStatus(makingStatus);
		if (batchMode == MAKE_ONLY) makeProgram();
		else buildAll();
		if (autoSaveProject) saveProject();
		leaveScreen(1);
		for (i = 1; i <= countedLines; i++) {
			writeMessageAsText(i);
			printText(TOKEN_TEXT_BUFFER);
			printText("\n");
		}
		restoreSystem();
		return mistakesMade ? 1 : 0;
	}
	runMenusAndWindows(i);
	leaveForGood(0);
	return 0;
}
#else
/* The switches are those of the text at commandLineHelp, and /n, which it does not tell: a file name that
   goes to sourceDirectories. For /x the text says: /x=r,n keeps r KB of extended memory for other programs and
   uses n KB for swapping. */
int cdecl main(int count, char far * far *arguments)
{
	int length, ems, reserve, size, given;
	int ok;
	unsigned at;
	int good;
	char *s;
	int i;

	given = 0;
	length = 0;
	ems = memoryForEms;
	reserve = extendedReserve;
	size = extendedSize;
	askSwitchLetter();
	/* the swap disk must be known before there is a heap */
	for (i = 0; i < count; i++)
		if (arguments[i][0] == switchLetter && RTL_TOUPPER(arguments[i][1]) == 'R') {
			swapDiskName[0] = arguments[i][2];
			swapDiskName[2] = slash;
		}
	if (HEAP_END_SEG - HEAP_START_SEG < 0x2500) {
		writeText(notEnoughMemory);
		writeText("\n");
		C0_TERMINATE(1);
	}
	catchBreak(1);
	switchInt9();
	installErrorHandler();
	initMemory(arguments[0]);
	STRING_COPY(systemPath, programPath);
	splitName(systemPath);
	pathName[0] = 0;
	pathSuffix[0] = 0;
	joinName(systemPath);
	installDispatchVector();

	for (i = 1; i < count; i++) {
		STRING_COPY(currentFile, arguments[i]);
		s = currentFile;
		if (*s == switchLetter) {
			s++;
			if (RTL_TOUPPER(*s) == 'H' || *s == '?') {
				printText(OVR_ENSURE_IMAGE_LOADED(commandLineHelp));
				restoreSystem();
				return 0;
			}
			switch (RTL_TOUPPER(*s++)) {
				case 'N': given = i; break;
				case 'M': batchMode = MAKE_ONLY; break;
				case 'B': batchMode = BUILD_ONLY; break;
				case 'D': dualMonitor = 1; break;
				case 'L': lcdColours = 1; break;
				case 'P': restorePalette = 1; break;
				case 'S':
					if (*s != '-') MEMORY_LIMIT_GIVEN = 1;
					break;
				case 'X':
					reserve = 0;
					if (*s == '-') reserve = -1;
					else if (*s == '=') {
						reserve = parseWord(++s, &ok);
						if ((s = (char *)RTL_STRCHR(s, ',')) != 0) {
							size = parseWord(++s, &ok);
							if (!ok) {
								reserve = -1;
								break;
							}
						}
					}
					if (reserve && reserve != -1) reserve += 1024;	/* now an address in KB */
					break;
				case 'E':
					ems = -1;
					if (*s == '-') {
						ems = 0;
						continue;
					}
					if (*s == '=') {
						ems = parseWord(++s, &ok);
						if (!ok) ems = 0;
					}
					break;
				case 'R':
					break;
				default:
					printText(OVR_ENSURE_IMAGE_LOADED(commandLineHelp));
					restoreSystem();
					return 0;
			}
		} else {
			at = length;
			acceptAnyName++;
			s[80] = 0;
			capitals(s);
			good = splitName(s);
			acceptAnyName--;
			if (good) {
				if (!compareTexts(pathSuffix, ".PRJ")) STRING_COPY(givenFile, s);
				else {
					length += STRING_LENGTH(s) + 1;
					if (!commandArguments) commandArguments = allocHandle(length);
					else resizeHandle(commandArguments, length);
					STRING_COPY(farAddress(ADDRESS(commandArguments, at)), s);
				}
			}
		}
	}
	if (reserve != -1) extendedMemory = INIT_EXT_BANK((unsigned long)(unsigned)reserve << 10, (unsigned long)(unsigned)size << 10);
	if (ems) expandedMemory = INIT_EMS_BANK(0, 0, ems == -1 ? 0 : ems);

	if (SET_JUMP(outerFrame)) leaveForGood(3);
	else RTL_MEMMOVE(ERROR_JUMP_BUFFER, outerFrame, sizeof outerFrame);
	i = startDesktop();
	if (given) STRING_COPY(sourceDirectories, arguments[given] + 2);
	if (batchMode) {
		if (defaultProject && isSpecialWindow(EDITED_WINDOW)) {
			leaveIde(1);
			return 0;
		}
		showStatus(makingStatus);
		if (batchMode == MAKE_ONLY) makeProgram();
		else buildAll();
		if (autoSaveProject) saveProject();
		leaveScreen(1);
		for (i = 1; i <= countedLines; i++) {
			writeMessageAsText(i);
			printText(TOKEN_TEXT_BUFFER);
			printText("\n");
		}
		restoreSystem();
		return mistakesMade ? 1 : 0;
	}
	runMenusAndWindows(i);
	leaveForGood(0);
	return 0;
}
#endif
