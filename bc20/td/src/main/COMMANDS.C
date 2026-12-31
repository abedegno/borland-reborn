/* target: ovr105 */
/* tdw: seg024_1016 */
/* td286: seg088 */
/* td286 bc30: seg092 */
/* opts: -mm -O -d -Y -Z */
/* COMMANDS.C: the menus of the menu line, and the commands in them that do not belong to one window */
#include "HINTTEXT.H"
#include "COMMANDS.H"
#include "ASK.H"
#include "HELP.H"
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

/* numbers in the tables of MESSAGES.H */
#define TITLE_CHANGED	0			/* headings: "Enter memory address, count" */
#define TITLE_TRUE	1			/* "Enter expression for conditional breakpoint" */
#define TITLE_SEGMENT	BY_VERSION(41, 39)			/* "Enter new relocation segment value" */
#define TITLE_TABLE	BY_VERSION(42, 40)			/* "Enter symbol table name" */

/* messages: what loadTheTable() may have to say */
#define BAD_TABLE	9			/* "Program has invalid symbol table" */
#define NO_MEMORY	10			/* "Not enough memory to load symbol table" */
#define WRONG_LINKER	12			/* "Program linked with wrong linker version" */
#define NO_TABLE	13			/* "Program has no symbol table" */
#define NO_FILE		31

/* the commands, in the order of the menus */
int far showAgain(void);
int far chooseFromList(void);
int far changeDisplayOptions(void);
int far breakpointOnChangedMemory(void), far breakIfExpressionIsTrue(void);
int far inspectNow(void);
void far startRunning(void), far executeUpToHere(void), far stepOneInto(void), far stepOverThis(void), far executeTo(void);
void far runReturn(void), far runAnimation(void), far stepBackOne(void), far oneStep(void);
void far openShell(void), far getSymbols(void), far tableRelocate(void);
int far openAnotherModuleWindow(void), far openFile(void), far viewAnyFile(void);
void far viewCalls(void), far viewWatches(void), far lookVariables(void), far viewNumericRegisters(void), far openHierarchy(void);

#define OPEN(m)		(menuCommand)(void far *)&(m), 0, 0
#define PULLED(items)	{ items, 0, 0, 0, ML_PULLED, 0 }
#define INNER(items)	{ items, 0, 0, 0, ML_LOCAL, 0 }
/* after them come the number of the help text, whether the item opens a menu, and whether a line is drawn below it */

extern menuItem systemItems[], windowItems[], macroItems[], optionItems[], breakpointItems[], dataItems[], runItems[], diskItems[];
extern menuItem anotherItems[], viewItems[], helpItems[], barItems[];

menu systemMenu = PULLED(systemItems);
menuItem systemItems[] = {
	{ "Repaint desktop", 'R', DO(showAgain), 96, 0, 0, MI_CLOSES, HT_DESKTOP_REPAINT },
	{ "Restore standard", 's', DO(restoreStandardLayout), 362, 0, 1, MI_CLOSES, HT_DESKTOP_RESTORE },
	{ "About", 'A', DO_ASKS(showAbout), 62, 0, 0, MI_CLOSES, HT_ABOUT },
	{ 0 }
};

/* addWindows() writes the names of the windows into the items without a text */
#define WINDOW_ITEM(command)	{ 0, 0, DO(command), 45, 0, 0, MI_CLOSES, HT_WINDOW_GO }
menu windowsMenu = PULLED(windowItems);
menuItem windowItems[] = {
	{ "Zoom                F5", 'Z', DO(fullOrNormal), 101, 0, 0, MI_CLOSES, HT_WINDOW_ZOOM },
	{ "Next                F6", 'N', DO(bringSomeToFront), 100, 0, 0, MI_CLOSES, HT_WINDOW_NEXT },
	{ "Next pane          Tab", 'x', DO(nextPane), 98, 0, 0, MI_CLOSES, HT_WINDOW_NEXT_PANE },
	{ "Size/move      Ctrl-F5", 'S', DO(moveOrResize), 99, 0, 0, MI_CLOSES, HT_WINDOW_MOVE },
	{ "Iconize/restore", 'I', DO(toggleIcon), 103, 0, 0, MI_CLOSES, HT_WINDOW_ICONIZE },
	{ "Close           Alt-F3", 'C', DO(closeCurrentWindow), 102, 0, 0, MI_CLOSES, HT_WINDOW_CLOSE },
	{ "Undo close      Alt-F6", 'U', DO(restoreClosedWindow), 360, 0, 1, MI_CLOSES, HT_WINDOW_UNDO_CLOSE },
	{ "Dump pane to log", 'D', DO(logContents), 361, 0, 0, MI_CLOSES, HT_WINDOW_DUMP },
	{ "User screen     Alt-F5", 'r', DO(showUserScreen), 76, 0, 0, MI_CLOSES, HT_USER_SCREEN },
	WINDOW_ITEM(bringWindow1),
	WINDOW_ITEM(bringWindow2),
	WINDOW_ITEM(bringWindow3),
	WINDOW_ITEM(bringWindow4),
	WINDOW_ITEM(bringWindow5),
	WINDOW_ITEM(bringWindow6),
	WINDOW_ITEM(bringWindow7),
	WINDOW_ITEM(bringWindow8),
	WINDOW_ITEM(bringWindow9),
	{ 0, 'W', DO(chooseFromList), 97, 0, 0, MI_CLOSES, HT_WINDOW_PICK },
	{ 0 }
};

menu macroMenu = INNER(macroItems);
menuItem macroItems[] = {
	{ "Create...       Alt =", 'C', DO(createMacro), 123, 0, 0, MI_CLOSES, HT_MACRO_CREATE },
	{ "Stop recording  Alt -", 'S', DO(stopRecordingMacro), 124, 0, 0, MI_ASKS, HT_MACRO_STOP },
	{ "Remove", 'R', DO_ASKS(deleteMacro), 125, 0, 0, MI_CLOSES, HT_MACRO_REMOVE },
	{ deleteAllText, 'D', DO(deleteAllMacros), 126, 0, 0, MI_CLOSES, HT_MACRO_DELETE_ALL },
	{ 0 }
};

menu optionsMenu = PULLED(optionItems);
menuItem optionItems[] = {
	{ "Language...           ", 'L', DO(selectExpressionLanguage), 105, 0, 0, MI_CLOSES, HT_OPTIONS_LANGUAGE },
	{ "Macros", 'M', OPEN_ARROW(macroMenu), 122, 1, 0, MI_CLOSES, HT_OPTIONS_MACROS },
	{ "Display options", 'D', DO_ASKS(changeDisplayOptions), 109, 0, 0, MI_CLOSES, HT_OPTIONS_DISPLAY },
	{ "Path for source", 'P', DO_ASKS(askSourcePath), 104, 0, 0, MI_CLOSES, HT_OPTIONS_PATH },
	{ "Save options", 'S', DO_ASKS(askSaveConfiguration), 107, 0, 0, MI_CLOSES, HT_OPTIONS_SAVE },
	{ "Restore options", 'R', DO_ASKS(restoreConfiguration), 108, 0, 0, MI_CLOSES, HT_OPTIONS_RESTORE },
	{ 0 }
};

menu breakpointsMenu = PULLED(breakpointItems);
menuItem breakpointItems[] = {
	{ "Toggle                 F2", 'T', DO(toggleBreakpointAtCursor), 93, 0, 0, MI_CLOSES, HT_BREAK_TOGGLE },
	{ "At...              Alt-F2", 'A', DO(setBreakpointAt), 94, 0, 0, MI_CLOSES, HT_BREAK_AT },
	{ "Changed memory global", 'C', DO_ASKS(breakpointOnChangedMemory), 116, 0, 0, MI_CLOSES, HT_BREAK_CHANGED },
	{ "Expression true global", 'E', DO_ASKS(breakIfExpressionIsTrue), 117, 0, 0, MI_CLOSES, HT_BREAK_TRUE },
#define HARDWARE_ITEM	4
#ifndef TDW
	{ "Hardware breakpoint", 'H', DO_ASKS(addHardwareBreakpoint), 600, 0, 0, MI_CLOSES, HT_BREAK_SET_HARDWARE },
#endif
	{ deleteAllText, 'D', DO(clearAllBreakpoints), 95, 0, 0, MI_CLOSES, HT_BREAKPOINTS_DELETE_ALL },
	{ 0 }
};

menu dataMenu = PULLED(dataItems);
menuItem dataItems[] = {
	{ inspectText, 'I', DO_ASKS(inspectNow), 89, 0, 0, MI_CLOSES, HT_DATA_INSPECT },
	{ "Evaluate/modify...   Ctrl-F4", 'E', DO(evaluateCommand), 90, 0, 0, MI_CLOSES, HT_DATA_EVALUATE },
	{ "Add watch...         Ctrl-F7", 'w', DO(askWatch), 91, 0, 0, MI_CLOSES, HT_DATA_WATCH },
	{ "Function return", 'F', DO(inspectReturnValue), 92, 0, 0, MI_CLOSES, HT_DATA_RETURN_VALUE },
	{ 0 }
};

menu programMenu = PULLED(runItems);
menuItem runItems[] = {
	{ "Run                    F9", 'R', DO(startRunning), 84, 0, 0, MI_CLOSES, HT_RUN_RUN },
	{ "Go to cursor           F4", 'G', DO(executeUpToHere), 86, 0, 0, MI_CLOSES, HT_RUN_TO_CURSOR },
	{ "Trace into             F7", 'T', DO(stepOneInto), 82, 0, 0, MI_CLOSES, HT_RUN_TRACE },
	{ "Step over              F8", 'S', DO(stepOverThis), 83, 0, 0, MI_CLOSES, HT_RUN_STEP },
	{ "Execute to...      Alt-F9", 'E', DO(executeTo), 85, 0, 0, MI_CLOSES, HT_RUN_EXECUTE_TO },
	{ "Until return       Alt-F8", 'U', DO(runReturn), 87, 0, 0, MI_CLOSES, HT_RUN_UNTIL_RETURN },
	{ "Animate", 'n', DO_ASKS(runAnimation), 81, 0, 0, MI_CLOSES, HT_RUN_ANIMATE },
	{ "Back trace         Alt-F4", 'B', DO(stepBackOne), 559, 0, 0, MI_CLOSES, HT_RUN_BACK },
	{ "Instruction trace  Alt-F7", 'I', DO(oneStep), 88, 0, 1, MI_CLOSES, HT_RUN_INSTRUCTION },
	{ "Arguments", 'A', DO_ASKS(askArguments), 106, 0, 0, MI_CLOSES, HT_RUN_ARGUMENTS },
	{ "Program reset     Ctrl-F2", 'P', DO(startAgain), 64, 0, 0, MI_CLOSES, HT_RUN_RESET },
	{ 0 }
};

menu diskMenu = PULLED(diskItems);
menuItem diskItems[] = {
	{ "Open", 'O', DO_ASKS(askForProgram), 63, 0, 0, MI_CLOSES, HT_FILE_OPEN },
	{ "Change dir", 'C', DO_ASKS(askForDir), 375, 0, 0, MI_CLOSES, HT_FILE_CHANGE_DIR },
#ifdef TDW
	{ "Get info", 'G', DO_ASKS(getInfo), 118, 0, 1, MI_CLOSES, HT_FILE_GET_INFO },
#else
	{ "Get info", 'G', DO_ASKS(getInfo), 118, 0, 0, MI_CLOSES, HT_FILE_GET_INFO },
	{ "DOS shell", 'D', DO(openShell), 65, 0, 1, MI_CLOSES, HT_FILE_DOS_SHELL },
#define RESIDENT_ITEM	4
	{ "Resident", 'R', DO(goResident), 67, 0, 0, MI_CLOSES, HT_FILE_RESIDENT },
#endif
	{ "Symbol load", 'S', DO_ASKS(getSymbols), 569, 0, 0, MI_CLOSES, HT_FILE_SYMBOL_LOAD },
#define RELOCATE_ITEM	6
#ifndef TDW
	{ "Table relocate", 'T', DO_ASKS(tableRelocate), 570, 0, 1, MI_CLOSES, HT_FILE_RELOCATE },
#endif
	{ "Quit        Alt-X", 'Q', DO(askLeave), 66, 0, 0, MI_CLOSES, HT_FILE_QUIT },
	{ 0 }
};

menu anotherMenu = INNER(anotherItems);
menuItem anotherItems[] = {
	{ moduleTitle, 'M', DO_ASKS(openAnotherModuleWindow), 119, 0, 0, MI_CLOSES, HT_ANOTHER_MODULE },
	{ dumpTitle, 'D', DO(openAnotherDump), 120, 0, 0, MI_CLOSES, HT_ANOTHER_DUMP },
	{ fileTitle, 'F', DO_ASKS(openFile), 121, 0, 0, MI_CLOSES, HT_ANOTHER_FILE },
	{ 0 }
};

menu viewMenu = PULLED(viewItems);
menuItem viewItems[] = {
	{ breakpointsTitle, 'B', DO(showBreakpointList), 68, 0, 0, MI_CLOSES, HT_VIEW_BREAKPOINTS },
	{ stackTitle, 'S', DO(viewCalls), 75, 0, 0, MI_CLOSES, HT_VIEW_STACK },
	{ logTitle, 'L', DO(openLog), 71, 0, 0, MI_CLOSES, HT_VIEW_LOG },
	{ watchesTitle, 'W', DO(viewWatches), 77, 0, 0, MI_CLOSES, HT_VIEW_WATCHES },
	{ variablesTitle, 'V', DO(lookVariables), 74, 0, 0, MI_CLOSES, HT_VIEW_VARIABLES },
	{ "Module...          F3", 'M', DO(askForModuleOrDll), 72, 0, 0, MI_CLOSES, HT_VIEW_MODULE },
	{ fileTitle, 'F', DO_ASKS(viewAnyFile), 70, 0, 0, MI_CLOSES, HT_VIEW_FILE },
	{ cpuTitle, 'C', DO(showACpu), 69, 0, 0, MI_CLOSES, HT_VIEW_CPU },
	{ dumpTitle, 'D', DO(dumpSelected), 78, 0, 0, MI_CLOSES, HT_VIEW_DUMP },
	{ registersTitle, 'R', DO(openRegisters), 79, 0, 0, MI_CLOSES, HT_VIEW_REGISTERS },
	{ numericTitle, 'N', DO(viewNumericRegisters), 73, 0, 0, MI_CLOSES, HT_VIEW_NUMERIC },
	{ historyTitle, 'E', DO(showRecordedSteps), 558, 0, 0, MI_CLOSES, HT_VIEW_HISTORY },
	{ hierarchyTitle, 'H', DO(openHierarchy), 548, 0, 0, MI_CLOSES, HT_VIEW_HIERARCHY },
#ifndef TD286
	{ "Windows messages", 'i', DO(openMessagesWindow), 621, 0, 0, MI_CLOSES, HT_VIEW_MESSAGES },
#endif
	{ "Another", 'A', OPEN_ARROW(anotherMenu), 80, 1, 0, MI_CLOSES, HT_VIEW_ANOTHER },
	{ 0 }
};

menu helpMenu = PULLED(helpItems);
menuItem helpItems[] = {
	{ "Index          Shift-F1", 'I', DO(helpIndexPage), 36, 0, 0, MI_CLOSES, HT_HELP_INDEX },
	{ "Previous topic   Alt-F1", 'P', DO(previousHelpTopic), 37, 0, 0, MI_CLOSES, HT_HELP_PREVIOUS },
	{ "Help on help", 'H', DO(helpOnHelp), 38, 0, 0, MI_CLOSES, HT_HELP_ON_HELP },
	{ 0 }
};

menu barMenu = { barItems, 0, 0, 1, ML_BAR, 0 };
menuItem barItems[] = {
	{ "\xF0", ' ', OPEN(systemMenu), 55, 1, 0, MI_CLOSES, HT_MENU_SYSTEM },
	{ fileTitle, 'F', OPEN(diskMenu), 54, 1, 0, MI_CLOSES, HT_MENU_FILE },
	{ "View", 'V', OPEN(viewMenu), 56, 1, 0, MI_CLOSES, HT_MENU_VIEW },
	{ runText, 'R', OPEN(programMenu), 57, 1, 0, MI_CLOSES, HT_MENU_RUN },
	{ breakpointsTitle, 'B', OPEN(breakpointsMenu), 58, 1, 0, MI_CLOSES, HT_MENU_BREAKPOINTS },
	{ dataText, 'D', OPEN(dataMenu), 59, 1, 0, MI_CLOSES, HT_MENU_DATA },
	{ "Options", 'O', OPEN(optionsMenu), 61, 1, 0, MI_CLOSES, HT_MENU_OPTIONS },
	{ "Window", 'W', OPEN(windowsMenu), 60, 1, 0, MI_CLOSES, HT_MENU_WINDOW },
	{ "Help", 'H', OPEN(helpMenu), 35, 1, 0, MI_CLOSES, HT_MENU_HELP },
	{ 0 }
};
menu *menuBar = &barMenu;
menu *windowMenu = &windowsMenu;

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
char programMark[] = "$*$*$*\3\063\5\2TURBODEBUGGER";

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
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_GROUP | DF_STOP, "None", 'N', { 0 }, 111, HT_SCREEN_SWAPPING },
#endif
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, SMART_FLAGS, "Smart", 'S', { 0 }, 111, HT_SCREEN_SWAPPING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Always", 'A', { 0 }, 111, HT_SCREEN_SWAPPING },
	{ DI_TEXT, { 27, 0 }, { 20, 3 }, DF_HIDDEN | DF_GROUP | DF_STOP, "Integer format" },
#define ITEM_INTEGERS	(ITEM_SWAPPING + SWAPPING_CHOICES + 1)
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_GROUP | DF_STOP, "Hex", 'H', { 0 }, 113, HT_INTEGER_FORMAT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Decimal", 'D', { 0 }, 113, HT_INTEGER_FORMAT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, bothText, 'B', { 0 }, 113, HT_INTEGER_FORMAT },
	{ DI_TEXT, { 1, 5 }, { 21, 1 }, DF_HIDDEN | DF_GROUP | DF_STOP, "Screen lines" },
#define ITEM_LINES	(ITEM_INTEGERS + 4)
#define ITEM_MANY_LINES	(ITEM_LINES + 1)
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, DF_GROUP | DF_STOP, "25", '2', { 0 }, 110, HT_SCREEN_LINES },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "43/50", '4', { 0 }, 110, HT_SCREEN_LINES },
#define ITEM_TABS	(ITEM_LINES + 2)
	{ DI_INPUT, { 28, 5 }, { 18, 1 }, DF_GROUP | DF_STOP, "Tab size", 'T', { 0 }, 112, HT_TAB_SIZE },
#define ITEM_OK		(ITEM_TABS + 1)
	{ DI_BUTTON, { 2, 8 }, { 0, 0 }, DF_DEFAULT | DF_GROUP | DF_STOP | DF_AT_START, okText, 'k', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 11, 8 }, { 0, 0 }, DF_CANCEL | DF_GROUP | DF_STOP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 24, 8 }, { 0, 0 }, DF_HELP | DF_GROUP | DF_STOP, helpTitle, 0, { 0 }, BY_VERSION(555, 565), HT_HELP },
	{ DI_END }
};

static list *memoryExpressions;			/* what was typed into the prompts of three commands */
static list *conditions;
static list *symbolFiles;

/* a breakpoint at the place that the window shows, and the dialog with its options */
void far setBreakpointAt(void)
{
	address at;
	int n = 0;

	codeAtHere(&at);
	n = breakpointAt(&at);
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
static int near pascal addGlobal(int title, int (far *fill)(char *text, breakpoint *b), list **history)
{
	int done = 0;
	char *proposal;
	char *text;

	proposal = wordAtCursor(frontWindow, 1);
	text = editWithHistory(&headings[title], history, proposal);
	dispose(proposal);
	if (text) {
		int n;
		breakpoint *b;

		if ((n = newGlobalBreakpoint()) != 0) {
			b = breakpointNumbered(n);
			if (!(*fill)(text, b))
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
			if ((size = inputNumber(d, ITEM_TABS)) < 1 || size > WIDEST_TAB) {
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
	register int answer;	/* match: register */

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
	address at;
	window *w;
	char *text;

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
	placeOf(&programAt, &programPlace);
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
		returnMemory();
		loadNewTable(name, 1);
		dispose(name);
	}
}

#ifndef TD286
/* the symbol table of the module whose file is named in scratch becomes the current one, with the segments that Windows gave it */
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
