/* target: ovr128 */
/* opts: -mm -O -d -Y -Z */
/* CONFIG.C: loads and saves the configuration: the options, the colours, the directories, the macros and the windows.
   C5.H describes the file and the variables */
#include <dos.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "B4.H"
#include "E1.H"
#include "A3.H"
#include "A4.H"
#include "C1.H"
#include "C2.H"
#include "C3.H"
#include "C5.H"

#define FILE_NAME_ROOM	82		/* for a name; the longest one is cut to leave room for the extension */
#define LONGEST_NAME	76
#define TEXT_ROOM	128

#define SAVE_FAILED	26		/* messages: "Error saving configuration" */
#define BAD_FILE_NAME	30		/* "Bad configuration file name" */
#define TITLE_CONFIGURATION 6		/* listTitles: "Enter name of configuration file" */

int close(int file);
int open(char *name, int access, ...);
int far pascal readMacros(int file, int size);		/* KEYS.C: how many bytes were taken */
int far pascal readMacroKeys(int file, int size);
int far pascal writeMacros(int file);

/* what opens a window of each kind, at a place whose size is AT; 0 for no place */
int far pascal openSizedLog(place *at);		/* the Log window */
int far pascal openWatchesWindow(place *size);		/* the Watches window */
int far pascal openCoprocessorWindow(place *at);		/* the coprocessor window */
int far pascal openStack(place *size);		/* the Stack window */
int far pascal openRegistersAlone(place *at);		/* the Registers window */
int far pascal newHistoryWindow(place *size);		/* the History window */
int far pascal openMessagesWindowSized(place *at);		/* the window of Windows messages */
int far pascal makeCpuWindow(address *code, address *data, unsigned sp, int pane, place *size, int mixed);	/* a CPU window */
int far pascal makeDumpWindow(address *data, place *at, char another);	/* a Dump window */
int far pascal newFileWindow(char *name, place *at);	/* a File window; NAME becomes its own */
int far pascal openBreakpointWindow(int n, place *size);	/* the Breakpoints window */
int far pascal openVariableWindow(place *at);			/* a Variables window */
int far pascal openHierarchyWindow(place *size, int class);	/* the Hierarchy window */
int far pascal howCpuMixes(window *w);			/* of a CPU window: the mode for makeCpuWindow() */
void far set32BitRegisters(void);				/* the current window shows the registers of a 386 */
int far longRegistersOf(window *w);				/* it does */

extern char configurationText[];	/* 5939h: "Turbo Debugger configuration file" and Ctrl-Z */
extern char configurationMask[];	/* 5B9Fh: "*.td" */
extern char configurationExtension[];	/* 5BA4h: "td" */
extern char defaultConfiguration[];	/* 580Dh: "tdconfig.td" */
extern colourSet *secondColours;	/* TOOLS.C: for the other one of two screens */

typedef int (far pascal *opener)(place *at);
static opener openers[W_MESSAGES + 1] = {	/* for the kinds that need nothing but a place */
	0, 0, 0, 0, 0,
	openSizedLog,
	0, 0,
	(opener)openWatchesWindow,
	openCoprocessorWindow,
	openStack,
	0, 0,
	openRegistersAlone,
	0, 0,
	newHistoryWindow,
	openMessagesWindowSized
};
static char paletteOfMode[] = { PALETTE_COLOUR, PALETTE_GREY, PALETTE_MONO, PALETTE_GREY };	/* by chosenMode, from 1 on */

static switchOptions loadedSwitches;	/* as the configuration had them, before the command line: these are saved */
static char fileName[FILE_NAME_ROOM];

#define NORMAL		0
#define ZOOMED		1
#define ICON		2

/* what follows CR_LAYOUT. FAILED and ENDED become 1 when the file is wrong, or at its end */
static void near pascal readLayout(int file, register int *failed, int *ended, int wanted)
{
	int done = 0;
	char tall = 0;
	char lastRow = ownScreen.bottom;
	window *current = 0;
	register int taken;		/* bytes of the record that were read */

	if (wanted & LOAD_LAYOUT)
		eraseAllWindows();
	placesGiven = 1;
	do {
		unsigned id;
		int length;

		switch (id = readHeader(file, &length)) {
		case CR_MANY_LINES:
			readRecordFromFile(file, 1, &tall);
			taken = 1;
			if (tall)
				ownScreen.bottom = largestScreen.bottom;
			break;
		case CR_WINDOW: {
			int shape, isCurrent;
			sourcePlace line;
			int mode, longRegisters;
			address data;
			window w;		/* only kind, pane and frame are used */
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
					/* bug: the limit is that of a text; a record with more than the 2 bytes that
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
				data.segment = programRegs.ds;
				data.offset = 0;
				placeCursor((place *)&w.frame);
				w.frame.left = w.frame.right - w.frame.left;	/* now it is the size */
				w.frame.top = w.frame.bottom - w.frame.top;
#define SIZE	((place *)&w.frame)
				switch (w.kind) {
				case W_CPU:
					makeCpuWindow(&programCounter, &data, REG16(esp), 1, SIZE, mode);
					break;
				case W_DUMP:
					makeDumpWindow(&data, SIZE, 1);
					break;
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
				case W_BREAKPOINTS:
					openBreakpointWindow(1, SIZE);
					break;
				case W_VARIABLES:
					if (hasProgramName())
						openVariableWindow(SIZE);
					break;
				case W_HIERARCHY:
					if (hasProgramName() && debugMore.classes)
						openHierarchyWindow(SIZE, 0);
					break;
				default:
					if (w.kind < W_EVERY && openers[w.kind])
						openers[w.kind](SIZE);
				}
				if (shape == ZOOMED)
					fullOrNormal();
				else if (shape == ICON)
					toggleIcon(currentWindow);
				if (longRegisters)
					set32BitRegisters();
				if (isCurrent)
					current = currentWindow;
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
		}
		/* bug: taken is not set for a record that is not known, so not as much is skipped as there is */
		if (!skipRecord(file, length - taken))
			*failed = 1;
	} while (!*failed && !*ended && !done);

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
	placesGiven = 0;
}

/* what follows CR_OPTIONS */
static void near pascal readOptions(register int file, int *failed, int *ended, int wanted)
{
	int done = 0;
	int textsCleared = 0;
	register int taken;

	do {
		unsigned id;
		int length;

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
				readRecordFromFile(file, taken = smaller(length, sizeof(displayOptions)), &chosenLanguage);
				followLanguage();
				programChanged();
			}
			break;
		case CR_HISTORY:
			if (wanted & LOAD_OPTIONS)
				readRecordFromFile(file, taken = smaller(length, sizeof(historyOptions)), &recordAll);
			break;
		case CR_DIRECTORY:
		case CR_EDITOR:
		case CR_SEARCH_DIR:
			if (wanted & LOAD_DIRECTORIES) {
				char text[TEXT_ROOM];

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
		}
		if (!skipRecord(file, length - taken))
			*failed = 1;
	} while (!*failed && !*ended && !done);
}

/* reads an open configuration file, and closes it. Gives back which LOAD_ were in it, 0 when it is wrong */
static int near pascal readConfiguration(register int file, int wanted)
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
			if (failed || ended)
				break;
			skipRecord(file, length - taken);
		}
	} else {
		if (startingUp)
			fatal("Old or invalid configuration file");
		failed = 1;
	}
	close(file);
	return failed ? 0 : found;
}

int far pascal loadInitialSetup(register int colours)
{
	register int found = 1;
	int file;
	char path[TEXT_ROOM];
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
	loadedSwitches = *(switchOptions *)&displayMode;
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
	return found;
}

void far pascal nameConfigurationFile(register char *name)
{
	char copy[FILE_NAME_ROOM];

	fileName[0] = 0;
	if (name) {
		strncpy(copy, name, LONGEST_NAME);
		copy[LONGEST_NAME] = 0;
		if (!extensionIn(copy))
			addExt(copy, configurationExtension);
		strcpy(fileName, copy);
	} else
		strcpy(fileName, defaultConfiguration);
}

static char * near pascal askFileName(int mode, register char *mask)
{
	if (!fileName[0])
		nameConfigurationFile(0);
	return chooseFileName(&listTitles[TITLE_CONFIGURATION], mask, mode, 0);
}

char * far askForFileToSave(void)
{
	register char *name;
	char copy[FILE_NAME_ROOM];

	if ((name = askFileName(FILE_ANY, fileName)) != 0) {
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
	register char *name = 0;
	register char *longer;
	int again = 1;

	while (name == 0 && again) {
		if ((name = askFileName(FILE_ANY, configurationMask)) != 0) {
			if (!extensionIn(name)) {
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

static int far saveFrame(register window *w, register int file)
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
	if (w == currentWindow)
		writeRecordToFile(file, CR_CURRENT, 0, 0);
	return writeRecordToFile(file, CR_PANE, sizeof(w->pane), &w->pane);
}

static int far saveWindow(register window *w, register int file)
{
	char *name;
	int mode;
	sourcePlace line;

	if (w->flags & WF_CLOSED)
		return 1;
	writeRecordToFile(file, CR_WINDOW, 0, 0);
	if (saveFrame(w, file)) {
		switch (w->kind) {
		case W_MODULE:
			shownPlace(w, (modulePlace *)&line);
			writeRecordToFile(file, CR_PLACE, sizeof(line), &line);
			break;
		case W_FILE:
			name = shownFile(w);
			writeRecordToFile(file, CR_FILE, strlen(name), name);
			break;
		case W_CPU:
			mode = howCpuMixes(w);
			writeRecordToFile(file, CR_CPU_MODE, sizeof(mode), &mode);
		case W_REGISTERS:
			if (longRegistersOf(w))
				writeRecordToFile(file, CR_LONG_REGISTERS, 0, 0);
		}
		writeRecordToFile(file, CR_WINDOW_END, 0, 0);
		return 1;
	}
	return 0;
}

int far storePathName(register char *name, int file)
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
	window *w;
	char tall = isTall();
	register int file, number;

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
			writeRecordToFile(file, CR_SWITCHES, sizeof(switchOptions), &loadedSwitches);
			writeRecordToFile(file, CR_DISPLAY, sizeof(displayOptions), &chosenLanguage);
			writeRecordToFile(file, CR_HISTORY, sizeof(historyOptions), &recordAll);
			forEach(sourceDirectories, (visitor)storePathName, (void *)file);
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
static int near pascal loadConfiguration(char *name, register int wanted)
{
	register int found = 0;
	int file;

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
			showMessage(&messages[BAD_FILE_NAME]);
	}
	return found & wanted;
}

int far restoreConfiguration(void)
{
	register char *name;

	if ((name = pickExistingConfiguration()) != 0)
		loadConfiguration(name, LOAD_DIRECTORIES | LOAD_MACROS | LOAD_LAYOUT | LOAD_SWITCHES);
	return 0;
}

int far pascal loadWindowsFromFile(register char *name)
{
	return loadConfiguration(name, LOAD_LAYOUT);
}

char * far configurationName(void)
{
	return fileName;
}
