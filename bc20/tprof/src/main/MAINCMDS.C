/* tprof: ovr066 ovr067 ovr068 */
/* tprof bc30: ovr074 ovr075 ovr076 */
/* tprofw bc30: seg007_0000 */
/* opts: -mm -O -d -Y -Z */
/* MAINCMDS.C: the menus of the menu line and the commands in them that do not belong to one window, "About" and "Get info";
   the keys that work in every window; and the statistics files, .tfs. The keys and the files have an overlay each.
   Turbo Profiler for Windows has no commands for files, interrupts, overlays and the shell of DOS.
   From 3.0 on also what belongs to the libraries of a Windows program: a symbol table and a file .tfa for each */
#define IN_MAINCMDS
#include <dir.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "MAINCMDS.H"
#include "ACTIVITY.H"
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "ASK.H"
#include "CALLWIN.H"
#include "CODEWIN.H"
#include "COLLECT.H"
#ifdef BC30
#include "MENUS.H"
#include "COVERAGE.H"
#else
#include "COMMANDS.H"
#endif
#include "CONFIG.H"
#include "DIALOG.H"
#include "FILES.H"
#include "FILEWIN.H"
#include "GETINFO.H"
#include "HELP.H"
#include "HINTTEXT.H"
#include "KEYS.H"
#include "LOADPROG.H"
#include "MENUCMDS.H"
#ifdef BC30
#include "SRCWIN.H"
#include "MSGCOUNT.H"
#include "SYMBOLS.H"
#include "SYMLOAD.H"
#include "WINPROG.H"
#else
#include "MODWIN.H"
#endif
#include "OVERLAYS.H"
#include "OVERWIN.H"
#include "PRINT.H"
#include "PROFWIN.H"
#include "REMOTE.H"
#include "ROUTINES.H"
#include "ROUTWIN.H"
#include "RUNNING.H"
#include "SCREEN.H"
#include "SHELL.H"
#include "TEXTS.H"
#include "TOOLS.H"
#ifdef TDW
#include "WINSELF.H"
#endif

/* numbers in the tables of MESSAGES.H */
#define CANNOT_CREATE	21		/* "Can't open file %s", as 23 */
#define CANNOT_WRITE	22		/* "Error writing statistics file" */
#define CANNOT_OPEN	23
#define BAD_FILE	24		/* "Invalid statistics file" */
#define CANNOT_READ	25		/* "Error reading statistics file" */
#define NO_PATH		26		/* "Path not found" */
#define RELOAD_FOR_AREAS 29		/* "Reload program so new area count takes effect?" */
#define RELOAD_FOR_MODE	44		/* the same for the mode: from or to coverage */
#define NOT_IN_COVERAGE	45		/* areas cannot be set in this mode */
#define TITLE_SAVE	10		/* headings: "Enter file name to save to" */
#define TITLE_LOAD	11
#define TITLE_DIRECTORY	12
#define TITLE_TABLE	13		/* the name of a symbol table */

/* messages: what loadTheTable() may have to say */
#define BAD_TABLE	9		/* "Program has invalid symbol table" */
#define NO_MEMORY	10		/* "Not enough memory to load symbol table" */
#define WRONG_LINKER	12		/* "Program linked with wrong linker version" */
#define NO_TABLE	13		/* "Program has no symbol table" */
#define NO_FILE		30

/* the commands, in the order of the menus */
int far editScreenSettings(void);
int far viewAreaAtCursor(void), far openResult(void), far openCallerList(void), far showProgramFiles(void);
int far openOverlayStatistics(void), far viewInterrupts(void), far viewRoutineWindow(void), far viewAnyFile(void);
#ifdef BC30
int far viewCoverage(void);
int far showUserScreen(void);		/* USERSCRN.C */
#endif
int far toggleCallersOption(void), far toggleFileReads(void), far switchInterruptStatistics(void), far toggleOverlaysCounts(void);
char * far callerState(void), * far filesText(void), * far interruptOnState(void), * far overlaysSetting(void);
int far setProfiling(void);
void far beginIfPossibleCommand(void);
void far openShell(void);
int far enterDirectoryNow(void), far viewSystemInformation(void);
int far showAgain(void);
void far restoreUsualLayout(void);
void far restoreClosed(void);
int far chooseFromList(void);
int far saveStatistics(void), far restoreStatistics(void);

#define OPEN(m)		(menuCommand)(void far *)&(m), 0, 0
#define SETTING(f, text) (menuCommand)(f), (char * (far *)(void))(text), 0
#ifdef BC30
/* a command with a hot key: the menu shows the key that it has now. Four items have the number, but not MI_HOTKEY, and show the usual key
   whatever it is now */
#define DO_HOT(f, number)	(menuCommand)(f), (char * (far *)(void))(number), 0
#define MI_CLOSES_HOT	(MI_CLOSES | MI_HOTKEY)
#else
#define DO_HOT(f, number)	DO(f)
#define MI_CLOSES_HOT	MI_CLOSES
#endif
#define PULLED(items)	{ items, 0, 0, 0, ML_PULLED, 0 }
#define INNER(items)	{ items, 0, 0, 0, 0, 0 }
/* after them come the number of the help text, whether the item opens a menu, and whether a line is drawn below it */

extern menuItem MENU_FAR macroItems[], MENU_FAR settingItems[], MENU_FAR viewItems[], MENU_FAR statisticsItems[], MENU_FAR printItems[], MENU_FAR runItems[], MENU_FAR diskItems[], MENU_FAR systemItems[];
extern menuItem MENU_FAR windowItems[], MENU_FAR helpItems[], MENU_FAR barItems[];

menu MENU_FAR macroMenu = INNER(macroItems);
menuItem MENU_FAR macroItems[] = {
	{ "Create...       Alt =", 'C', DO_HOT(createMacro, HK_CREATE_MACRO), BY_VERSION(258, 265), 0, 0, MI_CLOSES, HT_MACRO_CREATE },
	{ "Stop recording  Alt -", 'S', DO_HOT(stopRecordingMacro, HK_STOP_RECORDING), BY_VERSION(259, 266), 0, 0, MI_ASKS, HT_MACRO_STOP },
	{ "Remove", 'R', DO_ASKS(deleteMacro), BY_VERSION(260, 267), 0, 0, MI_CLOSES, HT_MACRO_REMOVE },
	{ "Delete all", 'D', DO(deleteAllMacros), BY_VERSION(261, 268), 0, 0, MI_CLOSES, HT_MACRO_DELETE_ALL },
	{ 0 }
};

menu MENU_FAR optionsMenu = PULLED(settingItems);
menuItem MENU_FAR settingItems[] = {
	{ "Macros", 'M', OPEN_ARROW(macroMenu), BY_VERSION(257, 264), 1, 0, MI_CLOSES, HT_OPTIONS_MACROS },
	{ "Display options", 'D', DO_ASKS(editScreenSettings), BY_VERSION(248, 255), 0, 0, MI_CLOSES, HT_OPTIONS_DISPLAY },
	{ "Path for source", 'P', DO_ASKS(askSourcePath), BY_VERSION(231, 238), 0, 0, MI_CLOSES, HT_OPTIONS_PATH },
	{ "Save options", 'S', DO_ASKS(askSaveConfiguration), BY_VERSION(246, 253), 0, 0, MI_CLOSES, HT_OPTIONS_SAVE },
	{ "Restore options", 'R', DO_ASKS(restoreConfiguration), BY_VERSION(247, 254), 0, 0, MI_CLOSES, HT_OPTIONS_RESTORE },
	{ 0 }
};

menu MENU_FAR viewMenu = PULLED(viewItems);
menuItem MENU_FAR viewItems[] = {
	{ BY_VERSION("Module...         F3", "Module...           "), 'M', DO_HOT(BY_VERSION(showOther, askForModuleOrDll), HK_MODULE), BY_VERSION(69, 72), 0, 0, MI_CLOSES_HOT, HT_VIEW_MODULE },
	{ profileWindowTitle, 'E', DO(openResult), BY_VERSION(71, 74), 0, 0, MI_CLOSES, HT_VIEW_PROFILE },
	{ callersTitle, 'C', DO(openCallerList), BY_VERSION(68, 71), 0, 0, MI_CLOSES, HT_VIEW_CALLERS },
#ifndef TDW
	{ overlaysTitle, 'O', DO(openOverlayStatistics), BY_VERSION(73, 76), 0, 0, MI_CLOSES, HT_VIEW_OVERLAYS },
	{ interruptsTitle, 'I', DO(viewInterrupts), BY_VERSION(70, 73), 0, 0, MI_CLOSES, HT_VIEW_INTERRUPTS },
	{ filesTitle, 'F', DO(showProgramFiles), BY_VERSION(349, 355), 0, 0, MI_CLOSES, HT_VIEW_FILES },
#endif
	{ areasTitle, 'A', DO(viewAreaAtCursor), BY_VERSION(67, 70), 0, 0, MI_CLOSES, HT_VIEW_AREAS },
	{ routinesTitle, 'R', DO(viewRoutineWindow), BY_VERSION(300, 308), 0, 0, MI_CLOSES, HT_VIEW_ROUTINES },
	{ disassemblyTitle, 'D', DO(showACpu), BY_VERSION(329, 335), 0, 0, MI_CLOSES, HT_VIEW_DISASSEMBLY },
	{ "Text file", 'T', DO_ASKS(viewAnyFile), BY_VERSION(370, 377), 0, 0, MI_CLOSES, HT_VIEW_FILE },
#ifdef BC30
	{ coverageText, 'v', DO(viewCoverage), 385, 0, 0, MI_CLOSES, HT_VIEW_COVERAGE },
#endif
	{ 0 }
};

menu MENU_FAR statisticsMenu = PULLED(statisticsItems);
menuItem MENU_FAR statisticsItems[] = {
	{ "Callers              ", 'C', SETTING(toggleCallersOption, callerState), BY_VERSION(82, 85), 0, 0, MI_SETTING, HT_COLLECT_CALLERS },
#ifndef TDW
	{ "Files                ", 'F', SETTING(toggleFileReads, filesText), BY_VERSION(83, 86), 0, 0, MI_SETTING, HT_COLLECT_FILES },
	{ "Interrupts           ", 'I', SETTING(switchInterruptStatistics, interruptOnState), BY_VERSION(84, 87), 0, 0, MI_SETTING,
		HT_COLLECT_INTERRUPTS },
	{ "Overlays             ", 'O', SETTING(toggleOverlaysCounts, overlaysSetting), BY_VERSION(85, 88), 0, 1, MI_SETTING, HT_COLLECT_OVERLAYS },
#endif
	{ "Profiling options", 'P', DO_ASKS(setProfiling), BY_VERSION(264, 271), 0, 0, MI_CLOSES, HT_PROFILING_OPTIONS },
	{ "Accumulation         ", 'A', SETTING(toggleCollecting, collectingSetting), BY_VERSION(86, 89), 0, 0, MI_SETTING, HT_ACCUMULATION },
	{ deleteAllText, 'D', DO(clearAllCounters), BY_VERSION(87, 90), 0, 1, MI_CLOSES, HT_DELETE_ALL },
	{ "Save", 'S', DO_ASKS(saveStatistics), BY_VERSION(89, 92), 0, 0, MI_CLOSES, HT_STATISTICS_SAVE },
	{ "Restore", 'R', DO_ASKS(restoreStatistics), BY_VERSION(200, 207), 0, 0, MI_CLOSES, HT_STATISTICS_RESTORE },
	{ 0 }
};

menu MENU_FAR printMenu = PULLED(printItems);
menuItem MENU_FAR printItems[] = {
	{ "Statistics", 'S', DO(printWindows), BY_VERSION(75, 78), 0, 0, MI_CLOSES, HT_PRINT_STATISTICS },
	{ "Module", 'M', DO_ASKS(printAllModules), BY_VERSION(76, 79), 0, 1, MI_CLOSES, HT_PRINT_MODULE },
	{ "Options", 'O', DO_ASKS(askPrinterOptions), BY_VERSION(77, 80), 0, 0, MI_CLOSES, HT_PRINT_OPTIONS },	/* bug (seen by running): this
							   text is that of an item of the dialog; HT_PRINT_TO would be right */
	{ 0 }
};

menu MENU_FAR programMenu = PULLED(runItems);
menuItem MENU_FAR runItems[] = {
	{ "Run                 F9", 'R', DO_HOT(beginIfPossibleCommand, HK_RUN), BY_VERSION(65, 68), 0, 0, MI_CLOSES, HT_RUN_RUN },
	{ BY_VERSION("Program reset  Ctrl-F2", "Program reset"), 'P', DO_HOT(restartProgramNow, HK_RESET), BY_VERSION(66, 69), 0, 0, MI_CLOSES_HOT, HT_RUN_RESET },
	{ "Arguments", 'A', DO_ASKS(askArguments), BY_VERSION(238, 245), 0, 0, MI_CLOSES, HT_RUN_ARGUMENTS },
	{ 0 }
};

menu MENU_FAR diskMenu = PULLED(diskItems);
menuItem MENU_FAR diskItems[] = {
	{ "Open", 'O', DO_ASKS(askProgram), BY_VERSION(61, 64), 0, 0, MI_CLOSES, HT_FILE_OPEN },
	{ "Change dir", 'C', DO_ASKS(enterDirectoryNow), BY_VERSION(240, 247), 0, 0, MI_CLOSES, HT_FILE_CHANGE_DIR },
	{ "Get info", 'G', DO_ASKS(viewSystemInformation), BY_VERSION(241, 248), 0, 0, MI_CLOSES, HT_FILE_GET_INFO },
#ifndef TDW
	{ "DOS shell", 'D', DO(openShell), BY_VERSION(63, 66), 0, 0, MI_CLOSES, HT_FILE_DOS_SHELL },
#endif
	{ BY_VERSION("Quit     Alt-X", "Quit          "), 'Q', DO_HOT(leave, HK_LEAVE), BY_VERSION(64, 67), 0, 0, MI_CLOSES, HT_FILE_QUIT },
	{ 0 }
};

menu MENU_FAR systemMenu = PULLED(systemItems);
menuItem MENU_FAR systemItems[] = {
	{ "Repaint desktop", 'R', DO(showAgain), BY_VERSION(99, 102), 0, 0, MI_CLOSES, HT_DESKTOP_REPAINT },
	{ "Restore standard", 's', DO(restoreUsualLayout), BY_VERSION(230, 237), 0, 1, MI_CLOSES, HT_DESKTOP_RESTORE },
	{ "About", 'A', DO_ASKS(showAbout), BY_VERSION(101, 104), 0, 0, MI_CLOSES, HT_ABOUT },
	{ 0 }
};

/* addWindows() writes the names of the windows into the items without a text */
#define WINDOW_ITEM(command)	{ 0, 0, DO(command), 45, 0, 0, MI_CLOSES, HT_WINDOW_GO }
menu MENU_FAR windowsMenu = PULLED(windowItems);
menuItem MENU_FAR windowItems[] = {
	{ BY_VERSION("Zoom                F5", "Zoom"), 'Z', DO_HOT(fullOrNormal, HK_ZOOM), BY_VERSION(98, 101), 0, 0, MI_CLOSES_HOT, HT_WINDOW_ZOOM },
	{ BY_VERSION("Next                F6", "Next"), 'N', DO_HOT(bringSomeToFront, HK_NEXT_WINDOW), BY_VERSION(92, 95), 0, 0, MI_CLOSES_HOT, HT_WINDOW_NEXT },
	{ "Next pane          Tab", 'x', DO(nextPane), BY_VERSION(93, 96), 0, 0, MI_CLOSES, HT_WINDOW_NEXT_PANE },
	{ BY_VERSION("Size/move      Ctrl-F5", "Size/move"), 'S', DO_HOT(moveOrResize, HK_MOVE_RESIZE), BY_VERSION(94, 97), 0, 0, MI_CLOSES_HOT, HT_WINDOW_MOVE },
	{ "Iconize/restore", 'I', DO(toggleIcon), BY_VERSION(97, 100), 0, 0, MI_CLOSES, HT_WINDOW_ICONIZE },
	{ BY_VERSION("Close           Alt-F3", "Close"), 'C', DO_HOT(closeCurrentWindow, HK_CLOSE), BY_VERSION(96, 99), 0, 0, MI_CLOSES_HOT, HT_WINDOW_CLOSE },
	{ BY_VERSION("Undo close      Alt-F6", "Undo close"), 'U', DO_HOT(restoreClosed, HK_UNDO_CLOSE), BY_VERSION(233, 240), 0, 1, MI_CLOSES_HOT, HT_WINDOW_UNDO_CLOSE },
	{ BY_VERSION("User screen     Alt-F5", "User screen"), 'r', DO_HOT(showUserScreen, HK_USER_SCREEN), BY_VERSION(72, 75), 0, 0, MI_CLOSES_HOT, HT_USER_SCREEN },
	WINDOW_ITEM(bringWindow1),
	WINDOW_ITEM(bringWindow2),
	WINDOW_ITEM(bringWindow3),
	WINDOW_ITEM(bringWindow4),
	WINDOW_ITEM(bringWindow5),
	WINDOW_ITEM(bringWindow6),
	WINDOW_ITEM(bringWindow7),
	WINDOW_ITEM(bringWindow8),
	WINDOW_ITEM(bringWindow9),
	{ 0, 'W', DO(chooseFromList), BY_VERSION(95, 98), 0, 0, MI_CLOSES, HT_WINDOW_PICK },
	{ 0 }
};

menu MENU_FAR helpMenu = PULLED(helpItems);
menuItem MENU_FAR helpItems[] = {
	{ BY_VERSION("Index          Shift-F1", "Index"), 'I', DO_HOT(helpIndexPage, HK_HELP_INDEX), 36, 0, 0, MI_CLOSES_HOT, HT_HELP_INDEX },
	{ BY_VERSION("Previous topic   Alt-F1", "Previous topic         "), 'P', DO_HOT(previousHelpTopic, HK_LAST_HELP), 37, 0, 0, MI_CLOSES_HOT, HT_HELP_PREVIOUS },
	{ "Help on help", 'H', DO(helpOnHelp), 38, 0, 0, MI_CLOSES, HT_HELP_ON_HELP },
	{ 0 }
};

menu MENU_FAR barMenu = { barItems, 0, 1, 1, ML_BAR, 0 };
menuItem MENU_FAR barItems[] = {
	{ "\xF0", ' ', OPEN(systemMenu), BY_VERSION(100, 103), 1, 0, MI_CLOSES, HT_MENU_SYSTEM },
	{ "File", 'F', OPEN(diskMenu), BY_VERSION(54, 57), 1, 0, MI_CLOSES, HT_MENU_FILE },
	{ "View", 'V', OPEN(viewMenu), BY_VERSION(55, 58), 1, 0, MI_CLOSES, HT_MENU_VIEW },
	{ runText, 'R', OPEN(programMenu), BY_VERSION(56, 59), 1, 0, MI_CLOSES, HT_MENU_RUN },
	{ "Statistics", 'S', OPEN(statisticsMenu), BY_VERSION(57, 60), 1, 0, MI_CLOSES, HT_MENU_STATISTICS },
	{ "Print", 'P', OPEN(printMenu), BY_VERSION(58, 61), 1, 0, MI_CLOSES, HT_MENU_PRINT },
	{ "Options", 'O', OPEN(optionsMenu), BY_VERSION(60, 63), 1, 0, MI_CLOSES, HT_MENU_OPTIONS },
	{ "Window", 'W', OPEN(windowsMenu), BY_VERSION(59, 62), 1, 0, MI_CLOSES, HT_MENU_WINDOW },
	{ "Help", 'H', OPEN(helpMenu), 35, 1, 0, MI_CLOSES, HT_MENU_HELP },
	{ 0 }
};
menu MENU_FAR *menuBar = &barMenu;
menu MENU_FAR *windowMenu = &windowsMenu;

hint mainKeys[] = {
	{ "F1", "Help", K_F1 },
	{ "F2", "Area", K_F2 },
	{ "F3", "Mod", K_F3 },
	{ "F5", "Zoom", K_F5 },
	{ "F6", "Next", K_F6 },
	{ "F9", "Run", K_F9 },
	{ "F10", "Menu", K_F10 },
	{ 0 }
};
hint arrowKeys[] = {			/* shown while Shift is down */
	{ "Shift: \x18\x19\x1b\x1a", "Move to new pane", 0 },
	{ 0 }
};

/* ---- "About" */

#ifdef TDW
char productText[] = "Turbo Profiler for Windows";
#else
char productText[] = "Turbo Profiler ";
#endif
char versionText[] = BY_VERSION("Version 1.11", "Version 2.0");
char copyrightText[] = " Copyright (c) 1990,91";
char companyText[] = "Borland International";
char authorsText[] = "Written by Chris & Rich Williams";
/* no code refers to it: perhaps a mark by which another program finds the place in the file. What the numbers mean is not
   known */
#ifdef BC30
#ifdef TDW
char programMark[] = "$*$*$*\1\101\0\2TURBOPROFILER";
#else
char programMark[] = "$*$*$*\1\074\0\2TURBOPROFILER";
#endif
#else
char programMark[] = "$*$*$*\1\030\5\1TURBOPROFILER";
#endif
#define ITEM_AUTHORS	4
#define ITEM_ABOUT_OK	5
extern dialogItem aboutItems[];
dialog aboutDialog = { { 20, 7 }, { 58, 16 }, 0, 0, 0, ITEM_ABOUT_OK, 0, aboutItems };
dialogItem aboutItems[] = {
	{ DI_LINE, { 0, 1 }, { 0, 0 }, DF_CENTRED | INFO_LINE, productText },
	{ DI_LINE, { 0, 3 }, { 0, 0 }, DF_CENTRED | INFO_LINE, versionText },
	{ DI_LINE, { 0, 4 }, { 0, 0 }, DF_CENTRED | INFO_LINE, copyrightText },
	{ DI_LINE, { 0, 5 }, { 0, 0 }, DF_CENTRED | INFO_LINE, companyText },
	{ DI_LINE, { 0, 6 }, { 0, 0 }, DF_CENTRED | INFO_LINE, authorsText },
	{ DI_BUTTON, { 17, 7 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, 2, 0 },
	{ DI_END }
};

/* Alt-I shows who wrote it */
int far useAboutEvent(dialog *d, int item, int event, void *context, int key)
{
	switch (event) {
	case DE_PREPARE:
		hideTheItem(d, ITEM_AUTHORS);
		break;
	case DE_KEY:
		if (key == K_ALT_I)
			refreshItem(d, ITEM_AUTHORS);
#ifdef BC30
		break;
#endif
	}
	return 0;
}

void far showAbout(void)
{
	if (!boxShows)
		runDialogBox(&aboutDialog, (dialogHandler)useAboutEvent, 0);
}

/* ---- the keys that work in every window, and Shift with an arrow, which moves the cursor freely inside the window */
#ifndef TDW
#pragma codeseg HOTKEYS_TEXT
#endif

#define K_SHIFT_F10	0x15D

#ifdef BC30
static int runKeys[] = { HK_RUN, 0 };	/* those that let the program run */
#else
/* those that let the program run. bug (read, not run): no 0 ends the table, so that kindOfHotKey() goes on into the dialog
   behind it, up to the first word that is 0; none of the words up to there is a hot key, so it does no harm */
static int runKeys[] = { K_F9 };

int keyWaiting;				/* the key for doHotKey(); 0: none. COMMANDS.H of Turbo Debugger calls it hotKey */
#endif

/* moves the cursor by ACROSS and DOWN until it is in another pane of the active window; not out of the window */
static void near pascal moveToPane(int across, int down)
{
	register window *w = activeWindow();	/* match: register */
	register window *there;	/* match: register */
	rectangle area;
	place at;
	int pane;

	getPlace(&at);
	windowsArea(&area);
#ifdef BC30
	for (;;) {
		pane = w->pane;
		at.column += across;
		at.row += down;
		if (at.column < area.left || at.column > area.right || at.row < area.top || at.row > area.bottom)
			return;
		there = windowAtPlace(&at);
		if (there && there != w && w != dialogWindow)
			return;
		paneAt(w, &at, 1);
		if (w->pane != pane) {
			changePane(w, w->pane);
			break;
		}
	}
#else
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
#endif
}

/* 1 when KEY was one of those */
int far pascal moveFreely(int key)
{
#ifndef BC30
	int arrow = key;	/* match: a copy, and no register; else the two registers are the other way round */

#define key arrow
#endif
	switch (key) {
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

#ifdef BC30
#define waitingCommand hotKey		/* HK_, or 0 (KEYS.H) */
#else
#undef key
#define waitingCommand keyWaiting
#endif

/* nothing calls it from 3.0 on */
static int near pascal isWindowKey(int key)
{
	return key >= K_ALT_1 && key <= K_ALT_9;
}

/* 0: none waits; 2: one that lets the program run; 1: another */
int far kindOfHotKey(void)
{
	int *p;

	if (waitingCommand) {
		for (p = runKeys; *p; )
			if (*p++ == waitingCommand)
				return 2;
		return 1;
	}
	return 0;
}

#ifndef BC30
/* when KEY is a hot key it waits from now on, and the answer is 1 */
int far pascal takeHotKey(int key)
{
	if (key >= K_F2 && key <= K_F6 && key != K_F4 || key == K_F9 || key >= K_ALT_F2 && key <= K_ALT_F6 && key != K_ALT_F4
	 || key == K_CTRL_F2 || key == K_CTRL_F5 || key == K_CTRL_F9 || key == K_SHIFT_F6 || isWindowKey(key) || key == K_SHIFT_F10) {
		keyWaiting = key;
		return 1;
	}
	return 0;
}
#endif

/* before (PUT 1) and after the command of KEY. The commands that stay in the window, or change it, use the cursor of
   the pane, so it goes to AT, and what it is afterwards goes back there */
static void near pascal keepCursor(int key, place *at, char put)
{
	if (at)
		switch (key) {
#ifdef BC30
		case HK_MODULE:
		case HK_ZOOM:
		case HK_NEXT_WINDOW:
		case HK_NEXT_PANE:
		case HK_CLOSE:
		case HK_UNDO_CLOSE:
#else
		case K_F3:
		case K_F5:
		case K_F6:
		case K_ALT_F4:			/* no command has it any more */
		case K_ALT_F6:
#endif
			if (put)
				placeCursor(at);
			else
				getPlace(at);
			break;
		}
}

/* the address of what is selected in W; 0 when there is none */
int far pascal addressOfThisWindow(window *w, address *to)
{
	switch (w->kind) {
	case W_VARIABLES:			/* here the Routines window */
		return selectedRoutineAddress(w, to);
	case W_CPU:
		instructionAddress(w, to);
		codeToStubSegment(to);
		break;
	case W_MODULE:
		return codeAtCursor(w, to);
	case W_AREAS:
		return findSelected(w, to);
	case W_PROFILE:
		return selectedAreaAddress(w, to);
#ifdef BC30
	case W_COVERAGE:
		return selectedBlockAddress(w, to);
#endif
	default:
		return 0;
	}
	return 1;
}

/* the area at the place that the current window shows comes or goes. ISADDRESS: as setArea() has it */
static void near pascal toggleArea(int isAddress)
{
	int done = 0;
	int number;
	address at;
	area far *a;

#ifdef BC30
	if (!areasInThisMode())
		return;
#endif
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
					followProgram(1);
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
	int key = waitingCommand;
	int done = 1;
	window *w;

	waitingCommand = 0;
	if (key != BY_VERSION(K_F3, HK_MODULE))
		keepCursor(key, at, 1);
	if (!menusOpen)
		tellPane(PS_LEAVE);
#ifdef BC30
	switch (key) {
	case HK_WINDOW0:				/* 0 is no window's number */
	case HK_WINDOW0 + 1:
	case HK_WINDOW0 + 2:
	case HK_WINDOW0 + 3:
	case HK_WINDOW0 + 4:
	case HK_WINDOW0 + 5:
	case HK_WINDOW0 + 6:
	case HK_WINDOW0 + 7:
	case HK_WINDOW0 + 8:
	case HK_WINDOW0 + 9:
		w = numberedWindow(key - (HK_WINDOW0 + 1));
		if (w && w != frontWindow)
			bringToFront(w);
		break;
	case HK_AREA:
		toggleArea(1);
		break;
	case HK_MODULE:
		done = askForModuleOrDll();
		break;
	case HK_ZOOM:
		fullOrNormal();
		break;
	case HK_NEXT_WINDOW:
		bringSomeToFront();
		break;
	case HK_RUN:
		runProgram();
		break;
	case HK_AREA_OPTIONS:
		toggleArea(0);
		break;
	case HK_CLOSE:
		closeCurrentWindow();
		break;
	case HK_USER_SCREEN:
		showUserScreen();
		break;
	case HK_UNDO_CLOSE:
		restoreClosed();
		break;
	case HK_RESET:
		restartProgramNow();
		break;
	case HK_NEXT_PANE:
		rotateWindows();
		break;
	case HK_MOVE_RESIZE:
		moveOrResize(1);
	}
#else
	if (isWindowKey(key)) {
		if ((w = numberedWindow(key - K_ALT_1)) != 0 && w != frontWindow)
			bringToFront(w);
	} else
		switch (key) {
		case K_F2:
			toggleArea(1);
			break;
		case K_F3:
			done = showOther();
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
			restartProgramNow();
			break;
		case K_SHIFT_F6:
			rotateWindows();
			break;
		case K_CTRL_F5:
			moveOrResize(1);
			break;
		}
#endif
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
#ifndef TDW
#pragma codeseg
#endif

/* ---- commands of the Window, File and View menus */

void far restoreClosed(void)
{
	if (!undoClose())
		shortBeep();
}

/* no item of Turbo Profiler for Windows calls it */
void far openShell(void)
{
	runInShell(0, 1);
}

int far chooseFromList(void)
{
	window *w;

	if ((w = pickWindow()) != 0) {
		bringToFront(w);
		return 1;
	}
	return 0;
}

#ifdef BC30
/* with the routines of the module that the current window shows, when the program has not come to one.
   bug (read, not run): whether that window has an address is not looked at; without one AT is whatever was on the stack */
int far viewRoutineWindow(void)
{
	address at;
	int module;

	addressOfThisWindow(frontWindow, &at);
	openRoutineWindow(0);
	if (programPlace.module == 0 && findKind(W_VARIABLES) && (module = moduleNumberOfCode(&at)) != 0)
		listRoutinesOfModule(frontWindow, module);
	return 1;
}
#else
int far viewRoutineWindow(void)
{
	openRoutineWindow(0);
}
#endif

/* these three begin at the area of the place that the current window shows */
int far viewAreaAtCursor(void)
{
	address at;
#ifndef BC30
	area far *a;
#endif
	int opened;
	int found;
#ifdef BC30				/* match: its place on the stack */
	area far *a;
#endif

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
				advanceCursorPlace();
				showTheCallersOfArea(0, areaNumber(a));
				return;			/* match: without a value */
			}
		}
	}
	openACallersWindow(0);
}

#ifndef TDW
int far openOverlayStatistics(void)
{
#ifdef BC30
	if (!hasProgramName()) {
		showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
#endif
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
#endif

/* a source file shows as its module; for another the File window is used that is there */
int far viewAnyFile(void)
{
	char *name;
	int module;

#ifdef BC30
	name = askFileToView();
	if (name) {
		module = moduleNamed(name);
		if (module) {
#else
	if ((name = askFileToView()) != 0) {
		if ((module = moduleNamed(name)) != 0) {
#endif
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

#ifdef BC30
int far viewCoverage(void)
{
	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (hasBlocks())
		return newCoverageWindow(0, 0);
	return 0;
}
#endif

/* ---- the statistics files. A file .tfs begins with statisticsMark as a file .tfa with areasFileText, and has all
   that such a file has (AREAWIN.C). Then come these, records as in a configuration file: a number, a length and the bytes */
#ifndef TDW
#pragma codeseg STATFILE_TEXT
#endif

#define SF_BEGIN	0x2000
#define SF_AREAS	0x2001		/* how many there are */
#define SF_RUNS_WANTED	0x2002
#define SF_RUNS_DONE	0x2003
#define SF_TOTAL_TIME	0x2004
#define SF_AREA		0x2005		/* the number of one. What follows is its, up to AR_CALLERS or AR_NO_CALLERS (AREAS.H) */
#define SF_CALLS	0x2006
#define SF_TIME		0x2007
#define SF_END		0x200E
#define SF_LONGEST	0x200F
#define SF_LONGEST_CALL	0x2010
#define SF_MODE		0x2011
/* then come COUNTS_BEGIN, LOADS_BEGIN and FILES_BEGIN with what INTCOUNT.C, OVERWIN.C and FILESWIN.C write, and last */
#define SF_NO_MORE	0xFFFF

list *savedFiles;			/* the names that were typed */
#ifdef BC30
static list *symbolFiles;		/* the same for the symbol tables */
static char windowsClock;		/* clockShown for the program of Windows on the other machine */
#endif

/* "Save": 1 when it went well */
int far saveStatistics(void)
{
	char *name;
	char *typed;
#ifdef BC30				/* match: its place on the stack */
	char *path;
#endif
	int saved = 0;
	int i;
	int count;
	long all;
	long calls, time, longest, longestCall;
	int file;
#ifndef BC30
	char *path;
#endif

	if (!hasProgramName()) {
		showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
	name = newNameWith(statisticsExtension);
	lowerCase(name);
#ifdef BC30
	if (inBatch)
		typed = name;
	else
		typed = chooseFileName(&headings[TITLE_SAVE], name, FILE_ANY, &savedFiles);
	if (typed) {
#else
	if ((typed = chooseFileName(&headings[TITLE_SAVE], name, FILE_ANY, &savedFiles)) != 0) {
#endif
		path = newZeroed(strlen(typed) + 5);
		strcpy(path, typed);
		dispose(typed);
		if (!extensionIn(path))
			addExt(path, statisticsExtension);
		if ((file = open(path, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE)) != -1) {
			if (putStart(file, statisticsMark)) {
				setState(STATE_WAIT);
				if ((saved = writeAreaRecords(file)) != 0) {
					writeRecordToFile(file, SF_BEGIN, 0, 0);
					count = areaTotal;
					writeRecordToFile(file, SF_AREAS, sizeof(int), &count);
					writeRecordToFile(file, SF_RUNS_WANTED, sizeof(int), &runsWanted);
					writeRecordToFile(file, SF_RUNS_DONE, sizeof(int), &finishedRunTotal);
#ifdef BC30
					if (profileMode == MODE_COVERAGE)
						saved = saveBlockCounts(file);
					else
#endif
					{
						writeRecordToFile(file, SF_MODE, sizeof(char), &lastModeUsed);
						all = totalTime;
						writeRecordToFile(file, SF_TOTAL_TIME, sizeof(long), &all);
						for (i = 0; i < count && saved; i++) {
							writeRecordToFile(file, SF_AREA, sizeof(int), &i);
							readCountsOfArea(&calls, &time, &longest, &longestCall, i);
							writeRecordToFile(file, SF_CALLS, sizeof(long), &calls);
							writeRecordToFile(file, SF_TIME, sizeof(long), &time);
							writeRecordToFile(file, SF_LONGEST, sizeof(long), &longest);
							writeRecordToFile(file, SF_LONGEST_CALL, sizeof(long), &longestCall);
							saved = saveCallersOf(file, i);
						}
#ifdef BC30
						saved = saveMessageCounts(file);	/* bug (read, not run): an error of the callers is forgotten here */
#endif
					}
					writeRecordToFile(file, SF_END, 0, 0);
#ifndef TDW
					writeInterruptCounts(file);
					writeOverlayLoads(file);
					writeFiles(file);
#endif
					writeRecordToFile(file, SF_NO_MORE, 0, 0);
					close(file);	/* bug (read, not run): only here; it stays open after an error */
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
	int file;
	int failed = 1;

#ifdef BC30
	if (inBatch) {
		path = newNameWith(statisticsExtension);
		lowerCase(path);
	} else
		path = chooseFileName(&headings[TITLE_LOAD], "*.tfs", FILE_EXISTS, &savedFiles);
	if (path) {
#else
	if ((path = chooseFileName(&headings[TITLE_LOAD], "*.tfs", FILE_EXISTS, &savedFiles)) != 0) {
#endif
		failed = 0;
		if ((file = open(path, O_RDONLY | O_BINARY)) == -1) {
#ifdef BC30
			if (!inBatch)
#endif
				showMessage(&errors[CANNOT_OPEN], path);
			failed = 1;
		} else {
			int what;
			int number;
			int count;
			int length;
			int done;			/* bytes of the record that were read */
#ifdef BC30
#define next what
#else
			int next;
#endif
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
#ifdef BC30
			if ((failed = readAreasAndSettings(file, 0)) != 0)
#else
			if ((failed = readAreasAndSettings(file)) != 0)
#endif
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
			readRecordFromFile(file, sizeof(int), &count);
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
#ifdef BC30
				case AR_BLOCK_COUNTS:
					readBlockCounts(file);
					break;
#endif
				case SF_RUNS_WANTED:
					readRecordFromFile(file, done = smaller(length, sizeof(int)), &runsWanted);
					break;
				case SF_RUNS_DONE:
					readRecordFromFile(file, done = smaller(length, sizeof(int)), &finishedRunTotal);
					break;
				case SF_MODE:
					readRecordFromFile(file, done = smaller(length, sizeof(char)), &lastModeUsed);
					break;
				case SF_TOTAL_TIME:
					readRecordFromFile(file, done = smaller(length, sizeof(long)), &ticks);
					totalTime = ticks;
					break;
				case SF_AREA:
					what = readRecordFromFile(file, done = smaller(length, sizeof(int)), &number);
					calls = time = 0;
					while (what != AR_NO_CALLERS && what != AR_CALLERS && !failed && !ended) {
						switch (what = readHeader(file, &length)) {
						case SF_CALLS:
							readRecordFromFile(file, done = smaller(length, sizeof(long)), &calls);
							break;
						case SF_TIME:
							readRecordFromFile(file, done = smaller(length, sizeof(long)), &time);
							break;
						case SF_LONGEST:
							readRecordFromFile(file, done = smaller(length, sizeof(long)), &longest);
							break;
						case SF_LONGEST_CALL:
							readRecordFromFile(file, done = smaller(length, sizeof(long)), &longestCall);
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
								if (what == AR_CALLERS || what == AR_NO_CALLERS)
									setCounterOfArea(calls, time, longest, longestCall, number);
								if (what == AR_CALLERS)
									readCallersOf(file, number);
							}
					}
					break;
				case SF_END:
				case SF_NO_MORE:
					ended = 1;
					done = 0;
					break;
#ifdef BC30
				case AR_MESSAGE_COUNTS:
					failed = readMessageCounts(file);
					break;
#endif
				default:
					done = 0;
				}
				if (!failed && !skipRecord(file, length - done))
					failed = 1;
#ifdef BC30
				if (failed || ended)
					break;
			} while (1);
#else
			} while (!failed && !ended);
#endif
#ifdef TDW
			staleProfile = staleCallers = 1;
#else
			staleProfile = staleCallers = staleFiles = staleSums = staleOverlays = 1;
#endif
			validCounters = COUNTERS_MATCHED;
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
#ifndef TDW
			if ((next = readHeader(file, &length)) == COUNTS_BEGIN) {
				failed = readInterruptCounts(file);
				next = readHeader(file, &length);
			}
			if (next == LOADS_BEGIN) {
				failed = readTheOverlayCounts(file);
				next = readHeader(file, &length);
			}
			if (next == FILES_BEGIN) {
				failed = readFiles(file);
				next = readHeader(file, &length);
			}
#endif
finish:
			close(file);
#ifdef BC30
			if (!inBatch) {
				redrawOrShow();
				if (failed == 1)
					showMessage(&errors[BAD_FILE]);
				else if (failed == 2)
					showMessage(&errors[CANNOT_READ]);
			}
#else
			if (failed == 1)
				showMessage(&errors[BAD_FILE]);
			else if (failed == 2)
				showMessage(&errors[CANNOT_READ]);
#endif
		}
		dispose(path);
	}
	if (!failed)
		return 1;
	return 0;
}

#ifndef TDW
#pragma codeseg HOTKEYS_TEXT
#endif
/* everything that was collected goes away; the areas stay */
void far resetTheCounters(void)
{
	window *w;
	int i;
#ifndef BC30
	counter far *c;
#endif

	clearTotalTime();
	finishedRunTotal = 0;
	resetAllTicksOfModules();
#ifdef BC30
	emptyTheProfile();
	if (profileMode == MODE_COVERAGE) {
		clearBlockCounts();
		staleCoverage = 1;
		changedKind(W_COVERAGE);
		redrawAreas();
	} else {
#endif
	for (i = 0; i < areaTotal; i++) {
#ifdef BC30
		counter far *c;

#endif
		c = COUNTER_OF(areaAtPlace(i));
		c->calls = 0;
		c->time = 0;
		c->longest = 0;
		c->timeBefore = 0;
		c->longestCall = 0;
		c->callers = 0;			/* forgetPaths() below takes back the memory of all of them */
	}
#ifdef BC30
	{
		int n;

		firstMessage();
		while ((n = nextMessage()) != 0) {
			counter far *c;

			c = &runCounters[n];
			c->calls = 0;
			c->time = 0;
			c->longest = 0;
			c->longestCall = 0;
		}
	}
#endif
	if ((w = findKind(W_PROFILE)) != 0)
		if (!(w->flags & WF_ICON)) {
			refreshWholeProfile(w);
			changeOfKind(w, W_PROFILE);
		} else
			staleProfile = 1;
	if ((w = findKind(W_CALLERS)) != 0)
		refreshCallersWindow(w);
#ifndef TDW
	forgetFiles();
#endif
#ifdef BC30
	}
#endif
#ifndef TDW
	resetOverlays();
	clearInterruptCounts();
#endif
	forgetPaths();
}

int far clearAllCounters(void)
{
#ifdef BC30
	redraw = 1;
#endif
	resetTheCounters();
	forgetPaths();
	redraw = 1;
	return 0;
}
#ifndef TDW
#pragma codeseg
#endif

void far restoreUsualLayout(void)
{
	eraseAllWindows();
	showNewProgram(0);
}

int far showAgain(void)
{
#ifndef BC30
	programShown = 1;
	redraw = 1;
#endif
	hideMouse();
	showProgramScreen();
	showOwnScreen();
	showMouse();
#ifdef BC30
	if (frontWindow)
		tellPane(PS_ENTER);
#else
	programShown = 0;
#endif
	return 0;
}

/* ---- "Change dir" */

/* 0 when it worked; the drive is the old one again otherwise */
int far changeToDirectory(char *name)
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
	char *name;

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

/* ---- "Get info". The dialog's width is that of the text for the program's state */

#ifndef TDW
char clockShown;			/* what formatTime() gave when the line with the time was made; or CLOCK_NEW */
#endif
#define CLOCK_NEW	(-1)
#ifdef BC30
#define HELP_GET_INFO	249		/* number of a help text */
#endif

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

#ifndef TDW
extern dialogItem systemLines[];
dialog systemDialog = { { 0, 2 }, { 0, 19 }, 1, 0, 0, ITEM_INFO_OK, "System information", systemLines };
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
#ifdef BC30
	{ DI_BUTTON, { 2, 15 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 16, 15 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, HELP_GET_INFO, HT_HELP },
#else
	{ DI_BUTTON, { 1, 15 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, 242, 0 },
#endif
	{ DI_END }
};

int far infoAnswer(dialog *d, int item, int event)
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
		setItemString(d, ITEM_MODE, modeTexts[profileMode]);	/* bug (read, not run): modeTexts has two; for
									   MODE_COVERAGE it takes "Enabled" from settingTexts[] */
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
#ifndef BC30				/* there the button does not stand in the middle, for "Help" stands beside it */
		d->items[ITEM_INFO_OK].at.column = width / 2 - 4;
#endif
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

#endif

#ifdef BC30
/* the same for a program of Windows, whose numbers come from WREMOTE on the other machine, or in Turbo Profiler for Windows from
   Windows itself */
#define ITEM_GLOBAL_MEMORY	5	/* four lines */
#define ITEM_WINDOWS_DOS	10
#define ITEM_WINDOWS_TIME	11
#define ITEM_WINDOWS_OK		12
extern dialogItem windowsLines[];
dialog windowsDialog = { { 0, 2 }, { 0, 20 }, 1, 0, 0, ITEM_WINDOWS_OK, "Windows system information", windowsLines };
dialogItem windowsLines[] = {
	{ DI_LINE, { 1, 0 }, { 0, 0 }, INFO_LINE, "Program:" },
	{ DI_LINE, { 10, 0 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 1 }, { 0, 0 }, INFO_LINE, "Status :" },
	{ DI_LINE, { 10, 1 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 3 }, { 0, 0 }, INFO_LINE, "\xC4\xC4\xC4\xC4 Global Memory \xC4\xC4\xC4\xC4" },
	{ DI_LINE, { 1, 5 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 6 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 7 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 8 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 12 }, { 0, 0 }, INFO_LINE, "DOS version    : " },
	{ DI_LINE, { 18, 12 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_LINE, { 1, 14 }, { 0, 0 }, INFO_LINE, 0 },
	{ DI_BUTTON, { 2, 16 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 16, 16 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, HELP_GET_INFO, HT_HELP },
	{ DI_END }
};

#ifndef TDW
/* what WREMOTE answers where TDREMOTE gives a memoryInfo */
typedef struct {
	int dosVersion;
	unsigned long banked, notBanked, largest;	/* bytes of global memory */
	char largeFrame;			/* how Windows uses expanded memory; both 0: not at all */
	char smallFrame;
} windowsMemory;
typedef union {
	memoryInfo dos;
	windowsMemory windows;
} anyMemory;
#endif

int far windowsAnswer(dialog *d, int item, int event)
{
	int width;
	int n;
#ifdef TDW
	windowsMemory info;
#define ABOUT_WINDOWS	info
#else
	anyMemory info;
#define ABOUT_WINDOWS	info.windows
#endif
	char text[122];

	switch (event) {
	case DE_PREPARE:
		windowsClock = CLOCK_NEW;
#ifdef TDW
		memoryInWindows(&info);
#else
		readMemoryInfo(&info.dos);
#endif
		stateText(text);
		width = strlen(text) + 10;
		clamp(&width, LEAST_WIDTH, MOST_WIDTH);
		d->size.column = width;
		strcpy(scratch, programPath());
		shortenText(scratch, width - TITLES_WIDTH);
		setItemString(d, ITEM_PROGRAM, scratch);
		setItemString(d, ITEM_STATE, text);
		setItemString(d, ITEM_GLOBAL_MEMORY, "Mode       :%s",
			ABOUT_WINDOWS.largeFrame ? "Large frame" : ABOUT_WINDOWS.smallFrame ? "Small frame" : "    Non-EMS");
		setItemString(d, ITEM_GLOBAL_MEMORY + 1, "Banked     :     %5uKb", ABOUT_WINDOWS.banked >> 10);
		setItemString(d, ITEM_GLOBAL_MEMORY + 2, "Not banked :     %5uKb", ABOUT_WINDOWS.notBanked >> 10);
		setItemString(d, ITEM_GLOBAL_MEMORY + 3, "Largest    :     %5uKb", ABOUT_WINDOWS.largest >> 10);
		setItemString(d, ITEM_WINDOWS_DOS, "%d.%2.2d", ABOUT_WINDOWS.dosVersion & 0xFF, (unsigned)ABOUT_WINDOWS.dosVersion >> 8);
		return 1;
	case DE_DONE:
		return 0;
	case DE_IDLE:
		if ((n = formatTime(text)) == !windowsClock || windowsClock == CLOCK_NEW) {
			setItemString(d, ITEM_WINDOWS_TIME, "%-30s", text);
			windowsClock = windowsClock == CLOCK_NEW ? n : !windowsClock;
			return GO_TO(ITEM_WINDOWS_TIME);
		}
	}
	return 0;
}
#endif

int far viewSystemInformation(void)
{
#ifdef BC30
#ifndef TDW
	if (windowsProgram && linkOpen)
#endif
		runDialogBox(&windowsDialog, (dialogHandler)windowsAnswer, 0);
#endif
#ifndef TDW
#ifdef BC30
	else
#endif
		runDialogBox(&systemDialog, (dialogHandler)infoAnswer, 0);
#endif
	return 1;
}

/* ---- "Display options" */

#ifdef TDW
#define ITEM_OK		5
#else
#define ITEM_OK		8
#endif
extern dialogItem screenItems[];
dialog screenDialog = { { 0, 0 }, { 50, 9 }, 1, 0, 0, ITEM_OK, "Display options", screenItems };
dialogItem screenItems[] = {
#ifdef TDW
	{ DI_TEXT, { 1, 0 }, { 21, 1 }, BOX, "Screen lines" },
#define ITEM_LINES	1
#define ITEM_MANY_LINES	2
#define ITEM_TABS	3
#define ITEM_NAMES	4
#else
	{ DI_TEXT, { 1, 0 }, { 21, 2 }, BOX, "Display swapping" },
#define ITEM_SWAPPING	1
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_GROUP | DF_STOP, "None", 'N', { 0 }, BY_VERSION(250, 257), HT_SCREEN_SWAPPING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Always", 'A', { 0 }, BY_VERSION(250, 257), HT_SCREEN_SWAPPING },
	{ DI_TEXT, { 1, 4 }, { 21, 1 }, BOX, "Screen lines" },
#define ITEM_LINES	4
#define ITEM_MANY_LINES	5
#define ITEM_TABS	6
#define ITEM_NAMES	7
#endif
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, DF_GROUP | DF_STOP, "25", '2', { 0 }, BY_VERSION(251, 258), HT_SCREEN_LINES },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "43/50", '4', { 0 }, BY_VERSION(251, 258), HT_SCREEN_LINES },
	{ DI_INPUT, { 27, 0 }, { 20, 1 }, DF_GROUP | DF_STOP, "Tab size", 'T', INPUT_OF(0, PASTE_ANY), BY_VERSION(252, 259), HT_TAB_SIZE },
	{ DI_INPUT, { 27, 3 }, { 20, 1 }, DF_GROUP | DF_STOP, "Width of names", 'W', INPUT_OF(0, PASTE_ANY), BY_VERSION(249, 256), HT_NAME_WIDTH },
	{ DI_BUTTON, { 2, 7 }, { 0, 0 }, DF_DEFAULT | DF_GROUP | DF_STOP | DF_AT_START, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 11, 7 }, { 0, 0 }, DF_CANCEL | DF_GROUP | DF_STOP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 24, 7 }, { 0, 0 }, DF_HELP | DF_GROUP | DF_STOP, helpTitle, 0, { 0 }, BY_VERSION(248, 255), HT_HELP },
	{ DI_END }
};
#define WIDEST_TAB	32
#define HELP_TAB_SIZE	BY_VERSION(254, 261)	/* numbers of help texts */
#define HELP_NAME_WIDTH	BY_VERSION(0, 402)
#define LEAST_NAME	8
#define MOST_NAME	40

/* a windowTest which is not a test: every source text gets the new tabs. updateNewTabs() of Turbo Debugger's COMMANDS.C;
   that name gives another order of the stubs here */
int far setTabs(window *w)
{
	if (w->kind == W_MODULE)
		dropTextLines(w);
	else if (w->kind == W_FILE)
		dropFileLines(w);
	return 0;
}

int far displayBoxHandler(dialog *d, int item, int event)
{
	int size;
#ifndef TDW
	int swapping;
#endif
	window *w;
	int width;

	switch (event) {
	case DE_PREPARE:
#ifndef TDW
		selectRadioButton(d, ITEM_SWAPPING, screenSwapping != 0);
#endif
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
#ifndef TDW
			swapping = whichIsOn(d, ITEM_SWAPPING);
#endif
#ifdef BC30
			size = inputNumber(d, ITEM_TABS);
			if (size < 1 || size > WIDEST_TAB) {
#else
			if ((size = inputNumber(d, ITEM_TABS)) < 1 || size > WIDEST_TAB) {
#endif
				outOfRange(1, WIDEST_TAB, HELP_TAB_SIZE);
				return GO_TO(ITEM_TABS);
			}
#ifdef BC30
			width = inputNumber(d, ITEM_NAMES);
			if (width < LEAST_NAME || width > MOST_NAME) {
#else
			if ((width = inputNumber(d, ITEM_NAMES)) < LEAST_NAME || width > MOST_NAME) {
#endif
				outOfRange(LEAST_NAME, MOST_NAME, HELP_NAME_WIDTH);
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
#ifndef TDW
			screenSwapping = swapping;
#endif
			if (nameWidth != width) {
				nameWidth = width;
				if ((w = findKind(W_CALLERS)) != 0) {
					useRectangle(w, &w->frame);
					showTitle(w);
				}
			}
#ifdef TDW
			staleProfile = staleCallers = 1;
#else
			staleProfile = staleCallers = staleFiles = staleSums = staleOverlays = 1;
#endif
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
void far showACpu(window *w)
{
	address code;
	address at;
	int kind;

	code = programCounter;
	kind = MIX_YES;
	if (w)
		switch (w->kind) {
		case W_MODULE:
			if (codeAtCursor(w, &at))
				code = at;
			if (sourceLanguage(w) == LANGUAGE_ASM)
				kind = MIX_BOTH;
			break;
		default:
			if (addressOfThisWindow(w, &at))
				code = at;
			break;
		}
	if (!adjustSegment(&code.segment))
		code = programCounter;
	makeCpuWindow(&code, 0, kind);
}

/* ---- the Statistics menu: what is collected besides the times. In Turbo Profiler for Windows only the callers are in it */

int far toggleCallersOption(void)
{
	if ((wantedKinds.callers = 1 - wantedKinds.callers) != 0)
		noteAllCallers();
	return 0;
}

#ifndef TDW
int far toggleFileReads(void)
{
	wantedKinds.files = 1 - wantedKinds.files;
	return 0;
}

int far switchInterruptStatistics(void)
{
	if ((wantedKinds.interrupts = 1 - wantedKinds.interrupts) != 0)
		watchUsualInterrupts();
	return 0;
}

int far toggleOverlaysCounts(void)
{
	if (wantedKinds.overlays == 0 && !withOverlays)
		showMessage(&errors[NO_OVERLAYS]);
	else
		wantedKinds.overlays = 1 - wantedKinds.overlays;
	return 0;
}
#endif

char * far callerState(void)
{
#ifndef BC30
	if (profileMode == MODE_COVERAGE)
		return noText;
#endif
	return settingTexts[1 - wantedKinds.callers];
}

char * far filesText(void)
{
#ifndef BC30
	if (profileMode == MODE_COVERAGE)
		return noText;
#endif
	return settingTexts[1 - wantedKinds.files];
}

char * far interruptOnState(void)
{
	return settingTexts[1 - wantedKinds.interrupts];
}

char * far overlaysSetting(void)
{
	return settingTexts[1 - wantedKinds.overlays];
}

/* ---- "Profiling options" */

#ifdef BC30
#define ITEM_ACTIVE	1
#define ITEM_PASSIVE	2
#define ITEM_COVERAGE	3
#define ITEM_RUNS	4
#define ITEM_CLOCK	5
#define ITEM_AREAS	6
#define ITEM_PROCEDURES	7
#define ITEM_MOST_COUNT	8
#define ITEM_PROFILE_OK	9
#define HELP_MODE	91		/* numbers of help texts */
#define HELP_OPTIONS	271
#define HELP_RUNS_RANGE	403
#define HELP_CLOCK_RANGE 404
#define HELP_AREAS_RANGE 405
#define HELP_PROCEDURES_RANGE 406
extern dialogItem profilingItems[];
dialog profileDialog = { { 0, 0 }, { 53, 11 }, 1, 0, 0, ITEM_PROFILE_OK, "Profiling options", profilingItems };
dialogItem profilingItems[] = {
	{ DI_TEXT, { 1, 0 }, { 16, 3 }, BOX, "Profile mode" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_GROUP | DF_STOP, "Active", 'A', { 0 }, HELP_MODE, HT_PROFILE_MODE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Passive", 'P', { 0 }, HELP_MODE, HT_PROFILE_MODE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, coverageText, 'v', { 0 }, HELP_MODE, HT_PROFILE_MODE },
	{ DI_INPUT, { 2, 5 }, { 14, 1 }, DF_GROUP | DF_STOP, "Run count", 'R', INPUT_OF(0, PASTE_ANY), 272, HT_RUN_COUNT },
	{ DI_INPUT, { 2, 8 }, { 14, 1 }, DF_GROUP | DF_STOP, "Clock speed", 'C', INPUT_OF(0, PASTE_ANY), 273, HT_CLOCK_SPEED },
	{ DI_INPUT, { 20, 2 }, { 17, 1 }, DF_GROUP | DF_STOP, "Maximum areas", 'M', INPUT_OF(0, PASTE_ANY), 274, HT_MOST_AREAS },
	{ DI_INPUT, { 20, 5 }, { 17, 1 }, DF_GROUP | DF_STOP, "Max window messages", 'w', INPUT_OF(0, PASTE_ANY), 275,
		HT_OPTIONS_WINDOW_PROCEDURES },
	{ DI_INPUT, { 20, 8 }, { 17, 1 }, DF_GROUP | DF_STOP, "Max coverage count", 'o', INPUT_OF(0, PASTE_ANY), 425, HT_COVERAGE_MAXIMUM },
	{ DI_BUTTON, { 42, 1 }, { 6, 0 }, DF_DEFAULT | DF_GROUP | DF_STOP | DF_AT_START, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 42, 3 }, { 6, 0 }, DF_CANCEL | DF_GROUP | DF_STOP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 42, 6 }, { 0, 0 }, DF_HELP | DF_GROUP | DF_STOP, helpTitle, 0, { 0 }, HELP_OPTIONS, HT_HELP },
	{ DI_END }
};
#define MOST_RUNS	20
#define SLOWEST_CLOCK	18
#define FASTEST_CLOCK	1000
#define MOST_COUNT	0xFFFF		/* the greatest that a block's count can have: 16 bits */

/* the numbers of counters as they were when the dialog opened */
typedef struct {
	int areas;
	int procedures;
} countersBefore;

static char loadingTable = 0;		/* loadTableOf() is at work. Nothing looks at it */

int far profilingHandler(dialog *d, int item, int event, countersBefore *before)
{
	switch (event) {
	case DE_PREPARE: {
		char text[10];

		selectRadioButton(d, ITEM_ACTIVE, profileMode);
		d->first = profileMode + 1;
		enterNumber(d, ITEM_RUNS, runsWanted);
		enterNumber(d, ITEM_AREAS, maxAreas);
		sprintf(text, "%u", mostCount);
		setInputString(d, ITEM_MOST_COUNT, text, 0);
		enterNumber(d, ITEM_CLOCK, ticksPerSecond);
		if (isWindows())
			enterNumber(d, ITEM_PROCEDURES, mostWindowProcedures);
		else
			setItemOff(d, ITEM_PROCEDURES);
#ifdef TDW
		if (isEnhancedMode())
			setItemOff(d, ITEM_PASSIVE);
#endif
		if (profileMode != MODE_PASSIVE)
			setItemOff(d, ITEM_CLOCK);
		else
			refreshItem(d, ITEM_CLOCK);
		if (profileMode == MODE_COVERAGE) {
			setItemOff(d, ITEM_AREAS);
			setItemOff(d, ITEM_PROCEDURES);
			refreshItem(d, ITEM_MOST_COUNT);
		} else {
			refreshItem(d, ITEM_AREAS);
			if (isWindows())
				refreshItem(d, ITEM_PROCEDURES);
			setItemOff(d, ITEM_MOST_COUNT);
		}
		if (blocksOfProgram())
			refreshItem(d, ITEM_COVERAGE);
		else
			setItemOff(d, ITEM_COVERAGE);
		break;
	}
	case DE_CHANGED:
		switch (item) {
		case ITEM_ACTIVE:
			setItemOff(d, ITEM_MOST_COUNT);
			setItemOff(d, ITEM_CLOCK);
			refreshItem(d, ITEM_AREAS);
			if (inputNumber(d, ITEM_AREAS) == 0)
				enterNumber(d, ITEM_AREAS, 1);
			break;
		case ITEM_PASSIVE:
			setItemOff(d, ITEM_MOST_COUNT);
			refreshItem(d, ITEM_CLOCK);
			refreshItem(d, ITEM_AREAS);
			if (inputNumber(d, ITEM_AREAS) == 0)
				enterNumber(d, ITEM_AREAS, 1);
			break;
		case ITEM_COVERAGE:
			setItemOff(d, ITEM_CLOCK);
			setItemOff(d, ITEM_AREAS);
			refreshItem(d, ITEM_MOST_COUNT);
			break;
		}
		break;
	case DE_DONE:
		if (item == ITEM_PROFILE_OK) {
			int procedures = before->procedures;
			int areas = maxAreas;
			int runs = inputNumber(d, ITEM_RUNS);
			int speed;
			int mode;
			int change = 0;		/* 1: other counters; 2: areas instead of coverage, or the other way round */
			int answer = 1;
			unsigned most;		/* bug (read, not run): without a value when the line has no number, and another mode was
						   chosen; it is used when the program is in MODE_COVERAGE already */

			if (runs < 1 || runs > MOST_RUNS) {
				outOfRange(1, MOST_RUNS, HELP_RUNS_RANGE);
				return GO_TO(ITEM_RUNS);
			}
			speed = inputNumber(d, ITEM_CLOCK);
			mode = whichIsOn(d, ITEM_ACTIVE);
			if (mode == MODE_PASSIVE && (speed < SLOWEST_CLOCK || speed > FASTEST_CLOCK)) {
				outOfRange(SLOWEST_CLOCK, FASTEST_CLOCK, HELP_CLOCK_RANGE);
				return GO_TO(ITEM_CLOCK);
			}
			if (mode != MODE_COVERAGE) {
				areas = inputNumber(d, ITEM_AREAS);
				if ((hasProgramName() ? 1 : 0) > areas || areas > MOST_AREAS) {
					outOfRange(1, MOST_AREAS, HELP_AREAS_RANGE);
					return GO_TO(ITEM_AREAS);
				}
				if (isWindows()) {
					procedures = inputNumber(d, ITEM_PROCEDURES);
					if (procedures < 0 || MOST_AREAS - areas < (unsigned)procedures) {
						outOfRange(0, MOST_AREAS - areas, HELP_PROCEDURES_RANGE);
						return GO_TO(ITEM_PROCEDURES);
					}
				}
			}
			{
				char *text;
				long value;

				text = itemText(d, ITEM_MOST_COUNT);
				value = atol(text);
				dispose(text);
				if (value > 0 && value <= MOST_COUNT)
					most = value;
				else if (mode == MODE_COVERAGE) {
					outOfRange(1, MOST_COUNT, 0);
					return GO_TO(ITEM_MOST_COUNT);
				}
			}
			if (profileMode != mode && hasProgramName() && (profileMode == MODE_COVERAGE || mode == MODE_COVERAGE))
				if ((answer = askQuestion(&errors[RELOAD_FOR_MODE])) != 1)
					mode = profileMode;
				else {
					change = 2;
					collectingOff = 0;
				}
			if (change == 0)
				if (profileMode != MODE_COVERAGE) {
					if ((before->areas != areas || before->procedures != procedures) && areas > 0
					 && (!hasProgramName() || (answer = askQuestion(&errors[RELOAD_FOR_AREAS])) == 1))
						change = 1;
				} else if (most != mostCount
				 && (!hasProgramName() || (answer = askQuestion(&errors[RELOAD_FOR_AREAS])) == 1))
					change = 1;
			setProfileMode(mode);
			if (change) {
				int again = 0;		/* the counts of the blocks have another size */

				redraw = 1;
				if (profileMode == MODE_COVERAGE)
					again = setMostCount(most);
				useAreaLimit(areas, procedures, again || change == 2);
				if (change == 2) {
					eraseAllWindows();
					showNewProgram(0);
					chooseUsualAreas();
				}
			}
			if (answer) {
				if (finishedRunTotal > runs || ticksPerSecond != speed)
					resetTheCounters();
				ticksPerSecond = speed;
				runsWanted = runs;
			}
			changedKind(W_EVERY);
		}
		break;
	}
	return 0;
}

int far setProfiling(void)
{
	countersBefore before;

	redrawOrShow();
	before.areas = maxAreas;
	before.procedures = mostWindowProcedures;
	runDialogBox(&profileDialog, (dialogHandler)profilingHandler, &before);
}
#else
#define ITEM_AREAS	4
extern dialogItem profilingItems[];
dialog profileDialog = { { 0, 0 }, { 34, 14 }, 1, 0, 0, ITEM_AREAS, "Profiling options", profilingItems };
dialogItem profilingItems[] = {
	{ DI_TEXT, { 1, 0 }, { 29, 1 }, BOX, "Profile mode" },
#define ITEM_ACTIVE	1
#define ITEM_PASSIVE	2
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, DF_GROUP | DF_STOP, "Active", 'A', { 0 }, 88, HT_PROFILE_MODE },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "Passive", 'P', { 0 }, 88, HT_PROFILE_MODE },
#define ITEM_RUNS	3
	{ DI_INPUT, { 2, 3 }, { 27, 1 }, DF_GROUP | DF_STOP, "Run count", 'R', { 0 }, 265, HT_RUN_COUNT },
	{ DI_INPUT, { 2, 6 }, { 27, 1 }, DF_GROUP | DF_STOP, "Maximum areas", 'M', { 0 }, 267, HT_MOST_AREAS },
#define ITEM_CLOCK	5
	{ DI_INPUT, { 2, 9 }, { 27, 1 }, DF_GROUP | DF_STOP, "Clock speed", 'C', { 0 }, 266, HT_CLOCK_SPEED },
#define ITEM_PROFILE_OK	6
	{ DI_BUTTON, { 2, 12 }, { 0, 0 }, DF_DEFAULT | DF_GROUP | DF_STOP | DF_AT_START, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 11, 12 }, { 0, 0 }, DF_CANCEL | DF_GROUP | DF_STOP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 24, 12 }, { 0, 0 }, DF_HELP | DF_GROUP | DF_STOP, helpTitle, 0, { 0 }, 264, HT_HELP },
	{ DI_END }
};
#define MOST_RUNS	20
#define SLOWEST_CLOCK	18
#define FASTEST_CLOCK	1000

/* BEFORE is maxAreas as it was */
int far profilingHandler(dialog *d, int item, int event, int *before)
{
	int runs;
	int speed;
	int mode;
	int changed;			/* the number of areas */
	int most;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_ACTIVE, profileMode);
		d->first = profileMode + 1;
		enterNumber(d, ITEM_RUNS, runsWanted);
		enterNumber(d, ITEM_AREAS, maxAreas);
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
	before = maxAreas;
	runDialogBox(&profileDialog, (dialogHandler)profilingHandler, &before);
}
#endif

void far beginIfPossibleCommand(void)
{
	if (canRunFreely())
		runProgram();
}

#ifdef BC30
/* ---- the coverage mode, option -b, and the symbol tables of libraries */

int far areasInThisMode(void)
{
	if (profileMode == MODE_COVERAGE) {
		showMessage(&errors[NOT_IN_COVERAGE]);
		return 0;
	}
	return 1;
}

/* the items are known by their letters. Coverage has only the overlays to offer; passive mode does not know the callers.
   bug (read, not run): "Interrupts" of the Statistics menu stays as it is */
void far offerForMode(void)
{
	int coverage = profileMode == MODE_COVERAGE;
	char passive = profileMode == MODE_PASSIVE;
	menu MENU_FAR *m;
	int i;

	m = &viewMenu;
	for (i = 0; m->items[i].text; i++) {
		int key = m->items[i].key;

		if (key == 'E' || key == 'C' || key == 'A' || key == 'R' || key == 'F') {
			if (coverage || passive && key == 'C' || windowsProgram && key == 'F')
				m->items[i].flags |= MF_DISABLED;
			else
				m->items[i].flags &= ~MF_DISABLED;
		} else if (key == 'v')
			if (!coverage)
				m->items[i].flags |= MF_DISABLED;
			else
				m->items[i].flags &= ~MF_DISABLED;
	}
	m = &statisticsMenu;
	for (i = 0; m->items[i].text; i++) {
		int key = m->items[i].key;

		if (key == 'C' || key == 'F' || key == 'A') {
			if (coverage || passive && key == 'C')
				m->items[i].flags |= MF_DISABLED;
			else
				m->items[i].flags &= ~MF_DISABLED;
		} else if (key == 'v')			/* there is none with this letter */
			if (!coverage)
				m->items[i].flags |= MF_DISABLED;
			else
				m->items[i].flags &= ~MF_DISABLED;
	}
	allowAreaItems();
}

void far runBatch(void)
{
	chooseFirstAreas();
	if (hasProgramName()) {
		restoreStatistics();
		runProgram();
	}
	leave();
}

void far finishBatch(void)
{
	saveStatistics();
	leave();
}

void far afterNewSymbolTable(void)
{
	dropCpuTexts();
	changedKind(W_EVERY);
}

/* reads the symbols of a program or library. Gives SYMBOLS_; MESSAGE becomes what there is to say about it, as a number for messages[], or 0 */
int far loadTableOf(char *name, int *message)
{
	char wasExe;
	int result;
	int found;

	wasExe = exeFile;
	found = 0;
	loadingTable++;
	result = loadTheTable(name);
	loadingTable = 0;
	exeFile = wasExe;
	switch (result) {
	case SYMBOLS_LOADED:
		if (isWindows())
			fetchSelectors(name);
#ifndef TDW
		else
			shiftSymbols(pspNow + (exeFile ? EXE_IMAGE : 0));
#endif
		break;
	case SYMBOLS_NEWER:
		found = WRONG_LINKER;
		break;
	case SYMBOLS_NO_FILE:
		found = NO_FILE;
		break;
	case SYMBOLS_NONE:
		found = NO_TABLE;
		break;
	case SYMBOLS_BAD:
		found = BAD_TABLE;
		break;
	case SYMBOLS_NO_ROOM:
		found = NO_MEMORY;
		break;
	}
	*message = found;
	return result;
}

/* 0 when NAME ends with .EXE. It becomes capitals */
static int far isLibrary(char *name)
{
	if (extensionIn(name)) {
		toCapitals(name);
		return strcmp(strrchr(name, '.') + 1, "EXE");
	}
	return 1;
}

/* bug (read, not run): the file stays open */
void far areasForTable(char *name)
{
	int file;
	char *extension = strrchr(name, '.');		/* nothing uses it */

	if (isLibrary(name)) {
		strcpy(scratch, name);
		changeExt(scratch, areasExtension);
		file = open(scratch, O_RDONLY | O_BINARY);
		fetchSelectors(name);
		forgetLastFound();
		saveProfile();
		newAreas();
		startChanges();
		if (file != -1) {
			if (findMark(file)) {
				readingForTable++;
				readAreasAndSettings(file, 1);
				readingForTable--;
			}
		} else
			chooseUsualAreas();
	}
}

/* the symbols of a library whose areas were saved are read once, and the table that was there comes back.
   bug (read, not run): the message that there may be is not shown */
void far libraryLoaded(char *name)
{
	savedTable TABLE_FAR *saved;
	int message;
	int file;

	if (isLibrary(name)) {
		saveProfile();
		putTableAway(&saved, noText);
		strcpy(scratch, name);
		changeExt(scratch, areasExtension);
		file = open(scratch, O_RDONLY | O_BINARY);
		if (file > 0) {
			close(file);
			loadTableOf(name, &message);
		}
		useSavedTable(saved);
		forgetSavedTable(saved);
		forgetLastFound();
	}
}

void far loadNewTable(char *name, char tell)
{
	int message = 0;
	int result;

	result = loadTableOf(name, &message);
	forgetLastFound();
	PLACE_OF(&programAt, &programPlace);
	forgetSourceFile();
	modulesLoaded(result != 0);
	afterNewSymbolTable();
	if (message) {
		setOwnTypes();
		if (tell)
			showMessage(&messages[message]);
	}
}

/* "Symbol load" of Turbo Debugger's File menu. This one has no such item, and nothing calls it */
static void far getSymbols(void)
{
	char *name;
	char *longer;

	if ((name = chooseFileName(&headings[TITLE_TABLE], "*.tds", 0, &symbolFiles)) != 0) {
		if (!extensionIn(name)) {
			longer = newBlock(strlen(name) + 5);
			strcpy(longer, name);
			dispose(name);
			addExt(longer, ".tds");
			name = longer;
		}
#ifndef TDW
		returnMemory();
#endif
		loadNewTable(name, 1);
		dispose(name);
	}
}

/* the symbol table of the library whose file is named in scratch becomes the current one, with the segments that Windows gave it. Nothing
   calls it */
void far loadDllInScratch(void)
{
	char name[82];

	strcpy(name, scratch);
	loadTheTable(name);
	fetchSelectors(name);
	afterNewSymbolTable();
}

#ifndef TDW
/* greys what is not to be had with a Windows program: files, interrupts and overlays */
#define VIEW_OVERLAYS	3		/* and the next two */
#define COLLECT_FILES	1
void far disableMenuCommands(void)
{
	if (windowsProgram) {
		viewMenu.items[VIEW_OVERLAYS].flags |= MF_DISABLED;
		viewMenu.items[VIEW_OVERLAYS + 1].flags |= MF_DISABLED;
		viewMenu.items[VIEW_OVERLAYS + 2].flags |= MF_DISABLED;
		statisticsMenu.items[COLLECT_FILES].flags |= MF_DISABLED;
		statisticsMenu.items[COLLECT_FILES + 1].flags |= MF_DISABLED;
		statisticsMenu.items[COLLECT_FILES + 2].flags |= MF_DISABLED;
	}
}
#endif
#endif
