/* target: seg008_0000 */
/* opts: -mm -O -d -Z */
/* INSTMENU.C: the menus and dialogs of the installers, and all that their commands do but the examples of the colours (COLOURS.C) */
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "INSTALL.H"
#include "MENUS.H"
#include "SCREEN.H"
#include "MOUSE.H"
#include "KEYS.H"
#include "LISTS.H"
#include "MEMORY.H"
#include "STRINGS.H"
#include "VECTORS.H"
#include "TOOLS.H"
#include "FILES.H"
#define NEAR_MESSAGES
#include "MESSAGES.H"
#include "ASK.H"
#include "TEXTS.H"

extern char inWindowsMenu;		/* COLOURS.C */

/* COLOURS.C; see INSTALL.H */
void far showTextExample(void);
void far showDataExample(void);
void far showCodeExample(void);
void far showOtherExample(void);
int far openConfiguration(void);

/* ---- the colours. An installer has the palettes twice: these are changed and written, those behind them are the ones that "Default
   color set" brings back. For monochrome, for black and white, for colours */
palette ownPalettes[3] = {
	{
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0x07, 0x70, 0x07, 0x07, 0x0F, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
#ifndef PROFILER
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x01, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
#endif
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
#ifdef PROFILER
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
#else
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x01, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
#endif
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x01 }
	},
	{
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
#if defined(BC30) && !defined(PROFILER)
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
#else
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x07, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
#endif
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x07, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x01 }
	},
	{
		{ 0x0F, 0x01, 0x02, 0x07, 0, 0x07, 0x04, 0x0F, 0x70, 0, 0x30, 0x30, 0x20, 0x40, 0, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x08, 0x0E, 0x01, 0x0E, 0x0F, 0x70, 0x20, 0x10, 0x30, 0x20, 0x40, 0, 0x0A, 0x0B, 0x0B, 0x02, 0, 0 },
		{ 0x0F, 0x0F, 0x0E, 0x07, 0, 0x03, 0x04, 0x0F, 0x10, 0x70, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x07, 0x0F, 0x01, 0x04, 0x0F, 0x70, 0, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x07, 0x0F, 0x01, 0x04, 0x0F, 0x30, 0x10, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x07, 0x0F, 0x08, 0x04, 0x0F, 0x70, 0, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x08, 0, 0x01, 0x04, 0x0F, 0x70, 0x20, 0x10, 0x30, 0x20, 0x40, 0, 0x0A, 0x0B, 0x0B, 0x02, 0, 0 }
	}
};
static palette defaultPalettes[3] = {
	{
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0x07, 0x70, 0x07, 0x07, 0x0F, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x0F, 0x07, 0x0F, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x01 }
	},
	{
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
#if defined(BC30) && !defined(PROFILER)
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x0F, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
#else
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x07, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x70, 0x07, 0x01 },
#endif
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0, 0x70, 0, 0, 0, 0x70, 0x07, 0x07, 0, 0, 0, 0, 0x01 },
		{ 0x07, 0x70, 0x07, 0x07, 0x07, 0x70, 0x07, 0x70, 0, 0, 0, 0, 0, 0, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x01 }
	},
	{
		{ 0x0F, 0x01, 0x02, 0x07, 0, 0x07, 0x04, 0x0F, 0x70, 0, 0x30, 0x30, 0x20, 0x40, 0, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x08, 0x0E, 0x01, 0x0E, 0x0F, 0x70, 0x20, 0x10, 0x30, 0x20, 0x40, 0, 0x0A, 0x0B, 0x0B, 0x02, 0, 0 },
		{ 0x0F, 0x0F, 0x0E, 0x07, 0, 0x03, 0x04, 0x0F, 0x10, 0x70, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x07, 0x0F, 0x01, 0x04, 0x0F, 0x70, 0, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x07, 0x0F, 0x01, 0x04, 0x0F, 0x30, 0x10, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x07, 0x0F, 0x08, 0x04, 0x0F, 0x70, 0, 0x30, 0x30, 0x20, 0x40, 0x01, 0x0A, 0, 0, 0, 0, 0 },
		{ 0x0F, 0, 0, 0x08, 0, 0x01, 0x04, 0x0F, 0x70, 0x20, 0x10, 0x30, 0x20, 0x40, 0, 0x0A, 0x0B, 0x0B, 0x02, 0, 0 }
	}
};

/* ---- the menus */
int far askDirectories(void);
int far askInput(void);
int far askLanguage(void);
int far askMiscellaneous(void);
int far useDefaultColours(void);
int far currentMode(void);
int far findModeOut(void);
int far useColour(void);
int far useBlackAndWhite(void);
int far useMonochrome(void);
int far useLcd(void);
int far saveAs(void);
void far askDisplay(void);
int far chooseOptions(void);
int far quitInstaller(void);

void far exit(int code);
extern char forWindows;			/* STARTUP.C: the option -w: the settings of TDW */

extern menuItem optionItems[], colourItems[], modeItems[], saveItems[], mainItems[];

static menu optionMenu = { optionItems };
menuItem optionItems[] = {
	{ "Directories", 'D', DO_ASKS(askDirectories), 0, 0, 0, MI_ASKS },
	{ "Input & prompting", 'I', DO_ASKS(askInput), 0, 0, 0, MI_ASKS },
#ifndef PROFILER
	{ "Source debugging", 'S', DO_ASKS(askLanguage), 0, 0, 0, MI_ASKS },
#endif
#ifndef TDWINST
	{ "Miscellaneous", 'M', DO_ASKS(askMiscellaneous), 0, 0, 0, MI_ASKS },
#endif
	{ 0 }
};
static menu colourMenu = { colourItems };
menuItem colourItems[] = {
	{ "Customize", 'C', (menuCommand)customizeColours, 0, MF_ARROW, 0, 0, 0, MI_ASKS },
	{ "Default color set", 'D', DO(useDefaultColours), 0, 0, 0, MI_ASKS },
	{ 0 }
};
static menu modeMenu = { modeItems, (int (far *)(window *))currentMode };
menuItem modeItems[] = {
	{ "Default", 'D', DO(findModeOut) },
	{ "Color", 'C', DO(useColour) },
	{ "Black and white", 'B', DO(useBlackAndWhite) },
	{ "Monochrome", 'M', DO(useMonochrome) },
	{ "LCD", 'L', DO(useLcd) },
	{ 0 }
};
static menu saveMenu = { saveItems, 0, 0, 0, ML_BAR };
menuItem saveItems[] = {
	{ "Save configuration file", 'S', DO_ASKS(saveAs), 0, 0, 0, MI_ASKS },
#ifdef PROFILER
#ifdef BC30
	{ menuModifyItem, 'M', DO(writeSettings), 0, 0, 0, MI_ASKS },
#else
	{ "Modify tprof.exe", 'M', DO(writeSettings), 0, 0, 0, MI_ASKS },
#endif
#else
	{ menuModifyItem, 'M', DO(writeSettings), 0, 0, 0, MI_ASKS },
#endif
	{ 0 }
};
#ifndef PROFILER
static menu *unusedMenu = &saveMenu;	/* nothing looks at it */
#endif
static menu mainItemsMenu = { mainItems, 0, 0, 0, ML_BAR };
menuItem mainItems[] = {
	{ "Colors", 'C', OPEN_ARROW(colourMenu), 0, 1 },
	{ "Display", 'D', DO_ASKS(askDisplay), 0, 0, 0, MI_ASKS },
	{ "Options", 'O', (menuCommand)chooseOptions, 0, MF_ARROW, 0, 0, 0, MI_ASKS },
	{ "Mode for display", 'M', OPEN_ARROW(modeMenu), 0, 1 },
#ifdef PROFILER
	{ "Save", 'S', OPEN_ARROW(saveMenu), 0, 1 },
#else
#ifdef BC30
	{ "Save", 'S', OPEN_ARROW(saveMenu), 0, 1 },
#else
	{ "Save", 'S', OPEN_ARROW(saveMenu), 0, 1, 0, MI_RUNS },
#endif
#endif
	{ "Quit", 'Q', DO(quitInstaller) },
	{ 0 }
};

#define KEYBOARD	9		/* its interrupt */

/* how items of the dialogs behave */
#define OK_BUTTON	(DF_AT_START | DF_STOP | DF_GROUP | DF_DEFAULT)
#define CANCEL_BUTTON	(DF_STOP | DF_GROUP | DF_CANCEL)
#define GROUP		(DF_STOP | DF_GROUP)

static generalOptions savedGeneral;
static switchOptions lastSwitches;
static displayOptions displayKept;
static historyOptions lastHistory;
static palette writtenPalette;		/* the settings as they were when they were last read or written */
static char otherChange;		/* a setting has changed that is not in one of these copies */
static unsigned char savedDisplayMode;	/* the option of the debugger, whose variable the installer's own screen uses, too */
int openedConfiguration;
char paletteStale;
static list *directories;		/* of the source files */
palette workingPalette;
#ifndef PROFILER
void interrupt (far *oldKeyboard)();	/* INSTMAIN.C jumps there */
#else
#define SETTING_WIDTH	34
static char shownBlanks[SETTING_WIDTH + 1];	/* the result of showBlanks() */
#endif
static char accepted;			/* "Accept color set" was closed with Ok */
static char shownExample;		/* number of the colour set less SET_TEXT */
static char exampleBefore;
#ifdef PROFILER
void interrupt (far *oldKeyboard)();	/* INSTMAIN.C jumps there */
#endif

/* ---- the directories of the source files. The list is what is written; sourcePath has them in one line, for the dialog */
int far appendDirectory(char *name, char *to)
{
	strcat(to, name);
	strcat(to, blankText);
	return 1;
}

/* nothing calls it */
void far joinDirectories(void)
{
	sourcePath[0] = 0;
	forEach(directories, (visitor)appendDirectory, sourcePath);
	sourcePath[strlen(sourcePath) - 1] = 0;
}

void far useDirectories(char *names)
{
	char *name;
	char *copy;

#ifdef BC30
	copy = copyText(names);
	if (copy != 0) {
#else
	if ((copy = copyText(names)) != 0) {
#endif
		name = copy;
		toCapitals(copy);
		sourcePath[0] = 0;
		for (; *name; name++)
			if (*name == ';')
				*name = ' ';
		name = strtok(copy, blankText);
		if (directories == 0)
			directories = newList(0);
		else
			disposeItems(directories);
		do
			addSourceDirectory(name);	/* bug: with an empty line NAME is 0 here (read) */
		while ((name = strtok(0, blankText)) != 0);
		dispose(copy);
	}
}

/* ---- running and leaving */
void far rememberSettings(void)
{
	savedGeneral = GENERAL_OPTIONS;
	lastSwitches = SWITCH_OPTIONS;
	displayKept = DISPLAY_OPTIONS;
	lastHistory = HISTORY_OPTIONS;
	otherChange = 0;
	movmem(colourSets, writtenPalette, sizeof(palette));
}

void far runInstaller(void)
{
	menuCommand command;

	savedDisplayMode = SWITCHES.displayMode;
	redrawOrShow();
	openConfiguration();
	useDirectories(sourcePath);
	rememberSettings();
	setPointer(0);
	showPointer();
	for (;;) {
		redrawOrShow();
		if (mainItemsMenu.selected == NO_LINE)
			mainItemsMenu.selected = 0;
		menusOpen = 1;
		if ((command = pickItem(&mainItemsMenu, 0)) != 0)
			runCommand(command);
		menusOpen = 0;
		if (paletteStale) {
			redraw = 1;
			paletteStale = 0;
		}
	}
}

int far storeDirectory(char *name, int file)
{
	int length;

	if ((length = strlen(name)) != 0)
		return writeRecordToFile(file, CR_DIRECTORY, length, name);
	return 1;
}

void far giveScreenBack(void)
{
	SWITCHES.displayMode = savedDisplayMode;
	cleanUp();
}

void far endInstaller(void)
{
	giveScreenBack();
	exit(0);
}

void far leave(void)
{
	if (!(otherChange = otherChange
	    || memcmp(&savedGeneral, &GENERAL_OPTIONS, sizeof(generalOptions))
	    || memcmp(&lastSwitches, &SWITCH_OPTIONS, sizeof(switchOptions))
	    || memcmp(&displayKept, &DISPLAY_OPTIONS, sizeof(displayOptions))
#ifdef PROFILER
#ifdef BC30
	    || memcmp(&lastHistory, &HISTORY_OPTIONS, sizeof(historyOptions))
#else
	    || memcmp(&lastHistory, &HISTORY_OPTIONS, sizeof(displayOptions))	/* the wrong size does no harm: only the first word is used */
#endif
#else
	    || memcmp(&lastHistory, &HISTORY_OPTIONS, sizeof(historyOptions))
#endif
	    || memcmp(writtenPalette, workingPalette, sizeof(palette)))
	    || askQuestion(&messages[ASK_LEAVE]) == 1)
		endInstaller();
}

int far quitInstaller(void)
{
	leave();
	return 0;
}

/* ---- the configuration file, with the records that CONFFILE.C knows. The debugger writes the same (saveConfiguration() in CONFIG.C) */
int far writeConfiguration(void)
{
	int length;

	if (openedConfiguration < 0)
		openedConfiguration = open(nameOfConfiguration, O_CREAT | O_TRUNC | O_BINARY | O_RDWR, S_IREAD | S_IWRITE);
#if defined(BC30) && !defined(PROFILER)
	if (openedConfiguration >= 0) {
#endif
	lseek(openedConfiguration, 0, SEEK_SET);
	if (putStart(openedConfiguration, configurationText)) {
		movmem(workingPalette, colourSets, sizeof(palette));
		writeRecordToFile(openedConfiguration, CR_OPTIONS, 0, 0);
		writeRecordToFile(openedConfiguration, CR_COLOURS, sizeof(palette), ownPalettes[PALETTE_MONO]);
		writeRecordToFile(openedConfiguration, CR_COLOURS1, sizeof(palette), ownPalettes[PALETTE_GREY]);
		writeRecordToFile(openedConfiguration, CR_COLOURS2, sizeof(palette), ownPalettes[PALETTE_COLOUR]);
		writeRecordToFile(openedConfiguration, CR_GENERAL, sizeof(generalOptions), &GENERAL_OPTIONS);
		writeRecordToFile(openedConfiguration, CR_SWITCHES, sizeof(switchOptions), &SWITCH_OPTIONS);
		writeRecordToFile(openedConfiguration, CR_DISPLAY, sizeof(displayOptions), &DISPLAY_OPTIONS);
		writeRecordToFile(openedConfiguration, CR_HISTORY, sizeof(historyOptions), &HISTORY_OPTIONS);
		if ((length = strlen(searchDirectory)) != 0)
			writeRecordToFile(openedConfiguration, CR_SEARCH_DIR, length, searchDirectory);
		forEach(directories, (visitor)storeDirectory, (void *)openedConfiguration);
		if ((length = strlen(editor)) != 0)
			writeRecordToFile(openedConfiguration, CR_EDITOR, length, editor);
#ifdef BC30
		writeRecordToFile(openedConfiguration, CR_OPTIONS_END, 0, 0);
		writeMacros(openedConfiguration);
#else
		writeMacros(openedConfiguration);
		writeRecordToFile(openedConfiguration, CR_OPTIONS_END, 0, 0);
#endif
		if (layout) {
			writeRecordToFile(openedConfiguration, CR_LAYOUT, 0, 0);
			write(openedConfiguration, layout, layoutSize);
		}
		writeRecordToFile(openedConfiguration, CR_END, 0, 0);
		rememberSettings();
	}
#if defined(BC30) && !defined(PROFILER)
	} else
		showMessage(&messages[NOT_SAVED]);
#endif
	return 0;
}

int far saveAs(void)
{
	char *name;

#ifdef BC30
	name = askLine(&messages[ENTER_FILE_NAME], nameOfConfiguration);
	if (name != 0) {
#else
	if ((name = askLine(&messages[ENTER_FILE_NAME], nameOfConfiguration)) != 0) {
#endif
		if (openedConfiguration >= 0) {
			close(openedConfiguration);
			openedConfiguration = -1;
		}
		nameConfigurationFile(name);
		writeConfiguration();
		dispose(name);
	}
	return 1;
}

/* ---- "Mode for display": the numbers are those of SCRNINIT.C's modes[] */
int far currentMode(void)
{
	return GENERAL.chosenMode;
}

int far findModeOut(void)
{
	GENERAL.chosenMode = MODE_FOUND_OUT;
	usePalette(ownColours());
	redrawMenus();
	drawState();
	return 0;
}

int far useMonochrome(void)
{
	GENERAL.chosenMode = MODE_MONOCHROME;
	usePalette(PALETTE_MONO);
	redrawMenus();
	drawState();
	return 0;
}

int far useBlackAndWhite(void)
{
	GENERAL.chosenMode = MODE_GREY;
	usePalette(PALETTE_GREY);
	redrawMenus();
	drawState();
	return 0;
}

int far useColour(void)
{
	GENERAL.chosenMode = MODE_COLOUR;
	usePalette(PALETTE_COLOUR);
	redrawMenus();
	drawState();
	return 0;
}

int far useLcd(void)
{
	GENERAL.chosenMode = MODE_LCD;
	usePalette(PALETTE_GREY);
	redrawMenus();
	drawState();
	return 0;
}

#ifdef PROFILER
/* the next way to share the screen; nothing calls it */
int far nextDisplayMode(void)
{
	SWITCHES.displayMode = (SWITCHES.displayMode + 1) % 3;
	return 0;
}
#endif

void far pascal addSourceDirectory(char *name)
{
	addString(directories, name);
	if (strlen(sourcePath) < sizeof(sourcePath) - strlen(name) - 1) {
		if (sourcePath[0])
			strcat(sourcePath, ";");
		strcat(sourcePath, name);
	}
}

#ifdef PROFILER
/* A directory as the value of a menu's item, with blanks that keep the words together. No menu here uses these */
void far showBlanks(char *from)
{
	char *to = shownBlanks;
	int n;

	for (n = 0; n < SETTING_WIDTH; n++)
		if (*from) {
			*to++ = *from == ' ' ? '\377' : *from;
			from++;
		} else
			*to++ = ' ';
	*to = 0;
}

char * far sourcePathSetting(void)
{
	showBlanks(sourcePath);
	return shownBlanks;
}

char * far searchDirectorySetting(void)
{
	showBlanks(searchDirectory);
	return shownBlanks;
}
#endif

/* ---- "Colors": the colours are changed in the examples that show behind this dialog */
void far exampleOfText(void)
{
	inWindowsMenu = 1;
	openExamples(SET_TEXT);
	showTextExample();
	inWindowsMenu = 0;
}

void far exampleOfData(void)
{
	inWindowsMenu = 1;
	openExamples(SET_DATA);
	showDataExample();
	inWindowsMenu = 0;
}

void far exampleOfCode(void)
{
	inWindowsMenu = 1;
	openExamples(SET_CODE);
	showCodeExample();
	inWindowsMenu = 0;
}

#ifndef PROFILER
void far exampleOfOther(void)
{
	inWindowsMenu = 1;
	openExamples(SET_OTHER);
	showOtherExample();
	inWindowsMenu = 0;
}
#endif

/* the last ones, of a dialog, would belong to a button that the box does not have */
static void (far *openers[])(void) = {
	exampleOfText, exampleOfData, exampleOfCode,
#ifndef PROFILER
	exampleOfOther,
#endif
	openDialogExample
};
static void (far *closers[])(void) = {
	closeExamples, closeExamples, closeExamples,
#ifndef PROFILER
	closeExamples,
#endif
	closeDialogExample
};

extern dialogItem acceptItems[];
static dialog acceptDialog = { { 0, 0 }, {
#ifdef PROFILER
	22, 8
#else
	22, 9
#endif
}, 1, 0, 0, 0, "Accept color set", acceptItems };
dialogItem acceptItems[] = {
	{ DI_BUTTON, { 2, 1 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 11, 1 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
#ifdef PROFILER
	{ DI_TEXT, { 2, 3 }, { 15, 3 }, BOX, "View colors", 0, { 0 } },
#else
	{ DI_TEXT, { 2, 3 }, { 15, 4 }, BOX, "View colors", 0, { 0 } },
#endif
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Text", 'T', { 0 } },
#ifdef PROFILER
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Statistics", 'S', { 0 } },
#else
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Data", 'D', { 0 } },
#endif
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Low level", 'L', { 0 } },
#ifndef PROFILER
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Other", 'O', { 0 } },
#endif
	{ DI_END }
};
#define ACCEPT_OK	0
#define FIRST_EXAMPLE	3

int far acceptEvent(dialog *d, int item, int event)
{
	int which;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, FIRST_EXAMPLE, 0);
		return 1;
	case DE_CHANGED:
		if ((which = item - FIRST_EXAMPLE) >= 0 && shownExample != which) {
			dialogState = 0;
			closers[exampleBefore]();
			shownExample = which;
			openers[shownExample]();
			dialogState = 1;
			exampleBefore = shownExample;
		}
		break;
	case DE_DONE:
		if (item == ACCEPT_OK)
			accepted = 1;
		break;
	}
	return 0;
}

/* shows the palettes FROM, and uses them if the user agrees */
static int near pascal offerPalettes(palette *from)
{
	colourSet *before = colourSets;

	exampleBefore = shownExample = accepted = 0;
	switch (GENERAL.chosenMode) {
	case MODE_MONOCHROME:
		colourSets = from[PALETTE_MONO];
		break;
	case MODE_GREY:
	case MODE_LCD:
		colourSets = from[PALETTE_GREY];
		break;
	case MODE_COLOUR:
		colourSets = from[PALETTE_COLOUR];
		break;
	default:
		colourSets = from[ownColours()];
		break;
	}
	movmem(colourSets, workingPalette, sizeof(palette));
	redrawMenus();
	openers[shownExample]();
	runDialogBox(&acceptDialog, (dialogHandler)acceptEvent, 0);
	closers[shownExample]();
	if (accepted) {
		movmem(from[PALETTE_MONO], ownPalettes[PALETTE_MONO], sizeof(palette));
		movmem(from[PALETTE_GREY], ownPalettes[PALETTE_GREY], sizeof(palette));
		movmem(from[PALETTE_COLOUR], ownPalettes[PALETTE_COLOUR], sizeof(palette));
		switch (GENERAL.chosenMode) {
		case MODE_MONOCHROME:
			usePalette(PALETTE_MONO);
			break;
		case MODE_GREY:
		case MODE_LCD:
			usePalette(PALETTE_GREY);
			break;
		case MODE_COLOUR:
			usePalette(PALETTE_COLOUR);
			break;
		default:
			usePalette(ownColours());
			break;
		}
	} else {
		colourSets = before;
		movmem(colourSets, workingPalette, sizeof(palette));
	}
	redrawMenus();
	return accepted;
}

int far useDefaultColours(void)
{
	return offerPalettes(defaultPalettes);
}

void far pascal setEditor(char *command)
{
	strcpy(editor, command);
}

int far openConfiguration(void)
{
	openedConfiguration = open(nameOfConfiguration, O_BINARY | O_RDWR);
	return 0;
}

#ifndef PROFILER
/* the button of the dialog for the setting; LANGUAGE_ has a number between Pascal and Assembler that is not offered */
int far languageButton(void)
{
	if (DISPLAY.chosenLanguage == 4)
		return 3;
	return DISPLAY.chosenLanguage;
}
#endif

/* ---- "Display". From 3.0 on, an input line has a 1 for: a text can be typed */
extern dialogItem displayItems[];
#ifdef PROFILER
static dialog displayDialog = { { 0, 0 }, { 54, 11 }, 1, 0, 0, 14, "Display options", displayItems };
dialogItem displayItems[] = {
	{ DI_TEXT, { 1, 1 }, { 24, 1 }, BOX, "Display swapping", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "None", 'N', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "Always", 'A', { 0 } },
#ifdef BC30
	{ DI_INPUT, { 30, 1 }, { 20, 1 }, GROUP, "Tab size", 'T', { 0, 0, 1 } },
#else
	{ DI_INPUT, { 30, 1 }, { 20, 1 }, GROUP, "Tab size", 'T', { 0 } },
#endif
	{ DI_TEXT, { 1, 4 }, { 24, 1 }, BOX, "Screen lines", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "25", '2', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "43/50", '4', { 0 } },
	{ DI_CHECK, { 2, 7 }, { 0, 0 }, GROUP, "Fast screen update ", 'r', { 0 } },
	{ DI_CHECK, { 2, 8 }, { 0, 0 }, GROUP, "Permit 43/50 lines ", 'P', { 0 } },
	{ DI_CHECK, { 2, 9 }, { 0, 0 }, GROUP, "Full graphics save ", 'g', { 0 } },
	{ DI_TEXT, { 29, 4 }, { 22, 3 }, BOX, "User screen updating", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Other display", 'O', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Flip pages", 'F', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Swap", 'w', { 0 } },
	{ DI_BUTTON, { 30, 9 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 41, 9 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define SWAPPING	1
#define TAB_SIZE	3
#define SCREEN_LINES	5
#define FAST_UPDATE	7
#define PERMIT_LINES	8
#define FULL_GRAPHICS	9
#define UPDATING	11
#define DISPLAY_OK	14

#ifdef BC30
int far displayEvent(dialog *d, int item, int event)
{
	int number;

	switch (event) {
	case DE_PREPARE:
		if (forWindows) {
			setItemOff(d, SWAPPING);
			setItemOff(d, FULL_GRAPHICS);
			setItemOff(d, SWAPPING + 1);	/* bug: no button of the group is on then, and whichIsOn() finds one of another group (read) */
		} else
			selectRadioButton(d, SWAPPING, DISPLAY.screenSwapping ? 1 : 0);
		selectRadioButton(d, SCREEN_LINES, DISPLAY.manyLines);
		enterNumber(d, TAB_SIZE, DISPLAY.tabSize);
		switchBoxOn(d, FAST_UPDATE, GENERAL.allowSnow);
		switchBoxOn(d, PERMIT_LINES, 1 - SWITCHES.fewLines);
		if (SWITCHES.fewLines) {
			setItemOff(d, SCREEN_LINES + 1);
			selectRadioButton(d, SCREEN_LINES, 0);
		}
		switchBoxOn(d, FULL_GRAPHICS, forWindows ? 1 : SWITCHES.saveGraphics);
		selectRadioButton(d, UPDATING, SWITCHES.displayMode);
		return 1;
	case DE_CHANGED:
		if (item == PERMIT_LINES)
			if (isChecked(d, PERMIT_LINES))
				refreshItem(d, SCREEN_LINES + 1);
			else {
				setItemOff(d, SCREEN_LINES + 1);
				selectRadioButton(d, SCREEN_LINES, 0);
			}
		break;
	case DE_DONE:
		if (item == DISPLAY_OK) {
			DISPLAY.screenSwapping = whichIsOn(d, SWAPPING);
			DISPLAY.manyLines = whichIsOn(d, SCREEN_LINES);
			number = inputNumber(d, TAB_SIZE);
			if (number < 1 || number > 32) {
				outOfRange(1, 32, 0);
				return GO_TO(TAB_SIZE);
			}
			DISPLAY.tabSize = number;
			GENERAL.allowSnow = isChecked(d, FAST_UPDATE);
			SWITCHES.fewLines = 1 - isChecked(d, PERMIT_LINES);
			SWITCHES.saveGraphics = isChecked(d, FULL_GRAPHICS);
			SWITCHES.displayMode = whichIsOn(d, UPDATING);
		}
	}
	return 0;
}
#else
int far displayEvent(dialog *d, int item, int event)
{
	int number;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, SWAPPING, DISPLAY.screenSwapping ? 1 : 0);
		selectRadioButton(d, SCREEN_LINES, DISPLAY.manyLines);
		enterNumber(d, TAB_SIZE, DISPLAY.tabSize);
		switchBoxOn(d, FAST_UPDATE, GENERAL.allowSnow);
		switchBoxOn(d, PERMIT_LINES, 1 - SWITCHES.fewLines);
		switchBoxOn(d, FULL_GRAPHICS, SWITCHES.saveGraphics);
		selectRadioButton(d, UPDATING, SWITCHES.displayMode);
		return 1;
	case DE_DONE:
		if (item == DISPLAY_OK) {
			DISPLAY.screenSwapping = whichIsOn(d, SWAPPING);
			DISPLAY.manyLines = whichIsOn(d, SCREEN_LINES);
			if ((number = inputNumber(d, TAB_SIZE)) < 1 || number > 32) {
				outOfRange(1, 32, 0);
				return GO_TO(TAB_SIZE);
			}
			DISPLAY.tabSize = number;
			GENERAL.allowSnow = isChecked(d, FAST_UPDATE);
			SWITCHES.fewLines = 1 - isChecked(d, PERMIT_LINES);
			SWITCHES.saveGraphics = isChecked(d, FULL_GRAPHICS);
			SWITCHES.displayMode = whichIsOn(d, UPDATING);
		}
		break;
	}
	return 0;
}
#endif
#elif defined(TDWINST)
/* without what the debugger for Windows does not have: no swapping of the screens, full graphics save, pages to flip */
static dialog displayDialog = { { 0, 0 }, { 74, 16 }, 1, 0, 0, 24, "Display options", displayItems };
dialogItem displayItems[] = {
	{ DI_TEXT, { 0, 0 }, { 23, 2 }, BOX, "Display swapping", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Smart", 'S', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Always", 'A', { 0 } },
	{ DI_TEXT, { 26, 0 }, { 20, 3 }, BOX, "Integer format", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Hex", 'H', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Decimal", 'D', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, bothText, 'B', { 0 } },
	{ DI_TEXT, { 50, 0 }, { 20, 2 }, BOX, "Beginning display", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Source", 'r', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Assembler", 'e', { 0 } },
	{ DI_TEXT, { 0, 5 }, { 23, 1 }, BOX, "Screen lines", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "25", '2', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "43/50", '4', { 0 } },
	{ DI_INPUT, { 27, 5 }, { 18, 1 }, GROUP, "Tab size", 'T', { 0, 0, 1 } },
	{ DI_INPUT, { 51, 5 }, { 18, 1 }, GROUP, "Max tiled watch", 'M', { 0, 0, 1 } },
	{ DI_CHECK, { 1, 9 }, { 0, 0 }, GROUP, "Fast screen update", 'c', { 0 } },
	{ DI_CHECK, { 1, 10 }, { 0, 0 }, GROUP, "Permit 43/50 lines", 'P', { 0 } },
	{ DI_CHECK, { 1, 11 }, { 0, 0 }, GROUP, "International sort", 'I', { 0 } },
	{ DI_TEXT, { 26, 8 }, { 20, 2 }, BOX, "User screen updating", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Other display", 'y', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Swap", 'w', { 0 } },
	{ DI_INPUT, { 51, 8 }, { 18, 1 }, GROUP, "Log list length", 'L', { 0, 0, 1 } },
	{ DI_INPUT, { 1, 13 }, { 21, 1 }, GROUP, "Floating precision", 'o', { 0, 0, 1 } },
	{ DI_INPUT, { 27, 13 }, { 18, 1 }, GROUP, "Range inspect", 'i', { 0, 0, 1 } },
	{ DI_BUTTON, { 51, 14 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 61, 14 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define SWAPPING	1		/* the settings of these two, SWAP_ and DISPLAY_, have one more value than there are buttons */
#define INTEGER_FORMAT	4
#define FIRST_VIEW	8
#define SCREEN_LINES	11
#define TAB_SIZE	13
#define TILED_WATCH	14
#define FAST_UPDATE	15
#define PERMIT_LINES	16
#define INTERNATIONAL	17
#define UPDATING	19
#define LOG_LENGTH	21
#define PRECISION	22
#define USUAL_LENGTH	23
#define DISPLAY_OK	24

int far displayEvent(dialog *d, int item, int event)
{
	int number;

	switch (event) {
	case DE_PREPARE:
		switchBoxOn(d, INTERNATIONAL, GENERAL.internationalSupport);
		selectRadioButton(d, SWAPPING, DISPLAY.screenSwapping - SWAP_SMART);
		selectRadioButton(d, INTEGER_FORMAT, DISPLAY.integerFormat);
		selectRadioButton(d, SCREEN_LINES, DISPLAY.manyLines);
		enterNumber(d, TAB_SIZE, DISPLAY.tabSize);
		enterNumber(d, TILED_WATCH, GENERAL.watchLines);
		enterNumber(d, LOG_LENGTH, GENERAL.logLength);
		selectRadioButton(d, FIRST_VIEW, SWITCHES.startAtEntry);
		enterNumber(d, PRECISION, DISPLAY.realDigits);
		enterNumber(d, USUAL_LENGTH, DISPLAY.usualLength);
		switchBoxOn(d, FAST_UPDATE, GENERAL.allowSnow);
		switchBoxOn(d, PERMIT_LINES, 1 - SWITCHES.fewLines);
		if (SWITCHES.fewLines) {
			setItemOff(d, SCREEN_LINES + 1);
			selectRadioButton(d, SCREEN_LINES, 0);
		}
		selectRadioButton(d, UPDATING, SWITCHES.displayMode == DISPLAY_TWO ? 0 : 1);
		return 1;
	case DE_CHANGED:
		if (item == PERMIT_LINES)
			if (isChecked(d, PERMIT_LINES))
				refreshItem(d, SCREEN_LINES + 1);
			else {
				setItemOff(d, SCREEN_LINES + 1);
				selectRadioButton(d, SCREEN_LINES, 0);
			}
		break;
	case DE_DONE:
		if (item == DISPLAY_OK) {
			DISPLAY.screenSwapping = whichIsOn(d, SWAPPING) == 0 ? SWAP_SMART : SWAP_ALWAYS;
			DISPLAY.integerFormat = whichIsOn(d, INTEGER_FORMAT);
			DISPLAY.manyLines = whichIsOn(d, SCREEN_LINES);
			number = inputNumber(d, TILED_WATCH);
			if (number < 1 || number > 20) {
				outOfRange(1, 20, 0);
				return GO_TO(TILED_WATCH);
			}
			GENERAL.watchLines = number;
			number = inputNumber(d, LOG_LENGTH);
			if (number < 4 || number > 200) {
				outOfRange(4, 200, 0);
				return GO_TO(LOG_LENGTH);
			}
			GENERAL.logLength = number;
			number = inputNumber(d, PRECISION);
			if (number < 1 || number > 32) {
				outOfRange(1, 32, 0);
				return GO_TO(PRECISION);
			}
			DISPLAY.realDigits = number;
			number = inputNumber(d, USUAL_LENGTH);
			if (number < 1 || number > 4096) {
				outOfRange(1, 4096, 0);
				return GO_TO(USUAL_LENGTH);
			}
			DISPLAY.usualLength = number;
			SWITCHES.startAtEntry = whichIsOn(d, FIRST_VIEW);
			number = inputNumber(d, TAB_SIZE);
			if (number < 1 || number > 32) {
				outOfRange(1, 32, 0);
				return GO_TO(TAB_SIZE);
			}
			DISPLAY.tabSize = number;
			GENERAL.allowSnow = isChecked(d, FAST_UPDATE);
			SWITCHES.fewLines = 1 - isChecked(d, PERMIT_LINES);
			SWITCHES.displayMode = whichIsOn(d, UPDATING) ? DISPLAY_SWAP : DISPLAY_TWO;
			SWITCHES.saveGraphics = 1;
			GENERAL.internationalSupport = isChecked(d, INTERNATIONAL);
		}
	}
	return 0;
}
#else
static dialog displayDialog = { { 0, 0 }, { 74, 16 }, 1, 0, 0, 26, "Display options", displayItems };
dialogItem displayItems[] = {
	{ DI_TEXT, { 0, 0 }, { 23, 3 }, BOX, "Display swapping", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "None", 'N', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Smart", 'S', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Always", 'A', { 0 } },
	{ DI_TEXT, { 26, 0 }, { 20, 3 }, BOX, "Integer format", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Hex", 'H', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Decimal", 'D', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, bothText, 'B', { 0 } },
	{ DI_TEXT, { 50, 0 }, { 20, 2 }, BOX, "Beginning display", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Source", 'r', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Assembler", 'e', { 0 } },
	{ DI_TEXT, { 0, 5 }, { 23, 1 }, BOX, "Screen lines", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "25", '2', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "43/50", '4', { 0 } },
#ifdef BC30
	{ DI_INPUT, { 27, 5 }, { 18, 1 }, GROUP, "Tab size", 'T', { 0, 0, 1 } },
	{ DI_INPUT, { 51, 5 }, { 18, 1 }, GROUP, "Max tiled watch", 'M', { 0, 0, 1 } },
#else
	{ DI_INPUT, { 27, 5 }, { 18, 1 }, GROUP, "Tab size", 'T', { 0 } },
	{ DI_INPUT, { 51, 5 }, { 18, 1 }, GROUP, "Max tiled watch", 'M', { 0 } },
#endif
	{ DI_CHECK, { 1, 9 }, { 0, 0 }, GROUP, "Fast screen update", 'c', { 0 } },
	{ DI_CHECK, { 1, 10 }, { 0, 0 }, GROUP, "Permit 43/50 lines", 'P', { 0 } },
	{ DI_CHECK, { 1, 11 }, { 0, 0 }, GROUP, "Full graphics save", 'g', { 0 } },
	{ DI_TEXT, { 26, 8 }, { 20, 3 }, BOX, "User screen updating", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Other display", 'y', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Flip pages", 'F', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Swap", 'w', { 0 } },
#ifdef BC30
	{ DI_INPUT, { 51, 8 }, { 18, 1 }, GROUP, "Log list length", 'L', { 0, 0, 1 } },
	{ DI_INPUT, { 1, 13 }, { 21, 1 }, GROUP, "Floating precision", 'o', { 0, 0, 1 } },
	{ DI_INPUT, { 27, 13 }, { 18, 1 }, GROUP, "Range inspect", 'i', { 0, 0, 1 } },
#else
	{ DI_INPUT, { 51, 8 }, { 18, 1 }, GROUP, "Log list length", 'L', { 0 } },
	{ DI_INPUT, { 1, 13 }, { 21, 1 }, GROUP, "Floating precision", 'o', { 0 } },
	{ DI_INPUT, { 27, 13 }, { 18, 1 }, GROUP, "Range inspect", 'i', { 0 } },
#endif
	{ DI_BUTTON, { 51, 14 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 61, 14 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define SWAPPING	1
#define SWAPPING_SMART	2
#define INTEGER_FORMAT	5
#define FIRST_VIEW	9
#define SCREEN_LINES	12
#define TAB_SIZE	14
#define TILED_WATCH	15
#define FAST_UPDATE	16
#define PERMIT_LINES	17
#define FULL_GRAPHICS	18
#define UPDATING	20
#define UPDATING_FLIP	21
#define LOG_LENGTH	23
#define PRECISION	24
#define USUAL_LENGTH	25
#define DISPLAY_OK	26

#ifdef BC30
int far displayEvent(dialog *d, int item, int event)
{
	int number;

	switch (event) {
	case DE_PREPARE:
		if (forWindows) {
			setItemOff(d, SWAPPING);
			setItemOff(d, FULL_GRAPHICS);
			setItemOff(d, UPDATING_FLIP);
		}
		selectRadioButton(d, SWAPPING, DISPLAY.screenSwapping);
		selectRadioButton(d, INTEGER_FORMAT, DISPLAY.integerFormat);
		selectRadioButton(d, SCREEN_LINES, DISPLAY.manyLines);
		enterNumber(d, TAB_SIZE, DISPLAY.tabSize);
		enterNumber(d, TILED_WATCH, GENERAL.watchLines);
		enterNumber(d, LOG_LENGTH, GENERAL.logLength);
		selectRadioButton(d, FIRST_VIEW, SWITCHES.startAtEntry);
		enterNumber(d, PRECISION, DISPLAY.realDigits);
		enterNumber(d, USUAL_LENGTH, DISPLAY.usualLength);
		switchBoxOn(d, FAST_UPDATE, GENERAL.allowSnow);
		switchBoxOn(d, PERMIT_LINES, 1 - SWITCHES.fewLines);
		if (SWITCHES.fewLines) {
			setItemOff(d, SCREEN_LINES + 1);
			selectRadioButton(d, SCREEN_LINES, 0);
		}
		switchBoxOn(d, FULL_GRAPHICS, forWindows ? 1 : SWITCHES.saveGraphics);
		selectRadioButton(d, UPDATING, SWITCHES.displayMode);
		return 1;
	case DE_CHANGED:
		if (item == PERMIT_LINES)
			if (isChecked(d, PERMIT_LINES))
				refreshItem(d, SCREEN_LINES + 1);
			else {
				setItemOff(d, SCREEN_LINES + 1);
				selectRadioButton(d, SCREEN_LINES, 0);
			}
		break;
	case DE_DONE:
		if (item == DISPLAY_OK) {
			DISPLAY.screenSwapping = whichIsOn(d, SWAPPING);
			DISPLAY.integerFormat = whichIsOn(d, INTEGER_FORMAT);
			DISPLAY.manyLines = whichIsOn(d, SCREEN_LINES);
			number = inputNumber(d, TILED_WATCH);
			if (number < 1 || number > 20) {
				outOfRange(1, 20, 0);
				return GO_TO(TILED_WATCH);
			}
			GENERAL.watchLines = number;
			number = inputNumber(d, LOG_LENGTH);
			if (number < 4 || number > 200) {
				outOfRange(4, 200, 0);
				return GO_TO(LOG_LENGTH);
			}
			GENERAL.logLength = number;
			number = inputNumber(d, PRECISION);
			if (number < 1 || number > 32) {
				outOfRange(1, 32, 0);
				return GO_TO(PRECISION);
			}
			DISPLAY.realDigits = number;
			number = inputNumber(d, USUAL_LENGTH);
			if (number < 1 || number > 4096) {
				outOfRange(1, 4096, 0);
				return GO_TO(USUAL_LENGTH);
			}
			DISPLAY.usualLength = number;
			SWITCHES.startAtEntry = whichIsOn(d, FIRST_VIEW);
			number = inputNumber(d, TAB_SIZE);
			if (number < 1 || number > 32) {
				outOfRange(1, 32, 0);
				return GO_TO(TAB_SIZE);
			}
			DISPLAY.tabSize = number;
			GENERAL.allowSnow = isChecked(d, FAST_UPDATE);
			SWITCHES.fewLines = 1 - isChecked(d, PERMIT_LINES);
			SWITCHES.displayMode = whichIsOn(d, UPDATING);
			SWITCHES.saveGraphics = forWindows ? 1 : isChecked(d, FULL_GRAPHICS);
		}
	}
	return 0;
}
#else
int far displayEvent(dialog *d, int item, int event)
{
	int number;

	switch (event) {
	case DE_PREPARE:
		if (forWindows) {
			setItemOff(d, SWAPPING);
			setItemOff(d, FULL_GRAPHICS);
			setItemOff(d, UPDATING_FLIP);
		}
		selectRadioButton(d, SWAPPING, DISPLAY.screenSwapping);
		selectRadioButton(d, INTEGER_FORMAT, DISPLAY.integerFormat);
		selectRadioButton(d, SCREEN_LINES, DISPLAY.manyLines);
		enterNumber(d, TAB_SIZE, DISPLAY.tabSize);
		enterNumber(d, TILED_WATCH, GENERAL.watchLines);
		enterNumber(d, LOG_LENGTH, GENERAL.logLength);
		selectRadioButton(d, FIRST_VIEW, SWITCHES.startAtEntry);
		enterNumber(d, PRECISION, DISPLAY.realDigits);
		enterNumber(d, USUAL_LENGTH, DISPLAY.usualLength);
		switchBoxOn(d, FAST_UPDATE, GENERAL.allowSnow);
		switchBoxOn(d, PERMIT_LINES, 1 - SWITCHES.fewLines);
		switchBoxOn(d, FULL_GRAPHICS, forWindows ? 1 : SWITCHES.saveGraphics);
		selectRadioButton(d, UPDATING, SWITCHES.displayMode);
		return 1;
	case DE_DONE:
		if (item == DISPLAY_OK) {
			DISPLAY.screenSwapping = whichIsOn(d, SWAPPING);
			DISPLAY.integerFormat = whichIsOn(d, INTEGER_FORMAT);
			DISPLAY.manyLines = whichIsOn(d, SCREEN_LINES);
			if ((number = inputNumber(d, TILED_WATCH)) < 1 || number > 20) {
				outOfRange(1, 20, 0);
				return GO_TO(TILED_WATCH);
			}
			GENERAL.watchLines = number;
			if ((number = inputNumber(d, LOG_LENGTH)) < 4 || number > 200) {
				outOfRange(4, 200, 0);
				return GO_TO(LOG_LENGTH);
			}
			GENERAL.logLength = number;
			if ((number = inputNumber(d, PRECISION)) < 1 || number > 32) {
				outOfRange(1, 32, 0);
				return GO_TO(PRECISION);
			}
			DISPLAY.realDigits = number;
			if ((number = inputNumber(d, USUAL_LENGTH)) < 1 || number > 4096) {
				outOfRange(1, 4096, 0);
				return GO_TO(USUAL_LENGTH);
			}
			DISPLAY.usualLength = number;		/* bug: a byte; 256 becomes 0 (read) */
			SWITCHES.startAtEntry = whichIsOn(d, FIRST_VIEW);
			if ((number = inputNumber(d, TAB_SIZE)) < 1 || number > 32) {
				outOfRange(1, 32, 0);
				return GO_TO(TAB_SIZE);
			}
			DISPLAY.tabSize = number;
			GENERAL.allowSnow = isChecked(d, FAST_UPDATE);
			SWITCHES.fewLines = 1 - isChecked(d, PERMIT_LINES);
			SWITCHES.displayMode = whichIsOn(d, UPDATING);
			SWITCHES.saveGraphics = forWindows ? 1 : isChecked(d, FULL_GRAPHICS);
		}
		break;
	}
	return 0;
}
#endif
#endif

void far askDisplay(void)
{
	runDialogBox(&displayDialog, (dialogHandler)displayEvent, 0);
}

int far chooseOptions(void)
{
	menuCommand command;

	if ((command = pickItem(&optionMenu, 0)) != 0)
		(*(int (far *)(void))command)();
	return 1;
}

/* ---- "Directories" */
extern dialogItem directoryItems[];
#ifdef TDWINST
static dialog directoryDialog = { { 0, 0 }, { 50, 9 }, 1, 0, 0, 0, "Directories", directoryItems };
dialogItem directoryItems[] = {
	{ DI_INPUT, { 2, 1 }, { 44, 1 }, GROUP, "Source directories", 'S', { 0, 0, 1 } },
	{ DI_INPUT, { 2, 4 }, { 44, 1 }, GROUP, "Turbo directory", 'T', { 0, 0, 1 } },
	{ DI_BUTTON, { 2, 7 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 14, 7 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define SOURCE_PATH	0
#define TURBO_DIRECTORY	1
#define DIRECTORIES_OK	2
#else
#ifdef PROFILER
static dialog directoryDialog = { { 0, 0 }, { 50, 11 }, 1, 0, 0, 3, "Directories", directoryItems };
#else
static dialog directoryDialog = { { 0, 0 }, { 50, 11 }, 1, 0, 0, 0, "Directories", directoryItems };
#endif
dialogItem directoryItems[] = {
#ifdef BC30
	{ DI_INPUT, { 2, 0 }, { 44, 1 }, GROUP, "Editor program name", 'E', { 0, 0, 1 } },
	{ DI_INPUT, { 2, 3 }, { 44, 1 }, GROUP, "Source directories", 'S', { 0, 0, 1 } },
	{ DI_INPUT, { 2, 6 }, { 44, 1 }, GROUP, "Turbo directory", 'T', { 0, 0, 1 } },
#else
	{ DI_INPUT, { 2, 0 }, { 44, 1 }, GROUP, "Editor program name", 'E', { 0 } },
	{ DI_INPUT, { 2, 3 }, { 44, 1 }, GROUP, "Source directories", 'S', { 0 } },
	{ DI_INPUT, { 2, 6 }, { 44, 1 }, GROUP, "Turbo directory", 'T', { 0 } },
#endif
	{ DI_BUTTON, { 2, 9 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 14, 9 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define EDITOR_NAME	0
#define SOURCE_PATH	1
#define TURBO_DIRECTORY	2
#define DIRECTORIES_OK	3
#endif

#ifdef BC30
int far directoryEvent(dialog *d, int item, int event)
{
	char *text;

	switch (event) {
	case DE_PREPARE:
#ifndef TDWINST
		if (forWindows)
			setItemOff(d, EDITOR_NAME);
		else
			setInputString(d, EDITOR_NAME, editor, 0);
#endif
		setInputString(d, SOURCE_PATH, sourcePath, 0);
		setInputString(d, TURBO_DIRECTORY, searchDirectory, 0);
		return 1;
	case DE_DONE:
		if (item == DIRECTORIES_OK) {
#ifndef TDWINST
			strcpy(editor, text = itemText(d, EDITOR_NAME));
			dispose(text);
#endif
			useDirectories(text = itemText(d, SOURCE_PATH));
			dispose(text);
			strcpy(searchDirectory, text = itemText(d, TURBO_DIRECTORY));
			dispose(text);
			otherChange = 1;
		}
	}
	return 0;
}
#else
int far directoryEvent(register dialog *d, int item, int event)	/* match: register */
{
	char *text;

	switch (event) {
	case DE_PREPARE:
		setInputString(d, EDITOR_NAME, editor, 0);
		setInputString(d, SOURCE_PATH, sourcePath, 0);
		setInputString(d, TURBO_DIRECTORY, searchDirectory, 0);
		return 1;
	case DE_DONE:
		if (item == DIRECTORIES_OK) {
			text = itemText(d, EDITOR_NAME);
			strcpy(editor, text);
			dispose(text);
			text = itemText(d, SOURCE_PATH);
			useDirectories(text);
			dispose(text);
			text = itemText(d, TURBO_DIRECTORY);
			strcpy(searchDirectory, text);
			dispose(text);
			otherChange = 1;
		}
		break;
	}
	return 0;
}
#endif

int far askDirectories(void)
{
	runDialogBox(&directoryDialog, (dialogHandler)directoryEvent, 0);
	return 0;
}

/* ---- "Input & prompting" */
#ifdef TDWINST
/* the key that interrupts a program is not asked here, and there is no recording of keys */
extern dialogItem inputItems[];
static dialog inputDialog = { { 0, 0 }, { 54, 8 }, 1, 0, 0, 0, "User input & prompting", inputItems };
dialogItem inputItems[] = {
	{ DI_INPUT, { 2, 1 }, { 20, 1 }, GROUP, "History list length", 'H', { 0, 0, 1 } },
	{ DI_CHECK, { 29, 2 }, { 0, 0 }, GROUP, "Mouse enabled     ", 'M', { 0 } },
	{ DI_CHECK, { 2, 4 }, { 0, 0 }, GROUP, "Beep on error    ", 'p', { 0 } },
	{ DI_CHECK, { 29, 4 }, { 0, 0 }, GROUP, "Full trace history", 'F', { 0 } },
	{ DI_CHECK, { 2, 6 }, { 0, 0 }, GROUP, "Control key shortcuts", 'C', { 0 } },
	{ DI_BUTTON, { 29, 6 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 40, 6 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define HISTORY_LENGTH	0
#define MOUSE_ENABLED	1
#define BEEP		2
#define FULL_HISTORY	3
#define SHORTCUTS	4
#define INPUT_OK	5

int far inputEvent(dialog *d, int item, int event)
{
	int number;

	switch (event) {
	case DE_PREPARE:
		enterNumber(d, HISTORY_LENGTH, GENERAL.historyLength);
		switchBoxOn(d, BEEP, GENERAL.soundOn);
		switchBoxOn(d, MOUSE_ENABLED, SWITCHES.useMouse);
		switchBoxOn(d, SHORTCUTS, GENERAL.controlKeys);
		switchBoxOn(d, FULL_HISTORY, recordAll);
		return 1;
	case DE_DONE:
		if (item == INPUT_OK) {
			number = inputNumber(d, HISTORY_LENGTH);
			if (number < 1 || number > 40) {
				outOfRange(1, 40, 0);
				return GO_TO(HISTORY_LENGTH);
			}
			GENERAL.historyLength = number;
			GENERAL.soundOn = isChecked(d, BEEP);
			SWITCHES.useMouse = isChecked(d, MOUSE_ENABLED);
			GENERAL.controlKeys = isChecked(d, SHORTCUTS);
			recordAll = isChecked(d, FULL_HISTORY);
		}
		break;
	case DE_CHANGED:
		break;
	}
	return 0;
}
#else
#define SCAN_ESC	1
#define SCAN_NUM_LOCK	0x45
#define SCAN_BREAK	0x46

/* waits for the key that is to interrupt the program. Esc alone changes nothing */
void far askInterruptKey(void)
{
	pressedScanCode = 0;
	oldKeyboard = programVectorOf(KEYBOARD);
	setvect(KEYBOARD, (handler)readInterruptKey);
	askForKey(&messages[PRESS_INTERRUPT]);
	setvect(KEYBOARD, oldKeyboard);
	if (newShiftKeys || pressedScanCode != SCAN_ESC) {
		GENERAL.interruptShifts = newShiftKeys;
		GENERAL.interruptKey = pressedScanCode;
	}
}

/* the button for the key in use: the last one for those that have none */
int far interruptButton(void)
{
	if (GENERAL.interruptShifts != SHIFT_CTRL)
		return 3;
	switch (GENERAL.interruptKey) {
	case SCAN_BREAK:
		return 0;
	case SCAN_ESC:
		return 1;
	case SCAN_NUM_LOCK:
		return 2;
	}
	return 3;
}

extern dialogItem inputItems[];
static dialog inputDialog = { { 0, 0 }, {
#ifdef PROFILER
	53, 11
#else
	53, 12
#endif
}, 1, 0, 0, 0, "User input & prompting", inputItems };
dialogItem inputItems[] = {
#ifdef BC30
	{ DI_INPUT, { 2, 0 }, { 20, 1 }, GROUP, "History list length", 'H', { 0, 0, 1 } },
#else
	{ DI_INPUT, { 2, 0 }, { 20, 1 }, GROUP, "History list length", 'H', { 0 } },
#endif
	{ DI_TEXT, { 1, 3 }, { 22, 4 }, BOX, "Interrupt Key", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Break", 'B', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Escape", 'E', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Num Lock", 'N', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Other", 'O', { 0 } },
	{ DI_BUTTON, { 2, 9 }, { 0, 0 }, GROUP, "Set Key", 't', { 0 } },
	{ DI_CHECK, { 26, 1 }, { 0, 0 }, GROUP, "Mouse enabled    ", 'M', { 0 } },
	{ DI_CHECK, { 26, 4 }, { 0, 0 }, GROUP, "Beep on error        ", 'p', { 0 } },
#ifdef PROFILER
	{ DI_CHECK, { 26, 6 }, { 0, 0 }, GROUP, "Control key shortcuts", 'C', { 0 } },
	{ DI_BUTTON, { 26, 9 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 38, 9 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
#else
	{ DI_CHECK, { 26, 6 }, { 0, 0 }, GROUP, "Keystroke recording  ", 'y', { 0 } },
	{ DI_CHECK, { 26, 8 }, { 0, 0 }, GROUP, "Control key shortcuts", 'C', { 0 } },
	{ DI_BUTTON, { 26, 10 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 38, 10 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
#endif
	{ DI_END }
};
#define HISTORY_LENGTH	0
#define KEY_BREAK	2
#define KEY_ESCAPE	3
#define KEY_NUM_LOCK	4
#define KEY_OTHER	5
#define SET_KEY		6
#define MOUSE_ENABLED	7
#define BEEP		8
#ifdef PROFILER
#define SHORTCUTS	9
#define INPUT_OK	10
#else
#define KEY_LOG		9
#define SHORTCUTS	10
#define INPUT_OK	11
#endif

int far inputEvent(dialog *d, int item, int event)
{
	int button;
	int number;

	switch (event) {
	case DE_PREPARE:
		enterNumber(d, HISTORY_LENGTH, GENERAL.historyLength);
		switchBoxOn(d, BEEP, GENERAL.soundOn);
		switchBoxOn(d, MOUSE_ENABLED, SWITCHES.useMouse);
		switchBoxOn(d, SHORTCUTS, GENERAL.controlKeys);
#ifndef PROFILER
		if (forWindows) {
			setItemOff(d, KEY_LOG);
			setItemOff(d, KEY_BREAK);
			setItemOff(d, KEY_ESCAPE);
			setItemOff(d, KEY_NUM_LOCK);
			setItemOff(d, KEY_OTHER);
			goto noKey;
		}
		switchBoxOn(d, KEY_LOG, SWITCHES.allowKeyLog);
#endif
		button = interruptButton();
		selectRadioButton(d, KEY_BREAK, button);
#if defined(BC30) && defined(PROFILER)
		if (forWindows) {
			setItemOff(d, KEY_BREAK);
			setItemOff(d, KEY_ESCAPE);
			setItemOff(d, KEY_NUM_LOCK);
			setItemOff(d, KEY_OTHER);
			setItemOff(d, SET_KEY);
		} else
#endif
		if (button == 4)		/* bug: "Other" is 3, so "Set Key" is never on at the start (read) */
			refreshItem(d, SET_KEY);
		else
noKey:			setItemOff(d, SET_KEY);
		return 1;
	case DE_PRESSED:
		if (item == SET_KEY) {
			askInterruptKey();
			return GO_TO(SET_KEY);
		}
		break;
	case DE_DONE:
		if (item == INPUT_OK) {
#ifdef BC30
			number = inputNumber(d, HISTORY_LENGTH);
			if (number < 1 || number > 40) {
#else
			if ((number = inputNumber(d, HISTORY_LENGTH)) < 1 || number > 40) {
#endif
				outOfRange(1, 40, 0);
				return GO_TO(HISTORY_LENGTH);
			}
			GENERAL.historyLength = number;
			GENERAL.soundOn = isChecked(d, BEEP);
			SWITCHES.useMouse = isChecked(d, MOUSE_ENABLED);
#ifdef PROFILER
			GENERAL.controlKeys = isChecked(d, SHORTCUTS);
#else
			GENERAL.controlKeys = isChecked(d, SHORTCUTS);
			SWITCHES.allowKeyLog = isChecked(d, KEY_LOG);
#endif
			switch (KEY_BREAK + whichIsOn(d, KEY_BREAK)) {
			case KEY_BREAK:
				GENERAL.interruptShifts = SHIFT_CTRL;
				GENERAL.interruptKey = SCAN_BREAK;
				break;
			case KEY_ESCAPE:
				GENERAL.interruptShifts = SHIFT_CTRL;
				GENERAL.interruptKey = SCAN_ESC;
				break;
			case KEY_NUM_LOCK:
				GENERAL.interruptShifts = SHIFT_CTRL;
				GENERAL.interruptKey = SCAN_NUM_LOCK;
				break;
			case KEY_OTHER:
				if (newShiftKeys || pressedScanCode != SCAN_ESC) {
					GENERAL.interruptShifts = newShiftKeys;
					GENERAL.interruptKey = pressedScanCode;
				} else
					return GO_TO(SET_KEY);
				break;
			}
		}
		break;
	case DE_CHANGED:
		switch (item) {
		case KEY_BREAK:
		case KEY_ESCAPE:
		case KEY_NUM_LOCK:
			setItemOff(d, SET_KEY);
			break;
		case KEY_OTHER:
			refreshItem(d, SET_KEY);
			break;
		}
		break;
	}
	return 0;
}
#endif

int far askInput(void)
{
	runDialogBox(&inputDialog, (dialogHandler)inputEvent, 0);
	return 0;
}

#ifndef PROFILER
/* ---- "Source debugging" */
extern dialogItem languageItems[];
#ifdef BC30
static dialog languageDialog = { { 0, 0 }, { 28, 12 }, 1, 0, 0, 7, "Source debugging", languageItems };
dialogItem languageItems[] = {
	{ DI_TEXT, { 1, 1 }, { 24, 4 }, BOX, "Language", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Source module", 'S', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "C", 'C', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Pascal", 'P', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Assembler", 'A', { 0 } },
	{ DI_CHECK, { 2, 7 }, { 0, 0 }, GROUP, "Ignore symbol case ", 'I', { 0 } },
	{ DI_CHECK, { 2, 8 }, { 0, 0 }, GROUP, "OWL window messages", 'O', { 0 } },
	{ DI_BUTTON, { 2, 10 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 14, 10 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define LANGUAGE	1
#define IGNORE_CASE	5
#define OWL_MESSAGES	6
#define LANGUAGE_OK	7
#else
static dialog languageDialog = { { 0, 0 }, { 28, 11 }, 1, 0, 0, 6, "Source debugging", languageItems };
dialogItem languageItems[] = {
	{ DI_TEXT, { 1, 1 }, { 24, 4 }, BOX, "Language", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "Source module", 'S', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "C", 'C', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Pascal", 'P', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Assembler", 'A', { 0 } },
	{ DI_CHECK, { 2, 7 }, { 0, 0 }, GROUP, "Ignore symbol case ", 'I', { 0 } },
	{ DI_BUTTON, { 2, 9 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 14, 9 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define LANGUAGE	1
#define IGNORE_CASE	5
#define LANGUAGE_OK	6
#endif

int far languageEvent(dialog *d, int item, int event)
{
	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, LANGUAGE, languageButton());
		switchBoxOn(d, IGNORE_CASE, SWITCHES.ignoreCase);
#ifdef BC30
		switchBoxOn(d, OWL_MESSAGES, owlMessages);
#endif
		return 1;
	case DE_DONE:
		if (item == LANGUAGE_OK) {
#ifdef BC30
			DISPLAY.chosenLanguage = whichIsOn(d, LANGUAGE);
			DISPLAY.chosenLanguage = DISPLAY.chosenLanguage == 3 ? 4 : DISPLAY.chosenLanguage;
			SWITCHES.ignoreCase = isChecked(d, IGNORE_CASE);
			owlMessages = isChecked(d, OWL_MESSAGES);
		}
#else
			DISPLAY.chosenLanguage = (DISPLAY.chosenLanguage = whichIsOn(d, LANGUAGE)) == 3 ? 4 : DISPLAY.chosenLanguage;
			SWITCHES.ignoreCase = isChecked(d, IGNORE_CASE);
		}
		break;
#endif
	}
	return 0;
}

int far askLanguage(void)
{
	runDialogBox(&languageDialog, (dialogHandler)languageEvent, 0);
	return 0;
}
#endif

#ifndef TDWINST
/* ---- "Miscellaneous" */
#define KB_IN_PARAGRAPHS	6		/* a shift */
#define MOST_SWAPPED		640

extern dialogItem miscellaneousItems[];
#ifdef BC30
#ifdef PROFILER
static dialog miscellaneousDialog = { { 0, 0 }, { 57, 17 }, 1, 0, 0, 22, "Miscellaneous options", miscellaneousItems };
dialogItem miscellaneousItems[] = {
	{ DI_TEXT, { 1, 1 }, { 28, 1 }, BOX, "Printer output", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "ASCII", 'A', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "Graphics", 'G', { 0 } },
	{ DI_CHECK, { 2, 4 }, { 0, 0 }, GROUP, "Use expanded memory    ", 'U', { 0 } },
	{ DI_CHECK, { 2, 5 }, { 0, 0 }, GROUP, "NMI intercept          ", 'N', { 0 } },
	{ DI_CHECK, { 2, 6 }, { 0, 0 }, GROUP, "Ignore case of symbols ", 'c', { 0 } },
	{ DI_CHECK, { 2, 7 }, { 0, 0 }, GROUP, "International support  ", 'I', { 0 } },
	{ DI_INPUT, { 2, 9 }, { 26, 1 }, GROUP, "DOS shell swap size (Kb)", 'D', { 0, 0, 1 } },
	{ DI_TEXT, { 1, 12 }, { 28, 3 }, BOX, "Remote type", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "None", 'o', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Serial", 'r', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Network", 't', { 0 } },
	{ DI_TEXT, { 31, 1 }, { 23, 1 }, BOX, "Remote link port", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "COM1", '1', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "COM2", '2', { 0 } },
	{ DI_TEXT, { 31, 4 }, { 23, 4 }, BOX, "Link speed", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "9,600 baud", '9', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "19,200 baud", '0', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "38,400 baud", '4', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "115,000 baud", '5', { 0 } },
	{ DI_INPUT, { 32, 10 }, { 21, 1 }, GROUP, "Network local name", 'l', { 0, 0, 1 } },
	{ DI_INPUT, { 32, 12 }, { 21, 1 }, GROUP, "Network remote name", 'm', { 0, 0, 1 } },
	{ DI_BUTTON, { 32, 15 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 47, 15 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define PRINTER		1
#define USE_EMS		3
#define NMI		4
#define IGNORE_CASE	5
#define INTERNATIONAL	6
#define SWAP_SIZE	7
#define REMOTE		9
#define PORT		13
#define SPEED		16
#define LOCAL_NAME	20
#define REMOTE_NAME	21
#define MISCELLANEOUS_OK 22

/* only the items that belong to the way to the other computer can be reached */
void far fitRemoteItems(dialog *d)
{
	(whichIsOn(d, REMOTE) == REMOTE_SERIAL ? setItemsOn : setItemsOff)(d, PORT, PORT + 1);
	(whichIsOn(d, REMOTE) == REMOTE_SERIAL ? setItemsOn : setItemsOff)(d, SPEED, SPEED + 3);
	(whichIsOn(d, REMOTE) == REMOTE_NETWORK ? setItemsOn : setItemsOff)(d, LOCAL_NAME, REMOTE_NAME);
}

int far miscellaneousEvent(dialog *d, int item, int event)
{
	int size;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, PRINTER, DISPLAY.printsGraphics);
		switchBoxOn(d, IGNORE_CASE, SWITCHES.ignoreCase);
		switchBoxOn(d, INTERNATIONAL, GENERAL.internationalSupport);
		selectRadioButton(d, REMOTE, SWITCHES.useRemote);
		selectRadioButton(d, PORT, SWITCHES.remotePort);
		selectRadioButton(d, SPEED, SWITCHES.remoteSpeed);
		switchBoxOn(d, USE_EMS, GENERAL.useEms);
		switchBoxOn(d, NMI, 1 - GENERAL.noNmi);
		enterNumber(d, SWAP_SIZE, GENERAL.shellSwapSize >> KB_IN_PARAGRAPHS);
		setInputString(d, LOCAL_NAME, localName, 0);
		setInputString(d, REMOTE_NAME, remoteName, 0);
		fitRemoteItems(d);
		if (forWindows) {
			setItemOff(d, NMI);
			setItemOff(d, SWAP_SIZE);
			setItemsOff(d, REMOTE, REMOTE + 2);
			setItemsOff(d, PORT, PORT + 1);
			setItemsOff(d, SPEED, REMOTE_NAME);
		}
		return 1;
	case DE_CHANGED:
		if (item >= REMOTE && item <= REMOTE + 2)
			fitRemoteItems(d);
		break;
	case DE_DONE:
		if (item == MISCELLANEOUS_OK) {
			size = inputNumber(d, SWAP_SIZE);
			if (size < 0 || size > MOST_SWAPPED) {
				outOfRange(0, MOST_SWAPPED, 0);
				return GO_TO(SWAP_SIZE);
			}
			GENERAL.noNmi = 1 - isChecked(d, NMI);
			GENERAL.useEms = isChecked(d, USE_EMS);
			GENERAL.shellSwapSize = size << KB_IN_PARAGRAPHS;
			DISPLAY.printsGraphics = whichIsOn(d, PRINTER);
			SWITCHES.ignoreCase = isChecked(d, IGNORE_CASE);
			GENERAL.internationalSupport = isChecked(d, INTERNATIONAL);
			SWITCHES.useRemote = whichIsOn(d, REMOTE);
			SWITCHES.remotePort = whichIsOn(d, PORT);
			SWITCHES.remoteSpeed = whichIsOn(d, SPEED);
			strncpy(localName, itemText(d, LOCAL_NAME), NETWORK_NAME);	/* bug: nothing disposes of the two blocks (read) */
			strncpy(remoteName, itemText(d, REMOTE_NAME), NETWORK_NAME);
		}
	}
	return 0;
}
#else
static dialog miscellaneousDialog = { { 0, 0 }, { 56, 17 }, 1, 0, 0, 21, "Miscellaneous options", miscellaneousItems };
dialogItem miscellaneousItems[] = {
	{ DI_CHECK, { 2, 1 }, { 0, 0 }, GROUP, "NMI intercept         ", 'N', { 0 } },
	{ DI_CHECK, { 2, 2 }, { 0, 0 }, GROUP, "Use expanded memory   ", 'U', { 0 } },
	{ DI_CHECK, { 2, 3 }, { 0, 0 }, GROUP, "Change process ID     ", 'C', { 0 } },
	{ DI_CHECK, { 2, 4 }, { 0, 0 }, GROUP, "Full trace history    ", 'F', { 0 } },
	{ DI_CHECK, { 2, 5 }, { 0, 0 }, GROUP, "International support ", 'I', { 0 } },
	{ DI_INPUT, { 2, 7 }, { 25, 1 }, GROUP, "DOS shell swap size (Kb)", 'D', { 0, 0, 1 } },
	{ DI_INPUT, { 2, 9 }, { 25, 1 }, GROUP, "Spare symbol memory (Kb)", 'S', { 0, 0, 1 } },
	{ DI_TEXT, { 1, 12 }, { 27, 3 }, BOX, "Remote type", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "None", 'o', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Serial", 'r', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Network", 't', { 0 } },
	{ DI_TEXT, { 30, 1 }, { 23, 1 }, BOX, "Remote link port", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "COM1", '1', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "COM2", '2', { 0 } },
	{ DI_TEXT, { 30, 4 }, { 23, 4 }, BOX, "Link speed", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "9,600 baud", '9', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "19,200 baud", '0', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "38,400 baud", '3', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "115,000 baud", '5', { 0 } },
	{ DI_INPUT, { 31, 10 }, { 21, 1 }, GROUP, "Network local name", 'l', { 0, 0, 1 } },
	{ DI_INPUT, { 31, 12 }, { 21, 1 }, GROUP, "Network remote name", 'm', { 0, 0, 1 } },
	{ DI_BUTTON, { 31, 15 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 46, 15 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define NMI		0
#define USE_EMS		1
#define CHANGE_PSP	2
#define FULL_HISTORY	3
#define INTERNATIONAL	4
#define SWAP_SIZE	5
#define SYMBOL_MEMORY	6
#define REMOTE		8
#define PORT		12
#define SPEED		15
#define LOCAL_NAME	19
#define REMOTE_NAME	20
#define MISCELLANEOUS_OK 21

/* only the items that belong to the way to the other computer can be reached */
void far fitRemoteItems(dialog *d)
{
	(whichIsOn(d, REMOTE) == REMOTE_SERIAL ? setItemsOn : setItemsOff)(d, PORT, PORT + 1);
	(whichIsOn(d, REMOTE) == REMOTE_SERIAL ? setItemsOn : setItemsOff)(d, SPEED, SPEED + 3);
	(whichIsOn(d, REMOTE) == REMOTE_NETWORK ? setItemsOn : setItemsOff)(d, LOCAL_NAME, REMOTE_NAME);
}

int far miscellaneousEvent(dialog *d, int item, int event)
{
	int size;

	switch (event) {
	case DE_PREPARE:
		switchBoxOn(d, NMI, 1 - GENERAL.noNmi);
		switchBoxOn(d, USE_EMS, GENERAL.useEms);
		switchBoxOn(d, CHANGE_PSP, SWITCHES.allowPspSwitch);
		switchBoxOn(d, FULL_HISTORY, recordAll);
		switchBoxOn(d, INTERNATIONAL, GENERAL.internationalSupport);
		enterNumber(d, SWAP_SIZE, GENERAL.shellSwapSize >> KB_IN_PARAGRAPHS);
		enterNumber(d, SYMBOL_MEMORY, SWITCHES.symbolMemory);
		selectRadioButton(d, REMOTE, SWITCHES.useRemote);
		selectRadioButton(d, PORT, SWITCHES.remotePort);
		selectRadioButton(d, SPEED, SWITCHES.remoteSpeed);
		setInputString(d, LOCAL_NAME, localName, 0);
		setInputString(d, REMOTE_NAME, remoteName, 0);
		fitRemoteItems(d);
		if (forWindows) {
			setItemsOff(d, NMI, CHANGE_PSP);
			setItemsOff(d, SWAP_SIZE, SYMBOL_MEMORY);
			setItemsOff(d, REMOTE, REMOTE + 2);
			setItemsOff(d, PORT, PORT + 1);
			setItemsOff(d, SPEED, REMOTE_NAME);
		}
		return 1;
	case DE_CHANGED:
		if (item >= REMOTE && item <= REMOTE + 2)
			fitRemoteItems(d);
		break;
	case DE_DONE:
		if (item == MISCELLANEOUS_OK) {
			size = inputNumber(d, SWAP_SIZE);
			if (size < 0 || size > MOST_SWAPPED) {
				outOfRange(0, MOST_SWAPPED, 0);
				return GO_TO(SWAP_SIZE);
			}
			GENERAL.noNmi = 1 - isChecked(d, NMI);
			GENERAL.useEms = isChecked(d, USE_EMS);
			SWITCHES.allowPspSwitch = isChecked(d, CHANGE_PSP);
			GENERAL.shellSwapSize = size << KB_IN_PARAGRAPHS;
			SWITCHES.symbolMemory = inputNumber(d, SYMBOL_MEMORY);
			SWITCHES.useRemote = whichIsOn(d, REMOTE);
			SWITCHES.remotePort = whichIsOn(d, PORT);
			SWITCHES.remoteSpeed = whichIsOn(d, SPEED);
			recordAll = isChecked(d, FULL_HISTORY);
			GENERAL.internationalSupport = isChecked(d, INTERNATIONAL);
			strncpy(localName, itemText(d, LOCAL_NAME), NETWORK_NAME);	/* bug: nothing disposes of the two blocks (read) */
			strncpy(remoteName, itemText(d, REMOTE_NAME), NETWORK_NAME);
		}
		break;
	}
	return 0;
}
#endif
#else
#ifdef PROFILER
static dialog miscellaneousDialog = { { 0, 0 }, { 56, 12 }, 1, 0, 0, 16, "Miscellaneous options", miscellaneousItems };
dialogItem miscellaneousItems[] = {
	{ DI_TEXT, { 0, 0 }, { 28, 1 }, BOX, "Printer output", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "ASCII", 'A', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "Graphics", 'G', { 0 } },
	{ DI_CHECK, { 1, 3 }, { 0, 0 }, GROUP, "Use expanded memory    ", 'U', { 0 } },
	{ DI_CHECK, { 1, 4 }, { 0, 0 }, GROUP, "NMI intercept          ", 'N', { 0 } },
	{ DI_CHECK, { 1, 5 }, { 0, 0 }, GROUP, "Ignore case of symbols ", 'I', { 0 } },
	{ DI_INPUT, { 1, 7 }, { 26, 1 }, GROUP, "DOS shell swap size (Kb)", 'D', { 0 } },
	{ DI_CHECK, { 31, 1 }, { 0, 0 }, GROUP, "Remote profiling  ", 'R', { 0 } },
	{ DI_TEXT, { 30, 3 }, { 23, 1 }, BOX, "Remote link port", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "COM1", '1', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "COM2", '2', { 0 } },
	{ DI_TEXT, { 30, 6 }, { 23, 4 }, BOX, "Link speed", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "9,600 baud", '9', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "19,200 baud", '0', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "38,400 baud", '4', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "115,000 baud", '5', { 0 } },
	{ DI_BUTTON, { 4, 10 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 14, 10 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define PRINTER		1
#define USE_EMS		3
#define NMI		4
#define IGNORE_CASE	5
#define SWAP_SIZE	6
#define REMOTE		7
#define PORT		9
#define SPEED		12
#define MISCELLANEOUS_OK 16

int far miscellaneousEvent(dialog *d, int item, int event)
{
	int size;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, PRINTER, DISPLAY.printsGraphics);
		switchBoxOn(d, IGNORE_CASE, SWITCHES.ignoreCase);
		switchBoxOn(d, REMOTE, SWITCHES.useRemote);
		selectRadioButton(d, PORT, SWITCHES.remotePort);
		selectRadioButton(d, SPEED, SWITCHES.remoteSpeed);
		switchBoxOn(d, USE_EMS, GENERAL.useEms);
		switchBoxOn(d, NMI, 1 - GENERAL.noNmi);
		enterNumber(d, SWAP_SIZE, GENERAL.shellSwapSize >> KB_IN_PARAGRAPHS);
		return 1;
	case DE_DONE:
		if (item == MISCELLANEOUS_OK) {
			if ((size = inputNumber(d, SWAP_SIZE)) < 0 || size > MOST_SWAPPED) {
				outOfRange(0, MOST_SWAPPED, 0);
				return GO_TO(SWAP_SIZE);
			}
			GENERAL.noNmi = 1 - isChecked(d, NMI);
			GENERAL.useEms = isChecked(d, USE_EMS);
			GENERAL.shellSwapSize = size << KB_IN_PARAGRAPHS;
			DISPLAY.printsGraphics = whichIsOn(d, PRINTER);
			SWITCHES.ignoreCase = isChecked(d, IGNORE_CASE);
			SWITCHES.useRemote = isChecked(d, REMOTE);
			SWITCHES.remotePort = whichIsOn(d, PORT);
			SWITCHES.remoteSpeed = whichIsOn(d, SPEED);
		}
		break;
	}
	return 0;
}
#else
static dialog miscellaneousDialog = { { 0, 0 }, { 56, 13 }, 1, 0, 0, 15, "Miscellaneous options", miscellaneousItems };
dialogItem miscellaneousItems[] = {
	{ DI_CHECK, { 2, 1 }, { 0, 0 }, GROUP, "NMI intercept       ", 'N', { 0 } },
	{ DI_CHECK, { 2, 2 }, { 0, 0 }, GROUP, "Use expanded memory ", 'U', { 0 } },
	{ DI_CHECK, { 2, 3 }, { 0, 0 }, GROUP, "Change process ID   ", 'C', { 0 } },
	{ DI_CHECK, { 2, 4 }, { 0, 0 }, GROUP, "Full trace history  ", 'F', { 0 } },
	{ DI_INPUT, { 2, 6 }, { 23, 1 }, GROUP, "DOS shell swap size (Kb)", 'D', { 0 } },
	{ DI_INPUT, { 2, 8 }, { 23, 1 }, GROUP, "Spare symbol memory (Kb)", 'S', { 0 } },
	{ DI_CHECK, { 30, 1 }, { 0, 0 }, GROUP, "Remote debugging", 'R', { 0 } },
	{ DI_TEXT, { 29, 3 }, { 23, 1 }, BOX, "Remote link port", 0, { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, GROUP, "COM1", '1', { 0 } },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "COM2", '2', { 0 } },
	{ DI_TEXT, { 29, 6 }, { 23, 4 }, BOX, "Link speed", 0, { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, GROUP, "9,600 baud", '9', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "19,200 baud", '0', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "38,400 baud", '3', { 0 } },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "115,000 baud", '5', { 0 } },
	{ DI_BUTTON, { 2, 11 }, { 0, 0 }, OK_BUTTON, okText, 'k', { 0 } },
	{ DI_BUTTON, { 14, 11 }, { 0, 0 }, CANCEL_BUTTON, cancelText, 0, { 0 } },
	{ DI_END }
};
#define NMI		0
#define USE_EMS		1
#define CHANGE_PSP	2
#define FULL_HISTORY	3
#define SWAP_SIZE	4
#define SYMBOL_MEMORY	5
#define REMOTE		6
#define PORT		8
#define PORT_COM2	9
#define SPEED		11
#define MISCELLANEOUS_OK 15

int far miscellaneousEvent(dialog *d, int item, int event)
{
	int size;

	switch (event) {
	case DE_PREPARE:
		switchBoxOn(d, NMI, 1 - GENERAL.noNmi);
		switchBoxOn(d, USE_EMS, GENERAL.useEms);
		switchBoxOn(d, CHANGE_PSP, SWITCHES.allowPspSwitch);
		switchBoxOn(d, FULL_HISTORY, recordAll);
		enterNumber(d, SWAP_SIZE, GENERAL.shellSwapSize >> KB_IN_PARAGRAPHS);
		enterNumber(d, SYMBOL_MEMORY, SWITCHES.symbolMemory);
		switchBoxOn(d, REMOTE, SWITCHES.useRemote);
		selectRadioButton(d, PORT, SWITCHES.remotePort);
		selectRadioButton(d, SPEED, SWITCHES.remoteSpeed);
		if (forWindows) {
			setItemOff(d, NMI);
			setItemOff(d, USE_EMS);
			setItemOff(d, CHANGE_PSP);
			setItemOff(d, NMI);		/* a second time: FULL_HISTORY was probably meant (inferred) */
			setItemOff(d, SWAP_SIZE);
			setItemOff(d, SYMBOL_MEMORY);
			setItemOff(d, REMOTE);
			setItemOff(d, PORT);
			setItemOff(d, PORT_COM2);
			setItemOff(d, SPEED);
			setItemOff(d, SPEED + 1);
			setItemOff(d, SPEED + 2);
			setItemOff(d, SPEED + 3);
		}
		return 1;
	case DE_DONE:
		if (item == MISCELLANEOUS_OK) {
			if ((size = inputNumber(d, SWAP_SIZE)) < 0 || size > MOST_SWAPPED) {
				outOfRange(0, MOST_SWAPPED, 0);
				return GO_TO(SWAP_SIZE);
			}
			GENERAL.noNmi = 1 - isChecked(d, NMI);
			GENERAL.useEms = isChecked(d, USE_EMS);
			SWITCHES.allowPspSwitch = isChecked(d, CHANGE_PSP);
			GENERAL.shellSwapSize = size << KB_IN_PARAGRAPHS;
			SWITCHES.symbolMemory = inputNumber(d, SYMBOL_MEMORY);
			SWITCHES.useRemote = isChecked(d, REMOTE);
			SWITCHES.remotePort = whichIsOn(d, PORT);
			SWITCHES.remoteSpeed = whichIsOn(d, SPEED);
			recordAll = isChecked(d, FULL_HISTORY);
		}
		break;
	}
	return 0;
}
#endif
#endif

int far askMiscellaneous(void)
{
	runDialogBox(&miscellaneousDialog, (dialogHandler)miscellaneousEvent, 0);
	return 0;
}
#endif
