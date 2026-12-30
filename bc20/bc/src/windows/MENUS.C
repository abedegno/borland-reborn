/* target: ovr127 */
/* opts: -mm -p -Y -O -Z -d -y -zRMENUS_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* MENUS.C: the menus. Each has the texts of its items, the items, and then the menu itself. A menu that opens from another one stands before it */
#include "DIALOG.H"
#include "SCREEN.H"
#include "SCRCOLRS.H"
#include "MENUS.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "MENUCMDS.H"

#ifdef TC101
extern int printWhole(void);		/* EDBUFFER.C: here it is the command itself */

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
	{ openText, 'O', loadOtherFileCommand, CB_ALWAYS, MK_PLAIN, 0, HC_OPEN, hintOpen },
	{ newText, 'N', createNewSource, CB_ALWAYS, MK_PLAIN, 0, HC_NEW, hintNew },
	{ saveText, 'S', writeFileCommand, CB_SOURCE, MK_PLAIN, 0, HC_SAVE, hintSave },
	{ saveAsText, 'a', writeFileAs, CB_EDITOR, MK_FULL_ONLY, 0, HC_SAVE_AS, hintSaveAs },
	{ saveAllText, 'l', saveChangedFilesCommand, CB_SAVE_ALL, MK_FULL_ONLY, 0, HC_SAVE_ALL, hintSaveAll },
	SEPARATOR,
	{ changeDirText, 'C', commandChdir, CB_ALWAYS, MK_FULL_ONLY, 0, HC_CHANGE_DIR, hintChangeDir },
	{ printText, 'P', printWhole, CB_EDITOR, MK_PLAIN, 0, HC_PRINT, hintPrint },
	{ getInfoText, 'G', showGivenDialog, CB_ALWAYS, MK_PLAIN, &informationDialog, HC_GET_INFO, hintGetInfo },
	{ dosShellText, 'D', shellToDosCommand, CB_ALWAYS, MK_PLAIN, 0, HC_DOS_SHELL, hintDosShell },
	{ quitText, 'Q', quitProgramCommand, CB_ALWAYS, MK_PLAIN, 0, HC_QUIT, hintQuit }
};
static menu fileMenu = MENU(ME_FROM_BAR, menuColours, fileMenuItems, 11);

static char restoreLineText[] = "Restore line";
static char cutText[] = "Cut            Shift-Del";
static char copyText[] = "Copy            Ctrl-Ins";
static char pasteText[] = "Paste          Shift-Ins";
static char showClipboardText[] = "Show clipboard";
static char copyExampleText[] = "Copy example";
static char clearText[] = "Clear           Ctrl-Del";
static menuItem editMenuItems[] = {
	{ restoreLineText, 'R', undoCommand, CB_RESTORE_LINE, MK_PLAIN, 0, HC_UNDO, hintRestoreLine },
	SEPARATOR,
	{ cutText, 't', cutBlock, CB_CUT, MK_PLAIN, 0, HC_CUT, hintCut },
	{ copyText, 'C', copyTextCommand, CB_COPY, MK_PLAIN, 0, HC_COPY, hintCopy },
	{ pasteText, 'P', pasteFromClipboardCommand, CB_PASTE, MK_PLAIN, 0, HC_PASTE, hintPaste },
	{ copyExampleText, 'e', copyFromHelp, CB_COPY_EXAMPLE, MK_PLAIN, 0, HC_COPY_EXAMPLE, hintCopyExample },
	{ showClipboardText, 'S', clipboardWindowCommand, CB_ALWAYS, MK_FULL_ONLY, 0, HC_SHOW_CLIPBOARD, hintShowClipboard },
	SEPARATOR,
	{ clearText, 'l', clearBlock, CB_CUT, MK_PLAIN, 0, HC_CLEAR, hintClear }
};
static menu editMenu = MENU(ME_FROM_BAR, menuColours, editMenuItems, 9);

static char findText[] = "Find...";
static char replaceText[] = "Replace...";
static char searchAgainText[] = "Search again";
static char goToLineNumberText[] = "Go to line number...";
static char previousErrorText[] = "Previous error   Alt-F7";
static char nextErrorText[] = "Next error       Alt-F8";
static char locateFunctionText[] = "Locate function...";
static menuItem searchMenuItems[] = {
	{ findText, 'F', searchForStringCommand, CB_EDITOR, MK_PLAIN, 0, HC_FIND, hintFind },
	{ replaceText, 'R', commandSearchReplace, CB_EDITOR, MK_PLAIN, 0, HC_REPLACE, hintReplace },
	{ searchAgainText, 'S', commandRepeatFind, CB_EDITOR, MK_PLAIN, 0, HC_SEARCH_AGAIN, hintSearchAgain },
	{ goToLineNumberText, 'G', askForLineNumber, CB_EDITOR, MK_PLAIN, 0, HC_GO_TO_LINE_NUMBER, hintGoToLineNumber },
	{ previousErrorText, 'P', commandPreviousError, CB_PREVIOUS_ERROR, MK_PLAIN, 0, HC_PREVIOUS_ERROR, hintPreviousError },
	{ nextErrorText, 'N', showMessageAfter, CB_NEXT_ERROR, MK_PLAIN, 0, HC_NEXT_ERROR, hintNextError },
	{ locateFunctionText, 'L', showAFunction, CB_DEBUGGING, MK_PLAIN, 0, HC_LOCATE_FUNCTION, hintLocateFunction }
};
static menu searchMenu = MENU(ME_FROM_BAR, menuColours, searchMenuItems, 7);

static char runText[] = "Run            Ctrl-F9";
static char programResetText[] = "Program reset  Ctrl-F2";
static char goToCursorText[] = "Go to cursor        F4";
static char traceIntoText[] = "Trace into          F7";
static char stepOverText[] = "Step over           F8";
static char argumentsText[] = "Arguments...";
static menuItem runMenuItems[] = {
	{ runText, 'R', runCommand, CB_RUN, MK_PLAIN, 0, HC_RUN, hintRun },
	{ programResetText, 'P', resetCommand, CB_DEBUGGING, MK_PLAIN, 0, HC_PROGRAM_RESET, hintProgramReset },
	{ goToCursorText, 'G', runUntilCursor, CB_SOURCE, MK_PLAIN, 0, HC_GO_TO_CURSOR, hintGoToCursor },
	{ traceIntoText, 'T', traceIntoCallsCommand, CB_RUN, MK_PLAIN, 0, HC_TRACE_INTO, hintTraceInto },
	{ stepOverText, 'S', stepOverFunction, CB_RUN, MK_PLAIN, 0, HC_STEP_OVER, hintStepOver },
	{ argumentsText, 'A', showGivenDialog, CB_ALWAYS, MK_PLAIN, &argumentsDialog, HC_ARGUMENTS, hintArguments }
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
	{ compileToObjText, 'C', compileOnTop, CB_SOURCE, MK_SHOWS | MK_FULL_ONLY, &objectFileShown, HC_COMPILE_TO_OBJ, hintCompileToObj },
	{ makeExeFileText, 'M', makeProgram, CB_MAKE, MK_SHOWS, &makeTargetShown, HC_MAKE_EXE_FILE, hintMakeExeFile },
	{ linkExeFileText, 'L', linkProgram, CB_MAKE, MK_FULL_ONLY, 0, HC_LINK_EXE_FILE, hintLinkExeFile },
	{ buildAllText, 'B', buildAll, CB_MAKE, MK_PLAIN, 0, HC_BUILD_ALL, hintBuildAll },
	{ emptyText, 0, doSeparatorCommand, CB_ALWAYS, MK_LINE | MK_FULL_ONLY, 0, 0, 0 },
	{ removeMessagesText, 'R', removeMessages, CB_MESSAGES, MK_FULL_ONLY, 0, HC_REMOVE_MESSAGES, hintRemoveMessages }
};
static menu compileMenu = MENU(ME_FROM_BAR, menuColours, compileMenuItems, 6);

static char codeGenerationText[] = "Code generation...";
static char cppOptionsText[] = "C++ options...";
static char optimizationsText[] = "Optimizations...";
static char sourceText[] = "Source...";
static char messagesText[] = "Messages...";
static char namesText[] = "Names...";
static menuItem compilerMenuItems[] = {
	{ codeGenerationText, 'C', showGivenDialog, CB_ALWAYS, MK_SHORT_ONLY, &shortCodeGenDialog, HC_CODE_GENERATION, hintCodeGeneration },
	{ codeGenerationText, 'C', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &codeGenDialog, HC_CODE_GENERATION, hintCodeGeneration },
	{ cppOptionsText, '+', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &cppDialog, HC_CPP_OPTIONS, hintCppOptions },
	{ optimizationsText, 'O', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &optimizeDialog, HC_OPTIMIZATIONS, hintOptimizations },
	{ sourceText, 'S', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &sourceDialog, HC_SOURCE, hintSource },
	{ messagesText, 'M', showGivenDialog, CB_ALWAYS, MK_SHORT_ONLY, &shortMessagesDialog, HC_MESSAGES, hintMessages },
	{ messagesText, 'M', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &messagesDialog, HC_MESSAGES, hintMessages },
	{ namesText, 'N', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &namesDialog, HC_NAMES, hintNames }
};
static menu compilerMenu = MENU(ME_FROM_MENU, submenuColours, compilerMenuItems, 8);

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
	{ evaluateModifyText, 'E', evaluateCommand, CB_ALWAYS, MK_PLAIN, &evaluateDialog, HC_EVALUATE_MODIFY, hintEvaluateModify },
	{ callStackText, 'C', showActiveCallsCommand, CB_CALL_STACK, MK_PLAIN, 0, HC_CALL_STACK, hintCallStack },
	{ watchesText, 'W', commandMenu, CB_ALWAYS, MK_PLAIN, &watchesMenu, HC_WATCHES, hintWatches },
	{ toggleBreakpointText, 'T', commandToggleBreakpoint, CB_SOURCE, MK_PLAIN, 0, HC_TOGGLE_BREAKPOINT, hintToggleBreakpoint },
	{ breakpointsText, 'B', commandBreakpointList, CB_ALWAYS, MK_PLAIN, &breakpointsDialog, HC_BREAKPOINTS, hintBreakpoints }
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
	{ localOptionsText, 'L', commandOptionsOfItem, CB_DELETE_ITEM, MK_FULL_ONLY, 0, HC_LOCAL_OPTIONS, hintLocalOptions },
	{ includeFilesText, 'I', commandShowIncludes, CB_INCLUDES, MK_PLAIN, 0, HC_INCLUDE_FILES, hintIncludeFiles }
};
static menu projectMenu = MENU(ME_FROM_BAR, menuColours, projectMenuItems, 7);

static char preferencesText[] = "Preferences...";
static char editorText[] = "Editor...";
static char mouseText[] = "Mouse...";
static menuItem environmentMenuItems[] = {
	{ preferencesText, 'P', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &preferencesDialog, HC_PREFERENCES, hintPreferences },
	{ preferencesText, 'P', showGivenDialog, CB_ALWAYS, MK_SHORT_ONLY, &shortPreferencesDialog, HC_PREFERENCES, hintPreferences },
	{ editorText, 'E', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &editorDialog, HC_EDITOR, hintEditor },
	{ mouseText, 'M', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &mouseDialog, HC_MOUSE, hintMouse }
};
static menu environmentMenu = MENU(ME_FROM_MENU, submenuColours, environmentMenuItems, 4);

static char fullMenusOffText[] = "Full menus      Off";
static char fullMenusOnText[] = "Full menus       On";
static char compilerText[] = "Compiler          \x10";
static char transferText[] = "Transfer...";
static char makeText[] = "Make...";
static char linkerText[] = "Linker...";
static char debuggerText[] = "Debugger...";
static char directoriesText[] = "Directories...";
static char environmentText[] = "Environment       \x10";
static char optionsSaveText[] = "Save...";
static char shortSaveText[] = "Save";
static menuItem optionsMenuItems[] = {
	{ fullMenusOffText, 'F', fullMenusCommand, CB_ALWAYS, MK_SHORT_ONLY, 0, HC_FULL_MENUS, hintFullMenus },
	{ fullMenusOnText, 'F', shortMenusCommand, CB_ALWAYS, MK_FULL_ONLY, 0, HC_FULL_MENUS, hintFullMenus },
	SEPARATOR,
	{ compilerText, 'C', commandMenu, CB_ALWAYS, MK_PLAIN, &compilerMenu, HC_COMPILER, hintCompiler },
	{ transferText, 'T', changeTransfers, CB_ALWAYS, MK_FULL_ONLY, &transferDialog, HC_TRANSFER, hintTransfer },
	{ makeText, 'M', showGivenDialog, CB_ALWAYS, MK_PLAIN, &makeDialog, HC_MAKE, hintMake },
	{ linkerText, 'L', showGivenDialog, CB_ALWAYS, MK_FULL_ONLY, &linkerDialog, HC_LINKER, hintLinker },
	{ debuggerText, 'b', commandDebugSetup, CB_ALWAYS, MK_FULL_ONLY, &debuggerDialog, HC_DEBUGGER, hintDebugger },
	{ directoriesText, 'D', showGivenDialog, CB_ALWAYS, MK_PLAIN, &directoriesDialog, HC_DIRECTORIES, hintDirectories },
	SEPARATOR,
	{ environmentText, 'E', commandMenu, CB_ALWAYS, MK_PLAIN, &environmentMenu, HC_ENVIRONMENT, hintEnvironment },
	SEPARATOR,
	{ optionsSaveText, 'S', commandSaveOptions, CB_ALWAYS, MK_FULL_ONLY, 0, HC_SAVE_OPTIONS, hintSaveOptions },
	{ shortSaveText, 'S', commandSaveOptions, CB_ALWAYS, MK_SHORT_ONLY, 0, HC_SAVE_OPTIONS, hintSaveOptions }
};
static menu optionsMenu = MENU(ME_FROM_BAR, menuColours, optionsMenuItems, 14);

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
	{ sizeMoveText, 'S', sizeMoveCommand, CB_WINDOW, MK_PLAIN, 0, HC_SIZE_MOVE, hintSizeMove },
	{ zoomText, 'Z', zoomThisWindowCommand, CB_ZOOM, MK_PLAIN, 0, HC_ZOOM, hintZoom },
	{ tileText, 'T', shareOut, CB_WINDOW, MK_PLAIN, 0, HC_TILE, hintTile },
	{ cascadeText, 'a', staggerAll, CB_WINDOW, MK_PLAIN, 0, HC_CASCADE, hintCascade },
	{ nextText, 'x', takeNextWindowCommand, CB_WINDOW, MK_PLAIN, 0, HC_NEXT, hintNext },
	{ closeText, 'C', closeActiveWindowCommand, CB_WINDOW, MK_PLAIN, 0, HC_CLOSE, hintClose },
	SEPARATOR,
	{ messageText, 'M', openMessages, CB_ALWAYS, MK_PLAIN, 0, HC_MESSAGE, hintMessage },
	{ outputText, 'O', commandOutputPage, CB_ALWAYS, MK_PLAIN, 0, HC_OUTPUT, hintOutput },
	{ watchText, 'W', watchWindowCommand, CB_ALWAYS, MK_PLAIN, 0, HC_WATCH, hintWatch },
	{ userScreenText, 'U', showUserScreenCommand, CB_ALWAYS, MK_PLAIN, 0, HC_USER_SCREEN, hintUserScreen },
	{ registerText, 'R', commandRegisters, CB_ALWAYS, MK_FULL_ONLY, 0, HC_REGISTER, hintRegister },
	{ projectText, 'P', commandProjectItems, CB_PROJECT, MK_PLAIN, 0, HC_PROJECT, hintProject },
	{ projectNotesText, 'n', commandNotes, CB_PROJECT, MK_FULL_ONLY, 0, HC_PROJECT_NOTES, hintProjectNotes },
	SEPARATOR,
	{ listText, 'L', commandListWindows, CB_ALWAYS, MK_PLAIN, 0, HC_LIST, hintList }
};
static menu windowMenu = MENU(ME_FROM_BAR, menuColours, windowMenuItems, 16);

static char contentsText[] = "Contents";
static char indexText[] = "Index            Shift-F1";
static char topicSearchText[] = "Topic search      Ctrl-F1";
static char previousTopicText[] = "Previous topic     Alt-F1";
static char helpOnHelpText[] = "Help on help";
static menuItem helpMenuItems[] = {
	{ contentsText, 'C', askTableOfContentsCommand, CB_ALWAYS, MK_PLAIN, 0, HC_CONTENTS, hintContents },
	{ indexText, 'I', showHelpIndexCommand, CB_ALWAYS, MK_PLAIN, 0, HC_INDEX, hintIndex },
	{ topicSearchText, 'T', findTopicCommand, CB_ALWAYS, MK_PLAIN, 0, HC_TOPIC_SEARCH, hintTopicSearch },
	{ previousTopicText, 'P', lastTopicCommand, CB_ALWAYS, MK_PLAIN, 0, HC_PREVIOUS_TOPIC, hintPreviousTopic },
	{ helpOnHelpText, 'H', openAboutHelpCommand, CB_ALWAYS, MK_PLAIN, 0, HC_HELP_ON_HELP, hintHelpOnHelp }
};
static menu helpMenu = MENU(ME_FROM_BAR, menuColours, helpMenuItems, 5);

static char aboutText[] = "About...";
static char clearDesktopText[] = "Clear desktop";
static char repaintDesktopText[] = "Repaint desktop";
menuItem systemMenuItems[] = {
	{ aboutText, 'A', commandAbout, CB_ALWAYS, MK_PLAIN, 0, HC_ABOUT, hintAbout },
	{ clearDesktopText, 'C', emptyAllWindowsCommand, CB_ALWAYS, MK_PLAIN, 0, HC_CLEAR_DESKTOP, hintClearDesktop },
	{ repaintDesktopText, 'R', repaintWholeScreenCommand, CB_ALWAYS, MK_PLAIN, 0, HC_REPAINT_DESKTOP, hintRepaintDesktop },
	SEPARATOR,
	{ menuNames[0], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[1], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[2], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[3], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[4], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[5], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[6], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[7], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[8], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[9], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[10], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[11], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[12], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[13], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[14], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[15], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[16], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo }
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
	{ gapBarText, 'x', doSeparatorCommand, CB_ALWAYS, MK_LINE, 0, 0, 0 },
	{ windowBarText, 'W', commandMenu, CB_ALWAYS, MK_PLAIN, &windowMenu, HC_WINDOW_MENU, hintWindowMenu },
	{ helpBarText, 'H', commandMenu, CB_ALWAYS, MK_PLAIN, &helpMenu, HC_HELP_MENU, hintHelpMenu }
};
menu mainMenu = MENU(ME_BAR, menuBarColours, mainMenuItems, 12);

#else		/* TC101 */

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
	{ openText, 'O', loadOtherFileCommand, CB_ALWAYS, MK_PLAIN, 0, HC_OPEN, hintOpen },
	{ newText, 'N', createNewSource, CB_ALWAYS, MK_PLAIN, 0, HC_NEW, hintNew },
	{ saveText, 'S', writeFileCommand, CB_EDITOR, MK_PLAIN, 0, HC_SAVE, hintSave },
	{ saveAsText, 'a', writeFileAs, CB_EDITOR, MK_PLAIN, 0, HC_SAVE_AS, hintSaveAs },
	{ saveAllText, 'l', saveChangedFilesCommand, CB_SAVE_ALL, MK_PLAIN, 0, HC_SAVE_ALL, hintSaveAll },
	SEPARATOR,
	{ changeDirText, 'C', commandChdir, CB_ALWAYS, MK_PLAIN, 0, HC_CHANGE_DIR, hintChangeDir },
	{ printText, 'P', commandPrintActive, CB_PRINT, MK_PLAIN, 0, HC_PRINT, hintPrint },
	{ getInfoText, 'G', showGivenDialog, CB_ALWAYS, MK_PLAIN, &informationDialog, HC_GET_INFO, hintGetInfo },
	{ dosShellText, 'D', shellToDosCommand, CB_ALWAYS, MK_PLAIN, 0, HC_DOS_SHELL, hintDosShell },
	{ quitText, 'Q', quitProgramCommand, CB_ALWAYS, MK_PLAIN, 0, HC_QUIT, hintQuit }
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
	{ undoText, 'U', undoCommand, CB_UNDO, MK_PLAIN, 0, HC_UNDO, hintUndo },
	{ redoText, 'R', redoChangeCommand, CB_REDO, MK_PLAIN, 0, HC_REDO, hintRedo },
	SEPARATOR,
	{ cutText, 't', cutBlock, CB_CUT, MK_PLAIN, 0, HC_CUT, hintCut },
	{ copyText, 'C', copyTextCommand, CB_COPY, MK_PLAIN, 0, HC_COPY, hintCopy },
	{ pasteText, 'P', pasteFromClipboardCommand, CB_PASTE, MK_PLAIN, 0, HC_PASTE, hintPaste },
	{ copyExampleText, 'e', copyFromHelp, CB_COPY_EXAMPLE, MK_PLAIN, 0, HC_COPY_EXAMPLE, hintCopyExample },
	{ showClipboardText, 'S', clipboardWindowCommand, CB_ALWAYS, MK_PLAIN, 0, HC_SHOW_CLIPBOARD, hintShowClipboard },
	SEPARATOR,
	{ clearText, 'l', clearBlock, CB_CUT, MK_PLAIN, 0, HC_CLEAR, hintClear }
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
	{ findText, 'F', searchForStringCommand, CB_EDITOR, MK_PLAIN, 0, HC_FIND, hintFind },
	{ replaceText, 'R', commandSearchReplace, CB_EDITOR, MK_PLAIN, 0, HC_REPLACE, hintReplace },
	{ searchAgainText, 'S', commandRepeatFind, CB_EDITOR, MK_PLAIN, 0, HC_SEARCH_AGAIN, hintSearchAgain },
	{ goToLineNumberText, 'G', askForLineNumber, CB_EDITOR, MK_PLAIN, 0, HC_GO_TO_LINE_NUMBER, hintGoToLineNumber },
	{ previousErrorText, 'P', commandPreviousError, CB_PREVIOUS_ERROR, MK_PLAIN, 0, HC_PREVIOUS_ERROR, hintPreviousError },
	{ nextErrorText, 'N', showMessageAfter, CB_NEXT_ERROR, MK_PLAIN, 0, HC_NEXT_ERROR, hintNextError },
	{ locateFunctionText, 'L', showAFunction, CB_DEBUGGING, MK_PLAIN, 0, HC_LOCATE_FUNCTION, hintLocateFunction }
};
static menu searchMenu = MENU(ME_FROM_BAR, menuColours, searchMenuItems, 7);

static char runText[] = "Run            Ctrl-F9";
static char programResetText[] = "Program reset  Ctrl-F2";
static char goToCursorText[] = "Go to cursor        F4";
static char traceIntoText[] = "Trace into          F7";
static char stepOverText[] = "Step over           F8";
static char argumentsText[] = "Arguments...";
static menuItem runMenuItems[] = {
	{ runText, 'R', runCommand, CB_RUN, MK_PLAIN, 0, HC_RUN, hintRun },
	{ programResetText, 'P', resetCommand, CB_DEBUGGING, MK_PLAIN, 0, HC_PROGRAM_RESET, hintProgramReset },
	{ goToCursorText, 'G', runUntilCursor, CB_SOURCE, MK_PLAIN, 0, HC_GO_TO_CURSOR, hintGoToCursor },
	{ traceIntoText, 'T', traceIntoCallsCommand, CB_RUN, MK_PLAIN, 0, HC_TRACE_INTO, hintTraceInto },
	{ stepOverText, 'S', stepOverFunction, CB_RUN, MK_PLAIN, 0, HC_STEP_OVER, hintStepOver },
	{ argumentsText, 'A', showGivenDialog, CB_ALWAYS, MK_PLAIN, &argumentsDialog, HC_ARGUMENTS, hintArguments }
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
	{ codeGenerationText, 'C', showGivenDialog, CB_ALWAYS, MK_PLAIN, &codeGenDialog, HC_CODE_GENERATION, hintCodeGeneration },
	{ entryExitCodeText, 'E', showGivenDialog, CB_ALWAYS, MK_PLAIN, &prologDialog, HC_ENTRY_EXIT_CODE, hintEntryExitCode },
	{ cppOptionsText, '+', showGivenDialog, CB_ALWAYS, MK_PLAIN, &cppDialog, HC_CPP_OPTIONS, hintCppOptions },
	{ optimizationsText, 'O', showGivenDialog, CB_ALWAYS, MK_PLAIN, &optimizeDialog, HC_OPTIMIZATIONS, hintOptimizations },
	{ sourceText, 'S', showGivenDialog, CB_ALWAYS, MK_PLAIN, &sourceDialog, HC_SOURCE, hintSource },
	{ messagesText, 'M', showGivenDialog, CB_ALWAYS, MK_PLAIN, &messagesDialog, HC_MESSAGES, hintMessages },
	{ namesText, 'N', showGivenDialog, CB_ALWAYS, MK_PLAIN, &namesDialog, HC_NAMES, hintNames }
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
	{ evaluateModifyText, 'E', evaluateCommand, CB_ALWAYS, MK_PLAIN, &evaluateDialog, HC_EVALUATE_MODIFY, hintEvaluateModify },
	{ callStackText, 'C', showActiveCallsCommand, CB_CALL_STACK, MK_PLAIN, 0, HC_CALL_STACK, hintCallStack },
	{ watchesText, 'W', commandMenu, CB_ALWAYS, MK_PLAIN, &watchesMenu, HC_WATCHES, hintWatches },
	{ toggleBreakpointText, 'T', commandToggleBreakpoint, CB_SOURCE, MK_PLAIN, 0, HC_TOGGLE_BREAKPOINT, hintToggleBreakpoint },
	{ breakpointsText, 'B', commandBreakpointList, CB_ALWAYS, MK_PLAIN, &breakpointsDialog, HC_BREAKPOINTS, hintBreakpoints }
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
	{ localOptionsText, 'L', commandOptionsOfItem, CB_DELETE_ITEM, MK_PLAIN, 0, HC_LOCAL_OPTIONS, hintLocalOptions },
	{ includeFilesText, 'I', commandShowIncludes, CB_INCLUDES, MK_PLAIN, 0, HC_INCLUDE_FILES, hintIncludeFiles }
};
static menu projectMenu = MENU(ME_FROM_BAR, menuColours, projectMenuItems, 7);

static char preferencesText[] = "Preferences...";
static char editorText[] = "Editor...";
static char mouseText[] = "Mouse...";
static char desktopText[] = "Desktop...";
static menuItem environmentMenuItems[] = {
	{ preferencesText, 'P', showGivenDialog, CB_ALWAYS, MK_PLAIN, &preferencesDialog, HC_PREFERENCES, hintPreferences },
	{ editorText, 'E', showGivenDialog, CB_ALWAYS, MK_PLAIN, &editorDialog, HC_EDITOR, hintEditor },
	{ mouseText, 'M', showGivenDialog, CB_ALWAYS, MK_PLAIN, &mouseDialog, HC_MOUSE, hintMouse },
	{ desktopText, 'D', showGivenDialog, CB_ALWAYS, MK_PLAIN, &desktopDialog, HC_DESKTOP, hintDesktop }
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
	{ transferText, 'T', changeTransfers, CB_ALWAYS, MK_PLAIN, &transferDialog, HC_TRANSFER, hintTransfer },
	{ makeText, 'M', showGivenDialog, CB_ALWAYS, MK_PLAIN, &makeDialog, HC_MAKE, hintMake },
	{ linkerText, 'L', showGivenDialog, CB_ALWAYS, MK_PLAIN, &linkerDialog, HC_LINKER, hintLinker },
	{ applicationText, 'A', commandApplication, CB_ALWAYS, MK_PLAIN, 0, HC_APPLICATION, hintApplication },
	{ debuggerText, 'b', commandDebugSetup, CB_ALWAYS, MK_PLAIN, &debuggerDialog, HC_DEBUGGER, hintDebugger },
	{ directoriesText, 'D', showGivenDialog, CB_ALWAYS, MK_PLAIN, &directoriesDialog, HC_DIRECTORIES, hintDirectories },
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
	{ sizeMoveText, 'S', sizeMoveCommand, CB_WINDOW, MK_PLAIN, 0, HC_SIZE_MOVE, hintSizeMove },
	{ zoomText, 'Z', zoomThisWindowCommand, CB_ZOOM, MK_PLAIN, 0, HC_ZOOM, hintZoom },
	{ tileText, 'T', shareOut, CB_WINDOW, MK_PLAIN, 0, HC_TILE, hintTile },
	{ cascadeText, 'a', staggerAll, CB_WINDOW, MK_PLAIN, 0, HC_CASCADE, hintCascade },
	{ nextText, 'x', takeNextWindowCommand, CB_WINDOW, MK_PLAIN, 0, HC_NEXT, hintNext },
	{ closeText, 'C', closeActiveWindowCommand, CB_WINDOW, MK_PLAIN, 0, HC_CLOSE, hintClose },
	SEPARATOR,
	{ messageText, 'M', openMessages, CB_ALWAYS, MK_PLAIN, 0, HC_MESSAGE, hintMessage },
	{ outputText, 'O', commandOutputPage, CB_ALWAYS, MK_PLAIN, 0, HC_OUTPUT, hintOutput },
	{ watchText, 'W', watchWindowCommand, CB_ALWAYS, MK_PLAIN, 0, HC_WATCH, hintWatch },
	{ userScreenText, 'U', showUserScreenCommand, CB_ALWAYS, MK_PLAIN, 0, HC_USER_SCREEN, hintUserScreen },
	{ registerText, 'R', commandRegisters, CB_ALWAYS, MK_PLAIN, 0, HC_REGISTER, hintRegister },
	{ projectText, 'P', commandProjectItems, CB_PROJECT, MK_PLAIN, 0, HC_PROJECT, hintProject },
	{ projectNotesText, 'n', commandNotes, CB_PROJECT, MK_PLAIN, 0, HC_PROJECT_NOTES, hintProjectNotes },
	SEPARATOR,
	{ listText, 'L', commandListWindows, CB_ALWAYS, MK_PLAIN, 0, HC_LIST, hintList }
};
static menu windowMenu = MENU(ME_FROM_BAR, menuColours, windowMenuItems, 16);

static char contentsText[] = "Contents";
static char indexText[] = "Index            Shift-F1";
static char topicSearchText[] = "Topic search      Ctrl-F1";
static char previousTopicText[] = "Previous topic     Alt-F1";
static char helpOnHelpText[] = "Help on help";
static menuItem helpMenuItems[] = {
	{ contentsText, 'C', askTableOfContentsCommand, CB_ALWAYS, MK_PLAIN, 0, HC_CONTENTS, hintContents },
	{ indexText, 'I', showHelpIndexCommand, CB_ALWAYS, MK_PLAIN, 0, HC_INDEX, hintIndex },
	{ topicSearchText, 'T', findTopicCommand, CB_ALWAYS, MK_PLAIN, 0, HC_TOPIC_SEARCH, hintTopicSearch },
	{ previousTopicText, 'P', lastTopicCommand, CB_ALWAYS, MK_PLAIN, 0, HC_PREVIOUS_TOPIC, hintPreviousTopic },
	{ helpOnHelpText, 'H', openAboutHelpCommand, CB_ALWAYS, MK_PLAIN, 0, HC_HELP_ON_HELP, hintHelpOnHelp }
};
static menu helpMenu = MENU(ME_FROM_BAR, menuColours, helpMenuItems, 5);

static char aboutText[] = "About...";
static char clearDesktopText[] = "Clear desktop";
static char repaintDesktopText[] = "Repaint desktop";
menuItem systemMenuItems[] = {
	{ aboutText, 'A', commandAbout, CB_ALWAYS, MK_PLAIN, 0, HC_ABOUT, hintAbout },
	{ clearDesktopText, 'C', emptyAllWindowsCommand, CB_ALWAYS, MK_PLAIN, 0, HC_CLEAR_DESKTOP, hintClearDesktop },
	{ repaintDesktopText, 'R', repaintWholeScreenCommand, CB_ALWAYS, MK_PLAIN, 0, HC_REPAINT_DESKTOP, hintRepaintDesktop },
	SEPARATOR,
	{ menuNames[0], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[1], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[2], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[3], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[4], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[5], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[6], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[7], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[8], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[9], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[10], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[11], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[12], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[13], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[14], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[15], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo },
	{ menuNames[16], 0, commandRunTransfer, CB_ALWAYS, MK_PLAIN, 0, HC_TRANSFER_TO, hintTransferTo }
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
	{ gapBarText, 'x', doSeparatorCommand, CB_ALWAYS, MK_LINE, 0, 0, 0 },
	{ windowBarText, 'W', commandMenu, CB_ALWAYS, MK_PLAIN, &windowMenu, HC_WINDOW_MENU, hintWindowMenu },
	{ helpBarText, 'H', commandMenu, CB_ALWAYS, MK_PLAIN, &helpMenu, HC_HELP_MENU, hintHelpMenu }
};
menu mainMenu = MENU(ME_BAR, menuBarColours, mainMenuItems, 12);

#endif

/* drawDesktop() (VIDEO.C) copies one of them to menuLine, the second when there are more than 25 lines */
struct menuLook menuLine25 = { 0, WIDE_BORDER + 1, WIDE_BORDER + 1 };
struct menuLook menuLineMore = { 0, 1, 1 };
