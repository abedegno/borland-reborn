/* in 3.0: 81 at 0000 */
/* opts in 3.0: -mm -zRMENUS_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* MENUS.C: the menus. Each has the texts of its items, the items, and then the menu itself. A menu that opens from another one stands before it.
   An item with MK_SHORT_ONLY shows with the command set Alternate, one with MK_FULL_ONLY with CUA */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "IDEMAIN.H"
#include "IDEWIN.H"
#include "MENUCMDS.H"
#include "MENUS.H"
#include "PICKCOLR.H"
#include "STARTDLG.H"
#include "SCREEN.H"

static char newText[] = "New";
static char openText[] = "Open...      F3";
static char fileMenuOpenText[] = "Open...";
static char saveText[] = "Save         F2";
static char shortSaveText[] = "Save";
static char saveAsText[] = "Save as...";
static char saveAllText[] = "Save all";
static char changeDirText[] = "Change dir...";
static char filePrintText[] = "Print";
static char dosShellText[] = "DOS shell";
static char quitText[] = "Quit      Alt+X";
static char exitText[] = "Exit      Alt+F4";
static menuItem fileMenuItems[] = {
	{ newText, 'N', createNewSource, CB_ALWAYS, MK_PLAIN, 0, HC_NEW, hintNew },
	{ openText, 'O', loadOtherFileCommand, CB_ALWAYS, MK_SHORT_ONLY, 0, HC_OPEN, hintOpen },
	{ fileMenuOpenText, 'O', loadOtherFileCommand, CB_ALWAYS, MK_FULL_ONLY, 0, HC_OPEN, hintOpen },
	{ saveText, 'S', writeFileCommand, CB_EDITOR, MK_SHORT_ONLY, 0, HC_SAVE, hintSave },
	{ shortSaveText, 'S', writeFileCommand, CB_EDITOR, MK_FULL_ONLY, 0, HC_SAVE, hintSave },
	{ saveAsText, 'a', writeFileAs, CB_EDITOR, MK_PLAIN, 0, HC_SAVE_AS, hintSaveAs },
	{ saveAllText, 'l', saveChangedFilesCommand, CB_SAVE_ALL, MK_PLAIN, 0, HC_SAVE_ALL, hintSaveAll },
	SEPARATOR,
	{ changeDirText, 'C', commandChdir, CB_ALWAYS, MK_PLAIN, 0, HC_CHANGE_DIR, hintChangeDir },
	{ filePrintText, 'P', commandPrintActive, CB_PRINT, MK_PLAIN, 0, HC_PRINT, hintPrint },
	{ dosShellText, 'D', shellToDosCommand, CB_ALWAYS, MK_PLAIN, 0, HC_DOS_SHELL, hintDosShell },
	SEPARATOR,
	{ quitText, 'Q', quitProgramCommand, CB_ALWAYS, MK_SHORT_ONLY, 0, HC_QUIT, hintQuit },
	{ exitText, 'x', quitProgramCommand, CB_ALWAYS, MK_FULL_ONLY, 0, HC_QUIT, hintQuit }
};
static menu fileMenu = MENU(ME_FROM_BAR, menuColours, fileMenuItems, 14);

static char undoText[] = "Undo            Alt+BkSp";
static char redoText[] = "Redo      Shift+Alt+BkSp";
static char cutText[] = "Cut            Shift+Del";
static char editCopyText[] = "Copy            Ctrl+Ins";
static char pasteText[] = "Paste          Shift+Ins";
static char editClearText[] = "Clear           Ctrl+Del";
static char showClipboardText[] = "Show clipboard";
static char copyExampleText[] = "Copy example";
static menuItem editMenuItems[] = {
	{ undoText, 'U', undoCommand, CB_UNDO, MK_PLAIN, 0, HC_UNDO, hintUndo },
	{ redoText, 'R', redoChangeCommand, CB_REDO, MK_PLAIN, 0, HC_REDO, hintRedo },
	SEPARATOR,
	{ cutText, 't', cutBlock, CB_CUT, MK_PLAIN, 0, HC_CUT, hintCut },
	{ editCopyText, 'C', copyTextCommand, CB_COPY, MK_PLAIN, 0, HC_COPY, hintCopy },
	{ pasteText, 'P', pasteFromClipboardCommand, CB_PASTE, MK_PLAIN, 0, HC_PASTE, hintPaste },
	{ editClearText, 'l', clearBlock, CB_CUT, MK_PLAIN, 0, HC_CLEAR, hintClear },
	{ copyExampleText, 'e', copyFromHelp, CB_COPY_EXAMPLE, MK_PLAIN, 0, HC_COPY_EXAMPLE, hintCopyExample },
	SEPARATOR,
	{ showClipboardText, 'S', clipboardWindowCommand, CB_ALWAYS, MK_PLAIN, 0, HC_SHOW_CLIPBOARD, hintShowClipboard }
};
static menu editMenu = MENU(ME_FROM_BAR, menuColours, editMenuItems, 10);

static char findText[] = "Find...";
static char replaceText[] = "Replace...";
static char searchAgainText[] = "Search again       Ctrl+L";
static char searchAgainF3Text[] = "Search again           F3";
static char goToLineNumberText[] = "Go to line number...";
static char previousErrorText[] = "Previous error     Alt+F7";
static char nextErrorText[] = "Next error         Alt+F8";
static char locateFunctionText[] = "Locate function...";
static menuItem searchMenuItems[] = {
	{ findText, 'F', searchForStringCommand, CB_EDITOR, MK_PLAIN, 0, HC_FIND, hintFind },
	{ replaceText, 'R', commandSearchReplace, CB_EDITOR, MK_PLAIN, 0, HC_REPLACE, hintReplace },
	{ searchAgainText, 'S', commandRepeatFind, CB_EDITOR, MK_SHORT_ONLY, 0, HC_SEARCH_AGAIN, hintSearchAgain },
	{ searchAgainF3Text, 'S', commandRepeatFind, CB_EDITOR, MK_FULL_ONLY, 0, HC_SEARCH_AGAIN, hintSearchAgain },
	SEPARATOR,
	{ goToLineNumberText, 'G', askForLineNumber, CB_EDITOR, MK_PLAIN, 0, HC_GO_TO_LINE_NUMBER, hintGoToLineNumber },
	{ previousErrorText, 'P', commandPreviousError, CB_PREVIOUS_ERROR, MK_PLAIN, 0, HC_PREVIOUS_ERROR, hintPreviousError },
	{ nextErrorText, 'N', showMessageAfter, CB_NEXT_ERROR, MK_PLAIN, 0, HC_NEXT_ERROR, hintNextError },
	{ locateFunctionText, 'L', showAFunction, CB_DEBUGGING, MK_PLAIN, 0, HC_LOCATE_FUNCTION, hintLocateFunction }
};
static menu searchMenu = MENU(ME_FROM_BAR, menuColours, searchMenuItems, 9);

static char runText[] = "Run             Ctrl+F9";
static char programResetText[] = "Program reset   Ctrl+F2";
static char goToCursorText[] = "Go to cursor         F4";
static char runMenuGoToCursorText[] = "Go to cursor           ";
static char traceIntoText[] = "Trace into           F7";
static char stepOverText[] = "Step over            F8";
static char argumentsText[] = "Arguments...";
static menuItem runMenuItems[] = {
	{ runText, 'R', runCommand, CB_RUN, MK_PLAIN, 0, HC_RUN, hintRun },
	{ programResetText, 'P', resetCommand, CB_DEBUGGING, MK_PLAIN, 0, HC_PROGRAM_RESET, hintProgramReset },
	{ goToCursorText, 'G', runUntilCursor, CB_SOURCE, MK_SHORT_ONLY, 0, HC_GO_TO_CURSOR, hintGoToCursor },
	{ runMenuGoToCursorText, 'G', runUntilCursor, CB_SOURCE, MK_FULL_ONLY, 0, HC_GO_TO_CURSOR, hintGoToCursor },
	{ traceIntoText, 'T', traceIntoCallsCommand, CB_RUN, MK_PLAIN, 0, HC_TRACE_INTO, hintTraceInto },
	{ stepOverText, 'S', stepOverFunction, CB_RUN, MK_PLAIN, 0, HC_STEP_OVER, hintStepOver },
	{ argumentsText, 'A', showGivenDialog, CB_ALWAYS, MK_PLAIN, &argumentsDialog, HC_ARGUMENTS, hintArguments }
};
static menu runMenu = MENU(ME_FROM_BAR, menuColours, runMenuItems, 7);

static char compileText[] = "Compile         Alt+F9";
static char makeText[] = "Make            F9";
static char compileLinkText[] = "Link";
static char buildAllText[] = "Build all";
static char informationText[] = "Information...";
static char removeMessagesText[] = "Remove messages";
static menuItem compileMenuItems[] = {
	{ compileText, 'C', compileOnTop, CB_COMPILE, MK_PLAIN, 0, HC_COMPILE_TO_OBJ, hintCompileToObj },
	{ makeText, 'M', makeProgram, CB_MAKE, MK_PLAIN, 0, HC_MAKE_EXE_FILE, hintMakeExeFile },
	{ compileLinkText, 'L', linkProgram, CB_MAKE, MK_PLAIN, 0, HC_LINK_EXE_FILE, hintLinkExeFile },
	{ buildAllText, 'B', buildAll, CB_MAKE, MK_PLAIN, 0, HC_BUILD_ALL, hintBuildAll },
	SEPARATOR,
	{ informationText, 'I', showGivenDialog, CB_ALWAYS, MK_PLAIN, &informationDialog, HC_GET_INFO, hintInformation },
	{ removeMessagesText, 'R', removeMessages, CB_MESSAGES, MK_PLAIN, 0, HC_REMOVE_MESSAGES, hintRemoveMessages }
};
static menu compileMenu = MENU(ME_FROM_BAR, menuColours, compileMenuItems, 7);

static char displayText[] = "Display...";
static char portabilityText[] = "Portability...";
static char ansiViolationsText[] = "Ansi violations...";
static char cWarningsText[] = "C++ warnings...";
static char frequentErrorsText[] = "Frequent errors...";
static char lessFrequentErrorsText[] = "Less frequent errors...";
static menuItem messagesMenuItems[] = {
	{ displayText, 'D', showGivenDialog, CB_ALWAYS, MK_PLAIN, &messagesDialog, HC_DISPLAY_MESSAGES, hintDisplayMessages },
	SEPARATOR,
	{ portabilityText, 'P', showGivenDialog, CB_ALWAYS, MK_PLAIN, &portabilityDialog, HC_PORTABILITY, hintPortability },
	{ ansiViolationsText, 'A', showGivenDialog, CB_ALWAYS, MK_PLAIN, &ansiDialog, HC_ANSI_VIOLATIONS, hintAnsiViolations },
	{ cWarningsText, 'C', showGivenDialog, CB_ALWAYS, MK_PLAIN, &cppWarningsDialog, HC_CPP_WARNINGS, hintCppWarnings },
	{ frequentErrorsText, 'F', showGivenDialog, CB_ALWAYS, MK_PLAIN, &frequentDialog, HC_FREQUENT_ERRORS, hintFrequentErrors },
	{ lessFrequentErrorsText, 'L', showGivenDialog, CB_ALWAYS, MK_PLAIN, &moreFrequentDialog, HC_FREQUENT_MORE, hintFrequentMore }
};
static menu messagesMenu = MENU(ME_FROM_MENU, submenuColours, messagesMenuItems, 7);

static char codeGenerationText[] = "Code generation...";
static char advancedCodeGenerationText[] = "Advanced code generation...";
static char entryExitCodeText[] = "Entry/Exit Code...";
static char cppOptionsText[] = "C++ options...";
static char advancedCOptionsText[] = "Advanced C++ options...";
static char optimizationsText[] = "Optimizations...";
static char sourceText[] = "Source...";
static char messagesText[] = "Messages                    \020";
static char namesText[] = "Names...";
static menuItem compilerMenuItems[] = {
	{ codeGenerationText, 'C', showGivenDialog, CB_ALWAYS, MK_PLAIN, &codeGenDialog, HC_CODE_GENERATION, hintCodeGeneration },
	{ advancedCodeGenerationText, 'A', showGivenDialog, CB_ALWAYS, MK_PLAIN, &moreCodeDialog, HC_CODE_GEN_MORE, hintCodeGenMore },
	{ entryExitCodeText, 'E', showGivenDialog, CB_ALWAYS, MK_PLAIN, &prologDialog, HC_ENTRY_EXIT_CODE, hintEntryExitCode },
	{ cppOptionsText, '+', showGivenDialog, CB_ALWAYS, MK_PLAIN, &cppDialog, HC_CPP_OPTIONS, hintCppOptions },
	{ advancedCOptionsText, 'v', showGivenDialog, CB_ALWAYS, MK_PLAIN, &advancedCppDialog, HC_ADVANCED_CPP_OPTIONS, hintAdvancedCOptions },
	{ optimizationsText, 'O', showGivenDialog, CB_ALWAYS, MK_PLAIN, &optimizeDialog, HC_OPTIMIZATIONS, hintOptimizations },
	{ sourceText, 'S', showGivenDialog, CB_ALWAYS, MK_PLAIN, &sourceDialog, HC_SOURCE, hintSource },
	{ messagesText, 'M', commandMenu, CB_ALWAYS, MK_PLAIN, &messagesMenu, HC_MESSAGES, hintMessages },
	{ namesText, 'N', showGivenDialog, CB_ALWAYS, MK_PLAIN, &namesDialog, HC_NAMES, hintNames }
};
static menu compilerMenu = MENU(ME_FROM_MENU, submenuColours, compilerMenuItems, 9);

static char addWatchText[] = "Add watch...       Ctrl+F7";
static char addWatchCtrlF5Text[] = "Add watch...       Ctrl+F5";
static char deleteWatchText[] = "Delete watch";
static char editWatchText[] = "Edit watch...";
static char removeAllWatchesText[] = "Remove all watches";
static menuItem watchesMenuItems[] = {
	{ addWatchText, 'A', commandAddWatch, CB_ALWAYS, MK_SHORT_ONLY, 0, HC_ADD_WATCH, hintAddWatch },
	{ addWatchCtrlF5Text, 'A', commandAddWatch, CB_ALWAYS, MK_FULL_ONLY, 0, HC_ADD_WATCH, hintAddWatch },
	{ deleteWatchText, 'D', commandDeleteWatch, CB_ALWAYS, MK_PLAIN, 0, HC_DELETE_WATCH, hintDeleteWatch },
	{ editWatchText, 'E', commandEditWatch, CB_ALWAYS, MK_PLAIN, 0, HC_EDIT_WATCH, hintEditWatch },
	{ removeAllWatchesText, 'R', commandRemoveWatches, CB_ALWAYS, MK_PLAIN, 0, HC_REMOVE_ALL_WATCHES, hintRemoveAllWatches }
};
static menu watchesMenu = MENU(ME_FROM_MENU, submenuColours, watchesMenuItems, 5);

static char debugInspectText[] = "Inspect...          Alt+F4";
static char debugInspectText2[] = "Inspect...          Alt+F5";
static char evaluateModifyCtrlF4Text[] = "Evaluate/modify... Ctrl+F4";
static char callStackText[] = "Call stack...      Ctrl+F3";
static char evaluateModifyText[] = "Evaluate/modify...        ";
static char debugMenuCallStackText[] = "Call stack...             ";
static char watchesText[] = "Watches                     \020";
static char toggleBreakpointF5Text[] = "Toggle breakpoint       F5";
static char toggleBreakpointText[] = "Toggle breakpoint  Ctrl+F8";
static char breakpointsText[] = "Breakpoints...";
static menuItem debugMenuItems[] = {
	{ debugInspectText, 'I', commandInspect, CB_ALWAYS, MK_SHORT_ONLY, &inspectDialog, HC_INSPECT, hintInspect },
	{ debugInspectText2, 'I', commandInspect, CB_ALWAYS, MK_FULL_ONLY, &inspectDialog, HC_INSPECT, hintInspect },
	{ evaluateModifyCtrlF4Text, 'E', evaluateCommand, CB_ALWAYS, MK_SHORT_ONLY, &evaluateDialog, HC_EVALUATE_MODIFY, hintEvaluateModify },
	{ evaluateModifyText, 'E', evaluateCommand, CB_ALWAYS, MK_FULL_ONLY, &evaluateDialog, HC_EVALUATE_MODIFY, hintEvaluateModify },
	{ callStackText, 'C', showActiveCallsCommand, CB_CALL_STACK, MK_SHORT_ONLY, 0, HC_CALL_STACK, hintCallStack },
	{ debugMenuCallStackText, 'C', showActiveCallsCommand, CB_CALL_STACK, MK_FULL_ONLY, 0, HC_CALL_STACK, hintCallStack },
	{ watchesText, 'W', commandMenu, CB_ALWAYS, MK_PLAIN, &watchesMenu, HC_WATCHES, hintWatches },
	{ toggleBreakpointText, 'T', commandToggleBreakpoint, CB_SOURCE, MK_SHORT_ONLY, 0, HC_TOGGLE_BREAKPOINT, hintToggleBreakpoint },
	{ toggleBreakpointF5Text, 'T', commandToggleBreakpoint, CB_SOURCE, MK_FULL_ONLY, 0, HC_TOGGLE_BREAKPOINT, hintToggleBreakpoint },
	{ breakpointsText, 'B', commandBreakpointList, CB_ALWAYS, MK_PLAIN, &breakpointsDialog, HC_BREAKPOINTS, hintBreakpoints }
};
static menu debugMenu = MENU(ME_FROM_BAR, menuColours, debugMenuItems, 10);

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
static char startupText[] = "Startup...";
static char colorsText[] = "Colors...";
static menuItem environmentMenuItems[] = {
	{ preferencesText, 'P', showGivenDialog, CB_ALWAYS, MK_PLAIN, &preferencesDialog, HC_PREFERENCES, hintPreferences },
	{ editorText, 'E', showGivenDialog, CB_ALWAYS, MK_PLAIN, &editorDialog, HC_EDITOR, hintEditor },
	{ mouseText, 'M', showGivenDialog, CB_ALWAYS, MK_PLAIN, &mouseDialog, HC_MOUSE, hintMouse },
	{ desktopText, 'D', showGivenDialog, CB_ALWAYS, MK_PLAIN, &desktopDialog, HC_DESKTOP, hintDesktop },
	{ startupText, 'S', showGivenDialog, CB_ALWAYS, MK_PLAIN, &startupDialog, HC_STARTUP, hintStartup },
	{ colorsText, 'C', changeColours, CB_ALWAYS, MK_PLAIN, &colourDialog, HC_COLORS, hintColors }
};
static menu environmentMenu = MENU(ME_FROM_MENU, submenuColours, environmentMenuItems, 6);

static char settingsText[] = "Settings...";
static char librariesText[] = "Libraries...";
static menuItem linkerMenuItems[] = {
	{ settingsText, 'S', showGivenDialog, CB_ALWAYS, MK_PLAIN, &linkerDialog, HC_SETTINGS, hintSettings },
	{ librariesText, 'L', showGivenDialog, CB_ALWAYS, MK_PLAIN, &librariesDialog, HC_LIBRARIES, hintLibraries }
};
static menu linkerMenu = MENU(ME_FROM_MENU, submenuColours, linkerMenuItems, 2);

static char applicationText[] = "Application...";
static char compilerText[] = "Compiler          \020";
static char transferText[] = "Transfer...";
static char optionsMenuMakeText[] = "Make...";
static char linkerText[] = "Linker            \020";
static char librarianText[] = "Librarian...";
static char debuggerText[] = "Debugger...";
static char directoriesText[] = "Directories...";
static char environmentText[] = "Environment       \020";
static char optionsSaveText[] = "Save...";
static menuItem optionsMenuItems[] = {
	{ applicationText, 'A', commandApplication, CB_ALWAYS, MK_PLAIN, 0, HC_APPLICATION, hintApplication },
	{ compilerText, 'C', commandMenu, CB_ALWAYS, MK_PLAIN, &compilerMenu, HC_COMPILER, hintCompiler },
	{ transferText, 'T', changeTransfers, CB_ALWAYS, MK_PLAIN, &transferDialog, HC_TRANSFER, hintTransfer },
	{ optionsMenuMakeText, 'M', showGivenDialog, CB_ALWAYS, MK_PLAIN, &makeDialog, HC_MAKE, hintMake },
	{ linkerText, 'L', commandMenu, CB_ALWAYS, MK_PLAIN, &linkerMenu, HC_LINKER, hintLinker },
	{ librarianText, 'i', askLibrarianOptions, CB_ALWAYS, MK_PLAIN, &librarianDialog, HC_LIBRARIAN, hintLibrarian },
	{ debuggerText, 'b', commandDebugSetup, CB_ALWAYS, MK_PLAIN, &debuggerDialog, HC_DEBUGGER, hintDebugger },
	{ directoriesText, 'D', showGivenDialog, CB_ALWAYS, MK_PLAIN, &directoriesDialog, HC_DIRECTORIES, hintDirectories },
	SEPARATOR,
	{ environmentText, 'E', commandMenu, CB_ALWAYS, MK_PLAIN, &environmentMenu, HC_ENVIRONMENT, hintEnvironment },
	SEPARATOR,
	{ optionsSaveText, 'S', commandSaveOptions, CB_ALWAYS, MK_PLAIN, 0, HC_SAVE_OPTIONS, hintSaveOptions }
};
static menu optionsMenu = MENU(ME_FROM_BAR, menuColours, optionsMenuItems, 12);

static char sizeMoveText[] = "Size/Move       Ctrl+F5";
static char windowMenuSizeMoveText[] = "Size/Move";
static char zoomText[] = "Zoom                 F5";
static char windowMenuZoomText[] = "Zoom";
static char tileText[] = "Tile                   ";
static char tileShiftF5Text[] = "Tile           Shift+F5";
static char cascadeText[] = "Cascade                ";
static char cascadeShiftF4Text[] = "Cascade        Shift+F4";
static char nextText[] = "Next                 F6";
static char nextCtrlF6Text[] = "Next            Ctrl+F6";
static char closeText[] = "Close            Alt+F3";
static char closeCtrlF4Text[] = "Close           Ctrl+F4";
static char closeAllText[] = "Close all";
static char messageText[] = "Message";
static char outputText[] = "Output";
static char watchText[] = "Watch";
static char userScreenText[] = "User screen      Alt+F5";
static char windowMenuUserScreenText[] = "User screen";
static char registerText[] = "Register";
static char projectText[] = "Project";
static char projectNotesText[] = "Project notes";
static char listAllText[] = "List all...       Alt+0";
static menuItem windowMenuItems[] = {
	{ sizeMoveText, 'S', sizeMoveCommand, CB_WINDOW, MK_SHORT_ONLY, 0, HC_SIZE_MOVE, hintSizeMove },
	{ windowMenuSizeMoveText, 'S', sizeMoveCommand, CB_WINDOW, MK_FULL_ONLY, 0, HC_SIZE_MOVE, hintSizeMove },
	{ zoomText, 'Z', zoomThisWindowCommand, CB_ZOOM, MK_SHORT_ONLY, 0, HC_ZOOM, hintZoom },
	{ windowMenuZoomText, 'Z', zoomThisWindowCommand, CB_ZOOM, MK_FULL_ONLY, 0, HC_ZOOM, hintZoom },
	{ tileText, 'T', shareOut, CB_WINDOW, MK_SHORT_ONLY, 0, HC_TILE, hintTile },
	{ tileShiftF5Text, 'T', shareOut, CB_WINDOW, MK_FULL_ONLY, 0, HC_TILE, hintTile },
	{ cascadeText, 'a', staggerAll, CB_WINDOW, MK_SHORT_ONLY, 0, HC_CASCADE, hintCascade },
	{ cascadeShiftF4Text, 'C', staggerAll, CB_WINDOW, MK_FULL_ONLY, 0, HC_CASCADE, hintCascade },
	{ nextText, 'x', takeNextWindowCommand, CB_WINDOW, MK_SHORT_ONLY, 0, HC_NEXT, hintNext },
	{ nextCtrlF6Text, 'x', takeNextWindowCommand, CB_WINDOW, MK_FULL_ONLY, 0, HC_NEXT, hintNext },
	{ closeText, 'C', closeActiveWindowCommand, CB_WINDOW, MK_SHORT_ONLY, 0, HC_CLOSE, hintClose },
	{ closeCtrlF4Text, 'e', closeActiveWindowCommand, CB_WINDOW, MK_FULL_ONLY, 0, HC_CLOSE, hintClose },
	{ closeAllText, 'e', emptyAllWindowsCommand, CB_ALWAYS, MK_SHORT_ONLY, 0, HC_CLEAR_DESKTOP, hintClearDesktop },
	{ closeAllText, 'a', emptyAllWindowsCommand, CB_ALWAYS, MK_FULL_ONLY, 0, HC_CLEAR_DESKTOP, hintClearDesktop },
	SEPARATOR,
	{ messageText, 'M', openMessages, CB_ALWAYS, MK_PLAIN, 0, HC_MESSAGE, hintMessage },
	{ outputText, 'O', commandOutputPage, CB_ALWAYS, MK_PLAIN, 0, HC_OUTPUT, hintOutput },
	{ watchText, 'W', watchWindowCommand, CB_ALWAYS, MK_PLAIN, 0, HC_WATCH, hintWatch },
	{ userScreenText, 'U', showUserScreenCommand, CB_ALWAYS, MK_SHORT_ONLY, 0, HC_USER_SCREEN, hintUserScreen },
	{ windowMenuUserScreenText, 'U', showUserScreenCommand, CB_ALWAYS, MK_FULL_ONLY, 0, HC_USER_SCREEN, hintUserScreen },
	{ registerText, 'R', commandRegisters, CB_ALWAYS, MK_PLAIN, 0, HC_REGISTER, hintRegister },
	{ projectText, 'P', commandProjectItems, CB_PROJECT, MK_PLAIN, 0, HC_PROJECT, hintProject },
	{ projectNotesText, 'n', commandNotes, CB_PROJECT, MK_PLAIN, 0, HC_PROJECT_NOTES, hintProjectNotes },
	SEPARATOR,
	{ listAllText, 'L', commandListWindows, CB_ALWAYS, MK_PLAIN, 0, HC_LIST, hintList }
};
static menu windowMenu = MENU(ME_FROM_BAR, menuColours, windowMenuItems, 25);

static char contentsText[] = "Contents";
static char indexText[] = "Index            Shift+F1";
static char topicSearchText[] = "Topic search      Ctrl+F1";
static char previousTopicText[] = "Previous topic     Alt+F1";
static char helpOnHelpText[] = "Help on help";
static char activeFileText[] = "Active file...";
static char aboutText[] = "About...";
static menuItem helpMenuItems[] = {
	{ contentsText, 'C', askTableOfContentsCommand, CB_ALWAYS, MK_PLAIN, 0, HC_CONTENTS, hintContents },
	{ indexText, 'I', showHelpIndexCommand, CB_ALWAYS, MK_PLAIN, 0, HC_INDEX, hintIndex },
	{ topicSearchText, 'T', findTopicCommand, CB_ALWAYS, MK_PLAIN, 0, HC_TOPIC_SEARCH, hintTopicSearch },
	{ previousTopicText, 'P', lastTopicCommand, CB_ALWAYS, MK_PLAIN, 0, HC_PREVIOUS_TOPIC, hintPreviousTopic },
	{ helpOnHelpText, 'H', openAboutHelpCommand, CB_ALWAYS, MK_PLAIN, 0, HC_HELP_ON_HELP, hintHelpOnHelp },
	{ activeFileText, 'f', showGivenDialog, CB_ALWAYS, MK_PLAIN, &helpFileDialog, HC_ACTIVE_FILE, hintActiveHelpFile },
	SEPARATOR,
	{ aboutText, 'A', commandAbout, CB_ALWAYS, MK_PLAIN, 0, HC_ABOUT, hintAbout }
};
static menu helpMenu = MENU(ME_FROM_BAR, menuColours, helpMenuItems, 8);

static char repaintDesktopText[] = "Repaint desktop";
menuItem systemMenuItems[] = {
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

static char systemBarText[] = " \360 ";
static char fileBarText[] = " File ";
static char editBarText[] = " Edit ";
static char searchBarText[] = " Search ";
static char runBarText[] = " Run ";
static char compileBarText[] = " Compile ";
static char debugBarText[] = " Debug ";
static char projectBarText[] = " Project ";
static char optionsBarText[] = " Options ";
static char mainMenuGapBarText[] = "  ";
static char windowBarText[] = " Window ";
static char helpBarText[] = " Help ";
static menuItem mainMenuItems[] = {
	{ systemBarText, 'ð', commandMenu, CB_ALWAYS, MK_PLAIN, &systemMenu, HC_SYSTEM, hintSystem },
	{ fileBarText, 'F', commandMenu, CB_ALWAYS, MK_PLAIN, &fileMenu, HC_FILE_MENU, hintFileMenu },
	{ editBarText, 'E', commandMenu, CB_ALWAYS, MK_PLAIN, &editMenu, HC_EDIT_MENU, hintEditMenu },
	{ searchBarText, 'S', commandMenu, CB_ALWAYS, MK_PLAIN, &searchMenu, HC_SEARCH_MENU, hintSearchMenu },
	{ runBarText, 'R', commandMenu, CB_ALWAYS, MK_PLAIN, &runMenu, HC_RUN_MENU, hintRunMenu },
	{ compileBarText, 'C', commandMenu, CB_ALWAYS, MK_PLAIN, &compileMenu, HC_COMPILE_MENU, hintCompileMenu },
	{ debugBarText, 'D', commandMenu, CB_ALWAYS, MK_PLAIN, &debugMenu, HC_DEBUG_MENU, hintDebugMenu },
	{ projectBarText, 'P', commandMenu, CB_ALWAYS, MK_PLAIN, &projectMenu, HC_PROJECT_MENU, hintProjectMenu },
	{ optionsBarText, 'O', commandMenu, CB_ALWAYS, MK_PLAIN, &optionsMenu, HC_OPTIONS_MENU, hintOptionsMenu },
	{ mainMenuGapBarText, 'x', doSeparatorCommand, CB_ALWAYS, MK_LINE, 0, HC_COMPILER_MESSAGE, 0 },
	{ windowBarText, 'W', commandMenu, CB_ALWAYS, MK_PLAIN, &windowMenu, HC_WINDOW_MENU, hintWindowMenu },
	{ helpBarText, 'H', commandMenu, CB_ALWAYS, MK_PLAIN, &helpMenu, HC_HELP_MENU, hintHelpMenu }
};
menu mainMenu = MENU(ME_BAR, menuBarColours, mainMenuItems, 12);

struct menuLook menuLine25 = { 0, 17, 17 };
struct menuLook menuLineMore = { 0, 1, 1 };
