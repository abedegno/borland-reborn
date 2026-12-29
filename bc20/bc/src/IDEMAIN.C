/* target: seg014 */
/* opts: -mm -p -Y -O -Z -d -y -DIDE */
/* IDEMAIN.C: the start of the IDE with its command line, and the commands that compile a file, make the
   program, or build it anew.

   With /m or /b the IDE makes or builds the project without showing its menus, writes the messages on
   the user's screen, and ends. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "HEAP.H"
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
#include "MESSAGE.H"
#include "COMPRUN.H"
#include "LINKER.H"
#include "IDEMEM.H"
#include "IDEMAIN.H"

/* results of compileFile() and translateFile(): 0 good, 1 warnings, 2 errors, 3 fatal, and */
#define FOR_ASSEMBLER	4		/* there is an assembler file that must still be translated */
#define STOPPED		0x7FFF
#define FAILED		(-1)

#define MAKE_AND_RUN	2		/* makeExe()'s */
#define LINK_ONLY	0x40

/* closeProgress()'s */
#define COMPILED	8
#define INTERRUPTED	0x20

/* the options as the compiler wants them */
extern signed char NAME_LIMIT;
extern unsigned char OPTION_OVERLAY_CODE, OPTION_WINDOWS_MODE, OPTION_FLAGS;
extern char far *OPTION_OUTPUT_DIR;
extern char far *OPTION_OBJECT_NAME;
extern char far *PCH_FILE_NAME;
extern char noDebugInfo;		/* DS:670F */
extern signed char C31_MEMORY_OPTION;
struct warningSwitch { char name[3]; char on; };
#define WARNINGS	((struct warningSwitch *)WARNING_SWITCH_TABLE)

/* and as the dialogs keep them: texts, and one bit for the button that is on */
extern char identifierText[], errorsText[], warningsText[];	/* DS:06AE 06B2 06B7 */
extern char farThresholdText[], codePackSizeText[], segmentAlignText[];		/* DS:0A6B 0A73 0A7B */
extern unsigned codePackSize, segmentAlign;		/* DS:0694 0696 */
extern unsigned prologKind, outputKind, assumeSsIsDs;	/* DS:00B8 00BA 00BE */
extern char linkerDebug, compilerDebug;		/* DS:067B 067A */
extern int stopAfter;				/* DS:069A: the result that stops a make */
extern int alwaysCpp;				/* DS:069C */
extern char outputDirectory[];			/* DS:0927 */
extern int isResource;				/* DS:8936 */
extern int autoSaveProject;			/* DS:00A6 */

/* the assembler run that the compiler has prepared */
extern char far *TASM_OBJECT_NAME;
extern char far *TASM_SOURCE_NAME;
extern char far *TASM_OPTIONS;
extern char near TOKEN_TEXT_BUFFER[];
extern unsigned near ERROR_JUMP_BUFFER[];
extern struct date CURRENT_DATE;
extern struct time CURRENT_TIME;
extern unsigned DIAGNOSTIC_COUNT;
extern int COMPILE_ONE_FILE(char far *name);
extern void RTL_GETDATE(struct date far *);
extern void RTL_GETTIME(struct time far *);
extern char far *RTL_STRCHR(char far *text, int c);

extern char objectExtension[], cppExtension[], exeExtension[];	/* DS:0CD5 0CDA 0CE4 */
extern char dllExtension[], resourceExtension[];	/* DS:0CEE 0CF8 */
extern char notEnoughMemory[], breakHint[];		/* DS:0D14 0F69 */
extern char far translatorMissing[];				/* 12A6:09DE: "Translator not installed: " */

/* the progress window (115E) */
extern int progressReady;				/* DS:87C2: its texts for a compile are there */
extern void showHint(char *text);
extern void beginProgress(int purpose);		/* 115E:004F */
extern void prepareProgress(int purpose);	/* 115E:0118 */
extern void showFile(char *name);		/* 115E:020E */
extern int closeProgress(int state);		/* 115E:02AC */
extern unsigned cursorPlace(void);			/* 15E8:0000: line and column */
extern void clearPage(void);			/* 15B6:0254 */

/* the other parts of the IDE */
extern int buildProject(void);			/* 0074:0489 */
extern int makeExe(int purpose);		/* 0074:0976 */
extern int startOnly(int how);			/* 11C2:0219 */
extern void restoreDebugger(void);
extern void closeMenus(int level);		/* 124A:1912 */
extern void checkDirectories(void);		/* 11AE:0000 */
extern void showFatal(char far *, char far *);
extern void showProjectWindow(void);		/* 125F:031C */

/* start and end */
extern void askSwitchLetter(void);		/* 0BFD:000D */
extern int memoryForEms, extendedReserve, extendedSize;	/* DS:00B0 00B2 00B4 */
extern int lcdColours;				/* DS:9A86 */
extern int restorePalette;			/* DS:2AB0 */
extern char pchFile[];				/* DS:8D90 */
extern int forWindows;				/* DS:8AF2 */
extern char fileFromSwitch[];			/* DS:00C0: /n */
extern char far programPath[];			/* 107C:009A */
extern char far commandLineHelp[];		/* 1238:0000 */
extern char far makingStatus[];			/* 12A4:03B7 */
extern void cdecl C0_TERMINATE(int);
extern void INSTALL_BREAK_HANDLERS(int);
extern void switchInt9(void);
extern void installErrorHandler(void);
extern int startDesktop(void);			/* 123A:041A: the first command */
extern void quitIde(int code);			/* 123A:0162 */
extern int isSpecialWindow(void far *window);	/* 1268:1486 */
extern void showStatus(char far *status);	/* 03FF:02F8 */
extern void runMenus(int command);		/* 1268:17AB */
extern void saveProject(void);			/* 11A7:1574 */
extern void far *EDITED_WINDOW;
extern void startMessages(int);			/* 117C:050A */
extern void drawMessages(void);			/* 117C:00B0 */

int batchMode = 0;
int dualMonitor = 0;
char firstFile[80] = " ";

struct date CURRENT_DATE;
struct time CURRENT_TIME;
unsigned commandArguments;
char givenFile[80];
char targetMade[80];
long linesDone;
int linkState;
unsigned outerFrame[7];			/* where an error goes that no command catches */
int runningJob;
char currentFile[128];
unsigned messagesMade;
unsigned mistakesMade;
char systemPath[68];
char objName[80];

/* the window with the messages, if there are any */
int removeMessages(void)
{
	if (messageCount) {
		startMessages(0);
		drawMessages();
	}
	return DONE;
}

/* makes texts of the numbers, and the compiler's options of the buttons. A button that is in the low byte
   of its word, from an older configuration probably, moves to the high one. */
void takeOptions(void)
{
	formatInto(identifierText, "%d", NAME_LIMIT);
	formatInto(errorsText, "%d", OPTION_ERROR_LIMIT);
	formatInto(warningsText, "%d", OPTION_WARNING_LIMIT);
	formatInto(farThresholdText, "%u", FAR_DATA_THRESHOLD);
	formatInto(codePackSizeText, "%u", codePackSize);
	formatInto(segmentAlignText, "%u", segmentAlign);

	if (!prologKind) prologKind = 0x8000;
	if (!outputKind) outputKind = 0x8000;
	if (prologKind & 0xF0) prologKind <<= 4;
	if (outputKind & 0xF0) outputKind <<= 4;

	OPTION_OVERLAY_CODE = 0;
	OPTION_WINDOWS_MODE = 0;
	switch (prologKind) {
		case 1: OPTION_OVERLAY_CODE = 1; break;
		case 0x100: OPTION_WINDOWS_MODE = 1; break;
		case 0x200: OPTION_WINDOWS_MODE = 3; break;
		case 0x400: OPTION_WINDOWS_MODE = 4; break;
		case 0x800: OPTION_WINDOWS_MODE = 2; break;
		case 0x4000: OPTION_WINDOWS_MODE = 5; break;
	}

	compilerDebug = linkerDebug = 0;
	if (outputKind & 0x8001) {
		linkerDebug = 2;
		compilerDebug = 1;
	} else if (outputKind & 0x700) {
		linkerDebug = 2;
		compilerDebug = 2;
	} else if (outputKind & 0x4800) {
		linkerDebug = 3;
		compilerDebug = 2;
	}

	OPTION_SS_EQUALS_DS = OPTION_DS_NOT_SS = 0;
	switch (assumeSsIsDs) {
		case 1: OPTION_DS_NOT_SS = 1; break;
		case 0x100: OPTION_SS_EQUALS_DS = 1; break;
	}

	/* the dialogs have one button for warnings of the same name */
	WARNINGS[6] = WARNINGS[7] = WARNINGS[8] = WARNINGS[9];
	WARNINGS[26] = WARNINGS[27];
	WARNINGS[58] = WARNINGS[57];
}

/* Compiles one file with the options of its item in the project. The result stays STOPPED when an error
   ended the compile through the frame of CATCH_ERROR(). */
int compileFile(char *name)
{
	char options[128];
	char object[84];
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
		fetchCurrentOutput(object);
		checkDirectories();
		joinName(currentFile);
		showFile(currentFile);
		if (!object[0]) {
			OPTION_OBJECT_NAME = 0;
			OPTION_OUTPUT_DIR = outputDirectory;
		} else {
			OPTION_OBJECT_NAME = object;
			OPTION_OUTPUT_DIR = 0;
		}
		WARNINGS[26].on = WARNINGS[27].on;
		acceptAnyName = 1;
		dropResults(1);
		getLocalOptions(options);
		expandMacros(options, 7, 1);
		IDE_EXTRA_OPTIONS = options;
		PCH_FILE_NAME = pchFile;
		if (currentFlagsOfItem() & NO_DEBUG_INFO) noDebugInfo = 1;
		else noDebugInfo = 0;
		result = COMPILE_ONE_FILE(currentFile);
		IDE_EXTRA_OPTIONS = 0;
		closeCompilation(result <= stopAfter ? 1 : 0);
		acceptAnyName = 0;
		RTL_MEMMOVE(ERROR_JUMP_BUFFER, outerFrame, 14);
		linesDone += LINES_COMPILED;
		mistakesMade += ERROR_TOTAL;
		messagesMade += DIAGNOSTIC_COUNT;
		LINES_COMPILED = ERROR_TOTAL = DIAGNOSTIC_COUNT = 0;
	}
	catchDepth--;
	return result;
}

/* A file that does not go to the compiler goes to its item's program, or to the import librarian or the
   resource compiler, whose window is the progress window. */
int translateFile(char *name)
{
	int number;
	char title[80];
	char line[200];
	char shown[200];
	int result, program;

	splitName(name);
	if (COMPARE_NAME(pathSuffix, exeExtension) && COMPARE_NAME(pathSuffix, dllExtension)) translatorOfItem(title);
	else if (forWindows) STRING_COPY(title, "~Import Librarian");
	else STRING_COPY(title, "R~esource Compiler");

	if (title[0] == 0) {
		if ((result = compileFile(name)) == FOR_ASSEMBLER) {
			formatInto(line, "$NOSWAP $CAP MSG(TASM2MSG) %s %s,%s", TASM_OPTIONS, TASM_SOURCE_NAME, TASM_OBJECT_NAME);
			if ((program = findTransfer("~Turbo Assembler", 1)) == NOT_THERE) {
				STRING_COPY(title, "~Turbo Assembler");
				dropTilde(title);
				showFatal(translatorMissing, title);
				deleteFile(TASM_SOURCE_NAME);
				result = FAILED;
			} else {
				result = runTransfer(program, line) == 0 ? 0 : stopAfter + 1;
				closeCompilation(result <= stopAfter ? 1 : 0);
				if (result) deleteFile(TASM_OBJECT_NAME);
				else deleteFile(TASM_SOURCE_NAME);
			}
			progressReady = 0;
			prepareProgress(1);
			if (result) {
				mistakesMade++;
				messagesMade++;
			}
		}
		return result;
	} else {
		isResource = COMPARE_NAME(pathSuffix, resourceExtension) == 0;
		if ((program = findTransfer(title, 1)) == NOT_THERE) {
			dropTilde(title);
			showFatal(translatorMissing, title);
			result = FAILED;
		} else {
			getLocalOptions(line);
			if (line[0] == 0 && !(currentFlagsOfItem() & OWN_OPTIONS) && (number = transferByTitle(title)) != NOT_THERE)
				addTransferOptions(number, line);
			copyText(shown, line);
			expandMacros(shown, 7, 0);
			dropTilde(title);
			showStatusWindow();
			clearPage();
			paintMark(1, 3, "Running: ", 0);
			paintMark(3, 4, title, 0);
			paintMark(1, (cursorPlace() >> 8) + 1, "Command Line: ", 0);
			paintMark(3, (cursorPlace() >> 8) + 1, shown, 0);
			showHint(breakHint);
			result = runTransfer(program, line) == 0 ? 0 : stopAfter + 1;
			closeCompilation(result <= stopAfter ? 1 : 0);
		}
		progressReady = 0;
		prepareProgress(1);
		if (result) {
			mistakesMade++;
			messagesMade++;
		}
		updateStatusWindow(0, 1);
		return result;
	}
}

/* the file that gives the program its name: of the project, or the one on top */
char *programSource(char *to)
{
	int number = -1;

	if (projectName[0]) {
		if (projectOpen) {
			if (findNextItem(&number) == -1) {	/* match: the same as after the if, so BCC joins the two */
				STRING_COPY(to, WINDOW_FILE_NAME(editorOnTop()));
				return to;
			}
			STRING_COPY(to, ((struct projectItem far *)handleAddress(projectItems))[number].name);
			return to;
		}
		STRING_COPY(to, projectName);
		return to;
	}
	STRING_COPY(to, WINDOW_FILE_NAME(editorOnTop()));
	return to;
}

static char * near fileOnTop(void)
{
	return WINDOW_FILE_NAME(editorOnTop());
}

/* the names of the program and of the object file for the menus: on the drive of the output directory, or on
   the current one */
void nameResults(void)
{
	char source[80];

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
	if (projectOpen) givenFile[0] = 0;
	else STRING_COPY(givenFile, projectName);
}

/* compiles all again: without the precompiled header, and without the times that make compares */
int buildAll(void)
{
	int result;

	deleteFile(pchFile);
	removeAllLists();
	restoreDebugger();
	closeMenus(-1);
	if ((result = buildProject()) == DONE) result = makeExe(result);
	return result;
}

int makeProgram(void)
{
	restoreDebugger();
	closeMenus(-1);
	return makeExe(1);
}

int linkProgram(void)
{
	restoreDebugger();
	closeMenus(-1);
	return makeExe(LINK_ONLY);
}

int compileOnTop(void)			/* the file of the editor on top */
{
	int key;
	char *name;
	int result;

	if (CATCH_ERROR()) {
		catchDepth--;
		closeProgress(INTERRUPTED);
		return DONE;
	}
	restoreDebugger();
	closeMenus(-1);
	name = fileOnTop();
	progressReady = 0;
	beginProgress(1);
	prepareProgress(1);
	setCurrentItem(name);
	result = translateFile(name);
	showRoom();
	result = result == STOPPED ? INTERRUPTED : COMPILED;
	key = closeProgress(result);
	stopMaking();
	showProjectWindow();
	catchDepth--;
	return key;
}

int makeAndRun(int how)			/* and starts the program under the debugger */
{
	int result;

	restoreDebugger();
	if ((result = makeExe(MAKE_AND_RUN)) == MAKE_AND_RUN) result = startOnly(how);
	return result;
}

/* The switches are those of the text at commandLineHelp, and /n, which it does not tell: a file name that
   goes to fileFromSwitch. For /x the text says: /x=r,n keeps r KB of extended memory for other programs and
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
	INSTALL_BREAK_HANDLERS(1);
	switchInt9();
	installErrorHandler();
	initMemory(arguments[0]);
	STRING_COPY(systemPath, programPath);
	splitName(systemPath);
	pathName[0] = 0;
	pathSuffix[0] = 0;
	joinName(systemPath);
	installEmulatorVector();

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
					if (*s != '-') C31_MEMORY_OPTION = 1;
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

	if (C45_SETJUMP(outerFrame)) quitIde(3);
	else RTL_MEMMOVE(ERROR_JUMP_BUFFER, outerFrame, 14);
	i = startDesktop();
	if (given) STRING_COPY(fileFromSwitch, arguments[given] + 2);
	if (batchMode) {
		if (projectOpen && isSpecialWindow(EDITED_WINDOW)) {
			leaveIde(1);
			return 0;
		}
		showStatus(makingStatus);
		if (batchMode == MAKE_ONLY) makeProgram();
		else buildAll();
		if (autoSaveProject) saveProject();
		leaveScreen(1);
		for (i = 1; i <= messageCount; i++) {
			writeMessageAsText(i);
			printText(TOKEN_TEXT_BUFFER);
			printText("\n");
		}
		restoreSystem();
		return mistakesMade ? 1 : 0;
	}
	runMenus(i);
	quitIde(0);
	return 0;
}
