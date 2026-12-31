/* target: ovr105 */
/* tdw: seg024_1016 */
/* td286: seg088 */
/* td286 bc30: seg092 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg031_0000 */
/* td bc30: ovr109 */
/* COMMANDS.C: the menus of the menu line, and the commands in them that do not belong to one window */
#include "HINTTEXT.H"
#include "COMMANDS.H"
#include "ASK.H"
#include "HELP.H"
#include "MENUCMDS.H"
#include "RUN.H"
#include "FILEWIN.H"
#include "LOGWIN.H"
#include "SYMLOAD.H"
#include "EXPR.H"
#include "LOADPROG.H"
#include "OVERLAYS.H"
#include "GETINFO.H"
#include "MSGWIN.H"
#include "BREAKWIN.H"
#include "WATCHES.H"
#include "INSPECT.H"
#include "CLASSWIN.H"
#include "CPUWIN.H"
#include "MODWIN.H"
#include "STACKWIN.H"
#include "HISTWIN.H"
#include "FPUWIN.H"
#include "CONFIG.H"
#include "SHELL.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef BC30
#include "CLIPBRD.H"
#include "BRKGROUP.H"
#endif

/* numbers in the tables of MESSAGES.H */
#define TITLE_CHANGED	0			/* headings: "Enter memory address, count" */
#define TITLE_TRUE	1			/* "Enter expression for conditional breakpoint" */
#ifdef TD286
#define TITLE_SEGMENT	BY_VERSION(41, 39)			/* "Enter new relocation segment value" */
#define TITLE_TABLE	BY_VERSION(42, 40)			/* "Enter symbol table name" */
#else
#define TITLE_SEGMENT	BY_VERSION(41, 40)
#define TITLE_TABLE	BY_VERSION(42, 41)
#endif

/* messages: what loadTheTable() may have to say */
#define BAD_TABLE	9			/* "Program has invalid symbol table" */
#define NO_MEMORY	10			/* "Not enough memory to load symbol table" */
#define WRONG_LINKER	12			/* "Program linked with wrong linker version" */
#define NO_TABLE	13			/* "Program has no symbol table" */
#define NO_FILE		BY_VERSION(31, 30)

/* the commands, in the order of the menus but for a few */
int far showAgain(void);
int far chooseFromList(void);
int far changeDisplayOptions(void);
int far breakpointOnChangedMemory(void), far breakIfExpressionIsTrue(void);
int far inspectNow(void);
void far startRunning(void), far executeUpToHere(void), far executeTo(void), far stepOneInto(void), far stepOverThis(void);
void far oneStep(void), far stepBackOne(void), far runAnimation(void), far runReturn(void);
void far openShell(void), far tableRelocate(void), far getSymbols(void);
#ifdef BC30
int far copySelected(void), far pasteClip(void), far logSelected(void);
#endif
int far openAnotherModuleWindow(void), far openFile(void);
void far lookVariables(void), far viewCalls(void), far viewWatches(void), far viewNumericRegisters(void);
int far viewAnyFile(void);
void far openHierarchy(void);
#ifdef BC30
void far viewClipboard(void);
#ifdef TD286
int far checkForWindows(void);
#endif
#endif

#define OPEN(m)		(menuCommand)(void far *)&(m), 0, 0
#define PULLED(items)	{ items, 0, 0, 0, ML_PULLED, 0 }
#define INNER(items)	{ items, 0, 0, 0, ML_LOCAL, 0 }
/* after them come the number of the help text, whether the item opens a menu, and whether a line is drawn below it */

extern menuItem MENU_FAR systemItems[], MENU_FAR windowItems[], MENU_FAR macroItems[], MENU_FAR optionItems[], MENU_FAR breakpointItems[], MENU_FAR dataItems[], MENU_FAR runItems[], MENU_FAR diskItems[];
extern menuItem MENU_FAR anotherItems[], MENU_FAR viewItems[], MENU_FAR helpItems[], MENU_FAR barItems[];
#ifdef BC30
extern menuItem MENU_FAR editItems[];

/* a command with a hot key: the menu shows the key that it has now */
#define DO_HOT(f, number)	(menuCommand)(f), (char * (far *)(void))(number), 0
#define MI_CLOSES_HOT	(MI_CLOSES | MI_HOTKEY)
#define MI_ASKS_HOT	(MI_ASKS | MI_HOTKEY)
#else
#define DO_HOT(f, number)	DO(f)
#define MI_CLOSES_HOT	MI_CLOSES
#define MI_ASKS_HOT	MI_ASKS
#endif

menu MENU_FAR systemMenu = PULLED(systemItems);
menuItem MENU_FAR systemItems[] = {
	{ "Repaint desktop", 'R', DO(showAgain), BY_VERSION(96, 99), 0, 0, MI_CLOSES, HT_DESKTOP_REPAINT },
	{ "Restore standard", 's', DO(restoreStandardLayout), BY_VERSION(362, 373), 0, 1, MI_CLOSES, HT_DESKTOP_RESTORE },
	{ "About", 'A', DO_ASKS(showAbout), BY_VERSION(62, 65), 0, 0, MI_CLOSES, HT_ABOUT },
	{ 0 }
};

/* addWindows() writes the names of the windows into the items without a text */
#define WINDOW_ITEM(command)	{ 0, 0, DO(command), 45, 0, 0, MI_CLOSES, HT_WINDOW_GO }
menu MENU_FAR windowsMenu = PULLED(windowItems);
menuItem MENU_FAR windowItems[] = {
	{ BY_VERSION("Zoom                F5", "Zoom"), 'Z', DO_HOT(fullOrNormal, HK_ZOOM), BY_VERSION(101, 104), 0, 0, MI_CLOSES_HOT, HT_WINDOW_ZOOM },
	{ BY_VERSION("Next                F6", "Next"), 'N', DO_HOT(bringSomeToFront, HK_NEXT_WINDOW), BY_VERSION(100, 103), 0, 0, MI_CLOSES_HOT, HT_WINDOW_NEXT },
	{ "Next pane          Tab", 'x', DO(nextPane), BY_VERSION(98, 101), 0, 0, MI_CLOSES, HT_WINDOW_NEXT_PANE },
	{ BY_VERSION("Size/move      Ctrl-F5", sizeMoveText), 'S', DO_HOT(moveOrResize, HK_MOVE_RESIZE), BY_VERSION(99, 102), 0, 0, MI_CLOSES_HOT, HT_WINDOW_MOVE },
	{ "Iconize/restore", 'I', DO(toggleIcon), BY_VERSION(103, 106), 0, 0, MI_CLOSES, HT_WINDOW_ICONIZE },
	{ BY_VERSION("Close           Alt-F3", "Close"), 'C', DO_HOT(closeCurrentWindow, HK_CLOSE), BY_VERSION(102, 105), 0, 0, MI_CLOSES_HOT, HT_WINDOW_CLOSE },
	{ BY_VERSION("Undo close      Alt-F6", "Undo close"), 'U', DO_HOT(restoreClosedWindow, HK_UNDO_CLOSE), BY_VERSION(360, 371), 0, 1, MI_CLOSES_HOT, HT_WINDOW_UNDO_CLOSE },
#ifndef BC30
	{ "Dump pane to log", 'D', DO(logContents), 361, 0, 0, MI_CLOSES, HT_WINDOW_DUMP },
#endif
	{ BY_VERSION("User screen     Alt-F5", "User screen"), 'r', DO_HOT(showUserScreen, HK_USER_SCREEN), BY_VERSION(76, 79), 0, 0, MI_CLOSES_HOT, HT_USER_SCREEN },
	WINDOW_ITEM(bringWindow1),
	WINDOW_ITEM(bringWindow2),
	WINDOW_ITEM(bringWindow3),
	WINDOW_ITEM(bringWindow4),
	WINDOW_ITEM(bringWindow5),
	WINDOW_ITEM(bringWindow6),
	WINDOW_ITEM(bringWindow7),
	WINDOW_ITEM(bringWindow8),
	WINDOW_ITEM(bringWindow9),
	{ 0, 'W', DO(chooseFromList), BY_VERSION(97, 100), 0, 0, MI_CLOSES, HT_WINDOW_PICK },
	{ 0 }
};

menu MENU_FAR macroMenu = INNER(macroItems);
menuItem MENU_FAR macroItems[] = {
	{ BY_VERSION("Create...       Alt =", "Create..."), 'C', DO_HOT(createMacro, HK_CREATE_MACRO), BY_VERSION(123, 126), 0, 0, MI_CLOSES_HOT, HT_MACRO_CREATE },
	{ BY_VERSION("Stop recording  Alt -", "Stop recording        "), 'S', DO_HOT(stopRecordingMacro, HK_STOP_RECORDING), BY_VERSION(124, 127), 0, 0, MI_ASKS_HOT, HT_MACRO_STOP },
	{ "Remove", 'R', DO_ASKS(deleteMacro), BY_VERSION(125, 128), 0, 0, MI_CLOSES, HT_MACRO_REMOVE },
	{ deleteAllText, 'D', DO(deleteAllMacros), BY_VERSION(126, 129), 0, 0, MI_CLOSES, HT_MACRO_DELETE_ALL },
	{ 0 }
};

menu MENU_FAR optionsMenu = PULLED(optionItems);
menuItem MENU_FAR optionItems[] = {
	{ "Language...           ", 'L', DO(selectExpressionLanguage), BY_VERSION(105, 108), 0, 0, MI_CLOSES, HT_OPTIONS_LANGUAGE },
	{ "Macros", 'M', OPEN_ARROW(macroMenu), BY_VERSION(122, 125), 1, 0, MI_CLOSES, HT_OPTIONS_MACROS },
	{ "Display options", 'D', DO_ASKS(changeDisplayOptions), BY_VERSION(109, 112), 0, 0, MI_CLOSES, HT_OPTIONS_DISPLAY },
	{ "Path for source", 'P', DO_ASKS(askSourcePath), BY_VERSION(104, 107), 0, 0, MI_CLOSES, HT_OPTIONS_PATH },
	{ "Save options", 'S', DO_ASKS(askSaveConfiguration), BY_VERSION(107, 110), 0, 0, MI_CLOSES, HT_OPTIONS_SAVE },
	{ "Restore options", 'R', DO_ASKS(restoreConfiguration), BY_VERSION(108, 111), 0, 0, MI_CLOSES, HT_OPTIONS_RESTORE },
	{ 0 }
};

menu MENU_FAR breakpointsMenu = PULLED(breakpointItems);
menuItem MENU_FAR breakpointItems[] = {
	{ BY_VERSION("Toggle                 F2", "Toggle"), 'T', DO_HOT(toggleBreakpointAtCursor, HK_BREAKPOINT), BY_VERSION(93, 96), 0, 0, MI_CLOSES_HOT, HT_BREAK_TOGGLE },
	{ BY_VERSION("At...              Alt-F2", "At..."), 'A', DO_HOT(setBreakpointAt, HK_BREAKPOINT_AT), BY_VERSION(94, 97), 0, 0, MI_CLOSES_HOT, HT_BREAK_AT },
	{ "Changed memory global", 'C', DO_ASKS(breakpointOnChangedMemory), BY_VERSION(116, 119), 0, 0, MI_CLOSES, HT_BREAK_CHANGED },
	{ "Expression true global", 'E', DO_ASKS(breakIfExpressionIsTrue), BY_VERSION(117, 120), 0, 0, MI_CLOSES, HT_BREAK_TRUE },
#define HARDWARE_ITEM	4
#if !defined(TDW) || defined(BC30)
	{ "Hardware breakpoint", 'H', DO_ASKS(addHardwareBreakpoint), BY_VERSION(600, 614), 0, 0, MI_CLOSES, HT_BREAK_SET_HARDWARE },
#endif
	{ deleteAllText, 'D', DO(clearAllBreakpoints), BY_VERSION(95, 98), 0, 0, MI_CLOSES, HT_BREAKPOINTS_DELETE_ALL },
	{ 0 }
};

menu MENU_FAR dataMenu = PULLED(dataItems);
menuItem MENU_FAR dataItems[] = {
	{ inspectText, 'I', DO_ASKS(inspectNow), BY_VERSION(89, 92), 0, 0, MI_CLOSES, HT_DATA_INSPECT },
	{ BY_VERSION("Evaluate/modify...   Ctrl-F4", "Evaluate/modify...          "), 'E', DO_HOT(evaluateCommand, HK_EVALUATE), BY_VERSION(90, 93), 0, 0, MI_CLOSES_HOT, HT_DATA_EVALUATE },
	{ BY_VERSION("Add watch...         Ctrl-F7", "Add watch..."), 'w', DO_HOT(askWatch, HK_ADD_WATCH), BY_VERSION(91, 94), 0, 0, MI_CLOSES_HOT, HT_DATA_WATCH },
	{ "Function return", 'F', DO(inspectReturnValue), BY_VERSION(92, 95), 0, 0, MI_CLOSES, HT_DATA_RETURN_VALUE },
	{ 0 }
};

menu MENU_FAR programMenu = PULLED(runItems);
menuItem MENU_FAR runItems[] = {
	{ BY_VERSION("Run                    F9", "Run                      "), 'R', DO_HOT(startRunning, HK_RUN), BY_VERSION(84, 87), 0, 0, MI_CLOSES_HOT, HT_RUN_RUN },
	{ BY_VERSION("Go to cursor           F4", "Go to cursor"), 'G', DO_HOT(executeUpToHere, HK_HERE), BY_VERSION(86, 89), 0, 0, MI_CLOSES_HOT, HT_RUN_TO_CURSOR },
	{ BY_VERSION("Trace into             F7", "Trace into"), 'T', DO_HOT(stepOneInto, HK_TRACE), BY_VERSION(82, 85), 0, 0, MI_CLOSES_HOT, HT_RUN_TRACE },
	{ BY_VERSION("Step over              F8", "Step over"), 'S', DO_HOT(stepOverThis, HK_STEP), BY_VERSION(83, 86), 0, 0, MI_CLOSES_HOT, HT_RUN_STEP },
	{ BY_VERSION("Execute to...      Alt-F9", "Execute to..."), 'E', DO_HOT(executeTo, HK_EXECUTE_TO), BY_VERSION(85, 88), 0, 0, MI_CLOSES_HOT, HT_RUN_EXECUTE_TO },
	{ BY_VERSION("Until return       Alt-F8", "Until return"), 'U', DO_HOT(runReturn, HK_UNTIL_RETURN), BY_VERSION(87, 90), 0, 0, MI_CLOSES_HOT, HT_RUN_UNTIL_RETURN },
	{ "Animate", 'n', DO_ASKS(runAnimation), BY_VERSION(81, 84), 0, 0, MI_CLOSES, HT_RUN_ANIMATE },
	{ BY_VERSION("Back trace         Alt-F4", "Back trace"), 'B', DO_HOT(stepBackOne, HK_BACK), BY_VERSION(559, 569), 0, 0, MI_CLOSES_HOT, HT_RUN_BACK },
	{ BY_VERSION("Instruction trace  Alt-F7", "Instruction trace"), 'I', DO_HOT(oneStep, HK_TRACE_INSTRUCTION), BY_VERSION(88, 91), 0, 1, MI_CLOSES_HOT, HT_RUN_INSTRUCTION },
	{ "Arguments", 'A', DO_ASKS(askArguments), BY_VERSION(106, 109), 0, 0, MI_CLOSES, HT_RUN_ARGUMENTS },
	{ BY_VERSION("Program reset     Ctrl-F2", "Program reset"), 'P', DO_HOT(startAgain, HK_RESET), BY_VERSION(64, 67), 0, 0, MI_CLOSES_HOT, HT_RUN_RESET },
	{ 0 }
};

menu MENU_FAR diskMenu = PULLED(diskItems);
menuItem MENU_FAR diskItems[] = {
	{ "Open", 'O', DO_ASKS(askForProgram), BY_VERSION(63, 66), 0, 0, MI_CLOSES, HT_FILE_OPEN },
	{ "Change dir", 'C', DO_ASKS(askForDir), BY_VERSION(375, 386), 0, 0, MI_CLOSES, HT_FILE_CHANGE_DIR },
#ifdef TDW
	{ "Get info", 'G', DO_ASKS(getInfo), BY_VERSION(118, 121), 0, 1, MI_CLOSES, HT_FILE_GET_INFO },
#else
	{ "Get info", 'G', DO_ASKS(getInfo), BY_VERSION(118, 121), 0, 0, MI_CLOSES, HT_FILE_GET_INFO },
	{ "DOS shell", 'D', DO(openShell), BY_VERSION(65, 68), 0, 1, MI_CLOSES, HT_FILE_DOS_SHELL },
#define RESIDENT_ITEM	4
	{ "Resident", 'R', DO(goResident), BY_VERSION(67, 70), 0, 0, MI_CLOSES, HT_FILE_RESIDENT },
#endif
	{ "Symbol load", 'S', DO_ASKS(getSymbols), BY_VERSION(569, 583), 0, 0, MI_CLOSES, HT_FILE_SYMBOL_LOAD },
#define RELOCATE_ITEM	6
#ifndef TDW
	{ "Table relocate", 'T', DO_ASKS(tableRelocate), BY_VERSION(570, 584), 0, 1, MI_CLOSES, HT_FILE_RELOCATE },
#endif
	{ BY_VERSION("Quit        Alt-X", "Quit             "), 'Q', DO_HOT(askLeave, HK_LEAVE), BY_VERSION(66, 69), 0, 0, MI_CLOSES_HOT, HT_FILE_QUIT },
	{ 0 }
};

#ifdef BC30
menu MENU_FAR editMenu = PULLED(editItems);
menuItem MENU_FAR editItems[] = {
	{ "Copy         ", 'C', DO_HOT(copySelected, HK_COPY), 658, 0, 0, MI_CLOSES_HOT, HT_EDIT_COPY },
	{ pasteWord, 'P', DO_HOT(pasteClip, HK_PASTE), 659, 0, 0, MI_CLOSES_HOT, HT_EDIT_PASTE },
	{ "Copy to log", 'o', DO(logSelected), 683, 0, 0, MI_CLOSES, HT_CLIP_PUT },
	{ "Dump pane to log", 'D', DO(logContents), 372, 0, 0, MI_CLOSES, HT_WINDOW_DUMP },
	{ 0 }
};

#endif
menu MENU_FAR anotherMenu = INNER(anotherItems);
menuItem MENU_FAR anotherItems[] = {
	{ moduleTitle, 'M', DO_ASKS(openAnotherModuleWindow), BY_VERSION(119, 122), 0, 0, MI_CLOSES, HT_ANOTHER_MODULE },
	{ dumpTitle, 'D', DO(openAnotherDump), BY_VERSION(120, 123), 0, 0, MI_CLOSES, HT_ANOTHER_DUMP },
	{ fileTitle, 'F', DO_ASKS(openFile), BY_VERSION(121, 124), 0, 0, MI_CLOSES, HT_ANOTHER_FILE },
	{ 0 }
};

menu MENU_FAR viewMenu = PULLED(viewItems);
menuItem MENU_FAR viewItems[] = {
	{ breakpointsTitle, 'B', DO(showBreakpointList), BY_VERSION(68, 71), 0, 0, MI_CLOSES, HT_VIEW_BREAKPOINTS },
	{ stackTitle, 'S', DO(viewCalls), BY_VERSION(75, 78), 0, 0, MI_CLOSES, HT_VIEW_STACK },
	{ logTitle, 'L', DO(openLog), BY_VERSION(71, 74), 0, 0, MI_CLOSES, HT_VIEW_LOG },
	{ watchesTitle, 'W', DO(viewWatches), BY_VERSION(77, 80), 0, 0, MI_CLOSES, HT_VIEW_WATCHES },
	{ variablesTitle, 'V', DO(lookVariables), BY_VERSION(74, 77), 0, 0, MI_CLOSES, HT_VIEW_VARIABLES },
	{ BY_VERSION("Module...          F3", "Module...            "), 'M', DO_HOT(askForModuleOrDll, HK_MODULE), BY_VERSION(72, 75), 0, 0, MI_CLOSES_HOT, HT_VIEW_MODULE },
	{ fileTitle, 'F', DO_ASKS(viewAnyFile), BY_VERSION(70, 73), 0, 0, MI_CLOSES, HT_VIEW_FILE },
	{ cpuTitle, 'C', DO(showACpu), BY_VERSION(69, 72), 0, 0, MI_CLOSES, HT_VIEW_CPU },
	{ dumpTitle, 'D', DO(dumpSelected), BY_VERSION(78, 81), 0, 0, MI_CLOSES, HT_VIEW_DUMP },
	{ registersTitle, 'R', DO(openRegisters), BY_VERSION(79, 82), 0, 0, MI_CLOSES, HT_VIEW_REGISTERS },
	{ numericTitle, 'N', DO(viewNumericRegisters), BY_VERSION(73, 76), 0, 0, MI_CLOSES, HT_VIEW_NUMERIC },
	{ historyTitle, 'E', DO(showRecordedSteps), BY_VERSION(558, 568), 0, 0, MI_CLOSES, HT_VIEW_HISTORY },
	{ hierarchyTitle, 'H', DO(openHierarchy), BY_VERSION(548, 558), 0, 0, MI_CLOSES, HT_VIEW_HIERARCHY },
#if !defined(TD286)
	{ "Windows messages", 'i', DO(openMessagesWindow), BY_VERSION(621, 635), 0, 0, MI_CLOSES, HT_VIEW_MESSAGES },
#elif defined(BC30)
	{ "Windows messages", 'i', DO(checkForWindows), 635, 0, 0, MI_CLOSES, HT_VIEW_MESSAGES },
#endif
#ifdef BC30
	{ clipboardText, 'o', DO(viewClipboard), 656, 0, 0, MI_CLOSES, HT_VIEW_CLIPBOARD },
#endif
	{ "Another", 'A', OPEN_ARROW(anotherMenu), BY_VERSION(80, 83), 1, 0, MI_CLOSES, HT_VIEW_ANOTHER },
	{ 0 }
};

menu MENU_FAR helpMenu = PULLED(helpItems);
menuItem MENU_FAR helpItems[] = {
	{ BY_VERSION("Index          Shift-F1", "Index"), 'I', DO_HOT(helpIndexPage, HK_HELP_INDEX), 36, 0, 0, MI_CLOSES_HOT, HT_HELP_INDEX },
	{ BY_VERSION("Previous topic   Alt-F1", "Previous topic         "), 'P', DO_HOT(previousHelpTopic, HK_LAST_HELP), 37, 0, 0, MI_CLOSES_HOT, HT_HELP_PREVIOUS },
	{ "Help on help", 'H', DO(helpOnHelp), 38, 0, 0, MI_CLOSES, HT_HELP_ON_HELP },
	{ 0 }
};

menu MENU_FAR barMenu = { barItems, 0, 0, 1, ML_BAR, 0 };
menuItem MENU_FAR barItems[] = {
	{ "\xF0", ' ', OPEN(systemMenu), BY_VERSION(55, 58), 1, 0, MI_CLOSES, HT_MENU_SYSTEM },
	{ fileTitle, 'F', OPEN(diskMenu), BY_VERSION(54, 57), 1, 0, MI_CLOSES, HT_MENU_FILE },
#ifdef BC30
	{ "Edit", 'E', OPEN(editMenu), 657, 1, 0, MI_CLOSES, HT_EDIT_COPY_PASTE },
#endif
	{ "View", 'V', OPEN(viewMenu), BY_VERSION(56, 59), 1, 0, MI_CLOSES, HT_MENU_VIEW },
	{ runText, 'R', OPEN(programMenu), BY_VERSION(57, 60), 1, 0, MI_CLOSES, HT_MENU_RUN },
	{ breakpointsTitle, 'B', OPEN(breakpointsMenu), BY_VERSION(58, 61), 1, 0, MI_CLOSES, HT_MENU_BREAKPOINTS },
	{ dataText, 'D', OPEN(dataMenu), BY_VERSION(59, 62), 1, 0, MI_CLOSES, HT_MENU_DATA },
	{ "Options", 'O', OPEN(optionsMenu), BY_VERSION(61, 64), 1, 0, MI_CLOSES, HT_MENU_OPTIONS },
	{ "Window", 'W', OPEN(windowsMenu), BY_VERSION(60, 63), 1, 0, MI_CLOSES, HT_MENU_WINDOW },
	{ "Help", 'H', OPEN(helpMenu), 35, 1, 0, MI_CLOSES, HT_MENU_HELP },
	{ 0 }
};
menu MENU_FAR *menuBar = &barMenu;
menu MENU_FAR *windowMenu = &windowsMenu;

hint mainKeys[] = {
	{ f1Text, helpTitle, K_F1 },
	{ "F2", bkptText, K_F2 },
	{ f3Text, "Mod", K_F3 },
	{ f4Text, "Here", K_F4 },
	{ f5Text, "Zoom", K_F5 },
	{ f6Text, "Next", K_F6 },
	{ f7Text, traceText, K_F7 },
	{ f8Text, stepText, K_F8 },
	{ f9Text, runText, K_F9 },
	{ f10Text, "Menu", K_F10 },
	{ 0 }
};

/* no code refers to it: perhaps a mark by which another program finds the place in the file. What the numbers mean is not
   known */
#ifdef BC30
#ifdef TD286
char programMark[] = "$*$*$*\1\070\0\3TURBODEBUGGER";
#elif defined(TDW)
char programMark[] = "$*$*$*\1\102\0\3TURBODEBUGGER";
#else
char programMark[] = "$*$*$*\1\071\0\3TURBODEBUGGER";
#endif
#else
char programMark[] = "$*$*$*\3\063\5\2TURBODEBUGGER";
#endif

extern dialogItem displayItems[];
#ifdef TDW
#define SMART_FLAGS	(DF_GROUP | DF_STOP)	/* "None" is not there, so that this one is the first */
#define SWAPPING_CHOICES 2
#define FIRST_SWAPPING	SWAP_SMART
#else
#define SMART_FLAGS	0
#define SWAPPING_CHOICES 3
#define FIRST_SWAPPING	0
#endif
dialog displayDialog = { { 0, 0 }, { 50, 10 }, 1, 0, 1, 9 + SWAPPING_CHOICES, "Display options", displayItems };
dialogItem displayItems[] = {
	{ DI_TEXT, { 1, 0 }, { 21, SWAPPING_CHOICES }, DF_HIDDEN | DF_GROUP | DF_STOP, "Display swapping" },
#define ITEM_SWAPPING	1
#ifndef TDW
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_GROUP | DF_STOP, "None", 'N', { 0 }, BY_VERSION(111, 114), HT_SCREEN_SWAPPING },
#endif
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, SMART_FLAGS, "Smart", 'S', { 0 }, BY_VERSION(111, 114), HT_SCREEN_SWAPPING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Always", 'A', { 0 }, BY_VERSION(111, 114), HT_SCREEN_SWAPPING },
	{ DI_TEXT, { 27, 0 }, { 20, 3 }, DF_HIDDEN | DF_GROUP | DF_STOP, "Integer format" },
#define ITEM_INTEGERS	(ITEM_SWAPPING + SWAPPING_CHOICES + 1)
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_GROUP | DF_STOP, "Hex", 'H', { 0 }, BY_VERSION(113, 116), HT_INTEGER_FORMAT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Decimal", 'D', { 0 }, BY_VERSION(113, 116), HT_INTEGER_FORMAT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, bothText, 'B', { 0 }, BY_VERSION(113, 116), HT_INTEGER_FORMAT },
	{ DI_TEXT, { 1, 5 }, { 21, 1 }, DF_HIDDEN | DF_GROUP | DF_STOP, "Screen lines" },
#define ITEM_LINES	(ITEM_INTEGERS + 4)
#define ITEM_MANY_LINES	(ITEM_LINES + 1)
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, DF_GROUP | DF_STOP, "25", '2', { 0 }, BY_VERSION(110, 113), HT_SCREEN_LINES },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "43/50", '4', { 0 }, BY_VERSION(110, 113), HT_SCREEN_LINES },
#define ITEM_TABS	(ITEM_LINES + 2)
	{ DI_INPUT, { 28, 5 }, { 18, 1 }, DF_GROUP | DF_STOP, "Tab size", 'T', INPUT_OF(0, PASTE_ANY), BY_VERSION(112, 115), HT_TAB_SIZE },
#define ITEM_OK		(ITEM_TABS + 1)
	{ DI_BUTTON, { 2, 8 }, { 0, 0 }, DF_DEFAULT | DF_GROUP | DF_STOP | DF_AT_START, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 11, 8 }, { 0, 0 }, DF_CANCEL | DF_GROUP | DF_STOP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 24, 8 }, { 0, 0 }, DF_HELP | DF_GROUP | DF_STOP, helpTitle, 0, { 0 }, BY_VERSION(555, 565), HT_HELP },
	{ DI_END }
};

static list *symbolFiles;			/* what was typed into the prompts of three commands */
static list *conditions;
static list *memoryExpressions;

/* a breakpoint at the place that the window shows, and the dialog with its options */
void far setBreakpointAt(void)
{
	address at;
	int n = 0;

	codeAtHere(&at);
#ifdef BC30
	if (at.segment || at.offset)
		n = breakpointOrDisabledAt(&at);
#else
	n = breakpointAt(&at);
#endif
	changeBreakpointDialog(n);
}

#ifndef TDW
/* greys the commands that are not to be had: with -w "Resident" and "Table relocate", with -r the hardware breakpoint */
void far disableMenuCommands(void)
{
	if (windowsProgram) {
		diskMenu.items[RESIDENT_ITEM].flags |= MF_DISABLED;
		diskMenu.items[RELOCATE_ITEM].flags |= MF_DISABLED;
	}
	if (useRemote)
		breakpointsMenu.items[HARDWARE_ITEM].flags |= MF_DISABLED;
}
#endif

#ifdef BC30
/* in a Module window for all the places where the line has code, as in a template.
   bug (read, not run): without a window KIND is read before that is seen, from the start of the debugger's data */
int far toggleBreakpointAtCursor(void)
{
	address at;
	int kind;

	if ((kind = frontWindow->kind) == W_MODULE) {
		list *places = newList(1);

		codesAtCursor(frontWindow, places);
		toggleBreakpoints(places);
		showBreakpoints();
		disposeListAndItems(places);
		return 1;
	} else if (frontWindow)
		if (kind == W_CPU && scopeOfNames(&at)
		|| kind == W_VARIABLES && hasFunctionLine(frontWindow, &at)) {
			toggleBreakpoint(&at);
			showBreakpoints();
			return 1;
		}
	shortBeep();
	return 0;
}
#else
int far toggleBreakpointAtCursor(void)
{
	address at;
	int kind;

	if (frontWindow)
		if (((kind = frontWindow->kind) == W_MODULE || kind == W_CPU) && scopeOfNames(&at)
		|| kind == W_VARIABLES && hasFunctionLine(frontWindow, &at)) {
			toggleBreakpoint(&at);
			showBreakpoints();
			return 1;
		}
	shortBeep();
	return 0;
}
#endif

/* ---- the commands. Most only call the function of another file, with what it needs: 0 as SIZE is the usual size of a window */

void far openShell(void)
{
	runInShell(0, 1);
}

/* "Inspect": 0 when there is nothing to inspect */
int far inspectNow(void)
{
	char *name;

	name = getInspectedVariable();
	if (name)
		return inspectExpression(name);
	return 0;
}

void far lookVariables(void)
{
	openVariableWindow(0);
}

void far viewCalls(void)
{
	openStack(0);
}

void far viewWatches(void)
{
	openWatchesWindow(0);
}

void far viewNumericRegisters(void)
{
	openCoprocessorWindow(0);
}

void far openHierarchy(void)
{
	openHierarchyWindow(0, 0);
}

#ifdef BC30
void far viewClipboard(void)
{
	openClipboard(0);
}
#endif

/* "File" of the View menu, and with ANOTHER that of its menu "Another". A source file shows as its module. Any other file goes
   into the File window that is there, or with ANOTHER into a new one */
static int far viewFile(int another)
{
	char *name;
	int module;

	name = askFileToView();
	if (name) {
		module = moduleNamed(name);
		if (module) {
			module = viewModuleNumber(module);
			dispose(name);
			return module;
		}
		if (!another && showKind(W_FILE)) {
			viewAnotherFile(name);
			return;			/* match: without a value */
		}
		return newFileWindow(name, 0);
	}
	return 0;
}

int far viewAnyFile(void)
{
	return viewFile(0);
}

int far openFile(void)
{
	return viewFile(1);
}

int far openAnotherModuleWindow(void)
{
	int module;

	module = pickModule();
	if (!module)
		return 0;
	return anotherModule(sourceModule(module));
}

/* "Close": an inspector takes the others and the class windows with it */
void far closeCurrentWindow(void)
{
	if (frontWindow) {
		leaveTiling(frontWindow);
		if (frontWindow->kind == W_INSPECTOR || frontWindow->kind == W_CLASS) {
			removeInspectors();
			closeClassWindows();
		} else
			closeCurrent();
	} else
		shortBeep();
}

void far restoreClosedWindow(void)
{
	if (!undoClose())
		shortBeep();
}

/* "Window pick", the last item of the Window menu when more than nine windows are open */
int far chooseFromList(void)
{
	window *w;

	if ((w = pickWindow()) != 0) {
		bringToFront(w);
		return 1;
	}
	return 0;
}

int far pascal pointerOfData(window *w, address *at, int *type)
{
	unsigned mask;			/* not used */

	if (w->kind == W_INSPECTOR)
		return findSelectedPartValue(w, at, type, 0) == 1;
	if (w->kind == W_VARIABLES)
		return selectedVariable(w, at, type);
	if (w->kind == W_WATCHES)
		return !valueOfSelectedWatch(w, at, type, 0, &mask);
	if (w->kind == W_DUMP) {
		*type = 0;
		return placeOfDump(w, at);
	}
	return 0;
}

/* more panes of the CPU window, as makeCpuWindow() takes them */
#define CPU_STACK	4
#define CPU_DATA	5

/* The CPU window opens where W stands: at its code, and for data in the pane for data; else where the program has stopped. For a module
   in assembler the code pane shows the lines of the source instead of instructions */
void far showACpu(window *w)
{
	unsigned sp;
	address code;
	address data;
	int mixed;
	int pane;

	sp = programSp;
	code = programCounter;
	pane = CPU_CODE;
	mixed = MIX_YES;
	data.segment = programDs;
	data.offset = 0;
	if (w) {
		int type;
		activation *call;
		address at;

		switch (w->kind) {
		case W_BREAKPOINTS:
			if (addressOfCurrentEntry(frontWindow, &at))
				code = at;
			break;
		case W_MODULE:
			if (codeAtCursor(w, &at))
				code = at;
			if (sourceLanguage(w) == LANGUAGE_ASM)
				mixed = MIX_BOTH;
			break;
		case W_STACK:
			if (callInStack(w, &call)) {
				sp = call->bp;
				code = call->at;
				pane = CPU_STACK;
			}
			break;
		default:
			if (pointerOfData(w, &at, &type))
				if (type && classOfType(type) == TC_FUNCTION)
					code = at;
				else {
					data = at;
					pane = CPU_DATA;
				}
			break;
		}
	}
	if (!adjustSegment(&code.segment))
		code = programCounter;
	makeCpuWindow(&code, &data, sp, pane, 0, mixed);
}

void far restoreStandardLayout(void)
{
	eraseAllWindows();
	showNewProgram(0);
}

/* "Repaint desktop": the screen of the program, and then the debugger's again */
int far showAgain(void)
{
	hideMouse();
	showProgramScreen();
	showOwnScreen();
	showMouse();
#ifdef BC30
	if (frontWindow)
		tellPane(1);
#endif
	return 0;
}

int far askWatch(void)
{
	char *name;

	name = askForWatch();
	if (name) {
		storeWatchLine(name);
		return 1;
	}
	dispose(name);
	return 0;
}

/* asks with the message number TITLE. FILL makes the breakpoint's condition from the answer */
#ifdef BC30
static int near pascal addGlobal(int title, int (far *fill)(char *text, rulePlace *p, int n), list **history)
#else
static int near pascal addGlobal(int title, int (far *fill)(char *text, breakpoint *b), list **history)
#endif
{
	int done = 0;
	char *proposal;
	char *text;
#if defined(BC30) && !defined(TD286)
	int n;
#endif

	proposal = wordAtCursor(frontWindow, 1);
#ifdef BC30
	text = editWithHistory(&headings[title], history, proposal, PASTE_ANY);
#else
	text = editWithHistory(&headings[title], history, proposal);
#endif
	dispose(proposal);
	if (text) {
#ifdef BC30
		rulePlace r;
#endif
#if !defined(BC30) || defined(TD286)
		int n;
#endif
		breakpoint *b;

#ifdef TD286				/* match: each compiler shows which way it was */
		if ((n = newGlobalBreakpoint()) != 0) {
#else
		n = newGlobalBreakpoint();
		if (n) {
#endif
			b = breakpointNumbered(n);
#ifdef BC30
			addRule(b);
			r.b = b;
			r.rule = listItem(b->rules, 1);
			if (!(*fill)(text, &r, 0))
#else
			if (!(*fill)(text, b))
#endif
				clearBreakpoint((address *)b);
			else {
				changedKind(W_BREAKPOINTS);
				done = 1;
			}
		} else
			dispose(text);
	}
	forgetCursorPlace();
	return done;
}

int far breakpointOnChangedMemory(void)
{
	return addGlobal(TITLE_CHANGED, breakOnMemory, &memoryExpressions);
}

int far breakIfExpressionIsTrue(void)
{
	return addGlobal(TITLE_TRUE, setConditionTrue, &conditions);
}

/* a windowTest which is not a test: every source text gets the new tabs */
int far updateNewTabs(window *w)
{
	if (w->kind == W_MODULE)
		dropTextLines(w);
	else if (w->kind == W_FILE)
		dropFileLines(w);
	return 0;
}

#define WIDEST_TAB	32
#define HELP_TAB_SIZE	BY_VERSION(115, 118)		/* number of a help text */

/* the handler of "Display options". All takes effect with OK, and the windows are drawn anew */
int far displayDialogHandler(dialog *d, int item, int event)
{
	int size;
	char newFormat;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_SWAPPING, (unsigned char)screenSwapping - FIRST_SWAPPING);
		selectRadioButton(d, ITEM_INTEGERS, integerFormat);
		selectRadioButton(d, ITEM_LINES, manyLines);
		enterNumber(d, ITEM_TABS, tabSize);
		if (canBeTall())
			refreshItem(d, ITEM_MANY_LINES);
		else
			setItemOff(d, ITEM_MANY_LINES);
#ifndef TDW
		if (useRemote) {
			setItemOff(d, ITEM_SWAPPING);
			setItemOff(d, ITEM_SWAPPING + 1);
			setItemOff(d, ITEM_SWAPPING + 2);
		}
#endif
		return 1;
	case DE_DONE:
		if (item == ITEM_OK) {
			screenSwapping = whichIsOn(d, ITEM_SWAPPING) + FIRST_SWAPPING;
			if ((newFormat = whichIsOn(d, ITEM_INTEGERS)) != integerFormat) {
				integerFormat = newFormat;
				programChanged();
			}
			size = inputNumber(d, ITEM_TABS);
			if (size < 1 || size > WIDEST_TAB) {
				outOfRange(1, WIDEST_TAB, HELP_TAB_SIZE);
				return GO_TO(ITEM_TABS);
			}
			tabSize = size;
			if (whichIsOn(d, ITEM_LINES)) {
				if (!isTall() && setManyLines())
					manyLines = 1;
			} else if (isTall()) {
				manyLines = 0;
				setFewLines();
			}
			redraw = 1;
			changedKind(W_MODULE);
			changedKind(W_FILE);
			findWindow((windowTest)updateNewTabs, 0);
		}
	}
	return 0;
}

int far changeDisplayOptions(void)
{
#ifdef BC30
	int answer;
#else
	register int answer;	/* match: register */
#endif

	answer = runDialogBox((dialog *)&displayDialog, (dialogHandler)displayDialogHandler, 0);
#ifdef TD286
	return answer;
#endif
	/* match: no return in the other programs; the answer is still in AX */
}

void far startRunning(void)
{
	if (canRunFreely())
		runProgram();
}

void far executeUpToHere(void)
{
	if (canRunFreely())
		runToCursor();
}

void far stepOneInto(void)
{
	if (canStep())
		traceInto();
}

void far stepOverThis(void)
{
	if (canStep())
		stepOver();
}

void far executeTo(void)
{
	char *address;

	if ((address = askRunAddress()) != 0)
		runToText(address);
}

void far runReturn(void)
{
	if (canRunFreely())
		runToReturn();
}

void far runAnimation(void)
{
	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM_HERE]);
	else if (askAnimate())
		animateStep();
}

void far stepBackOne(void)
{
	if (canStep())
		stepBack();
}

void far oneStep(void)
{
	if (canStep())
		traceIntoInts();
}

void far afterNewSymbolTable(void)
{
	dropCpuTexts();
	changedKind(W_EVERY);
}

/* the program's segments begin somewhere else, as with a part that it moved.
   bug (read, not run): TEXT is never disposed of */
void far tableRelocate(void)
{
	window *w;
	char *text;
	address at;

	if ((text = askLine(&headings[TITLE_SEGMENT], noText)) != 0 && readNumber(text, (unsigned long *)&at)) {
		w = findKind(W_CPU);
		setLoadSegmentTo(at.offset);
		if (w) {
			at.segment = at.offset;
			at.offset = 0;
			showCodeAt(w, &at);
		}
		afterNewSymbolTable();
	}
}

void far loadNewTable(char *name, char tell)
{
	char wasExe;
	int message = 0;
	int result;

	wasExe = exeFile;
	result = loadTheTable(name);
	exeFile = wasExe;
	switch (result) {
	case SYMBOLS_LOADED:
#ifndef TD286
		if (isWindows())
			fetchSelectors(name);
#ifndef TDW
		else
#endif
#endif
#ifndef TDW
			shiftSymbols(pspNow + (exeFile ? EXE_IMAGE : 0));
#endif
		break;
	case SYMBOLS_NEWER:
		message = WRONG_LINKER;
		break;
	case SYMBOLS_NO_FILE:
		message = NO_FILE;
		break;
	case SYMBOLS_NONE:
		message = NO_TABLE;
		break;
	case SYMBOLS_BAD:
		message = BAD_TABLE;
		break;
	case SYMBOLS_NO_ROOM:
		message = NO_MEMORY;
		break;
	}
	forgetLastFound();
#ifdef BC30
	assumeModuleNumber(0);
#endif
	PLACE_OF(&programAt, &programPlace);
	forgetSourceFile();
	modulesLoaded(result != 0);
	afterNewSymbolTable();
	if (message) {
		setOwnTypes();
		if (tell) {
			redrawOrShow();
			showMessage(&messages[message]);
		}
	}
}

/* "Symbol load": a table of symbols from a file .TDS */
void far getSymbols(void)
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
#ifndef BC30
		returnMemory();
#else
#if !defined(TDW) && !defined(TD286)
		returnMemory();
#endif
#endif
		loadNewTable(name, 1);
		dispose(name);
	}
}

#ifndef TD286
/* the symbol table of the module whose file is named in scratch becomes the current one, with the segments that Windows gave it. Nothing in
   TD.EXE calls it */
void far loadDllInScratch(void)
{
	char name[82];

	strcpy(name, scratch);
	loadTheTable(name);
	fetchSelectors(name);
	afterNewSymbolTable();
}
#endif

char *languageNames[] = { "Source", cText, pascalText, basicText, assemblerText };

/* the name goes to the end of the menu item, whose text has room for the longest */
void far writeLanguage(void)
{
	int length;
	char *to;
	char *name;

	name = languageNames[(unsigned char)chosenLanguage];
	to = strrchr(optionsMenu.items->text, ' ');
	length = strlen(name);
	while (*++to)
		*to = ' ';
	strcpy(to - length, name);
}

#ifdef BC30
/* ---- the Edit menu */

int far copySelected(void)
{
	copyFromPane(frontWindow);
	return 1;
}

int far pasteClip(void)
{
	pasteIntoPane(frontWindow);
	return 1;
}

/* "Copy to log": a copy for the clipboard that goes into the log instead */
int far logSelected(void)
{
	if (frontWindow->kind != W_CLIPBOARD) {
		copyToLog = 1;
		copyFromPane(frontWindow);
		copyToLog = 0;
	} else
		logClip(frontWindow);
	return 1;
}

#ifdef TD286
/* "Windows messages": TD286.EXE has no such window. All that happens is the message when no Windows program is debugged */
int far checkForWindows(void)
{
	debugsWindows();
	return 1;
}
#endif
#endif
