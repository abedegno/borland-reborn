/* tprof: ovr066 ovr067 ovr068 */
/* opts: -mm -O -d -Y -Z */
/* MAINCMDS.C: the menus of the menu line and the commands in them that do not belong to one window, "About" and "Get info"
   (ovr066); the keys that work in every window (ovr067); and the statistics files, .tfs (ovr068). One source file: the literal
   "*.tfs" of ovr068 lies between the literals of ovr066's menus and of its dialogs, and the variable savedFiles between clockShown
   and keyWaiting */
#include <dir.h>
#include "P2.H"
#include "ASK.H"
#include "BREAKS.H"
#include "CONFIG.H"
#include "COMMANDS.H"
#include "CPUWIN.H"
#include "DIALOG.H"
#include "FILES.H"
#include "FILEWIN.H"
#include "GETINFO.H"
#include "HELP.H"
#include "INSPECT.H"
#include "KEYS.H"
#include "LOADPROG.H"
#include "MODWIN.H"
#include "OVERLAYS.H"
#include "REMOTE.H"
#include "SCREEN.H"
#include "SHELL.H"
#include "TEXTS.H"
#include "TOOLS.H"
#include "ACTIVITY.H"

/* numbers in the tables of MESSAGES.H */
#define NO_LOADED_PROGRAM	14	/* errors: "No program loaded" */
#define NO_OVERLAYS	17		/* "Program does not have overlays" */
#define CANNOT_CREATE	21		/* "Can't open file %s", as 23 */
#define CANNOT_WRITE	22		/* "Error writing statistics file" */
#define CANNOT_OPEN	23
#define BAD_FILE	24		/* "Invalid statistics file" */
#define CANNOT_READ	25		/* "Error reading statistics file" */
#define NO_PATH		26		/* "Path not found" */
#define RELOAD_FOR_AREAS 29		/* "Reload program so new area count takes effect?" */
#define TITLE_SAVE	10		/* headings: "Enter file name to save to" */
#define TITLE_LOAD	11
#define TITLE_DIRECTORY	12

/* the texts for the last line of the screen (ovr101) */
#define HT_MACRO_CREATE		92	/* "Create a new keystroke macro" */
#define HT_MACRO_STOP		93
#define HT_MACRO_REMOVE		94
#define HT_MACRO_DELETE_ALL	95
#define HT_SCREEN_SWAPPING	97
#define HT_SCREEN_LINES		98
#define HT_TAB_SIZE		99
#define HT_NAME_WIDTH		96
#define HT_OPTIONS_MACROS	103
#define HT_OPTIONS_DISPLAY	104
#define HT_OPTIONS_PATH		105
#define HT_RUN_ARGUMENTS	106
#define HT_OPTIONS_SAVE		107
#define HT_OPTIONS_RESTORE	108
#define HT_VIEW_MODULE		109
#define HT_VIEW_PROFILE		110	/* "Open a statistics window" */
#define HT_VIEW_CALLERS		111
#define HT_VIEW_OVERLAYS	112
#define HT_VIEW_INTERRUPTS	113
#define HT_VIEW_FILES		114
#define HT_VIEW_AREAS		115
#define HT_VIEW_ROUTINES	116
#define HT_VIEW_DISASSEMBLY	117
#define HT_USER_SCREEN		118
#define HT_RUN_COUNT		119	/* "Set program run count for cumulative statistics" */
#define HT_CLOCK_SPEED		120	/* "Set clock speed in ticks per second" */
#define HT_MOST_AREAS		121
#define HT_PROFILE_MODE		122
#define HT_COLLECT_CALLERS	123	/* "Specify whether calling information will be collected" */
#define HT_COLLECT_FILES	124
#define HT_COLLECT_INTERRUPTS	125
#define HT_COLLECT_OVERLAYS	126
#define HT_PROFILING_OPTIONS	127
#define HT_ACCUMULATION		128	/* "Toggle whether statistics are being collected" */
#define HT_DELETE_ALL		129	/* "Clear all collected profiling statistics" */
#define HT_STATISTICS_SAVE	130
#define HT_STATISTICS_RESTORE	131
#define HT_PRINT_STATISTICS	132
#define HT_PRINT_MODULE		133
#define HT_PRINT_OPTIONS	135	/* that text is of an item of its dialog; 134 would be right (bug: read) */
#define HT_RUN_RUN		139
#define HT_RUN_RESET		140
#define HT_FILE_OPEN		141
#define HT_FILE_CHANGE_DIR	142
#define HT_FILE_GET_INFO	143
#define HT_FILE_DOS_SHELL	144
#define HT_FILE_QUIT		145
#define HT_MENU_SYSTEM		146
#define HT_ABOUT		147
#define HT_WINDOW_PICK		148
#define HT_WINDOW_NEXT		149
#define HT_WINDOW_ZOOM		150
#define HT_WINDOW_NEXT_PANE	151
#define HT_WINDOW_MOVE		152
#define HT_WINDOW_ICONIZE	153
#define HT_WINDOW_CLOSE		154
#define HT_WINDOW_UNDO_CLOSE	155
#define HT_DESKTOP_RESTORE	156
#define HT_DESKTOP_REPAINT	157
#define HT_MENU_FILE		158
#define HT_MENU_VIEW		159
#define HT_MENU_RUN		160
#define HT_MENU_STATISTICS	161
#define HT_MENU_PRINT		162
#define HT_MENU_WINDOW		163
#define HT_MENU_OPTIONS		164
#define HT_OK			165
#define HT_CANCEL		166
#define HT_HELP			167
#define HT_MENU_HELP		181
#define HT_HELP_INDEX		182
#define HT_HELP_PREVIOUS	183
#define HT_HELP_ON_HELP		184
#define HT_WINDOW_GO		185
#define HT_VIEW_FILE		186

/* ---- of other packages, with the names that they have there. Where the name is a segment and an offset, it is a placeholder */
extern char profileWindowTitle[];	/* DS:19B7: "Execution Profile" */
extern char callersTitle[];		/* DS:1983: "Callers" */
extern char overlaysTitle[];		/* DS:198B: "Overlays" */
extern char areasTitle[];		/* DS:197D: "Areas" */
extern char routinesTitle[];		/* DS:196C: "Routines" */
extern char disassemblyTitle[];		/* DS:19AB: "Disassembly" */
extern char *modeTexts[];		/* DS:19F6: " Active", "Passive"; settingTexts[] follows */
extern char statisticsExtension[];	/* DS:18BA: ".tfs" */
extern char statisticsMark[];		/* DS:16FE: "Turbo Profiler statistics file\x1A" */

void far ovr069_0000(void), far ovr069_0010(void);	/* "Accumulation": switches collectingOff, and its text */
int far ovr069_006A(void);		/* "Path for source" */
int far ovr069_00B0(void);		/* "Arguments" */
int far pascal ovr071_0438(place *size);		/* the Routines window */
int far pascal ovr071_0565(window *w, address *to);	/* the routine that it shows */
int far ovr071_0774(void);		/* "Open": a program */
int far ovr071_082C(void);		/* "Program reset" */
int far ovr072_01F1(void);		/* "Module...": 1 when one was chosen */
void far writeHeading(void);		/* the Areas window gets columns of another width */
int far pascal makeAreasWindow(place *size);		/* the Areas window; 0 when there is no memory for it */
void far pascal selectArea(window *w, area far *a);	/* selects A in it */
void far useAreaLimit(int most);		/* another number of areas: they are made anew */
int far pascal findSelected(window *w, address *to);	/* the area that is selected in it */
int far pascal writeAreaRecords(int file);	/* the areas, into the file; 1 when it went well */
int far pascal readAreasAndSettings(int file);	/* and back: 0 when it went well, 1 or 2 when not */
int far pascal newProfileWindow(place *size, int number, int what);	/* the Execution Profile window, at that area */
int far openProfileWindow(place *size);
int far pascal selectedAreaAddress(window *w, address *to);	/* the area that is selected in it */
void far refreshWholeProfile(window *w);	/* its lines are made anew */
void far pascal selectTheAreaNumber(window *w, int number);	/* the same, and goes to that area */
int far pascal ovr085_0F4C(window *w, address *to);	/* the instruction that the CPU window shows */
void far doTheChanges(int all);		/* shows the Areas window anew */
void far ovr085_140C(int always);
int far pascal ovr085_1524(address *at, place *size, int how);	/* a CPU window */
void far ovr088_1550(void);		/* clears what ovr097 has counted in the symbol table (inferred) */
void far seg019_0157(void);		/* the next window begins one place further (seg019: 8F92h) */
void far assignCounters(void);		/* AREAS.C (ovr087), as the next five; P4.H has saveCallersOf() without its value */
area far * far pascal areaAtPlace(int number);
void far pascal dropArea(area far *a);
void far pascal readCountsOfArea(long *calls, long *time, long *longest, long *longestCall, int ofArea);
void far pascal setCounterOfArea(long calls, long time, long longest, long longestCall, int ofArea);
int far pascal saveCallersOf(int file, int ofArea);
void far pascal readCallersOf(int file, int ofArea);
int far pascal backToRoutine(address *at);		/* ROUTINES.C (ovr094) */

/* the commands, in the order of the menus */
int far editScreenSettings(void);
int far openResult(void), far openCallerList(void), far openOverlayStatistics(void), far viewInterrupts(void);
int far showProgramFiles(void), far viewAreaAtCursor(void), far viewRoutineWindow(void), far viewAnyFile(void);
int far toggleCallersOption(void), far toggleFileReads(void), far switchInterruptStatistics(void), far toggleOverlaysCounts(void);
char * far callerState(void), * far filesText(void), * far interruptOnState(void), * far overlaysSetting(void);
int far setProfiling(void);
void far beginIfPossibleCommand(void);
int far enterDirectoryNow(void), far viewSystemInformation(void);
void far openShell(void);
int far showAgain(void);
void far restoreUsualLayout(void);
void far restoreClosed(void);
int far chooseFromList(void);
int far saveStatistics(void), far restoreStatistics(void);

#define OPEN(m)		(menuCommand)(void far *)&(m), 0, 0
#define SETTING(f, text) (menuCommand)(f), (char * (far *)(void))(text), 0
#define PULLED(items)	{ items, 0, 0, 0, ML_PULLED, 0 }
#define INNER(items)	{ items, 0, 0, 0, 0, 0 }
/* after them come the number of the help text, whether the item opens a menu, and whether a line is drawn below it */

extern menuItem macroItems[], settingItems[], viewItems[], statisticsItems[], printItems[], runItems[], diskItems[], systemItems[];
extern menuItem windowItems[], helpItems[], barItems[];

menu macroMenu = INNER(macroItems);
menuItem macroItems[] = {
	{ "Create...       Alt =", 'C', DO(createMacro), 258, 0, 0, MI_CLOSES, HT_MACRO_CREATE },
	{ "Stop recording  Alt -", 'S', DO(stopRecordingMacro), 259, 0, 0, MI_ASKS, HT_MACRO_STOP },
	{ "Remove", 'R', DO_ASKS(deleteMacro), 260, 0, 0, MI_CLOSES, HT_MACRO_REMOVE },
	{ "Delete all", 'D', DO(deleteAllMacros), 261, 0, 0, MI_CLOSES, HT_MACRO_DELETE_ALL },
	{ 0 }
};

menu optionsMenu = PULLED(settingItems);
menuItem settingItems[] = {
	{ "Macros", 'M', OPEN_ARROW(macroMenu), 257, 1, 0, MI_CLOSES, HT_OPTIONS_MACROS },
	{ "Display options", 'D', DO_ASKS(editScreenSettings), 248, 0, 0, MI_CLOSES, HT_OPTIONS_DISPLAY },
	{ "Path for source", 'P', DO_ASKS(ovr069_006A), 231, 0, 0, MI_CLOSES, HT_OPTIONS_PATH },
	{ "Save options", 'S', DO_ASKS(askSaveConfiguration), 246, 0, 0, MI_CLOSES, HT_OPTIONS_SAVE },
	{ "Restore options", 'R', DO_ASKS(restoreConfiguration), 247, 0, 0, MI_CLOSES, HT_OPTIONS_RESTORE },
	{ 0 }
};

menu viewMenu = PULLED(viewItems);
menuItem viewItems[] = {
	{ "Module...         F3", 'M', DO(ovr072_01F1), 69, 0, 0, MI_CLOSES, HT_VIEW_MODULE },
	{ profileWindowTitle, 'E', DO(openResult), 71, 0, 0, MI_CLOSES, HT_VIEW_PROFILE },
	{ callersTitle, 'C', DO(openCallerList), 68, 0, 0, MI_CLOSES, HT_VIEW_CALLERS },
	{ overlaysTitle, 'O', DO(openOverlayStatistics), 73, 0, 0, MI_CLOSES, HT_VIEW_OVERLAYS },
	{ interruptsTitle, 'I', DO(viewInterrupts), 70, 0, 0, MI_CLOSES, HT_VIEW_INTERRUPTS },
	{ filesTitle, 'F', DO(showProgramFiles), 349, 0, 0, MI_CLOSES, HT_VIEW_FILES },
	{ areasTitle, 'A', DO(viewAreaAtCursor), 67, 0, 0, MI_CLOSES, HT_VIEW_AREAS },
	{ routinesTitle, 'R', DO(viewRoutineWindow), 300, 0, 0, MI_CLOSES, HT_VIEW_ROUTINES },
	{ disassemblyTitle, 'D', DO(showACpu), 329, 0, 0, MI_CLOSES, HT_VIEW_DISASSEMBLY },
	{ "Text file", 'T', DO_ASKS(viewAnyFile), 370, 0, 0, MI_CLOSES, HT_VIEW_FILE },
	{ 0 }
};

menu statisticsMenu = PULLED(statisticsItems);
menuItem statisticsItems[] = {
	{ "Callers              ", 'C', SETTING(toggleCallersOption, callerState), 82, 0, 0, MI_SETTING, HT_COLLECT_CALLERS },
	{ "Files                ", 'F', SETTING(toggleFileReads, filesText), 83, 0, 0, MI_SETTING, HT_COLLECT_FILES },
	{ "Interrupts           ", 'I', SETTING(switchInterruptStatistics, interruptOnState), 84, 0, 0, MI_SETTING,
		HT_COLLECT_INTERRUPTS },
	{ "Overlays             ", 'O', SETTING(toggleOverlaysCounts, overlaysSetting), 85, 0, 1, MI_SETTING, HT_COLLECT_OVERLAYS },
	{ "Profiling options", 'P', DO_ASKS(setProfiling), 264, 0, 0, MI_CLOSES, HT_PROFILING_OPTIONS },
	{ "Accumulation         ", 'A', SETTING(ovr069_0000, ovr069_0010), 86, 0, 0, MI_SETTING, HT_ACCUMULATION },
	{ deleteAllText, 'D', DO(clearAllCounters), 87, 0, 1, MI_CLOSES, HT_DELETE_ALL },
	{ "Save", 'S', DO_ASKS(saveStatistics), 89, 0, 0, MI_CLOSES, HT_STATISTICS_SAVE },
	{ "Restore", 'R', DO_ASKS(restoreStatistics), 200, 0, 0, MI_CLOSES, HT_STATISTICS_RESTORE },
	{ 0 }
};

menu printMenu = PULLED(printItems);
menuItem printItems[] = {
	{ "Statistics", 'S', DO(printWindows), 75, 0, 0, MI_CLOSES, HT_PRINT_STATISTICS },
	{ "Module", 'M', DO_ASKS(printAllModules), 76, 0, 1, MI_CLOSES, HT_PRINT_MODULE },
	{ "Options", 'O', DO_ASKS(askPrinterOptions), 77, 0, 0, MI_CLOSES, HT_PRINT_OPTIONS },
	{ 0 }
};

menu programMenu = PULLED(runItems);
menuItem runItems[] = {
	{ "Run                 F9", 'R', DO(beginIfPossibleCommand), 65, 0, 0, MI_CLOSES, HT_RUN_RUN },
	{ "Program reset  Ctrl-F2", 'P', DO(ovr071_082C), 66, 0, 0, MI_CLOSES, HT_RUN_RESET },
	{ "Arguments", 'A', DO_ASKS(ovr069_00B0), 238, 0, 0, MI_CLOSES, HT_RUN_ARGUMENTS },
	{ 0 }
};

menu diskMenu = PULLED(diskItems);
menuItem diskItems[] = {
	{ "Open", 'O', DO_ASKS(ovr071_0774), 61, 0, 0, MI_CLOSES, HT_FILE_OPEN },
	{ "Change dir", 'C', DO_ASKS(enterDirectoryNow), 240, 0, 0, MI_CLOSES, HT_FILE_CHANGE_DIR },
	{ "Get info", 'G', DO_ASKS(viewSystemInformation), 241, 0, 0, MI_CLOSES, HT_FILE_GET_INFO },
	{ "DOS shell", 'D', DO(openShell), 63, 0, 0, MI_CLOSES, HT_FILE_DOS_SHELL },
	{ "Quit     Alt-X", 'Q', DO(leave), 64, 0, 0, MI_CLOSES, HT_FILE_QUIT },
	{ 0 }
};

menu systemMenu = PULLED(systemItems);
menuItem systemItems[] = {
	{ "Repaint desktop", 'R', DO(showAgain), 99, 0, 0, MI_CLOSES, HT_DESKTOP_REPAINT },
	{ "Restore standard", 's', DO(restoreUsualLayout), 230, 0, 1, MI_CLOSES, HT_DESKTOP_RESTORE },
	{ "About", 'A', DO_ASKS(showAbout), 101, 0, 0, MI_CLOSES, HT_ABOUT },
	{ 0 }
};

/* addWindows() writes the names of the windows into the items without a text */
#define WINDOW_ITEM(command)	{ 0, 0, DO(command), 45, 0, 0, MI_CLOSES, HT_WINDOW_GO }
menu windowsMenu = PULLED(windowItems);
menuItem windowItems[] = {
	{ "Zoom                F5", 'Z', DO(fullOrNormal), 98, 0, 0, MI_CLOSES, HT_WINDOW_ZOOM },
	{ "Next                F6", 'N', DO(bringSomeToFront), 92, 0, 0, MI_CLOSES, HT_WINDOW_NEXT },
	{ "Next pane          Tab", 'x', DO(nextPane), 93, 0, 0, MI_CLOSES, HT_WINDOW_NEXT_PANE },
	{ "Size/move      Ctrl-F5", 'S', DO(moveOrResize), 94, 0, 0, MI_CLOSES, HT_WINDOW_MOVE },
	{ "Iconize/restore", 'I', DO(toggleIcon), 97, 0, 0, MI_CLOSES, HT_WINDOW_ICONIZE },
	{ "Close           Alt-F3", 'C', DO(closeCurrentWindow), 96, 0, 0, MI_CLOSES, HT_WINDOW_CLOSE },
	{ "Undo close      Alt-F6", 'U', DO(restoreClosed), 233, 0, 1, MI_CLOSES, HT_WINDOW_UNDO_CLOSE },
	{ "User screen     Alt-F5", 'r', DO(showUserScreen), 72, 0, 0, MI_CLOSES, HT_USER_SCREEN },
	WINDOW_ITEM(bringWindow1),
	WINDOW_ITEM(bringWindow2),
	WINDOW_ITEM(bringWindow3),
	WINDOW_ITEM(bringWindow4),
	WINDOW_ITEM(bringWindow5),
	WINDOW_ITEM(bringWindow6),
	WINDOW_ITEM(bringWindow7),
	WINDOW_ITEM(bringWindow8),
	WINDOW_ITEM(bringWindow9),
	{ 0, 'W', DO(chooseFromList), 95, 0, 0, MI_CLOSES, HT_WINDOW_PICK },
	{ 0 }
};

menu helpMenu = PULLED(helpItems);
menuItem helpItems[] = {
	{ "Index          Shift-F1", 'I', DO(helpIndexPage), 36, 0, 0, MI_CLOSES, HT_HELP_INDEX },
	{ "Previous topic   Alt-F1", 'P', DO(previousHelpTopic), 37, 0, 0, MI_CLOSES, HT_HELP_PREVIOUS },
	{ "Help on help", 'H', DO(helpOnHelp), 38, 0, 0, MI_CLOSES, HT_HELP_ON_HELP },
	{ 0 }
};

menu barMenu = { barItems, 0, 1, 1, ML_BAR, 0 };
menuItem barItems[] = {
	{ "\xF0", ' ', OPEN(systemMenu), 100, 1, 0, MI_CLOSES, HT_MENU_SYSTEM },
	{ "File", 'F', OPEN(diskMenu), 54, 1, 0, MI_CLOSES, HT_MENU_FILE },
	{ "View", 'V', OPEN(viewMenu), 55, 1, 0, MI_CLOSES, HT_MENU_VIEW },
	{ runText, 'R', OPEN(programMenu), 56, 1, 0, MI_CLOSES, HT_MENU_RUN },
	{ "Statistics", 'S', OPEN(statisticsMenu), 57, 1, 0, MI_CLOSES, HT_MENU_STATISTICS },
	{ "Print", 'P', OPEN(printMenu), 58, 1, 0, MI_CLOSES, HT_MENU_PRINT },
	{ "Options", 'O', OPEN(optionsMenu), 60, 1, 0, MI_CLOSES, HT_MENU_OPTIONS },
	{ "Window", 'W', OPEN(windowsMenu), 59, 1, 0, MI_CLOSES, HT_MENU_WINDOW },
	{ "Help", 'H', OPEN(helpMenu), 35, 1, 0, MI_CLOSES, HT_MENU_HELP },
	{ 0 }
};
menu *mainMenu = &barMenu;
menu *windowMenu = &windowsMenu;

hint mainKeys[] = {			/* DS:55FC points to it */
	{ "F1", "Help", K_F1 },
	{ "F2", "Area", K_F2 },
	{ "F3", "Mod", K_F3 },
	{ "F5", "Zoom", K_F5 },
	{ "F6", "Next", K_F6 },
	{ "F9", "Run", K_F9 },
	{ "F10", "Menu", K_F10 },
	{ 0 }
};
hint arrowKeys[] = {			/* ovr085 shows it while Shift is down */
	{ "Shift: \x18\x19\x1b\x1a", "Move to new pane", 0 },
	{ 0 }
};

/* ---- "About" */

char productText[] = "Turbo Profiler ";
char versionText[] = "Version 1.11";
char copyrightText[] = " Copyright (c) 1990,91";
char companyText[] = "Borland International";
char authorsText[] = "Written by Chris & Rich Williams";
/* no code refers to it: a mark by which another program can find the place in the file (inferred). What the numbers mean
   is not known */
char programMark[] = "$*$*$*\1\030\5\1TURBOPROFILER";
extern dialogItem aboutItems[];
dialog aboutDialog = { { 20, 7 }, { 58, 16 }, 0, 0, 0, 5, 0, aboutItems };
dialogItem aboutItems[] = {
	{ DI_LINE, { 0, 1 }, { 0, 0 }, DF_CENTRED | INFO_LINE, productText },
	{ DI_LINE, { 0, 3 }, { 0, 0 }, DF_CENTRED | INFO_LINE, versionText },
	{ DI_LINE, { 0, 4 }, { 0, 0 }, DF_CENTRED | INFO_LINE, copyrightText },
	{ DI_LINE, { 0, 5 }, { 0, 0 }, DF_CENTRED | INFO_LINE, companyText },
	{ DI_LINE, { 0, 6 }, { 0, 0 }, DF_CENTRED | INFO_LINE, authorsText },
	{ DI_BUTTON, { 17, 7 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, 2, 0 },
	{ DI_END }
};
#define ITEM_AUTHORS	4
#define K_ALT_I		0x117

/* Alt-I shows who wrote it */
int far useAboutEvent(register dialog *d, int item, int event, void *context, register int key)
{
	switch (event) {
	case DE_PREPARE:
		hideTheItem(d, ITEM_AUTHORS);
		break;
	case DE_KEY:
		if (key == K_ALT_I)
			refreshItem(d, ITEM_AUTHORS);
	}
	return 0;
}

void far showAbout(void)
{
	if (!boxShows)
		runDialogBox(&aboutDialog, (dialogHandler)useAboutEvent, 0);
}

/* ---- commands of the Window, File and View menus */

void far restoreClosed(void)
{
	if (!undoClose())
		shortBeep();
}

void far openShell(void)
{
	runInShell(0, 1);
}

int far chooseFromList(void)
{
	register window *w;

	if ((w = pickWindow()) != 0) {
		bringToFront(w);
		return 1;
	}
	return 0;
}

int far viewRoutineWindow(void)
{
	ovr071_0438(0);
}

/* these three begin at the area of the place that the current window shows */
int far viewAreaAtCursor(void)
{
	address at;
	area far *a;
	register int opened;
	register int found;

	found = addressOfThisWindow(frontWindow, &at);
	if ((opened = makeAreasWindow(0)) != 0 && found && (a = findArea(&at)) != 0)
		selectArea(frontWindow, a);
	return opened;
}

int far openResult(void)
{
	address at;
	area far *a;
	counter far *c;

	if (addressOfThisWindow(frontWindow, &at) && (a = findArea(&at)) != 0) {
		c = COUNTER_OF(a);
		if (c->calls || c->time) {
			newProfileWindow(0, areaNumber(a), 0);
			return;				/* match: without a value */
		}
	}
	openProfileWindow(0);
}

/* for a line in a routine, the callers are those of the routine */
int far openCallerList(void)
{
	address at;
	area far *a;

	if (addressOfThisWindow(frontWindow, &at) && (a = findArea(&at)) != 0) {
		if (a->options.returns == RETURNS_NEVER) {
			address begin;

			begin = a->at;
			if (backToRoutine(&begin))
				a = findArea(&begin);
		}
		if (a) {
			counter far *c;

			c = COUNTER_OF(a);
			if (c->callers) {
				seg019_0157();
				showTheCallersOfArea(0, areaNumber(a));
				return;			/* match: without a value */
			}
		}
	}
	openACallersWindow(0);
}

int far openOverlayStatistics(void)
{
	openOverlayWindow(0);
}

int far viewInterrupts(void)
{
	openInterruptWindow(0);
}

int far showProgramFiles(void)
{
	openFilesWindow(0);
}

/* a source file shows as its module; for another the File window is used that is there */
int far viewAnyFile(void)
{
	register char *name;
	register int module;

	if ((name = askFileToView()) != 0) {
		if ((module = moduleNamed(name)) != 0) {
			module = viewModuleNumber(module);
			dispose(name);
			return module;
		}
		if (showKind(W_FILE)) {
			viewAnotherFile(name);
			return;				/* match: without a value */
		}
		return newFileWindow(name, 0);
	}
	return 0;
}

void far restoreUsualLayout(void)
{
	eraseAllWindows();
	showNewProgram(0);
}

int far showAgain(void)
{
	programShown = 1;
	redraw = 1;
	hideMouse();
	showProgramScreen();
	showOwnScreen();
	showMouse();
	programShown = 0;
	return 0;
}

/* ---- "Change dir" */

/* 0 when it worked; the drive is the old one again otherwise */
int far changeToDirectory(register char *name)
{
	char failed = 0;
	char oldDrive = getdisk();
	char onlyDrive = 0;
	char drive;

	dropBackslash(name);
	if (strlen(name) > 1 && name[1] == ':') {
		drive = name[0];
		onlyDrive = name[2] == 0;
		drive -= drive >= 'a' && drive <= 'z' ? 'a' : 'A';
		setdisk(drive);
		if (getdisk() != drive)
			failed = 1;
	}
	if (!failed && !onlyDrive)
		failed = chdir(name);
	if (failed)
		setdisk(oldDrive);
	return failed;
}

int far enterDirectoryNow(void)
{
	char *current;
	register char *name;

	current = 0;
	currentPathName(&current);
	if ((name = askLine(&headings[TITLE_DIRECTORY], current)) != 0) {
		if (changeToDirectory(name))
			showMessage(&errors[NO_PATH]);
		dispose(name);
	}
	dispose(current);
	return 0;
}

/* ---- the keys that work in every window, and Shift with an arrow, which moves the cursor freely inside the window */
#pragma codeseg OVR067_TEXT

#define K_SHIFT_F6	0x159
#define K_SHIFT_F10	0x15D
#define K_CTRL_F2	0x15F
#define K_CTRL_F9	0x166
#define K_ALT_F2	0x169
#define K_ALT_F3	0x16A
#define K_ALT_F4	0x16B
#define K_ALT_F5	0x16C
#define K_ALT_F6	0x16D
#define K_ALT_9		0x180

/* those that let the program run. bug: no 0 ends the table, so that kindOfHotKey() goes on into the dialog behind it, up to the first
   word that is 0 (read); none of the words up to there is a hot key, so it does no harm */
static int runKeys[] = { K_F9 };

int keyWaiting;				/* the key for doHotKey(); 0: none. COMMANDS.H of Turbo Debugger calls it hotKey */

/* moves the cursor by ACROSS and DOWN until it is in another pane of the active window; not out of the window */
static void near pascal moveToPane(int across, int down)
{
	register window *w = activeWindow();
	register window *there;
	rectangle area;
	place at;
	int pane;

	getPlace(&at);
	windowsArea(&area);
	do {
		pane = w->pane;
		at.column += across;
		at.row += down;
		if (at.column < area.left || at.column > area.right || at.row < area.top || at.row > area.bottom)
			return;
		if ((there = windowAtPlace(&at)) != 0 && there != w && w != dialogWindow)
			return;
		paneAt(w, &at, 1);
	} while (w->pane == pane);
	changePane(w, w->pane);
}

/* 1 when KEY was one of those */
int far pascal moveFreely(int key)
{
	int arrow = key;	/* match: a copy, and no register; else the two registers are the other way round */

	switch (arrow) {
	case K_SHIFT_DOWN:
		moveToPane(0, 1);
		break;
	case K_SHIFT_LEFT:
		moveToPane(-1, 0);
		break;
	case K_SHIFT_RIGHT:
		moveToPane(1, 0);
		break;
	case K_SHIFT_UP:
		moveToPane(0, -1);
		break;
	default:
		return 0;
	}
	return 1;
}

static int near pascal isWindowKey(register int key)
{
	return key >= K_ALT_1 && key <= K_ALT_9;
}

/* 0: none waits; 2: one that lets the program run; 1: another */
int far kindOfHotKey(void)
{
	register int *p;

	if (keyWaiting) {
		for (p = runKeys; *p; )
			if (*p++ == keyWaiting)
				return 2;
		return 1;
	}
	return 0;
}

/* when KEY is a hot key it waits from now on, and the answer is 1 */
int far pascal takeHotKey(register int key)
{
	if (key >= K_F2 && key <= K_F6 && key != K_F4 || key == K_F9 || key >= K_ALT_F2 && key <= K_ALT_F6 && key != K_ALT_F4
	 || key == K_CTRL_F2 || key == K_CTRL_F5 || key == K_CTRL_F9 || key == K_SHIFT_F6 || isWindowKey(key) || key == K_SHIFT_F10) {
		keyWaiting = key;
		return 1;
	}
	return 0;
}

/* before (PUT 1) and after the command of KEY. The commands that stay in the window, or change it, use the cursor of
   the pane, so it goes to AT, and what it is afterwards goes back there */
static void near pascal keepCursor(int key, register place *at, char put)
{
	if (at)
		switch (key) {
		case K_F3:
		case K_F5:
		case K_F6:
		case K_ALT_F4:			/* no command has it any more */
		case K_ALT_F6:
			if (put)
				placeCursor(at);
			else
				getPlace(at);
		}
}

/* the address of what is selected in W; 0 when there is none */
int far pascal addressOfThisWindow(register window *w, register address *to)
{
	switch (w->kind) {
	case W_VARIABLES:			/* here the Routines window */
		return ovr071_0565(w, to);
	case W_CPU:
		ovr085_0F4C(w, to);
		codeToStubSegment(to);
		break;
	case W_MODULE:
		return codeAtCursor(w, to);
	case W_AREAS:
		return findSelected(w, to);
	case W_PROFILE:
		return selectedAreaAddress(w, to);
	default:
		return 0;
	}
	return 1;
}

/* the area at the place that the current window shows comes or goes. ISADDRESS: as setArea() has it */
static void near pascal toggleArea(int isAddress)
{
	register int done = 0;
	register int number;
	address at;
	area far *a;

	if (frontWindow) {
		number = -1;
		if ((frontWindow->kind == W_MODULE || frontWindow->kind == W_CPU || frontWindow->kind == W_VARIABLES)
		&& addressOfThisWindow(frontWindow, &at)) {
			a = findArea(&at);
			if ((number = setArea(&at, isAddress, SA_TOGGLE)) != -1)
				if (a) {
					dropArea(a);
					assignCounters();
					staleProfile = 1;
					redrawAreas();
					ovr085_140C(1);
				} else
					doTheChanges(number);
		}
		done = number != -1;
	}
	if (!done)
		shortBeep();
}

int far toggleAnAreaAtThisLine(void)
{
	toggleArea(1);
	return 1;
}

void far pascal doHotKey(place *at)
{
	register int key = keyWaiting;
	int done = 1;
	register window *w;

	keyWaiting = 0;
	if (key != K_F3)
		keepCursor(key, at, 1);
	if (!menusOpen)
		tellPane(PS_LEAVE);
	if (isWindowKey(key)) {
		if ((w = numberedWindow(key - K_ALT_1)) != 0 && w != frontWindow)
			bringToFront(w);
	} else
		switch (key) {
		case K_F2:
			toggleArea(1);
			break;
		case K_F3:
			done = ovr072_01F1();
			break;
		case K_F5:
			fullOrNormal();
			break;
		case K_F6:
			bringSomeToFront();
			break;
		case K_F9:
		case K_CTRL_F9:
			runProgram();
			break;
		case K_ALT_F2:
			toggleArea(0);
			break;
		case K_ALT_F3:
			closeCurrentWindow();
			break;
		case K_ALT_F5:
			showUserScreen();
			break;
		case K_ALT_F6:
			restoreClosed();
			break;
		case K_CTRL_F2:
			ovr071_082C();
			break;
		case K_SHIFT_F6:
			rotateWindows();
			break;
		case K_CTRL_F5:
			moveOrResize(1);
			break;
		}
	if (!menusOpen)
		tellPane(PS_ENTER);
	if (done)
		keepCursor(key, at, 0);
}

void far closeCurrentWindow(void)
{
	if (frontWindow) {
		leaveTiling(frontWindow);
		closeCurrent();
	} else
		shortBeep();
}

/* everything that was collected goes away; the areas stay */
void far resetTheCounters(void)
{
	register window *w;
	register int i;
	counter far *c;

	clearTotalTime();
	runsDone = 0;
	ovr088_1550();
	for (i = 0; i < areaTotal; i++) {
		c = COUNTER_OF(areaAtPlace(i));
		c->calls = 0;
		c->time = 0;
		c->longest = 0;
		c->timeBefore = 0;
		c->longestCall = 0;
		c->callers = 0;			/* forgetPaths() below takes back the memory of all of them */
	}
	if ((w = findKind(W_PROFILE)) != 0)
		if (!(w->flags & WF_ICON)) {
			refreshWholeProfile(w);
			changeOfKind(w, W_PROFILE);
		} else
			staleProfile = 1;
	if ((w = findKind(W_CALLERS)) != 0)
		refreshCallersWindow(w);
	forgetFiles();
	resetOverlays();
	clearInterruptCounts();
	forgetPaths();
}

int far clearAllCounters(void)
{
	resetTheCounters();
	forgetPaths();
	redraw = 1;
	return 0;
}

/* ---- the statistics files. They have the records of a configuration file: a number, a length and the bytes */
#pragma codeseg OVR068_TEXT

#define SF_BEGIN	0x2000
#define SF_AREAS	0x2001		/* how many there are */
#define SF_RUNS_WANTED	0x2002
#define SF_RUNS_DONE	0x2003
#define SF_TOTAL_TIME	0x2004
#define SF_AREA		0x2005		/* the number of one. What follows is its, up to SF_CALLERS or SF_CALLERS_END */
#define SF_CALLS	0x2006
#define SF_TIME		0x2007
#define SF_CALLERS	0x2008		/* readCallersOf() */
#define SF_CALLERS_END	0x200D
#define SF_END		0x200E
#define SF_LONGEST	0x200F
#define SF_LONGEST_CALL	0x2010
#define SF_MODE		0x2011
#define SF_INTERRUPTS	0x5000		/* writeInterruptCounts() */
#define SF_OVERLAYS	0x6000		/* writeOverlayLoads */
#define SF_FILES	0x8000		/* writeFiles() */
#define SF_NO_MORE	0xFFFF

#define NEW_FILE	0x8304		/* open(): O_BINARY | O_TRUNC | O_CREAT | O_RDWR */
#define OLD_FILE	0x8001		/* O_BINARY | O_RDONLY */
#define MAY_BOTH	0x180		/* S_IREAD | S_IWRITE */

list *savedFiles;			/* the names that were typed */

/* "Save": 1 when it went well */
int far saveStatistics(void)
{
	char *name;
	char *typed;
	int saved = 0;
	int i;
	int count;
	long all;
	long calls, time, longest, longestCall;
	register int file;
	register char *path;

	if (!hasProgramName()) {
		showMessage(&errors[NO_LOADED_PROGRAM]);
		return 0;
	}
	name = newNameWith(statisticsExtension);
	lowerCase(name);
	if ((typed = chooseFileName(&headings[TITLE_SAVE], name, FILE_ANY, &savedFiles)) != 0) {
		path = newZeroed(strlen(typed) + 5);
		strcpy(path, typed);
		dispose(typed);
		if (!extensionIn(path))
			addExt(path, statisticsExtension);
		if ((file = open(path, NEW_FILE, MAY_BOTH)) != -1) {
			if (putStart(file, statisticsMark)) {
				setState(STATE_WAIT);
				if ((saved = writeAreaRecords(file)) != 0) {
					writeRecordToFile(file, SF_BEGIN, 0, 0);
					count = areaTotal;
					writeRecordToFile(file, SF_AREAS, 2, &count);
					writeRecordToFile(file, SF_RUNS_WANTED, 2, &runsWanted);
					writeRecordToFile(file, SF_RUNS_DONE, 2, &runsDone);
					writeRecordToFile(file, SF_MODE, 1, &lastModeUsed);
					all = totalTime;
					writeRecordToFile(file, SF_TOTAL_TIME, 4, &all);
					for (i = 0; i < count && saved; i++) {
						writeRecordToFile(file, SF_AREA, 2, &i);
						readCountsOfArea(&calls, &time, &longest, &longestCall, i);
						writeRecordToFile(file, SF_CALLS, 4, &calls);
						writeRecordToFile(file, SF_TIME, 4, &time);
						writeRecordToFile(file, SF_LONGEST, 4, &longest);
						writeRecordToFile(file, SF_LONGEST_CALL, 4, &longestCall);
						saved = saveCallersOf(file, i);
					}
					writeRecordToFile(file, SF_END, 0, 0);
					writeInterruptCounts(file);
					writeOverlayLoads(file);
					writeFiles(file);
					writeRecordToFile(file, SF_NO_MORE, 0, 0);
					close(file);	/* bug: only here; it stays open after an error (read) */
				}
			}
			if (!saved)
				showMessage(&errors[CANNOT_WRITE]);
		} else
			showMessage(&errors[CANNOT_CREATE], path);
		dispose(path);
	}
	return saved;
}

/* "Restore": 1 when it went well */
int far restoreStatistics(void)
{
	place cursor;
	char *path;
	register int file;
	register int failed = 1;

	if ((path = chooseFileName(&headings[TITLE_LOAD], "*.tfs", FILE_EXISTS, &savedFiles)) != 0) {
		failed = 0;
		if ((file = open(path, OLD_FILE)) == -1) {
			showMessage(&errors[CANNOT_OPEN], path);
			failed = 1;
		} else {
			int what;
			int number;
			int count;
			int length;
			int done;			/* bytes of the record that were read */
			int next;
			window *w;
			int ended;
			long ticks;
			long calls, time, longest, longestCall;
			unsigned psp;

			setState(STATE_WAIT);
			getPlace(&cursor);
			clearAllCounters();
			if (!findMark(file)) {
				failed = 1;
				goto finish;
			}
			if ((failed = readAreasAndSettings(file)) != 0)
				goto finish;
			done = 0;
			placeCursor(&cursor);
			if (readHeader(file, &length) != SF_BEGIN) {
				failed = 1;
				goto finish;
			}
			if (readHeader(file, &length) != SF_AREAS) {
				failed = 1;
				goto finish;
			}
			readRecordFromFile(file, 2, &count);
			if (count != areaTotal) {
				failed = 1;
				goto finish;
			}
			ended = 0;
			longest = 0;
			longestCall = 0;
			psp = programPsp;
			do {
				switch (readHeader(file, &length)) {
				case SF_RUNS_WANTED:
					readRecordFromFile(file, done = smaller(length, 2), &runsWanted);
					break;
				case SF_RUNS_DONE:
					readRecordFromFile(file, done = smaller(length, 2), &runsDone);
					break;
				case SF_MODE:
					readRecordFromFile(file, done = smaller(length, 1), &lastModeUsed);
					break;
				case SF_TOTAL_TIME:
					readRecordFromFile(file, done = smaller(length, 4), &ticks);
					totalTime = ticks;
					break;
				case SF_AREA:
					what = readRecordFromFile(file, done = smaller(length, 2), &number);
					calls = time = 0;
					while (what != SF_CALLERS_END && what != SF_CALLERS && !failed && !ended) {
						switch (what = readHeader(file, &length)) {
						case SF_CALLS:
							readRecordFromFile(file, done = smaller(length, 4), &calls);
							break;
						case SF_TIME:
							readRecordFromFile(file, done = smaller(length, 4), &time);
							break;
						case SF_LONGEST:
							readRecordFromFile(file, done = smaller(length, 4), &longest);
							break;
						case SF_LONGEST_CALL:
							readRecordFromFile(file, done = smaller(length, 4), &longestCall);
							break;
						case SF_END:
							ended = 1;
							done = 0;
							break;
						case SF_NO_MORE:
							failed = 1;
							done = 0;
							break;
						default:
							done = 0;
						}
						if (!failed)
							if (!skipRecord(file, length - done))
								failed = 1;
							else {
								if (what == SF_CALLERS || what == SF_CALLERS_END)
									setCounterOfArea(calls, time, longest, longestCall, number);
								if (what == SF_CALLERS)
									readCallersOf(file, number);
							}
					}
					break;
				case SF_END:
				case SF_NO_MORE:
					ended = 1;
					done = 0;
					break;
				default:
					done = 0;
				}
				if (!failed && !skipRecord(file, length - done))
					failed = 1;
			} while (!failed && !ended);
			staleProfile = staleCallers = staleFiles = staleSums = staleOverlays = 1;
			countersState = CS_VALID;
			if ((w = findKind(W_PROFILE)) != 0) {
				area far *a = 0;
				address at;
				counter far *c;

				redraw = 1;
				changeOfKind(w, W_PROFILE);
				if (addressOfThisWindow(frontWindow, &at))
					a = findArea(&at);
				if (a) {
					c = COUNTER_OF(a);
					if (c->calls || c->time)
						selectTheAreaNumber(w, areaNumber(a));
					else
						refreshWholeProfile(w);
				} else
					refreshWholeProfile(w);
			}
			if ((w = findKind(W_CALLERS)) != 0)
				refreshCallersWindow(w);
			unloadProgram();
			programPsp = psp;
			programState = PS_ENDED;
			if ((next = readHeader(file, &length)) == SF_INTERRUPTS) {
				failed = readInterruptCounts(file);
				next = readHeader(file, &length);
			}
			if (next == SF_OVERLAYS) {
				failed = readTheOverlayCounts(file);
				next = readHeader(file, &length);
			}
			if (next == SF_FILES) {
				failed = readFiles(file);
				next = readHeader(file, &length);
			}
finish:
			close(file);
			if (failed == 1)
				showMessage(&errors[BAD_FILE]);
			else if (failed == 2)
				showMessage(&errors[CANNOT_READ]);
		}
		dispose(path);
	}
	if (!failed)
		return 1;
	return 0;
}
#pragma codeseg

/* ---- "Get info". The dialog's width is that of the text for the program's state */

char clockShown;			/* what formatTime() gave when the line with the time was made; or CLOCK_NEW */
#define CLOCK_NEW	(-1)

#define ITEM_PROGRAM	1
#define ITEM_STATE	3
#define ITEM_MODE	5
#define ITEM_COLLECTION	7
#define ITEM_MEMORY	9		/* five lines */
#define ITEM_EMS_TITLE	14
#define ITEM_EMS	15		/* four lines */
#define ITEM_VERSION	20
#define ITEM_TIME	21
#define ITEM_INFO_OK	22
#define LEAST_WIDTH	40
#define MOST_WIDTH	65
#define TITLES_WIDTH	12		/* what is not free for the program's name */

extern dialogItem systemLines[];
dialog systemDialog = { { 0, 2 }, { 0, 19 }, 1, 0, 0, 22, "System information", systemLines };
dialogItem systemLines[] = {
	{ DI_LINE, { 1, 0 }, { 0, 0 }, INFO_LINE, "Program:" },
	{ DI_LINE, { 10, 0 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 1 }, { 0, 0 }, INFO_LINE, "Status :" },
	{ DI_LINE, { 10, 1 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 2 }, { 0, 0 }, INFO_LINE, "Mode   :" },
	{ DI_LINE, { 10, 2 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 3 }, { 0, 0 }, INFO_LINE, "Collection:" },
	{ DI_LINE, { 13, 3 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 5 }, { 0, 0 }, INFO_LINE, "\xC4\xC4\xC4\xC4 Memory \xC4\xC4\xC4\xC4" },
	{ DI_LINE, { 1, 6 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 7 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 8 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 9 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 10 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 21, 5 }, { 0, 0 }, INFO_LINE, "\xC4\xC4\xC4\xC4\xC4\xC4\xC4 EMS \xC4\xC4\xC4\xC4\xC4\xC4" },
	{ DI_LINE, { 21, 6 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 21, 7 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 21, 8 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 21, 9 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 12 }, { 0, 0 }, INFO_LINE, "DOS version    : " },
	{ DI_LINE, { 18, 12 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 13 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_BUTTON, { 1, 15 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, 242, 0 },
	{ DI_END }
};

int far infoAnswer(register dialog *d, int item, register int event)
{
	int width;
	int n;
	memoryInfo info;
	char text[122];

	switch (event) {
	case DE_PREPARE:
		clockShown = CLOCK_NEW;
		if (linkOpen)
			readMemoryInfo(&info);
		else
			getMemoryInfo(&info);
		stateText(text);
		width = strlen(text) + 10;
		clamp(&width, LEAST_WIDTH, MOST_WIDTH);
		d->size.column = width;
		strcpy(scratch, programPath());
		shortenText(scratch, width - TITLES_WIDTH);
		setItemString(d, ITEM_PROGRAM, scratch);
		setItemString(d, ITEM_STATE, text);
		setItemString(d, ITEM_MODE, modeTexts[profileMode]);	/* bug: modeTexts has two; for MODE_COVERAGE it takes "Enabled"
									   from settingTexts[] (read) */
		setItemString(d, ITEM_COLLECTION, settingTexts[collectingOff]);
		setItemString(d, ITEM_MEMORY, "DOS      : %3dKb", info.dos);
		setItemString(d, ITEM_MEMORY + 1, "Profiler : %3dKb", info.debugger);
		setItemString(d, ITEM_MEMORY + 2, "Symbols  : %3dKb", info.symbols);
		setItemString(d, ITEM_MEMORY + 3, "Program  : %3dKb", info.program);
		setItemString(d, ITEM_MEMORY + 4, "Available: %3dKb", info.available);
		if (info.hasEms) {
			d->items[ITEM_EMS_TITLE].flags &= ~DF_ERASED;
			setItemString(d, ITEM_EMS, "DOS      : %5dKb", info.emsDos);
			setItemString(d, ITEM_EMS + 1, "Profiler : %5dKb", info.emsDebugger);
			setItemString(d, ITEM_EMS + 2, "Program  : %5dKb", info.emsProgram);
			setItemString(d, ITEM_EMS + 3, "Available: %5dKb", info.emsAvailable);
		} else
			d->items[ITEM_EMS_TITLE].flags |= DF_ERASED;
		setItemString(d, ITEM_VERSION, "%d.%2.2d", info.dosVersion & 0xFF, (unsigned)info.dosVersion >> 8);
		d->items[ITEM_INFO_OK].at.column = width / 2 - 4;
		return 1;
	case DE_DONE:
		return 0;
	case DE_IDLE:
		if ((n = formatTime(text)) == !clockShown || clockShown == CLOCK_NEW) {
			setItemString(d, ITEM_TIME, "%-30s", text);
			clockShown = clockShown == CLOCK_NEW ? n : !clockShown;
			return GO_TO(ITEM_TIME);
		}
	}
	return 0;
}

int far viewSystemInformation(void)
{
	runDialogBox(&systemDialog, (dialogHandler)infoAnswer, 0);
	return 1;
}

/* ---- "Display options" */

extern dialogItem screenItems[];
dialog screenDialog = { { 0, 0 }, { 50, 9 }, 1, 0, 0, 8, "Display options", screenItems };
dialogItem screenItems[] = {
	{ DI_TEXT, { 1, 0 }, { 21, 2 }, BOX, "Display swapping" },
#define ITEM_SWAPPING	1
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_GROUP | DF_STOP, "None", 'N', { 0 }, 250, HT_SCREEN_SWAPPING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Always", 'A', { 0 }, 250, HT_SCREEN_SWAPPING },
	{ DI_TEXT, { 1, 4 }, { 21, 1 }, BOX, "Screen lines" },
#define ITEM_LINES	4
#define ITEM_MANY_LINES	5
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, DF_GROUP | DF_STOP, "25", '2', { 0 }, 251, HT_SCREEN_LINES },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "43/50", '4', { 0 }, 251, HT_SCREEN_LINES },
#define ITEM_TABS	6
	{ DI_INPUT, { 27, 0 }, { 20, 1 }, DF_GROUP | DF_STOP, "Tab size", 'T', { 0 }, 252, HT_TAB_SIZE },
#define ITEM_NAMES	7
	{ DI_INPUT, { 27, 3 }, { 20, 1 }, DF_GROUP | DF_STOP, "Width of names", 'W', { 0 }, 249, HT_NAME_WIDTH },
#define ITEM_OK		8
	{ DI_BUTTON, { 2, 7 }, { 0, 0 }, DF_DEFAULT | DF_GROUP | DF_STOP | DF_AT_START, okText, 'k', { 0 }, 33, HT_OK },
	{ DI_BUTTON, { 11, 7 }, { 0, 0 }, DF_CANCEL | DF_GROUP | DF_STOP, cancelText, 0, { 0 }, 34, HT_CANCEL },
	{ DI_BUTTON, { 24, 7 }, { 0, 0 }, DF_HELP | DF_GROUP | DF_STOP, helpTitle, 0, { 0 }, 248, HT_HELP },
	{ DI_END }
};
#define WIDEST_TAB	32
#define HELP_TAB_SIZE	254		/* number of a help text */
#define LEAST_NAME	8
#define MOST_NAME	40

/* a windowTest which is not a test: every source text gets the new tabs */
int far setTabs(register window *w)
{
	if (w->kind == W_MODULE)
		dropTextLines(w);
	else if (w->kind == W_FILE)
		dropFileLines(w);
	return 0;
}

int far displayBoxHandler(register dialog *d, int item, int event)
{
	int size;
	int swapping;
	window *w;
	register int width;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_SWAPPING, screenSwapping != 0);
		selectRadioButton(d, ITEM_LINES, manyLines);
		enterNumber(d, ITEM_TABS, tabSize);
		enterNumber(d, ITEM_NAMES, nameWidth);
		if (canBeTall())
			refreshItem(d, ITEM_MANY_LINES);
		else
			setItemOff(d, ITEM_MANY_LINES);
		return 1;
	case DE_DONE:
		if (item == ITEM_OK) {
			swapping = whichIsOn(d, ITEM_SWAPPING);
			if ((size = inputNumber(d, ITEM_TABS)) < 1 || size > WIDEST_TAB) {
				outOfRange(1, WIDEST_TAB, HELP_TAB_SIZE);
				return GO_TO(ITEM_TABS);
			}
			if ((width = inputNumber(d, ITEM_NAMES)) < LEAST_NAME || width > MOST_NAME) {
				outOfRange(LEAST_NAME, MOST_NAME, 0);
				return GO_TO(ITEM_NAMES);
			}
			if (whichIsOn(d, ITEM_LINES)) {
				if (!isTall() && setManyLines())
					manyLines = 1;
			} else if (isTall()) {
				manyLines = 0;
				setFewLines();
			}
			tabSize = size;
			screenSwapping = swapping;
			if (nameWidth != width) {
				nameWidth = width;
				if ((w = findKind(W_CALLERS)) != 0) {
					useRectangle(w, &w->frame);
					showTitle(w);
				}
			}
			staleProfile = staleCallers = staleFiles = staleSums = staleOverlays = 1;
			writeHeading();
			changedKind(W_EVERY);
			findWindow((windowTest)setTabs, 0);
		}
	}
	return 0;
}

int far editScreenSettings(void)
{
	runDialogBox(&screenDialog, (dialogHandler)displayBoxHandler, 0);
}

/* ---- "Disassembly": a CPU window at the place that W shows */
void far showACpu(register window *w)
{
	address code;
	address at;
	register int kind;

	code = programCounter;
	kind = 1;
	if (w)
		switch (w->kind) {
		case W_MODULE:
			if (codeAtCursor(w, &at))
				code = at;
			if (sourceLanguage(w) == LANGUAGE_ASM)
				kind = 2;
			break;
		default:
			if (addressOfThisWindow(w, &at))
				code = at;
		}
	if (!adjustSegment(&code.segment))
		code = programCounter;
	ovr085_1524(&code, 0, kind);
}

/* ---- the Statistics menu: what is collected besides the times */

int far toggleCallersOption(void)
{
	if ((callersWanted = 1 - callersWanted) != 0)
		noteAllCallers();
	return 0;
}

int far toggleFileReads(void)
{
	filesWanted = 1 - filesWanted;
	return 0;
}

int far switchInterruptStatistics(void)
{
	if ((interruptsWanted = 1 - interruptsWanted) != 0)
		watchUsualInterrupts();
	return 0;
}

int far toggleOverlaysCounts(void)
{
	if (overlaysWanted == 0 && !programOverlaid)
		showMessage(&errors[NO_OVERLAYS]);
	else
		overlaysWanted = 1 - overlaysWanted;
	return 0;
}

char * far callerState(void)
{
	if (profileMode == MODE_COVERAGE)
		return noText;
	return settingTexts[1 - callersWanted];
}

char * far filesText(void)
{
	if (profileMode == MODE_COVERAGE)
		return noText;
	return settingTexts[1 - filesWanted];
}

char * far interruptOnState(void)
{
	return settingTexts[1 - interruptsWanted];
}

char * far overlaysSetting(void)
{
	return settingTexts[1 - overlaysWanted];
}

/* ---- "Profiling options" */

extern dialogItem profilingItems[];
dialog profileDialog = { { 0, 0 }, { 34, 14 }, 1, 0, 0, 4, "Profiling options", profilingItems };
dialogItem profilingItems[] = {
	{ DI_TEXT, { 1, 0 }, { 29, 1 }, BOX, "Profile mode" },
#define ITEM_ACTIVE	1
#define ITEM_PASSIVE	2
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, DF_GROUP | DF_STOP, "Active", 'A', { 0 }, 88, HT_PROFILE_MODE },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "Passive", 'P', { 0 }, 88, HT_PROFILE_MODE },
#define ITEM_RUNS	3
	{ DI_INPUT, { 2, 3 }, { 27, 1 }, DF_GROUP | DF_STOP, "Run count", 'R', { 0 }, 265, HT_RUN_COUNT },
#define ITEM_AREAS	4
	{ DI_INPUT, { 2, 6 }, { 27, 1 }, DF_GROUP | DF_STOP, "Maximum areas", 'M', { 0 }, 267, HT_MOST_AREAS },
#define ITEM_CLOCK	5
	{ DI_INPUT, { 2, 9 }, { 27, 1 }, DF_GROUP | DF_STOP, "Clock speed", 'C', { 0 }, 266, HT_CLOCK_SPEED },
#define ITEM_PROFILE_OK	6
	{ DI_BUTTON, { 2, 12 }, { 0, 0 }, DF_DEFAULT | DF_GROUP | DF_STOP | DF_AT_START, okText, 'k', { 0 }, 33, HT_OK },
	{ DI_BUTTON, { 11, 12 }, { 0, 0 }, DF_CANCEL | DF_GROUP | DF_STOP, cancelText, 0, { 0 }, 34, HT_CANCEL },
	{ DI_BUTTON, { 24, 12 }, { 0, 0 }, DF_HELP | DF_GROUP | DF_STOP, helpTitle, 0, { 0 }, 264, HT_HELP },
	{ DI_END }
};
#define MOST_RUNS	20
#define SLOWEST_CLOCK	18
#define FASTEST_CLOCK	1000

/* BEFORE is mostAreas as it was */
int far profilingHandler(register dialog *d, int item, int event, int *before)
{
	int runs;
	int speed;
	int mode;
	int changed;			/* the number of areas */
	register int most;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_ACTIVE, profileMode);
		d->first = profileMode + 1;
		enterNumber(d, ITEM_RUNS, runsWanted);
		enterNumber(d, ITEM_AREAS, mostAreas);
		enterNumber(d, ITEM_CLOCK, ticksPerSecond);
		if (profileMode != MODE_PASSIVE)
			setItemOff(d, ITEM_CLOCK);
		else
			refreshItem(d, ITEM_CLOCK);
		break;
	case DE_CHANGED:
		switch (item) {
		case ITEM_ACTIVE:
			setItemOff(d, ITEM_CLOCK);
			break;
		case ITEM_PASSIVE:
			refreshItem(d, ITEM_CLOCK);
			break;
		}
		break;
	case DE_DONE:
		if (item == ITEM_PROFILE_OK) {
			runs = inputNumber(d, ITEM_RUNS);
			changed = 0;
			if (runs < 1 || runs > MOST_RUNS) {
				outOfRange(1, MOST_RUNS, 0);
				return GO_TO(ITEM_RUNS);
			}
			speed = inputNumber(d, ITEM_CLOCK);
			if (speed < SLOWEST_CLOCK || speed > FASTEST_CLOCK) {
				outOfRange(SLOWEST_CLOCK, FASTEST_CLOCK, 0);
				return GO_TO(ITEM_CLOCK);
			}
			most = inputNumber(d, ITEM_AREAS);
			if (most < 1 || most > MOST_AREAS) {
				outOfRange(1, MOST_AREAS, 0);
				return GO_TO(ITEM_AREAS);
			}
			mode = whichIsOn(d, ITEM_ACTIVE);
			if (!changed && *before != most && profileMode != MODE_COVERAGE && most > 0
			 && (!hasProgramName() || askQuestion(&errors[RELOAD_FOR_AREAS]) == 1))
				changed = 1;
			setProfileMode(mode);
			if (changed)
				useAreaLimit(most);
			ticksPerSecond = speed;
			runsWanted = runs;
		}
	}
	return 0;
}

int far setProfiling(void)
{
	int before;

	redrawOrShow();
	before = mostAreas;
	runDialogBox(&profileDialog, (dialogHandler)profilingHandler, &before);
}

void far beginIfPossibleCommand(void)
{
	if (canRunFreely())
		runProgram();
}
