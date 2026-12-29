/* target: ovr127 */
/* opts: -mm -p -Y -O -Z -d -y -zRMENUS_TEXT -zAOVRCODE -zTOVRCODE -zS */
/* MENUS.C: the menus. Each has the texts of its items, the items, and then the menu itself. A menu that opens from another one stands before it */
#include "DIALOG.H"
#include "MENUS.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "MENUCMDS.H"

static char openText[] = "Open...      F3";
static char newText[] = "New";
static char saveText[] = "Save         F2";
static char saveAsText[] = "Save as...";
static char saveAllText[] = "Save all";
static char changeDirText[] = "Change dir...";
static char printText[] = "Print";
static char getInfoText[] = "Get info...";
static char dosShellText[] = "DOS shell";
static char quitText[] = "Quit      Alt-X";
static menuItem fileMenuItems[] = {
	{ openText, 'O', commandOpen, CB_ALWAYS, MK_PLAIN, 0, HC_OPEN, hintOpen },
	{ newText, 'N', commandNew, CB_ALWAYS, MK_PLAIN, 0, HC_NEW, hintNew },
	{ saveText, 'S', commandSave, CB_EDITOR, MK_PLAIN, 0, HC_SAVE, hintSave },
	{ saveAsText, 'a', commandSaveAs, CB_EDITOR, MK_PLAIN, 0, HC_SAVE_AS, hintSaveAs },
	{ saveAllText, 'l', commandSaveAll, CB_SAVE_ALL, MK_PLAIN, 0, HC_SAVE_ALL, hintSaveAll },
	SEPARATOR,
	{ changeDirText, 'C', commandChangeDir, CB_ALWAYS, MK_PLAIN, 0, HC_CHANGE_DIR, hintChangeDir },
	{ printText, 'P', commandPrint, CB_PRINT, MK_PLAIN, 0, HC_PRINT, hintPrint },
	{ getInfoText, 'G', commandDialog, CB_ALWAYS, MK_PLAIN, &informationDialog, HC_GET_INFO, hintGetInfo },
	{ dosShellText, 'D', commandDosShell, CB_ALWAYS, MK_PLAIN, 0, HC_DOS_SHELL, hintDosShell },
	{ quitText, 'Q', commandQuit, CB_ALWAYS, MK_PLAIN, 0, HC_QUIT, hintQuit }
};
static menu fileMenu = MENU(ME_FROM_BAR, menuColours, fileMenuItems, 11);

static char undoText[] = "Undo             Alt-Bsp";
static char redoText[] = "Redo";
static char cutText[] = "Cut            Shift-Del";
static char copyText[] = "Copy            Ctrl-Ins";
static char pasteText[] = "Paste          Shift-Ins";
static char showClipboardText[] = "Show clipboard";
static char copyExampleText[] = "Copy example";
static char clearText[] = "Clear           Ctrl-Del";
static menuItem editMenuItems[] = {
	{ undoText, 'U', commandUndo, CB_UNDO, MK_PLAIN, 0, HC_UNDO, hintUndo },
	{ redoText, 'R', commandRedo, CB_REDO, MK_PLAIN, 0, HC_REDO, hintRedo },
	SEPARATOR,
	{ cutText, 't', commandCut, CB_CUT, MK_PLAIN, 0, HC_CUT, hintCut },
	{ copyText, 'C', commandCopy, CB_COPY, MK_PLAIN, 0, HC_COPY, hintCopy },
	{ pasteText, 'P', commandPaste, CB_PASTE, MK_PLAIN, 0, HC_PASTE, hintPaste },
	{ copyExampleText, 'e', commandCopyExample, CB_COPY_EXAMPLE, MK_PLAIN, 0, HC_COPY_EXAMPLE, hintCopyExample },
	{ showClipboardText, 'S', commandShowClipboard, CB_ALWAYS, MK_PLAIN, 0, HC_SHOW_CLIPBOARD, hintShowClipboard },
	SEPARATOR,
	{ clearText, 'l', commandClear, CB_CUT, MK_PLAIN, 0, HC_CLEAR, hintClear }
};
static menu editMenu = MENU(ME_FROM_BAR, menuColours, editMenuItems, 10);

static char findText[] = "Find...";
static char replaceText[] = "Replace...";
static char searchAgainText[] = "Search again";
static char goToLineNumberText[] = "Go to line number...";
static char previousErrorText[] = "Previous error   Alt-F7";
static char nextErrorText[] = "Next error       Alt-F8";
static char locateFunctionText[] = "Locate function...";
static menuItem searchMenuItems[] = {
	{ findText, 'F', commandFind, CB_EDITOR, MK_PLAIN, 0, HC_FIND, hintFind },
	{ replaceText, 'R', commandReplace, CB_EDITOR, MK_PLAIN, 0, HC_REPLACE, hintReplace },
	{ searchAgainText, 'S', commandSearchAgain, CB_EDITOR, MK_PLAIN, 0, HC_SEARCH_AGAIN, hintSearchAgain },
	{ goToLineNumberText, 'G', commandGoToLine, CB_EDITOR, MK_PLAIN, 0, HC_GO_TO_LINE_NUMBER, hintGoToLineNumber },
	{ previousErrorText, 'P', commandPreviousError, CB_PREVIOUS_ERROR, MK_PLAIN, 0, HC_PREVIOUS_ERROR, hintPreviousError },
	{ nextErrorText, 'N', commandNextError, CB_NEXT_ERROR, MK_PLAIN, 0, HC_NEXT_ERROR, hintNextError },
	{ locateFunctionText, 'L', commandLocateFunction, CB_DEBUGGING, MK_PLAIN, 0, HC_LOCATE_FUNCTION, hintLocateFunction }
};
static menu searchMenu = MENU(ME_FROM_BAR, menuColours, searchMenuItems, 7);

static char runText[] = "Run            Ctrl-F9";
static char programResetText[] = "Program reset  Ctrl-F2";
static char goToCursorText[] = "Go to cursor        F4";
static char traceIntoText[] = "Trace into          F7";
static char stepOverText[] = "Step over           F8";
static char argumentsText[] = "Arguments...";
static menuItem runMenuItems[] = {
	{ runText, 'R', commandRun, CB_RUN, MK_PLAIN, 0, HC_RUN, hintRun },
	{ programResetText, 'P', commandProgramReset, CB_DEBUGGING, MK_PLAIN, 0, HC_PROGRAM_RESET, hintProgramReset },
	{ goToCursorText, 'G', commandGoToCursor, CB_SOURCE, MK_PLAIN, 0, HC_GO_TO_CURSOR, hintGoToCursor },
	{ traceIntoText, 'T', commandTrace, CB_RUN, MK_PLAIN, 0, HC_TRACE_INTO, hintTraceInto },
	{ stepOverText, 'S', commandStep, CB_RUN, MK_PLAIN, 0, HC_STEP_OVER, hintStepOver },
	{ argumentsText, 'A', commandDialog, CB_ALWAYS, MK_PLAIN, &argumentsDialog, HC_ARGUMENTS, hintArguments }
};
static menu runMenu = MENU(ME_FROM_BAR, menuColours, runMenuItems, 6);

static shownText makeTargetShown = { 14, targetMade };
static shownText objectFileShown = { 14, objName };
static shownText primaryFileShown = { 14, givenFile };
static char compileToObjText[] = "Compile to OBJ";
static char makeExeFileText[] = "Make EXE file";
static char linkExeFileText[] = "Link EXE file";
static char buildAllText[] = "Build all";
static char removeMessagesText[] = "Remove messages";
static menuItem compileMenuItems[] = {
	{ compileToObjText, 'C', compileOnTop, CB_SOURCE, MK_SHOWS, &objectFileShown, HC_COMPILE_TO_OBJ, hintCompileToObj },
	{ makeExeFileText, 'M', makeProgram, CB_MAKE, MK_SHOWS, &makeTargetShown, HC_MAKE_EXE_FILE, hintMakeExeFile },
	{ linkExeFileText, 'L', linkProgram, CB_MAKE, MK_PLAIN, 0, HC_LINK_EXE_FILE, hintLinkExeFile },
	{ buildAllText, 'B', buildAll, CB_MAKE, MK_PLAIN, 0, HC_BUILD_ALL, hintBuildAll },
	SEPARATOR,
	{ removeMessagesText, 'R', removeMessages, CB_MESSAGES, MK_PLAIN, 0, HC_REMOVE_MESSAGES, hintRemoveMessages }
};
static menu compileMenu = MENU(ME_FROM_BAR, menuColours, compileMenuItems, 6);

static char codeGenerationText[] = "Code generation...";
static char entryExitCodeText[] = "Entry/Exit Code...";
static char cppOptionsText[] = "C++ options...";
static char optimizationsText[] = "Optimizations...";
static char sourceText[] = "Source...";
static char messagesText[] = "Messages...";
static char namesText[] = "Names...";
static menuItem compilerMenuItems[] = {
	{ codeGenerationText, 'C', commandDialog, CB_ALWAYS, MK_PLAIN, &codeGenDialog, HC_CODE_GENERATION, hintCodeGeneration },
	{ entryExitCodeText, 'E', commandDialog, CB_ALWAYS, MK_PLAIN, &prologDialog, HC_ENTRY_EXIT_CODE, hintEntryExitCode },
	{ cppOptionsText, '+', commandDialog, CB_ALWAYS, MK_PLAIN, &cppDialog, HC_CPP_OPTIONS, hintCppOptions },
	{ optimizationsText, 'O', commandDialog, CB_ALWAYS, MK_PLAIN, &optimizeDialog, HC_OPTIMIZATIONS, hintOptimizations },
	{ sourceText, 'S', commandDialog, CB_ALWAYS, MK_PLAIN, &sourceDialog, HC_SOURCE, hintSource },
	{ messagesText, 'M', commandDialog, CB_ALWAYS, MK_PLAIN, &messagesDialog, HC_MESSAGES, hintMessages },
	{ namesText, 'N', commandDialog, CB_ALWAYS, MK_PLAIN, &namesDialog, HC_NAMES, hintNames }
};
static menu compilerMenu = MENU(ME_FROM_MENU, submenuColours, compilerMenuItems, 7);

static char addWatchText[] = "Add watch...       Ctrl-F7";
static char deleteWatchText[] = "Delete watch";
static char editWatchText[] = "Edit watch...";
static char removeAllWatchesText[] = "Remove all watches";
static menuItem watchesMenuItems[] = {
	{ addWatchText, 'A', commandAddWatch, CB_ALWAYS, MK_PLAIN, 0, HC_ADD_WATCH, hintAddWatch },
	{ deleteWatchText, 'D', commandDeleteWatch, CB_ALWAYS, MK_PLAIN, 0, HC_DELETE_WATCH, hintDeleteWatch },
	{ editWatchText, 'E', commandEditWatch, CB_ALWAYS, MK_PLAIN, 0, HC_EDIT_WATCH, hintEditWatch },
	{ removeAllWatchesText, 'R', commandRemoveWatches, CB_ALWAYS, MK_PLAIN, 0, HC_REMOVE_ALL_WATCHES, hintRemoveAllWatches }
};
static menu watchesMenu = MENU(ME_FROM_MENU, submenuColours, watchesMenuItems, 4);

static char inspectText[] = "Inspect...          Alt-F4";
static char evaluateModifyText[] = "Evaluate/modify... Ctrl-F4";
static char callStackText[] = "Call stack...      Ctrl-F3";
static char watchesText[] = "Watches                     \x10";
static char toggleBreakpointText[] = "Toggle breakpoint  Ctrl-F8";
static char breakpointsText[] = "Breakpoints...";
static menuItem debugMenuItems[] = {
	{ inspectText, 'I', commandInspect, CB_ALWAYS, MK_PLAIN, &inspectDialog, HC_INSPECT, hintInspect },
	{ evaluateModifyText, 'E', commandEvaluate, CB_ALWAYS, MK_PLAIN, &evaluateDialog, HC_EVALUATE_MODIFY, hintEvaluateModify },
	{ callStackText, 'C', commandCallStack, CB_CALL_STACK, MK_PLAIN, 0, HC_CALL_STACK, hintCallStack },
	{ watchesText, 'W', commandMenu, CB_ALWAYS, MK_PLAIN, &watchesMenu, HC_WATCHES, hintWatches },
	{ toggleBreakpointText, 'T', commandToggleBreak, CB_SOURCE, MK_PLAIN, 0, HC_TOGGLE_BREAKPOINT, hintToggleBreakpoint },
	{ breakpointsText, 'B', commandBreakpoints, CB_ALWAYS, MK_PLAIN, &breakpointsDialog, HC_BREAKPOINTS, hintBreakpoints }
};
static menu debugMenu = MENU(ME_FROM_BAR, menuColours, debugMenuItems, 6);

static char openProjectText[] = "Open project...";
static char closeProjectText[] = "Close project";
static char addItemText[] = "Add item...";
static char deleteItemText[] = "Delete item";
static char localOptionsText[] = "Local options...";
static char includeFilesText[] = "Include files...";
static menuItem projectMenuItems[] = {
	{ openProjectText, 'O', commandOpenProject, CB_ALWAYS, MK_PLAIN, 0, HC_OPEN_PROJECT, hintOpenProject },
	{ closeProjectText, 'C', commandCloseProject, CB_PROJECT, MK_PLAIN, 0, HC_CLOSE_PROJECT, hintCloseProject },
	SEPARATOR,
	{ addItemText, 'A', commandAddItem, CB_ADD_ITEM, MK_PLAIN, 0, HC_ADD_ITEM, hintAddItem },
	{ deleteItemText, 'D', commandDeleteItem, CB_DELETE_ITEM, MK_PLAIN, 0, HC_DELETE_ITEM, hintDeleteItem },
	{ localOptionsText, 'L', commandLocalOptions, CB_DELETE_ITEM, MK_PLAIN, 0, HC_LOCAL_OPTIONS, hintLocalOptions },
	{ includeFilesText, 'I', commandIncludes, CB_INCLUDES, MK_PLAIN, 0, HC_INCLUDE_FILES, hintIncludeFiles }
};
static menu projectMenu = MENU(ME_FROM_BAR, menuColours, projectMenuItems, 7);

static char preferencesText[] = "Preferences...";
static char editorText[] = "Editor...";
static char mouseText[] = "Mouse...";
static char desktopText[] = "Desktop...";
static menuItem environmentMenuItems[] = {
	{ preferencesText, 'P', commandDialog, CB_ALWAYS, MK_PLAIN, &preferencesDialog, HC_PREFERENCES, hintPreferences },
	{ editorText, 'E', commandDialog, CB_ALWAYS, MK_PLAIN, &editorDialog, HC_EDITOR, hintEditor },
	{ mouseText, 'M', commandDialog, CB_ALWAYS, MK_PLAIN, &mouseDialog, HC_MOUSE, hintMouse },
	{ desktopText, 'D', commandDialog, CB_ALWAYS, MK_PLAIN, &desktopDialog, HC_DESKTOP, hintDesktop }
};
static menu environmentMenu = MENU(ME_FROM_MENU, submenuColours, environmentMenuItems, 4);

static char compilerText[] = "Compiler          \x10";
static char transferText[] = "Transfer...";
static char makeText[] = "Make...";
static char linkerText[] = "Linker...";
static char debuggerText[] = "Debugger...";
static char applicationText[] = "Application...";
static char directoriesText[] = "Directories...";
static char environmentText[] = "Environment       \x10";
static char optionsSaveText[] = "Save...";
static menuItem optionsMenuItems[] = {
	{ compilerText, 'C', commandMenu, CB_ALWAYS, MK_PLAIN, &compilerMenu, HC_COMPILER, hintCompiler },
	{ transferText, 'T', commandTransfer, CB_ALWAYS, MK_PLAIN, &transferDialog, HC_TRANSFER, hintTransfer },
	{ makeText, 'M', commandDialog, CB_ALWAYS, MK_PLAIN, &makeDialog, HC_MAKE, hintMake },
	{ linkerText, 'L', commandDialog, CB_ALWAYS, MK_PLAIN, &linkerDialog, HC_LINKER, hintLinker },
	{ applicationText, 'A', commandApplication, CB_ALWAYS, MK_PLAIN, 0, HC_APPLICATION, hintApplication },
	{ debuggerText, 'b', commandDebugger, CB_ALWAYS, MK_PLAIN, &debuggerDialog, HC_DEBUGGER, hintDebugger },
	{ directoriesText, 'D', commandDialog, CB_ALWAYS, MK_PLAIN, &directoriesDialog, HC_DIRECTORIES, hintDirectories },
	SEPARATOR,
	{ environmentText, 'E', commandMenu, CB_ALWAYS, MK_PLAIN, &environmentMenu, HC_ENVIRONMENT, hintEnvironment },
	SEPARATOR,
	{ optionsSaveText, 'S', commandSaveOptions, CB_ALWAYS, MK_PLAIN, 0, HC_SAVE_OPTIONS, hintSaveOptions }
};
static menu optionsMenu = MENU(ME_FROM_BAR, menuColours, optionsMenuItems, 11);

static char sizeMoveText[] = "Size/Move       Ctrl-F5";
static char zoomText[] = "Zoom                 F5";
static char tileText[] = "Tile                   ";
static char cascadeText[] = "Cascade                ";
static char nextText[] = "Next                 F6";
static char closeText[] = "Close            Alt-F3";
static char messageText[] = "Message";
static char outputText[] = "Output";
static char watchText[] = "Watch";
static char userScreenText[] = "User screen      Alt-F5";
static char registerText[] = "Register";
static char projectText[] = "Project";
static char projectNotesText[] = "Project notes";
static char listText[] = "List...           Alt-0";
static menuItem windowMenuItems[] = {
	{ sizeMoveText, 'S', commandSizeMove, CB_WINDOW, MK_PLAIN, 0, HC_SIZE_MOVE, hintSizeMove },
	{ zoomText, 'Z', commandZoom, CB_ZOOM, MK_PLAIN, 0, HC_ZOOM, hintZoom },
	{ tileText, 'T', shareOut, CB_WINDOW, MK_PLAIN, 0, HC_TILE, hintTile },
	{ cascadeText, 'a', staggerAll, CB_WINDOW, MK_PLAIN, 0, HC_CASCADE, hintCascade },
	{ nextText, 'x', commandNextWindow, CB_WINDOW, MK_PLAIN, 0, HC_NEXT, hintNext },
	{ closeText, 'C', commandClose, CB_WINDOW, MK_PLAIN, 0, HC_CLOSE, hintClose },
	SEPARATOR,
	{ messageText, 'M', commandMessages, CB_ALWAYS, MK_PLAIN, 0, HC_MESSAGE, hintMessage },
	{ outputText, 'O', commandOutput, CB_ALWAYS, MK_PLAIN, 0, HC_OUTPUT, hintOutput },
	{ watchText, 'W', commandWatches, CB_ALWAYS, MK_PLAIN, 0, HC_WATCH, hintWatch },
	{ userScreenText, 'U', commandUserScreen, CB_ALWAYS, MK_PLAIN, 0, HC_USER_SCREEN, hintUserScreen },
	{ registerText, 'R', commandRegisters, CB_ALWAYS, MK_PLAIN, 0, HC_REGISTER, hintRegister },
	{ projectText, 'P', commandProject, CB_PROJECT, MK_PLAIN, 0, HC_PROJECT, hintProject },
	{ projectNotesText, 'n', commandProjectNotes, CB_PROJECT, MK_PLAIN, 0, HC_PROJECT_NOTES, hintProjectNotes },
	SEPARATOR,
	{ listText, 'L', commandWindowList, CB_ALWAYS, MK_PLAIN, 0, HC_LIST, hintList }
};
static menu windowMenu = MENU(ME_FROM_BAR, menuColours, windowMenuItems, 16);

static char contentsText[] = "Contents";
static char indexText[] = "Index            Shift-F1";
static char topicSearchText[] = "Topic search      Ctrl-F1";
static char previousTopicText[] = "Previous topic     Alt-F1";
static char helpOnHelpText[] = "Help on help";
static menuItem helpMenuItems[] = {
	{ contentsText, 'C', commandContents, CB_ALWAYS, MK_PLAIN, 0, HC_CONTENTS, hintContents },
	{ indexText, 'I', commandIndex, CB_ALWAYS, MK_PLAIN, 0, HC_INDEX, hintIndex },
	{ topicSearchText, 'T', commandTopicSearch, CB_ALWAYS, MK_PLAIN, 0, HC_TOPIC_SEARCH, hintTopicSearch },
	{ previousTopicText, 'P', commandPreviousTopic, CB_ALWAYS, MK_PLAIN, 0, HC_PREVIOUS_TOPIC, hintPreviousTopic },
	{ helpOnHelpText, 'H', commandHelpOnHelp, CB_ALWAYS, MK_PLAIN, 0, HC_HELP_ON_HELP, hintHelpOnHelp }
};
static menu helpMenu = MENU(ME_FROM_BAR, menuColours, helpMenuItems, 5);

static char aboutText[] = "About...";
static char clearDesktopText[] = "Clear desktop";
static char repaintDesktopText[] = "Repaint desktop";
menuItem systemMenuItems[] = {
	{ aboutText, 'A', commandAbout, CB_ALWAYS, MK_PLAIN, 0, HC_ABOUT, hintAbout },
	{ clearDesktopText, 'C', commandClearDesktop, CB_ALWAYS, MK_PLAIN, 0, HC_CLEAR_DESKTOP, hintClearDesktop },
	{ repaintDesktopText, 'R', commandRepaint, CB_ALWAYS, MK_PLAIN, 0, HC_REPAINT_DESKTOP, hintRepaintDesktop },
	SEPARATOR,
	{ transferItems[0], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[1], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[2], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[3], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[4], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[5], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[6], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[7], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[8], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[9], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[10], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[11], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[12], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[13], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[14], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[15], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ transferItems[16], 0, commandTransferTo, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo }
};
menu systemMenu = MENU(ME_FROM_BAR, menuColours, systemMenuItems, 1);

static char systemBarText[] = " \xF0 ";
static char fileBarText[] = " File ";
static char editBarText[] = " Edit ";
static char searchBarText[] = " Search ";
static char runBarText[] = " Run ";
static char compileBarText[] = " Compile ";
static char debugBarText[] = " Debug ";
static char projectBarText[] = " Project ";
static char optionsBarText[] = " Options ";
static char gapBarText[] = "  ";
static char windowBarText[] = " Window ";
static char helpBarText[] = " Help ";
static menuItem mainMenuItems[] = {
	{ systemBarText, '\xF0', commandMenu, CB_ALWAYS, MK_PLAIN, &systemMenu, HC_SYSTEM, hintSystem },
	{ fileBarText, 'F', commandMenu, CB_ALWAYS, MK_PLAIN, &fileMenu, HC_FILE_MENU, hintFileMenu },
	{ editBarText, 'E', commandMenu, CB_ALWAYS, MK_PLAIN, &editMenu, HC_EDIT_MENU, hintEditMenu },
	{ searchBarText, 'S', commandMenu, CB_ALWAYS, MK_PLAIN, &searchMenu, HC_SEARCH_MENU, hintSearchMenu },
	{ runBarText, 'R', commandMenu, CB_ALWAYS, MK_PLAIN, &runMenu, HC_RUN_MENU, hintRunMenu },
	{ compileBarText, 'C', commandMenu, CB_ALWAYS, MK_PLAIN, &compileMenu, HC_COMPILE_MENU, hintCompileMenu },
	{ debugBarText, 'D', commandMenu, CB_ALWAYS, MK_PLAIN, &debugMenu, HC_DEBUG_MENU, hintDebugMenu },
	{ projectBarText, 'P', commandMenu, CB_ALWAYS, MK_PLAIN, &projectMenu, HC_PROJECT_MENU, hintProjectMenu },
	{ optionsBarText, 'O', commandMenu, CB_ALWAYS, MK_PLAIN, &optionsMenu, HC_OPTIONS_MENU, hintOptionsMenu },
	{ gapBarText, 'x', commandNothing, CB_ALWAYS, MK_LINE, 0, 0, 0 },
	{ windowBarText, 'W', commandMenu, CB_ALWAYS, MK_PLAIN, &windowMenu, HC_WINDOW_MENU, hintWindowMenu },
	{ helpBarText, 'H', commandMenu, CB_ALWAYS, MK_PLAIN, &helpMenu, HC_HELP_MENU, hintHelpMenu }
};
menu mainMenu = MENU(ME_BAR, menuBarColours, mainMenuItems, 12);

/* seg058 (0A50) copies one of them to DS:0A97, the second when there are more than 25 lines. Its last two bytes are the column and the width of
   the open item in the bar, which ovr166 puts in; what the 0x11 and 1 are is not known */
char menuLine25[] = { 0, 0x11, 0x11, 0, 0 };
char menuLineMore[] = { 0, 1, 1, 0, 0 };
