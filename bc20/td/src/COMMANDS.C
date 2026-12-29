/* target: ovr105 */
/* opts: -mm -O -d -Y -Z */
/* COMMANDS.C: the menus of the menu line, and the commands in them that do not belong to one window */
#include "B2.H"
#include "B3.H"
#include "E1.H"
#include "A3.H"
#include "A4.H"
#include "C1.H"
#include "C2.H"
#include "C3.H"
#include "C5.H"
#include "SYMLOAD.H"

/* functions of files that are not finished; the first ones are commands of the menus */
void far addHardwareBreakpoint(void);			/* Hardware breakpoint */
void far openRegisters(void);			/* Registers */
void far dumpSelected(window *w);			/* Dump */
void far openAnotherDump(window *w);			/* another Dump */
int far evaluateCommand(void);			/* Evaluate/modify... */
void far showBreakpointList(void);			/* Breakpoints */
int far getInfo(void);			/* Get info */
int far askForDir(void);			/* Change dir */
int far showRecordedSteps(void);			/* Execution history */
int far askForModuleOrDll(void);			/* Module... */
int far openMessagesWindow(void);			/* Windows messages */
int far inspectReturnValue(void);		/* E8.H */
int far showUserScreen(void);

/* D3.H, which has another askWhereTo() than C1.H */
int far openLog(void);
int far pascal newFileWindow(char *name, place *size);
void far viewAnotherFile(char *name);
char * far askFileToView(void);
void far pascal dropFileLines(window *w);

int far pascal inspectExpression(char *name);	/* opens an inspector */
void far storeWatchLine(char *name);		/* adds it to the watches */
char * far askForWatch(void);			/* asks what to watch */
int far pascal valueOfSelectedWatch(window *w, address *at, int *type, int unknown, int *unknown2);	/* pointerOfData() of these windows ... */
int far pascal placeOfDump(window *w, address *at);
int far pascal selectedVariable(window *w, address *at, int *type);
int far pascal findSelectedPartValue(window *w, address *at, int *type, int unknown);	/* 1 when there is an address */
int far pascal openHierarchyWindow(place *size, int class);		/* opens the Hierarchy window */
void far closeClassWindows(void);			/* closes the windows of object types */
int far pascal addressOfCurrentEntry(window *w, address *at);	/* of the selected breakpoint; 0 when it is a global one */
int far breakOnMemory(char *text, breakpoint *b);	/* "address, count" becomes the condition of B; 0 when that is wrong */
int far setConditionTrue(char *text, breakpoint *b);	/* the same with an expression */
void far pascal codeAtHere(address *at);		/* of what the current window shows, or 0 */
void far changeBreakpointDialog(int breakpoint);			/* the dialog with its options */
int far pascal makeCpuWindow(address *code, address *data, unsigned sp, int pane, place *size, int mixed);	/* opens a CPU window */
void far dropCpuTexts(void);
int far pascal showCodeAt(window *w, address *at);	/* shows AT in the code pane */
int far pascal viewModuleNumber(int module);			/* shows it in the Module window */
int far pascal anotherModule(int module);			/* opens another Module window */
char * far pascal wordAtCursor(window *w, int full);	/* a name at the cursor, as a proposal */
void far forgetCursorPlace(void);
int far pascal sourceLanguage(window *w);			/* the language of a Module window */
void far modulesLoaded(char failed);			/* tells the Module windows about the new symbols */
int far pickModule(void);				/* asks for a module; its number or 0 */
void far pascal dropTextLines(window *w);			/* forgets the lines of a Module window (inferred) */
int far pascal codeAtCursor(window *w, address *at);	/* of the line of the cursor */
void far pascal openCoprocessorWindow(int unknown);		/* opens the Numeric processor window */
int far pascal hasFunctionLine(window *w, address *at);	/* of the selected routine in the Variables window */
void far pascal openVariableWindow(int unknown);		/* opens the Variables window */
char * far getInspectedVariable(void);				/* asks what to inspect */
void far removeInspectors(void);				/* closes all inspectors */
int far pascal scopeOfNames(address *at);
typedef struct {
	int unknown0;
	address at;
	unsigned bp;
} callOfStack;
int far pascal callInStack(window *w, callOfStack **to);	/* the selected one in the Stack window */
int far pascal openStack(place *size);		/* opens the Stack window */

/* texts of a file with those that many others share */
extern char inspectText[], deleteAllText[], numericTitle[], dataText[], bkptText[], runText[], basicText[];
extern char traceText[], stepText[];
extern char f1Text[], f3Text[], f4Text[], f5Text[], f6Text[], f7Text[], f8Text[], f9Text[], f10Text[];

extern unsigned programSp, programDs;

/* messages of B4.H's tables */
#define TITLE_CHANGED	0			/* headings: "Enter memory address, count" */
#define TITLE_TRUE	1			/* "Enter expression for conditional breakpoint" */
#define TITLE_SEGMENT	41			/* "Enter new relocation segment value" */
#define TITLE_TABLE	42			/* "Enter symbol table name" */
#define NO_PROGRAM_LOADED 35			/* errors */

/* the results of loadTheTable(), and the messages for them */
#define ST_LOADED	0
#define ST_INVALID	1
#define ST_NO_MEMORY	2
#define ST_NO_FILE	3
#define ST_WRONG_LINKER	4
#define ST_NONE		5
#define BAD_TABLE	9
#define NO_MEMORY	10
#define WRONG_LINKER	12
#define NO_TABLE	13
#define NO_FILE		31

/* the commands, in the order of the menus */
int far showAgain(void);
void far restoreStandardLayout(void);
void far closeCurrentWindow(void), far restoreClosedWindow(void);
int far chooseFromList(void);
int far changeDisplayOptions(void);
void far setBreakpointAt(void);
int far breakpointOnChangedMemory(void), far breakIfExpressionIsTrue(void);
int far inspectNow(void), far askWatch(void);
void far startRunning(void), far executeUpToHere(void), far stepOneInto(void), far stepOverThis(void), far executeTo(void);
void far runReturn(void), far runAnimation(void), far stepBackOne(void), far oneStep(void);
void far openShell(void), far getSymbols(void), far tableRelocate(void);
int far openAnotherModuleWindow(void), far openFile(void), far viewAnyFile(void);
void far viewCalls(void), far viewWatches(void), far lookVariables(void), far viewNumericRegisters(void), far openHierarchy(void);

extern hint mainKeys[], altKeys[];
struct hints mainHints = { mainKeys, altKeys, ctrlHints, 0 };

#define DO(f)		(menuCommand)(f), 0, 0		/* what an item does: a command, or a menu */
#define DO_ASKS(f)	(menuCommand)(f), 0, MF_ASKS
#define OPEN(m)		(menuCommand)(void far *)&(m), 0, 0
#define OPEN_ARROW(m)	(menuCommand)(void far *)&(m), 0, MF_ARROW
#define PULLED(items)	{ items, 0, 0, 0, ML_PULLED, 0 }
#define INNER(items)	{ items, 0, 0, 0, 0, 0 }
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
	{ "Hardware breakpoint", 'H', DO_ASKS(addHardwareBreakpoint), 600, 0, 0, MI_CLOSES, HT_BREAK_SET_HARDWARE },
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
	{ "Get info", 'G', DO_ASKS(getInfo), 118, 0, 0, MI_CLOSES, HT_FILE_GET_INFO },
	{ "DOS shell", 'D', DO(openShell), 65, 0, 1, MI_CLOSES, HT_FILE_DOS_SHELL },
#define RESIDENT_ITEM	4
	{ "Resident", 'R', DO(goResident), 67, 0, 0, MI_CLOSES, HT_FILE_RESIDENT },
	{ "Symbol load", 'S', DO_ASKS(getSymbols), 569, 0, 0, MI_CLOSES, HT_FILE_SYMBOL_LOAD },
#define RELOCATE_ITEM	6
	{ "Table relocate", 'T', DO_ASKS(tableRelocate), 570, 0, 1, MI_CLOSES, HT_FILE_RELOCATE },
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
	{ "Windows messages", 'i', DO(openMessagesWindow), 621, 0, 0, MI_CLOSES, HT_VIEW_MESSAGES },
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
menu *mainMenu = &barMenu;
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

/* no code refers to it: a mark by which another program can find the place in the file (inferred). What the numbers mean
   is not known */
char programMark[] = "$*$*$*\3\063\5\2TURBODEBUGGER";

extern dialogItem displayItems[];
/* a dialog as B4.H has it, but with a third bit, which is set here and which nothing reads */
typedef struct {
	place at;
	place size;
	unsigned atCursor : 1;
	unsigned open : 1;
	unsigned unknown2 : 1;
	char first;
	char far *title;
	dialogItem *items;
} markedDialog;
markedDialog displayDialog = { { 0, 0 }, { 50, 10 }, 1, 0, 1, 12, "Display options", displayItems };
dialogItem displayItems[] = {
	{ DI_TEXT, { 1, 0 }, { 21, 3 }, DF_HIDDEN | DF_GROUP | DF_STOP, "Display swapping" },
#define ITEM_SWAPPING	1
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_GROUP | DF_STOP, "None", 'N', { 0 }, 111, HT_SCREEN_SWAPPING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Smart", 'S', { 0 }, 111, HT_SCREEN_SWAPPING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Always", 'A', { 0 }, 111, HT_SCREEN_SWAPPING },
	{ DI_TEXT, { 27, 0 }, { 20, 3 }, DF_HIDDEN | DF_GROUP | DF_STOP, "Integer format" },
#define ITEM_INTEGERS	5
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_GROUP | DF_STOP, "Hex", 'H', { 0 }, 113, HT_INTEGER_FORMAT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Decimal", 'D', { 0 }, 113, HT_INTEGER_FORMAT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, bothText, 'B', { 0 }, 113, HT_INTEGER_FORMAT },
	{ DI_TEXT, { 1, 5 }, { 21, 1 }, DF_HIDDEN | DF_GROUP | DF_STOP, "Screen lines" },
#define ITEM_LINES	9
#define ITEM_MANY_LINES	10
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, DF_GROUP | DF_STOP, "25", '2', { 0 }, 110, HT_SCREEN_LINES },
	{ DI_RADIO, { -1, 0 }, { 0, 0 }, 0, "43/50", '4', { 0 }, 110, HT_SCREEN_LINES },
#define ITEM_TABS	11
	{ DI_INPUT, { 28, 5 }, { 18, 1 }, DF_GROUP | DF_STOP, "Tab size", 'T', { 0 }, 112, HT_TAB_SIZE },
#define ITEM_OK		12
	{ DI_BUTTON, { 2, 8 }, { 0, 0 }, DF_DEFAULT | DF_GROUP | DF_STOP | DF_AT_START, okText, 'k', { 0 }, 33, HT_OK },
	{ DI_BUTTON, { 11, 8 }, { 0, 0 }, DF_CANCEL | DF_GROUP | DF_STOP, cancelText, 0, { 0 }, 34, HT_CANCEL },
	{ DI_BUTTON, { 24, 8 }, { 0, 0 }, DF_HELP | DF_GROUP | DF_STOP, helpTitle, 0, { 0 }, 555, HT_HELP },
	{ DI_END }
};

list *memoryHistory;			/* what was typed into the prompts of three commands */
list *trueHistory;
list *symbolFileHistory;

/* a breakpoint at the place that the window shows, and the dialog with its options */
void far setBreakpointAt(void)
{
	address at;
	register int n = 0;

	codeAtHere(&at);
	n = breakpointAt(&at);
	changeBreakpointDialog(n);
}

void far disableMenuCommands(void)
{
	if (windowsProgram) {
		diskMenu.items[RESIDENT_ITEM].flags = diskMenu.items[RESIDENT_ITEM].flags | MF_DISABLED;
		diskMenu.items[RELOCATE_ITEM].flags = diskMenu.items[RELOCATE_ITEM].flags | MF_DISABLED;
	}
	if (useRemote)
		breakpointsMenu.items[HARDWARE_ITEM].flags = breakpointsMenu.items[HARDWARE_ITEM].flags | MF_DISABLED;
}

int far toggleBreakpointAtCursor(void)
{
	address at;
	register int kind;

	if (currentWindow)
		if (((kind = currentWindow->kind) == W_MODULE || kind == W_CPU) && scopeOfNames(&at)
		|| kind == W_VARIABLES && hasFunctionLine(currentWindow, &at)) {
			toggleBreakpoint(&at);
			showBreakpoints();
			return 1;
		}
	shortBeep();
	return 0;
}

void far openShell(void)
{
	runInShell(0, 1);
}

int far inspectNow(void)
{
	register char *name;

	if ((name = getInspectedVariable()) != 0)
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

/* a source file shows as its module; for another the File window is used that is there, if ANOTHER is 0 */
static int far viewFile(int another)
{
	register char *name;
	register int module;

	if ((name = askFileToView()) != 0) {
		if ((module = moduleNamed(name)) != 0) {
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
	register int module;

	if ((module = pickModule()) == 0)
		return 0;
	return anotherModule(sourceModule(module));
}

void far closeCurrentWindow(void)
{
	if (currentWindow) {
		leaveTiling(currentWindow);
		if (currentWindow->kind == W_INSPECTOR || currentWindow->kind == W_CLASS) {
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

int far chooseFromList(void)
{
	register window *w;

	if ((w = pickWindow()) != 0) {
		bringToFront(w);
		return 1;
	}
	return 0;
}

int far pascal pointerOfData(register window *w, address *at, register int *type)
{
	int unknown;

	if (w->kind == W_INSPECTOR)
		return findSelectedPartValue(w, at, type, 0) == 1;
	if (w->kind == W_VARIABLES)
		return selectedVariable(w, at, type);
	if (w->kind == W_WATCHES)
		return !valueOfSelectedWatch(w, at, type, 0, &unknown);
	if (w->kind == W_DUMP) {
		*type = 0;
		return placeOfDump(w, at);
	}
	return 0;
}

/* panes of the CPU window, as makeCpuWindow() takes them */
#define CPU_CODE	1
#define CPU_STACK	4
#define CPU_DATA	5
#define TYPE_FUNCTION	5		/* what getClassKind() gives for one */
#define ASSEMBLER	4		/* a language */

void far showACpu(register window *w)
{
	unsigned sp;
	address code;
	address data;
	int kind;
	int type;
	callOfStack *call;
	address at;
	register int pane;

	sp = programSp;
	code = programCounter;
	pane = CPU_CODE;
	kind = 1;
	data.segment = programDs;
	data.offset = 0;
	if (w)
		switch (w->kind) {
		case W_BREAKPOINTS:
			if (addressOfCurrentEntry(currentWindow, &at))
				code = at;
			break;
		case W_MODULE:
			if (codeAtCursor(w, &at))
				code = at;
			if (sourceLanguage(w) == ASSEMBLER)
				kind = 2;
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
				if (type && getClassKind(type) == TYPE_FUNCTION)
					code = at;
				else {
					data = at;
					pane = CPU_DATA;
				}
		}
	if (!adjustSegment(&code.segment))
		code = programCounter;
	makeCpuWindow(&code, &data, sp, pane, 0, kind);
}

void far restoreStandardLayout(void)
{
	eraseAllWindows();
	showNewProgram(0);
}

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
	register char *name;

	if ((name = askForWatch()) != 0) {
		storeWatchLine(name);
		return 1;
	}
	dispose(name);
	return 0;
}

/* asks with the heading number TITLE. FILL makes the breakpoint's condition from the answer */
static int near pascal addGlobal(int title, int (far *fill)(char *text, breakpoint *b), list **history)
{
	int done = 0;
	char *proposal;
	int n;
	register char *text;
	register breakpoint *b;

	proposal = wordAtCursor(currentWindow, 1);
	text = editWithHistory(&headings[title], history, proposal);
	dispose(proposal);
	if (text) {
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
	return addGlobal(TITLE_CHANGED, breakOnMemory, &memoryHistory);
}

int far breakIfExpressionIsTrue(void)
{
	return addGlobal(TITLE_TRUE, setConditionTrue, &trueHistory);
}

/* a windowTest which is not a test: every source text gets the new tabs */
int far updateNewTabs(register window *w)
{
	if (w->kind == W_MODULE)
		dropTextLines(w);
	else if (w->kind == W_FILE)
		dropFileLines(w);
	return 0;
}

#define WIDEST_TAB	32
#define HELP_TAB_SIZE	115		/* number of a help text */

int far displayDialogHandler(register dialog *d, int item, register int event)
{
	int size;
	char newFormat;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_SWAPPING, (unsigned char)screenSwapping);
		selectRadioButton(d, ITEM_INTEGERS, integerFormat);
		selectRadioButton(d, ITEM_LINES, manyLines);
		enterNumber(d, ITEM_TABS, tabSize);
		if (canBeTall())
			refreshItem(d, ITEM_MANY_LINES);
		else
			setItemOff(d, ITEM_MANY_LINES);
		if (useRemote) {
			setItemOff(d, ITEM_SWAPPING);
			setItemOff(d, ITEM_SWAPPING + 1);
			setItemOff(d, ITEM_SWAPPING + 2);
		}
		return 1;
	case DE_DONE:
		if (item == ITEM_OK) {
			screenSwapping = whichIsOn(d, ITEM_SWAPPING);
			if ((newFormat = whichIsOn(d, ITEM_INTEGERS)) != integerFormat) {
				integerFormat = newFormat;
				programChanged();
			}
			if ((size = inputNumber(d, ITEM_TABS)) < 1 || size > WIDEST_TAB) {
				outOfRange(1, WIDEST_TAB, HELP_TAB_SIZE);
				return ITEM_TABS + 1;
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
	register int answer;

	answer = runDialogBox((dialog *)&displayDialog, (dialogHandler)displayDialogHandler, 0);
	/* match: no return; the answer is still in AX */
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
	register char *address;

	if ((address = askWhereTo()) != 0)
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
		showMessage(&errors[NO_PROGRAM_LOADED]);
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
   bug: TEXT is never disposed of */
void far tableRelocate(void)
{
	address at;
	register window *w;
	register char *text;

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

#define PSP_PARAGRAPHS	0x10		/* an .EXE file begins behind the PSP */

void far loadNewTable(char *name, char tell)
{
	char wasExe;
	register int message = 0;
	register int result;

	wasExe = isExe;
	result = loadTheTable(name);
	isExe = wasExe;
	switch (result) {
	case ST_LOADED:
		if (isWindows())
			fetchSelectors(name);
		else
			shiftSymbols(currentPsp + (isExe ? PSP_PARAGRAPHS : 0));
		break;
	case ST_WRONG_LINKER:
		message = WRONG_LINKER;
		break;
	case ST_NO_FILE:
		message = NO_FILE;
		break;
	case ST_NONE:
		message = NO_TABLE;
		break;
	case ST_INVALID:
		message = BAD_TABLE;
		break;
	case ST_NO_MEMORY:
		message = NO_MEMORY;
		break;
	}
	forgetLastFound();
	placeOf(&programAt, &currentPlace);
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

void far getSymbols(void)
{
	register char *name;
	register char *longer;

	if ((name = chooseFileName(&headings[TITLE_TABLE], "*.tds", 0, &symbolFileHistory)) != 0) {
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

void far loadDllInScratch(void)
{
	char name[82];

	strcpy(name, scratch);
	loadTheTable(name);
	fetchSelectors(name);
	afterNewSymbolTable();
}

char *languageNames[] = { "Source", cText, pascalText, basicText, assemblerText };

/* the name goes to the end of the menu item, whose text has room for the longest */
void far writeLanguage(void)
{
	int length;
	register char *to;
	register char *name;

	name = languageNames[(unsigned char)chosenLanguage];
	to = strrchr(optionsMenu.items->text, ' ');
	length = strlen(name);
	while (*++to)
		*to = ' ';
	strcpy(to - length, name);
}
