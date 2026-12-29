/* target: seg011 */
/* opts: -mm -p -Y -O -Z -d -y */
/* BUILD.C: makes the program: finds out which files of the project must be translated, collects what the linker gets, links,
   and calls the resource compiler and the import librarian. At the end the dialog Options|Application.

   The linker's command line is a block of texts in five lists; the variables at linkFiles tell it where each begins. An item has the
   offset of the next one (0: the last), then the text. Texts of two bytes, the first 0xFF, are switches between the files. */
#include <dos.h>
#include "RTL.H"
#include "CATCH.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "FILES.H"
#include "IDETEXT.H"
#include "SCREEN.H"
#include "EDITOR.H"
#include "NOTICE.H"
#include "TEXTS.H"
#include "PROJECT.H"
#include "PROJDATE.H"
#include "TRANSFER.H"
#include "MESSAGE.H"
#include "COMPRUN.H"
#include "PROGRESS.H"
#include "OPTIONS.H"
#include "DIALOGS.H"
#include "DLGTOOLS.H"
#include "IDEWIN.H"
#include "IDEMEM.H"
#include "IDEMAIN.H"
#include "BUILD.H"

/* the lists of the linker, and flags for addForLinker() */
#define LIST_OBJECTS		1
#define LIST_LIBRARIES		2
#define LIST_PROGRAM		4
#define LIST_MAP		8
#define LIST_DEFINITION		0x100
#define ALL_LISTS		0x10F
#define DEBUG_INFO_AGAIN	0x10	/* only addForLinker() sets it: debug information is wanted again behind this file */
#define WITHOUT_DEBUG		0x20
#define IN_OVERLAY		0x40
/* for a file of the project with these flags */
#define FOR_ITEM(list, flags)	((!((flags) & ITEM_OVERLAY) ? (list) : (list) | IN_OVERLAY) | (!((flags) & NO_DEBUG_INFO) ? 0 : WITHOUT_DEBUG))

/* results of translateFile() */
#define STOPPED		0x7FFF

#define NO_TIME		(-1L)		/* FILE_TIME() gives it, or 0, for a file that is not there */
#define HAS_TIME(t)	((t) != 0 && (t) != NO_TIME)

extern long FILE_TIME(char far *name);
extern void SET_FILE_TIME(char *name, long time);
extern int CTRL_BREAK_PRESSED(void);
extern int compareLetters(char far *a, char far *b, int n);
extern char far *findAnyOf(char far *text, char far *characters);
extern unsigned heapBlockSize(void far *block);
extern unsigned DIAGNOSTIC_COUNT, ERROR_TOTAL;
extern signed char CTYPE_BY_CHAR[];
#define BLANK	1

extern char exeProgram[];
extern char dottedExtension[];			/* DS:220E: ".CPP", or what the user has chosen; defaultExtension begins behind the dot */
extern unsigned *linkFiles;			/* DS:0684 */
extern int linkObjects, linkMap, linkLibraries, linkDefinition;	/* DS:0688 068C 068E 0690 */
extern char *findMacro(char *text, int number, int where);	/* 12AB:1E5A: the text behind the macro and its '(' */
#define MACRO_DEP	0x18
extern void updateBreakpoints(void);		/* 1197:0CE7 */
extern void showProjectWindow(void);		/* 125F:031C */
extern drawnControl far applicationDrawn;
extern button far applicationOk;

char *programFile = exeProgram;
static char overlayBegins[] = "\xFF\1";
static char overlayEnds[] = "\xFF\2";
static char debugOn[] = "\xFF\3";
static char debugOff[] = "\xFF\4";
static char modelLetters[6] = "TSMCLH";

/* the compiler lays these out by a key of their names, which is why not all of them are the first that come to mind */
char makeItemName[NAME_SIZE];		/* the parts of itemFile: setSuffix() */
char makeItemType[EXTENSION_SIZE];
int applicationButton;			/* DOS_STANDARD... */
int resourceWanted;		/* the file being translated goes to the resource compiler */
char far *outputCaption;		/* the five options as the dialog shows them */
char far *prologLabel;
char far *memoryModelNow;
char far *graphText;
char far *ssTitle;
char projectName[80];
int presetPressed;		/* one of the buttons of the dialog was */
long exeTime;		/* of the program before this make */
char itemFile[80];		/* the file that makeExe() is at, and a buffer for names */
char exeProgram[80];		/* the program that is made */
int mustRunRc;		/* the resources are newer than the program */
unsigned finalMap;		/* the last item of a list, or 0 */
unsigned finalObj;
int mayLink;		/* 0 after an error, or Ctrl-Break */
unsigned finalLib;
int mustLink;
unsigned namesEnd;		/* the used part of linkItems */
char defText[80];		/* the module definition file */
unsigned lastExe;
char resText[80];		/* the compiled resources */
int forImportLibrary;
unsigned linkItems;		/* the block for the linker */
char overlayOn;		/* the files at the end of the lists go to overlays */
int makeParts;

/* gives the file the suffix when it has none, or always. Its name and suffix go to makeItemName and makeItemType */
static void near setSuffix(char *file, char *suffix, int always)
{
	char drive[DRIVE_SIZE];
	char directory[66];

	makeParts = splitPath(file, drive, directory, makeItemName, makeItemType);
	if (always || !(makeParts & HAS_EXTENSION)) {
		joinInto(file, drive, directory, makeItemName, suffix);
		copyText(makeItemType, suffix);
	}
}

static int near hasSuffix(char *suffix)
{
	return compareTexts(makeItemType, suffix) == 0;
}

/* Cx.LIB: the user has a library of his own in place of ours */
static int near isCLibrary(void)
{
	return makeItemName[0] == 'C' && findCharacter(startupLetters, makeItemName[1]);
}

static int near findLibrary(char *name, int currentToo)
{
	return findOnPath(name, libraryDirectories, currentToo);
}

/* the first file of the project begins with C0: no start-up code is added */
static int near isStartup(void)
{
	char object[80];

	if (compareLetters(makeItemName, startupName, 2) == 0) {
		if (hasSuffix(objectExtension)) return 1;
		objectNameOf(object, makeItemName);
		splitName(object);
		return compareLetters(pathName, startupName, 2) == 0 && compareTexts(pathSuffix, objectExtension) == 0;
	}
	return 0;
}

/* the program must be linked when this file is newer */
static void near checkLinkTime(char *file)
{
	long time;

	if (!mustLink) {
		time = FILE_TIME(file);
		if (time == NO_TIME || exeTime < time) mustLink = 1;
	}
}

extern void outputName(char *to, char *name, char *suffix);

void objectNameOf(char *to, char *name)
{
	fetchCurrentOutput(to);
	if (!*to) outputName(to, name, objectExtension);
}

void resourceNameOf(char *to, char *name)
{
	fetchCurrentOutput(to);
	if (!*to) outputName(to, name, compiledResourceExtension);
}

void outputName(char *to, char *name, char *suffix)
{
	joinText(joinText(addSlash(copyText(to, outputDirectory)), name), suffix);
}

static void near growBlock(void far *block, int more)
{
	RESIZE_POOL_BLOCK(block, heapBlockSize(block) + more);
}

/* puts the item at namesEnd at the end of its list */
static void near linkItem(int list)
{
	switch (list) {
		case LIST_OBJECTS:
			if (finalObj == 0) linkObjects = finalObj = namesEnd;
			else {
				*(int far *)MK_FP(linkItems, finalObj) = namesEnd;
				finalObj = namesEnd;
			}
			break;
		case LIST_LIBRARIES:
			if (finalLib == 0) linkLibraries = finalLib = namesEnd;
			else {
				*(int far *)MK_FP(linkItems, finalLib) = namesEnd;
				finalLib = namesEnd;
			}
			break;
		case LIST_PROGRAM:
			if (lastExe == 0) linkTextAt = lastExe = namesEnd;
			else {
				*(int far *)MK_FP(linkItems, lastExe) = namesEnd;
				lastExe = namesEnd;
			}
			break;
		case LIST_MAP:
			if (finalMap == 0) linkMap = finalMap = namesEnd;
			else {
				*(int far *)MK_FP(linkItems, finalMap) = namesEnd;
				finalMap = namesEnd;
			}
			break;
		case LIST_DEFINITION:
			linkDefinition = namesEnd;
			break;
	}
	*(int far *)MK_FP(linkItems, namesEnd) = 0;
}

static void near addForLinker(char *text, int list)
{
	int size;

	if (list & WITHOUT_DEBUG) {
		list &= ~WITHOUT_DEBUG;
		if (debugInfo != 2) {
			addForLinker(debugOff, list & (LIST_OBJECTS | LIST_LIBRARIES));
			list |= DEBUG_INFO_AGAIN;
		}
	}
	if (list & IN_OVERLAY) {
		list &= ~IN_OVERLAY;
		if (!overlayOn && (outputKind & OUTPUT_OVERLAID)) {
			addForLinker(overlayBegins, list & (LIST_OBJECTS | LIST_LIBRARIES));
			overlayOn = 1;
		}
	} else if (overlayOn != 0 && (list & (LIST_OBJECTS | LIST_LIBRARIES))) {
		overlayOn = 0;
		addForLinker(overlayEnds, list & (LIST_OBJECTS | LIST_LIBRARIES));
	}
	capitals(text);
	size = STRING_LENGTH(text) + 3;
	HEAP_MODE_SET_BIT13(&linkItems);
	growBlock(&linkItems, size);
	STRING_COPY(ADDRESS(linkItems, namesEnd + 2), text);
	linkItem(list & ALL_LISTS);
	namesEnd += size;
	if (list & DEBUG_INFO_AGAIN) addForLinker(debugOn, list & (LIST_OBJECTS | LIST_LIBRARIES));
}

static void near addStartup(void)
{
	char far *format;
	char name[80];

	if (outputKind & OUTPUT_DLL) format = dllStartupObject;
	else if (outputKind & OUTPUT_WINDOWS) format = windowsStartupObject;
	else if (assumeSsIsDs == SS_ALWAYS_DS) format = fullStartupObject;
	else format = startupObject;
	formatInto(name, OVR_ENSURE_IMAGE_LOADED(format), modelLetters[OPTION_MEMORY_MODEL]);
	findLibrary(name, 0);
	addForLinker(name, LIST_OBJECTS);
	checkLinkTime(name);
}

/* Makes all object files old, so that the next make translates all */
int buildProject(void)
{
	int more;
	int state = NOTHING_DONE;
	int result = DONE;

	openProgress(TO_BUILD);
	if (CATCH_ERROR()) {
		if (state != NOTHING_DONE) state = BROKEN_OFF;
	} else {
		beginItemList();
		while ((more = nextItemToMake(itemFile)) != 0) {
			if (more < 0) {
				state = BROKEN_OFF;
				break;
			}
			setSuffix(itemFile, dottedExtension, 0);
			if (CTRL_BREAK_PRESSED()) {
				state = INTERRUPTED;
				break;
			}
			if (!hasSuffix(objectExtension) && !hasSuffix(libraryExtension)) {
				splitName(itemFile);
				if (!hasSuffix(resourceExtension)) objectNameOf(itemFile, pathName);
				else resourceNameOf(itemFile, pathName);
				SET_FILE_TIME(itemFile, 0L);
			}
		}
		stopMaking();
	}
	if (state != NOTHING_DONE) result = closeProgress(state);
	catchDepth--;
	return result;
}

static int near beginLinkerFiles(void)
{
	POOL_INIT(&linkItems, 2);
	linkText = (int far *)&linkItems;
	namesEnd = finalObj = finalLib = lastExe = finalMap = 0;
	overlayOn = 0;
	return 0;
}

static int near endLinkerFiles(void)
{
	FREE_HANDLE_BLOCK(&linkItems);
	return 0;
}

/* The options of an item can name files that it depends on: $DEP(a.h, b.h). They are looked for from the project's directory.
   1: one is newer than the time, -1: a directory is wrong */
static int near dependsOnNewer(long time)
{
	int last;
	char options[128];
	char directory[80];
	char name[80];
	char *s;
	char *file;

	directory[0] = 0;
	getLocalOptions(options);
	s = options;
	while (*s != 0 && (file = findMacro(s, MACRO_DEP, 1)) != 0) {
		last = 0;
		s = file;
		if (!directory[0]) {
			splitName(projectName);
			joinInto(directory, pathDrive, pathDirectory, 0, 0);
		}
		while (!last) {
			while (CTYPE_BY_CHAR[*file] & BLANK) RTL_MEMMOVE(file, file + 1, STRING_LENGTH(file));
			s = (char *)findAnyOf(file, " \t,;)");
			if (!*s) last = 1;
			else if (*s == ')') {
				*s++ = 0;
				last = 1;
			} else *s++ = 0;
			completeName(copyText(name, file), directory, 0, 0);
			wholeDirectory(pathDrive, pathDirectory, directory);
			joinName(name);
			if (!(completeName(name, 0, 0, 0) & IS_COMPLETE)) {
				showFatal(invalidDirectory, name);
				return -1;
			}
			if (FILE_TIME(name) > time) return 1;
			file = s;
		}
	}
	return 0;
}

/* Translates the file of itemFile when that is needed. An error is told to the caller in *state, and in mayLink */
static void near makeItem(register int *state)
{
	long sourceTime, resultTime;
	int result = 0;
	int flags;
	char object[80];
	register int old;

	splitName(itemFile);
	if (resourceWanted == 0) objectNameOf(object, pathName);
	else resourceNameOf(object, pathName);
	if (!((flags = currentFlagsOfItem()) & NOT_LINKED)) addForLinker(object, FOR_ITEM(LIST_OBJECTS, flags));
	if (*state != TO_LINK) {
		resultTime = FILE_TIME(object);
		if (HAS_TIME(resultTime)) {
			if (resourceWanted == 0) mustLink |= exeTime < resultTime ? 1 : 0;
			else mustRunRc = exeTime < resultTime ? 1 : 0;
			showCheckText(*state);
			writeAt(2, 3, itemFile);
			clearTail();
			if ((sourceTime = FILE_TIME(itemFile)) != 0 && sourceTime != NO_TIME && resultTime >= sourceTime) {
				/* a slip: old has no value yet when the next test does not give it one */
				if (checkAutoDependencies && resourceWanted == 0) {
					if ((old = isItOutdated(object, resultTime)) == -1) {
						*state = BROKEN_OFF;
						mayLink = 0;
						return;
					}
				}
				if (!old) {
					if ((old = dependsOnNewer(resultTime)) == -1) {
						*state = BROKEN_OFF;
						mayLink = 0;
						return;
					}
				}
				if (!old) return;
			}
		}
		if (resourceWanted == 0) mustLink = 1;
		else mustRunRc = 1;
		if (!progressReady) prepareStatusWindow(TO_MAKE);
		result = translateFile(itemFile);
		if (result > stopAfter) {
			if (result == STOPPED) *state = BROKEN_OFF;
			mayLink = 0;
		}
	}
}

/* 1 when exeProgram is a program for Windows that the resource compiler has not marked yet: until then it expects no version 3.0 */
static int near mustMark(void)
{
	char header[64];
	int file;
	char *p;
	struct exeHeader { int unused[12]; int relocations; int more[17]; long newHeader; };
	struct newHeader { int mark; int unused[30]; int windowsVersion; };
	struct newHeader *new;

	if ((file = OPEN_FILE(exeProgram, 0)) < 0) return 0;
	if (readFile(file, header, 64) >= 64) {
		p = header;
		if (((struct exeHeader *)p)->relocations == 0x40) {
			seekFile(file, ((struct exeHeader *)p)->newHeader, 0);
			if (readFile(file, header, 64) >= 64) {
				new = (struct newHeader *)header;
				if (new->mark != ('E' << 8 | 'N')) goto close;
				if (new->windowsVersion != 0x300) {
					CLOSE_FILE(file);
					return 1;
				}
			}
		}
	}
close:
	CLOSE_FILE(file);
	return 0;
}

/* the library is looked for in the library directories only */
#define ADD_LIBRARY()	findLibrary(itemFile, 0); addForLinker(itemFile, LIST_LIBRARIES)

int makeExe(int state)
{
	int more;
	int ownLibrary = 0;
	int flags;
	int linked;
	int hasLinked = 0;
	register int bind = 0;
	int linkResult = 0;
	int isNew = 0;
	long now;
	int result = DONE;

	mustLink = state == TO_LINK ? 1 : 0;
	forImportLibrary = resourceWanted = mustRunRc = 0;
	linkDefinition = defText[0] = 0;
	mayLink = 1;
	openProgress(state);
	progressReady = 0;
	if (CATCH_ERROR()) {
		state = BROKEN_OFF;
		goto end;
	}
	beginItemList();
	if (beginLinkerFiles()) goto end;
	programSource(itemFile);
	splitName(itemFile);
	outputName(itemFile, pathName, outputKind & OUTPUT_DLL ? dllExtension : exeExtension);
	fullPath(exeProgram, itemFile);
	exeTime = FILE_TIME(exeProgram);
	addForLinker(exeProgram, LIST_PROGRAM);
	if (!mustLink) {
		if (!fileExists(exeProgram)) mustLink = 1;
		else exeTime = FILE_TIME(exeProgram);
		if (getListChange() > exeTime) mustLink = 1;
	}
	if (mapFileKind != 0) {
		copyText(itemFile, exeProgram);
		setSuffix(itemFile, mapExtension, 1);
		addForLinker(itemFile, LIST_MAP);
	}
	if (nextItemToMake(itemFile) <= 0) goto end;
	setSuffix(itemFile, dottedExtension, 0);
	if (isStartup()) {
		if (hasSuffix(objectExtension)) {
			addForLinker(itemFile, LIST_OBJECTS);
			goto check;
		}
	} else addStartup();
	goto first;
	while (mayLink && (more = nextItemToMake(itemFile)) != 0) {
		if (more < 0) {
			state = BROKEN_OFF;
			mayLink = 0;
			break;
		}
		setSuffix(itemFile, dottedExtension, 0);
	first:
		if (CTRL_BREAK_PRESSED()) {
			state = INTERRUPTED;
			mayLink = 0;
			break;
		}
		flags = currentFlagsOfItem();
		linked = !(flags & NOT_LINKED);
		if (hasSuffix(libraryExtension)) {
			if (!(makeParts & (HAS_DIRECTORY | HAS_DRIVE))) findLibrary(itemFile, 1);
			if (linked) addForLinker(itemFile, FOR_ITEM(LIST_LIBRARIES, flags));
			ownLibrary |= isCLibrary();
		} else if (hasSuffix(objectExtension)) {
			if (linked) addForLinker(itemFile, FOR_ITEM(LIST_OBJECTS, flags));
		} else if (hasSuffix(definitionExtension)) {
			if (linked) addForLinker(itemFile, LIST_DEFINITION);
			STRING_COPY(defText, itemFile);
		} else if (hasSuffix(compiledResourceExtension)) STRING_COPY(resText, itemFile);
		else {
			if (hasSuffix(resourceExtension)) {
				splitName(itemFile);
				resourceNameOf(resText, pathName);
				resourceWanted = 1;
			}
			makeItem(&state);
			resourceWanted = 0;
		}
		if (linked) {
		check:
			checkLinkTime(itemFile);
		}
	}
	if (mistakesMade || !mayLink) goto end;
	if (stopAfter == 3 && state != TO_LINK) {
		mayLink = 0;
		goto end;
	}
	if (mustLink) {
		showLinkerTitles(exeProgram);
		if (outputKind & OUTPUT_OVERLAID) {
			STRING_COPY(itemFile, OVR_ENSURE_IMAGE_LOADED(overlayLibrary));
			ADD_LIBRARY();
		}
		if (!ownLibrary) {
			char letter;
			register int kind;

			if (outputKind & OUTPUT_DLL) {
				/* the stack of a DLL is not in its data segment: small and medium take the libraries with far data */
				switch (OPTION_MEMORY_MODEL) {
					case 1: kind = 3; break;
					case 2: kind = 4; break;
					default: kind = OPTION_MEMORY_MODEL; break;
				}
			} else kind = OPTION_MEMORY_MODEL;
			letter = startupLetters[kind];
			if (outputKind & (OUTPUT_WINDOWS | OUTPUT_DLL)) {
				formatInto(itemFile, OVR_ENSURE_IMAGE_LOADED(windowsLibrary), letter);
				ADD_LIBRARY();
				STRING_COPY(itemFile, OVR_ENSURE_IMAGE_LOADED(importLibrary));
				ADD_LIBRARY();
			}
			if (OPTION_FLOAT_MODE != 0) {
				if (!(outputKind & (OUTPUT_WINDOWS | OUTPUT_DLL))) {
					STRING_COPY(itemFile, OVR_ENSURE_IMAGE_LOADED(OPTION_FLOAT_MODE == 1 ? emulatorLibrary : fp87Library));
					ADD_LIBRARY();
				}
				formatInto(itemFile, OVR_ENSURE_IMAGE_LOADED(mathLibrary), letter);
				ADD_LIBRARY();
			}
			formatInto(itemFile, OVR_ENSURE_IMAGE_LOADED(cLibrary), letter);
			ADD_LIBRARY();
			if (linkGraphics) {
				STRING_COPY(itemFile, OVR_ENSURE_IMAGE_LOADED(graphicsLibrary));
				ADD_LIBRARY();
			}
		}
		if ((linkResult = callLinker()) == 0) hasLinked = isNew = 1;
	}
	if (outputKind & (OUTPUT_WINDOWS | OUTPUT_DLL)) {
		bind = (hasLinked || mustRunRc) && !linkResult ? 1 : 0;
		if (!bind && !linkResult) bind = mustMark();
	}
	if (bind) {
		beginStep(bindingTitle);
		translateFile(exeProgram);
		clearStepLines();
	}
	if ((outputKind & OUTPUT_DLL) && importLibraryKind && !linkResult && !mistakesMade) {
		long libraryTime, definitionTime;
		register int make = 0;

		splitName(exeProgram);
		STRING_COPY(pathSuffix, libraryExtension);
		joinName(itemFile);
		if (importLibraryKind == 2) {
			if (defText[0] != 0) {
				definitionTime = FILE_TIME(defText);
				if (!HAS_TIME(definitionTime)) make = 1;
				else {
					libraryTime = FILE_TIME(itemFile);
					if (!HAS_TIME(libraryTime) || libraryTime < definitionTime) make = 1;
				}
			} else make = 1;
		} else if (importLibraryKind == 1) {
			if (hasLinked) make = 1;
			else {
				libraryTime = FILE_TIME(itemFile);
				if (!HAS_TIME(libraryTime) || libraryTime < exeTime) make = 1;
			}
		}
		if (make) {
			beginStep(implibTitle);
			forImportLibrary = 1;
			translateFile(exeProgram);
			clearStepLines();
		}
	}
	if (isNew && !mistakesMade) {
		now = FILE_TIME(exeProgram);
		((projectDate far *)farAddress(&projectChanged))->when = now;
	}
	*(int *)&linkModule = 0;
	if (progressReady) STOP_COMPILING(0);
	mistakesMade += ERROR_TOTAL;
	messagesMade += DIAGNOSTIC_COUNT;
	ERROR_TOTAL = DIAGNOSTIC_COUNT = 0;
	if (!hasLinked && !bind && !mistakesMade && state != TO_RUN) tellNothingToDo(exeProgram);
	if (linkResult || messagesMade && !stopAfter) mayLink = 0;
	else updateBreakpoints();
end:
	stopMaking();
	if (endLinkerFiles()) endIde(500);
	if (progressReady) showRoom();
	result = closeProgress(state);
	if (state != TO_LINK) showProjectWindow();
	catchDepth--;
	return result;
}

/* ---- Options|Application. The dialog shows five options, and each of its buttons sets all of them */
#define DOS_STANDARD	0x100
#define DOS_OVERLAY	0x101
#define WINDOWS_APP	0x102
#define WINDOWS_DLL	0x103

int commandApplication(void)
{
	switch (outputKind) {
		case (int)OUTPUT_DOS: outputCaption = standardDosExeText; break;
		case OUTPUT_OVERLAID: outputCaption = overlaidDosExeText; break;
		case OUTPUT_WINDOWS: outputCaption = windowsExeText; break;
		case OUTPUT_DLL: outputCaption = windowsDllText; break;
	}
	switch (prologKind) {
		case (int)PROLOG_DOS: prologLabel = dosStandardText; break;
		case PROLOG_OVERLAY: prologLabel = dosOverlayText; break;
		case PROLOG_WINDOWS_ALL: prologLabel = windowsAllFunctionsExportableText; break;
		case PROLOG_WINDOWS_EXPORTED: prologLabel = windowsExplicitFunctionsExportedText; break;
		case PROLOG_WINDOWS_SMART: prologLabel = windowsSmartCallbacksText; break;
		case PROLOG_DLL_ALL: prologLabel = windowsDllAllFunctionsText; break;
		case PROLOG_DLL_EXPORTED: prologLabel = windowsDllExplicitFunctionsText; break;
	}
	switch (OPTION_MEMORY_MODEL) {
		case 0: memoryModelNow = tinyText; break;
		case 1: memoryModelNow = smallText; break;
		case 2: memoryModelNow = mediumText; break;
		case 3: memoryModelNow = compactText; break;
		case 4: memoryModelNow = largeText; break;
		case 5: memoryModelNow = hugeText; break;
	}
	switch (assumeSsIsDs) {
		case SS_NEVER_DS: ssTitle = neverText; break;
		case SS_ALWAYS_DS: ssTitle = alwaysText; break;
		default: ssTitle = defaultForMemoryModelText; break;
	}
	if (linkGraphics) graphText = optionYes;
	else graphText = optionNo;
	presetPressed = 0;
	if (runDialog(&applicationDialog) == 1 && presetPressed) {
		switch (applicationButton) {
			case DOS_STANDARD:
				prologKind = outputKind = PROLOG_DOS;
				OPTION_MEMORY_MODEL = 1;
				linkGraphics = 1;
				assumeSsIsDs = SS_BY_MODEL;
				break;
			case DOS_OVERLAY:
				prologKind = outputKind = PROLOG_OVERLAY;
				OPTION_MEMORY_MODEL = 2;
				linkGraphics = 1;
				assumeSsIsDs = SS_BY_MODEL;
				break;
			case WINDOWS_APP:
				prologKind = PROLOG_WINDOWS_ALL;
				outputKind = OUTPUT_WINDOWS;
				OPTION_MEMORY_MODEL = 1;
				linkGraphics = 0;
				assumeSsIsDs = SS_BY_MODEL;
				break;
			case WINDOWS_DLL:
				prologKind = PROLOG_DLL_ALL;
				outputKind = OUTPUT_DLL;
				OPTION_MEMORY_MODEL = 3;
				assumeSsIsDs = SS_NEVER_DS;
				linkGraphics = 0;
				break;
		}
		takeOptions();
	}
	return DONE;
}

void drawApplication(void far *control, int event)
{
	int width;
	int line;
	char text[80];

	width = ((dialog far *)farAddress(&applicationDialog))->window.width;
	for (line = 1; line <= 7; line++) writeWithOptions(1, line, (char *)&width, 0x1B08);
	setColour(0x1B, 0);
	writeAt(28, 1, farAddress(currentSettings));
	writeAt(12, 3, farAddress(linkerOutput));
	writeAt(12, 4, farAddress(prologEpilog));
	writeAt(20, 5, farAddress(modelText));
	writeAt(6, 6, farAddress(assumeSsEqualsDs));
	writeAt(13, 7, farAddress(graphicsLibraryAsk));
	STRING_COPY(text, farAddress(outputCaption));
	dropTilde(text);
	writeAt(27, 3, text);
	STRING_COPY(text, farAddress(prologLabel));
	dropTilde(text);
	writeAt(27, 4, text);
	STRING_COPY(text, farAddress(memoryModelNow));
	dropTilde(text);
	writeAt(27, 5, text);
	STRING_COPY(text, farAddress(ssTitle));
	dropTilde(text);
	writeAt(27, 6, text);
	STRING_COPY(text, farAddress(graphText));
	dropTilde(text);
	writeAt(27, 7, text);
}

/* shows the options of the button that was pressed, and goes to OK */
static void near showChoice(void)
{
	drawApplication(&applicationDrawn, 1);
	currentControl(&applicationOk);
	drawControl(&applicationOk, 1);
	presetPressed = 1;
}

int pressedDosStandard(void)
{
	applicationButton = DOS_STANDARD;
	outputCaption = standardDosExeText;
	prologLabel = dosStandardText;
	memoryModelNow = smallText;
	graphText = optionYes;
	ssTitle = defaultForMemoryModelText;
	showChoice();
	return 0;
}

int pressedDosOverlay(void)
{
	applicationButton = DOS_OVERLAY;
	outputCaption = overlaidDosExeText;
	prologLabel = dosOverlayText;
	memoryModelNow = mediumText;
	graphText = optionYes;
	ssTitle = defaultForMemoryModelText;
	showChoice();
	return 0;
}

int pressedWindowsApp(void)
{
	applicationButton = WINDOWS_APP;
	outputCaption = windowsExeText;
	prologLabel = windowsAllFunctionsExportableText;
	memoryModelNow = smallText;
	graphText = optionNo;
	ssTitle = defaultForMemoryModelText;
	showChoice();
	return 0;
}

int pressedWindowsDll(void)
{
	applicationButton = WINDOWS_DLL;
	outputCaption = windowsDllText;
	prologLabel = windowsDllAllFunctionsText;
	memoryModelNow = compactText;
	ssTitle = neverText;
	graphText = optionNo;
	showChoice();
	return 0;
}
