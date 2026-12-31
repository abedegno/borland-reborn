/* target: ovr128 */
/* tprof: ovr113 */
/* tdw: seg005_052A */
/* td286: seg026 */
/* td286 bc30: seg027 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr122 */
/* tdw bc30: seg006_0A0C */
/* tprofw bc30: seg003_0640 */
/* td bc30: ovr134 */
/* CONFIG.C: loads and saves the configuration: the options, the colours, the directories, the macros and the windows.
   CONFIG.H describes the file and the variables. Turbo Profiler has no windows of 386 registers, so longRegisters is only set there */
#include <io.h>
#include <dos.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "WINDOWS.H"
#include "TOOLS.H"
#include "ASK.H"
#include "FILEWIN.H"
#include "LOGWIN.H"
#include "SYMLOAD.H"
#include "LOADPROG.H"
#include "MSGWIN.H"
#include "MODWIN.H"
#ifdef PROFILER
#include "ACTIVITY.H"
#include "AREAWIN.H"
#include "CALLWIN.H"
#include "CODEWIN.H"
#include "OVERWIN.H"
#include "PROFWIN.H"
#ifdef BC30
#include "ROUTWIN.H"
#endif
#ifdef TDW
#include "WINPROG.H"
#endif
#else
#include "BREAKWIN.H"
#include "WATCHES.H"
#include "CLASSWIN.H"
#include "CPUWIN.H"
#include "STACKWIN.H"
#include "HISTWIN.H"
#include "FPUWIN.H"
#ifdef BC30
#include "CLIPBRD.H"
#endif
#endif
#include "CONFIG.H"
#include "TEXTS.H"
#ifdef TD286
#include "PROTECT.H"
#endif

#define FILE_NAME_ROOM	82		/* for a name; the longest one is cut to leave room for the extension */
#define LONGEST_NAME	76
#define TEXT_ROOM	128

#define SAVE_FAILED	BY_VERSION(26, 25)		/* messages: "Error saving configuration" */
#define TITLE_CONFIGURATION 6		/* listTitles: "Enter name of configuration file" */

#ifndef PROFILER
typedef int (far pascal *opener)(place *at);
static opener openers[W_EVERY] = {	/* for the kinds that need nothing but a place */
	0, 0, 0, 0, 0,
	openSizedLog,
	0, 0,
	(opener)openWatchesWindow,
	openCoprocessorWindow,
	openStack,
	0, 0,
	openRegistersAlone,
	0, 0,
	newHistoryWindow
#ifdef BC30
	, openClipboard
#endif
#ifndef TD286
	, openMessagesWindowSized
#endif
};
#endif
static char paletteOfMode[] = { PALETTE_COLOUR, PALETTE_GREY, PALETTE_MONO, PALETTE_GREY };	/* by chosenMode, from 1 on */

static switchOptions loaded;	/* as the configuration had them, before the command line: these are saved */
static char fileName[FILE_NAME_ROOM];

/* the first variables of two blocks: a block is read and written as a whole, from its first variable on */
#ifdef PROFILER
#define FIRST_DISPLAY	collectingOff
#define FIRST_HISTORY	nameWidth
#define longRegistersOf(w)	0		/* there is no window with the registers */
#else
#define FIRST_DISPLAY	chosenLanguage
#define FIRST_HISTORY	recordAll
#endif

/* how a window was saved */
#define NORMAL		0
#define ZOOMED		1
#define ICON		2

/* what follows CR_LAYOUT. FAILED and ENDED become 1 when the file is wrong, or at its end */
static void near pascal readLayout(int file, int *failed, int *ended, int wanted)
{
	int done = 0;
	char tall = 0;
	char lastRow = ownScreen.bottom;
	window *current = 0;
	int taken;		/* bytes of the record that were read */

	if (wanted & LOAD_LAYOUT)
		eraseAllWindows();
	rectanglesGiven = 1;
	for (;;) {
		int id;
		int length;
		int shape, isCurrent;

		switch (id = readHeader(file, &length)) {
		case CR_MANY_LINES:
			readRecordFromFile(file, 1, &tall);
			taken = 1;
			if (tall)
				ownScreen.bottom = largestScreen.bottom;
			break;
		case CR_WINDOW: {
#ifdef TD286				/* there these two stand first on the stack: no one order of the declarations gives both */
			address data;
			window w;
#endif
			sourcePlace line;
			int mode, longRegisters;
#ifndef TD286
#ifndef PROFILER
			address data;
#endif
			window w;		/* only kind, pane and frame are used */
#endif
			char name[FILE_NAME_ROOM];

			isCurrent = shape = longRegisters = mode = 0;
			while (id != CR_WINDOW_END && !*failed) {
				switch (id = readHeader(file, &length)) {
				case CR_KIND:
					readRecordFromFile(file, taken = smaller(length, sizeof(w.kind)), &w.kind);
					break;
				case CR_ZOOMED:
					taken = 0;
					shape = ZOOMED;
					break;
				case CR_ICON:
					taken = 0;
					shape = ICON;
					break;
				case CR_FRAME:
					readRecordFromFile(file, taken = smaller(length, sizeof(w.frame)), &w.frame);
					break;
				case CR_PANE:
					readRecordFromFile(file, taken = smaller(length, sizeof(w.pane)), &w.pane);
					break;
				case CR_PLACE:
					readRecordFromFile(file, taken = smaller(length, sizeof(line)), &line);
					break;
				case CR_FILE:
					readRecordFromFile(file, taken = smaller(length, TEXT_LIMIT), name);
					name[taken] = 0;
					break;
				case CR_CPU_MODE:
					/* bug (read, not run): the limit is that of a text; a record with more than the 2 bytes that
					   saveWindow() writes would run over other variables */
					readRecordFromFile(file, taken = smaller(length, TEXT_LIMIT), &mode);
					name[taken] = 0;
					break;
				case CR_LONG_REGISTERS:
					taken = 0;
					longRegisters = 1;
					break;
				case CR_CURRENT:
					taken = 0;
					isCurrent = 1;
					break;
				case CR_END:
					*failed = 1;
					break;
				default:
					taken = 0;
				}
				if (!skipRecord(file, length - taken))
					*failed = 1;
			}
			if (!*failed && wanted & LOAD_LAYOUT) {
#ifndef PROFILER
				data.segment = regsOfDebuggee.ds;
				data.offset = 0;
#endif
				placeCursor((place *)&w.frame);
				w.frame.left = w.frame.right - w.frame.left;	/* now it is the size */
				w.frame.top = w.frame.bottom - w.frame.top;
#define SIZE	((place *)&w.frame)
				switch (w.kind) {
#ifndef PROFILER
				case W_CPU:
					makeCpuWindow(&programCounter, &data, REG16(esp), 1, SIZE, mode);
					break;
				case W_DUMP:
					makeDumpWindow(&data, SIZE, 1);
					break;
#endif
				case W_MODULE:
					if (hasProgramName() && !buildModuleWindow(0, &line, SIZE)
					 && (line.module = sourceModule(1)) != 0) {
						line.file = line.line = 0;
						buildModuleWindow(0, &line, SIZE);
					}
					break;
				case W_FILE:
					if (fileFound(name))
						newFileWindow(copyText(name), SIZE);
					break;
#ifdef PROFILER
#ifdef BC30
				case W_ROUTINES:
					if (hasProgramName())
						openRoutineWindow(SIZE);
					break;
#endif
#ifndef TDW
				case W_OVERLAYS:
					openOverlayWindow(SIZE);
					break;
				case W_INTERRUPTS:
					openInterruptWindow(SIZE);
					break;
				case W_FILES:
					openFilesWindow(SIZE);
					break;
#endif
				case W_PROFILE:
					openProfileWindow(SIZE);
					break;
				case W_AREAS:
					makeAreasWindow(SIZE);
					break;
				case W_CALLERS:
					openACallersWindow(SIZE);
					break;
				case W_CPU:
					makeCpuWindow(&programCounter, SIZE, mode);
#else
#ifndef BC30
				case W_BREAKPOINTS:
					openBreakpointWindow(1, SIZE);
					break;
#endif
				case W_VARIABLES:
					if (hasProgramName())
						openVariableWindow(SIZE);
					break;
#ifdef BC30
				case W_BREAKPOINTS:
					openBreakpointWindow(1, SIZE);
					break;
#endif
				case W_HIERARCHY:
					if (hasProgramName() && debugExtra.classes)
						openHierarchyWindow(SIZE, 0);
					break;
				default:
					if (w.kind < W_EVERY && openers[w.kind])
						openers[w.kind](SIZE);
#endif
					break;
				}
				if (shape == ZOOMED)
					fullOrNormal();
				else if (shape == ICON)
					toggleIcon(frontWindow);
#ifndef PROFILER
				if (longRegisters)
					set32BitRegisters();
#endif
				if (isCurrent)
					current = frontWindow;
			}
			taken = 0;
			break;
		}
		case CR_OPTIONS:
			*failed = 1;
			break;
		case CR_END:
			*ended = 1;
			break;
		case CR_LAYOUT_END:
			done = 1;
			taken = 0;
			break;
		default:
			break;
		}
		/* bug (read, not run): taken is not set for a record that is not known, so not as much is skipped as there is */
		if (!skipRecord(file, length - taken))
			*failed = 1;
		if (*failed || *ended || done)
			break;
	}

	ownScreen.bottom = lastRow;
	if (!tall || fewLines || !startingUp && !canBeTall()) {
		manyLines = 0;
		if (wanted & LOAD_LAYOUT)
			fitAllWindows();
	} else
		manyLines = 1;
	if (!programShown) {
		if (tall && canBeTall() && !isTall())
			setManyLines();
		else if (!tall && isTall())
			setFewLines();
	}
	if (current)
		bringToFront(current);
	rectanglesGiven = 0;
}

/* what follows CR_OPTIONS */
static void near pascal readOptions(int file, int *failed, int *ended, int wanted)
{
	int done = 0;
	int textsCleared = 0;
	int taken;

	for (;;) {
		int id;
		int length;
		char text[TEXT_ROOM];

		taken = 0;
		switch (id = readHeader(file, &length)) {
		case CR_COLOURS:
		case CR_COLOURS1:
		case CR_COLOURS2:
			if (wanted & LOAD_COLOURS)
				readRecordFromFile(file, taken = smaller(length, sizeof(palette)), palettes[id]);
			break;
		case CR_GENERAL:
			if (wanted & LOAD_OPTIONS)
				readRecordFromFile(file, taken = smaller(length, sizeof(generalOptions)), &desktopCharacter);
			break;
		case CR_SWITCHES:
			if (wanted & LOAD_OPTIONS)
				readRecordFromFile(file, taken = smaller(length, sizeof(switchOptions)), &displayMode);
			break;
		case CR_DISPLAY:
			if (wanted & LOAD_OPTIONS || wanted & LOAD_SWITCHES) {
				readRecordFromFile(file, taken = smaller(length, sizeof(displayOptions)), &FIRST_DISPLAY);
#ifdef PROFILER
#ifdef TDW
				avoidPassiveMode();
#endif
#else
				followLanguage();
				programChanged();
#endif
			}
			break;
		case CR_HISTORY:
#ifdef PROFILER
			if (wanted & LOAD_OPTIONS || wanted & LOAD_SWITCHES)
#else
			if (wanted & LOAD_OPTIONS)
#endif
				readRecordFromFile(file, taken = smaller(length, sizeof(historyOptions)), &FIRST_HISTORY);
			else
				break;		/* match: 3.0 has a jump more here than in the cases before */
			break;
		case CR_DIRECTORY:
		case CR_EDITOR:
		case CR_SEARCH_DIR:
			if (wanted & LOAD_DIRECTORIES) {
				if (!textsCleared) {
					sourcePath[0] = searchDirectory[0] = editor[0] = 0;
					textsCleared = 1;
				}
				readRecordFromFile(file, taken = smaller(length, TEXT_LIMIT), text);
				text[taken] = 0;
				switch (id) {
				case CR_DIRECTORY:
					addSourceDirectory(text);
					break;
				case CR_EDITOR:
					setEditor(text);
					break;
				case CR_SEARCH_DIR:
					setSearchDirectory(text);
				}
			}
			break;
		case CR_LAYOUT:
			*failed = 1;
			break;
		case CR_END:
			*ended = 1;
			break;
		case CR_OPTIONS_END:
			done = 1;
			break;
		default:
			break;
		}
		if (!skipRecord(file, length - taken))
			*failed = 1;
		if (*failed || *ended || done)
			break;
	}
}

/* reads an open configuration file, and closes it. Gives back which LOAD_ were in it, 0 when it is wrong */
static int near pascal readConfiguration(int file, int wanted)
{
	int failed = 0;
	int ended = 0;
	int found = 0;

	if (findMark(file)) {
		for (;;) {
			int length;
			int taken = 0;

			switch (readHeader(file, &length)) {
			case CR_MACRO_KEYS:
				if (wanted & LOAD_MACROS)
					taken = readMacroKeys(file, length);
				break;
			case CR_MACROS:
				if (wanted & LOAD_MACROS)
					taken = readMacros(file, length);
				found |= LOAD_MACROS;
				break;
			case CR_LAYOUT:
				readLayout(file, &failed, &ended, wanted);
				found |= LOAD_LAYOUT;
				break;
			case CR_OPTIONS:
				readOptions(file, &failed, &ended, wanted);
				found |= LOAD_OPTIONS | LOAD_DIRECTORIES;
				break;
			case CR_END:
				ended = 1;
			}
			if (!failed && !ended)
				skipRecord(file, length - taken);
			else
				break;
		}
	} else {
		if (startingUp)
			fatal("Old or invalid configuration file");
		failed = 1;
	}
	close(file);
	return failed ? 0 : found;
}

/* What the file sets, the command line can set anew afterwards. Then the palettes are chosen: colourSets for the debugger's screen, and
   secondColours for the other adapter */
int far pascal loadInitialSetup(int colours)
{
	int found = 1;
	char path[TEXT_ROOM];
	int file;
	char directories[84];

	strcpy(directories, sourcePath);	/* those that TDINST has put into TD.EXE */
	sourcePath[0] = 0;
	useSourceDirectories(directories);
	if (fileName[0] != 0) {
		if ((file = searchDirectories(fileName, path, O_RDONLY | O_BINARY, 0)) >= 0) {
			strcpy(fileName, path);
			sourcePath[0] = 0;
			if (!readConfiguration(file, LOAD_OPTIONS | LOAD_DIRECTORIES | LOAD_MACROS | LOAD_COLOURS) && startingUp)
				fatal("Bad configuration file");
		} else if (strcmp(fileName, defaultConfiguration) != 0)
			found = 0;
	}
	if (!fileName[0] || !found)
		strcpy(fileName, defaultConfiguration);
	loaded = *(switchOptions *)&displayMode;
	if (chosenMode != 0) {
		strcpy(fileName, defaultConfiguration);		/* inferred: a mistake. The name of the file is lost */
		colours = paletteOfMode[chosenMode - 1];
	} else if (displayMode == DISPLAY_TWO) {		/* the other screen is the debugger's */
		if (colours == PALETTE_MONO)
			colours = PALETTE_COLOUR;
		else
			colours = PALETTE_MONO;
	}
	if (displayMode == DISPLAY_TWO) {
		secondColours = palettes[colours];
		if (colours == PALETTE_MONO)
			colourSets = palettes[PALETTE_COLOUR];
		else
			colourSets = palettes[PALETTE_MONO];
	} else {
		colourSets = palettes[colours];
		if (colours == PALETTE_MONO)
			secondColours = palettes[PALETTE_COLOUR];
		else
			secondColours = palettes[PALETTE_MONO];
	}
#ifdef TD286
	optionsToRealPart();
#endif
	return found;
}

void far pascal nameConfigurationFile(char *name)
{
	fileName[0] = 0;
	if (name) {
		char copy[FILE_NAME_ROOM];

		strncpy(copy, name, LONGEST_NAME);
		copy[LONGEST_NAME] = 0;
		if (!extensionIn(copy))
			addExt(copy, configurationExtension);
		strcpy(fileName, copy);
	} else
		strcpy(fileName, defaultConfiguration);
}

/* ask for the name of a configuration file. MODE is FILE_ANY; MASK is the proposal */
static char * near pascal askFileName(int mode, char *mask)
{
	if (!fileName[0])
		nameConfigurationFile(0);
	return chooseFileName(&listTitles[TITLE_CONFIGURATION], mask, mode, 0);
}

char * far askForFileToSave(void)
{
	char *name;
	char copy[FILE_NAME_ROOM];

	name = askFileName(FILE_ANY, fileName);
	if (name) {
		strncpy(copy, name, LONGEST_NAME);
		copy[LONGEST_NAME] = 0;
		if (!extensionIn(copy))
			addExt(copy, configurationExtension);
		dispose(name);
		if (canCreate(copy))
			return copyText(copy);
	}
	return 0;
}

char * far pickExistingConfiguration(void)
{
	register char *name = 0;	/* match: register */
	int again = 1;

	while (name == 0 && again) {
		if ((name = askFileName(FILE_ANY, configurationMask)) != 0) {
			if (!extensionIn(name)) {
				char *longer;

				longer = newBlock(strlen(name) + 5);
				strcpy(longer, name);
				dispose(name);
				name = longer;
				changeExt(name, configurationExtension);
			}
			if (!fileFound(name)) {
				dispose(name);
				name = 0;
				showMessage(&messages[FILE_NOT_FOUND]);
			}
		} else
			again = 0;
	}
	return name;
}

/* the records of a window that all kinds have. The frame of one that is zoomed or an icon is the one that it goes back to */
static int far writeFrame(register window *w, int file)	/* match: register */
{
	writeRecordToFile(file, CR_KIND, sizeof(w->kind), &w->kind);
	if (w->flags & (WF_ZOOMED | WF_ICON)) {
		if (w->flags & WF_ZOOMED)
			writeRecordToFile(file, CR_ZOOMED, 0, 0);
		else
			writeRecordToFile(file, CR_ICON, 0, 0);
		writeRecordToFile(file, CR_FRAME, sizeof(rectangle), &w->restored);
	} else
		writeRecordToFile(file, CR_FRAME, sizeof(rectangle), &w->frame);
	if (w == frontWindow)
		writeRecordToFile(file, CR_CURRENT, 0, 0);
	return writeRecordToFile(file, CR_PANE, sizeof(w->pane), &w->pane);
}

/* one window, unless it is only kept for "Undo close" */
static int far saveWindow(register window *w, int file)	/* match: register */
{
	char *name;
	int mode;
	sourcePlace line;

	if (w->flags & WF_CLOSED)
		return 1;
	writeRecordToFile(file, CR_WINDOW, 0, 0);
	if (writeFrame(w, file)) {
		switch (w->kind) {
		case W_MODULE:
			shownPlace(w, (sourcePlace *)&line);
			writeRecordToFile(file, CR_PLACE, sizeof(line), &line);
			break;
		case W_FILE:
			name = shownFile(w);
			writeRecordToFile(file, CR_FILE, strlen(name), name);
			break;
		case W_CPU:
#ifdef PROFILER
			mode = howCpuIsMixed(w);
#else
			mode = howCpuMixes(w);
#endif
			writeRecordToFile(file, CR_CPU_MODE, sizeof(mode), &mode);
#ifndef PROFILER
		case W_REGISTERS:
#endif
			if (longRegistersOf(w))
				writeRecordToFile(file, CR_LONG_REGISTERS, 0, 0);
			break;
		default:
			break;
		}
		writeRecordToFile(file, CR_WINDOW_END, 0, 0);
		return 1;
	}
	return 0;
}

int far storePathName(char *name, int file)
{
	int length;

	if ((length = strlen(name)) != 0)
		return writeRecordToFile(file, CR_DIRECTORY, length, name);
	return 1;
}

int far saveConfiguration(char *name, int what)
{
	int ok = 0;
	int length;
	int number;
	window *w;
	char tall = isTall();
	int file;

	nameConfigurationFile(name);
	dispose(name);
	if ((file = open(fileName, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE)) != -1
	 && putStart(file, configurationText)) {
		if (what & SAVE_OPTIONS) {
			writeRecordToFile(file, CR_OPTIONS, 0, 0);
			writeRecordToFile(file, CR_COLOURS, sizeof(palette), palettes[0]);
			writeRecordToFile(file, CR_COLOURS1, sizeof(palette), palettes[1]);
			writeRecordToFile(file, CR_COLOURS2, sizeof(palette), palettes[2]);
			writeRecordToFile(file, CR_GENERAL, sizeof(generalOptions), &desktopCharacter);
			writeRecordToFile(file, CR_SWITCHES, sizeof(switchOptions), &loaded);
			writeRecordToFile(file, CR_DISPLAY, sizeof(displayOptions), &FIRST_DISPLAY);
			writeRecordToFile(file, CR_HISTORY, sizeof(historyOptions), &FIRST_HISTORY);
#ifdef BC30
			writeRecordToFile(file, CR_HOT_KEYS, sizeOfHotKeys(), hotKeys);	/* nothing here reads it back (read) */
#endif
			forEach(directoriesToSearch, (visitor)storePathName, (void *)file);
			if ((length = strlen(editor)) != 0)
				writeRecordToFile(file, CR_EDITOR, length, editor);
			if ((length = strlen(searchDirectory)) != 0)
				writeRecordToFile(file, CR_SEARCH_DIR, length, searchDirectory);
			writeRecordToFile(file, CR_OPTIONS_END, 0, 0);
		}
		if (what & SAVE_MACROS)
			writeMacros(file);
		if (what & SAVE_LAYOUT) {
			writeRecordToFile(file, CR_LAYOUT, 0, 0);
			writeRecordToFile(file, CR_MANY_LINES, sizeof(tall), &tall);
			for (number = 1; (w = findNumber(number)) != 0; number++)
				saveWindow(w, file);
			writeRecordToFile(file, CR_LAYOUT_END, 0, 0);
		}
		writeRecordToFile(file, CR_END, 0, 0);
		close(file);
		ok = 1;
	}
	if (!ok)
		showMessage(&messages[SAVE_FAILED]);
	return ok;
}

/* reads the file NAME, which is disposed of; 0: the one that is in use. Gives back which of WANTED were in it */
static int near pascal loadConfiguration(char *name, int wanted)
{
	int file;
	int found = 0;

	if (name) {
		nameConfigurationFile(name);
		dispose(name);
	}
	if ((file = open(fileName, O_RDONLY | O_BINARY)) != -1) {
		found = readConfiguration(file, wanted);
		if (wanted & LOAD_SWITCHES && !programShown) {
			if (manyLines && canBeTall() && !isTall())
				setManyLines();
			else if (isTall() && (!manyLines || !canBeTall()))
				setFewLines();
		}
		if (!startingUp && !found)
			showMessage(&messages[BAD_CONFIGURATION]);
	}
	return found & wanted;
}

int far restoreConfiguration(void)
{
	char *name;

	if ((name = pickExistingConfiguration()) != 0)
		loadConfiguration(name, LOAD_DIRECTORIES | LOAD_MACROS | LOAD_LAYOUT | LOAD_SWITCHES);
#ifdef TD286
	optionsToRealPart();
#endif
	return 0;
}

int far pascal loadWindowsFromFile(char *name)
{
	return loadConfiguration(name, LOAD_LAYOUT);
}

char * far configurationName(void)
{
	return fileName;
}

#if defined(TDW) && defined(PROFILER)
void far avoidPassiveMode(void)
{
	if (isEnhanced() && profileMode == MODE_PASSIVE)
		profileMode = MODE_ACTIVE;
}
#endif
