/* in 3.0: 90 at 0000 */
/* opts in 3.0: -mm -zRENVIRDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* ENVIRDLG.C: dialogs of Options|Environment, and Options|Save */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "DLGVARS.H"
#include "KEYS.H"
#include "OPTIONS.H"
#include "PROJFILE.H"

/* the dialogs of two kinds of menus share these texts; the definitions are below */
extern char createBackupFilesText[];
extern char shortPreferencesTabSizeText[];

/* ---- Options|Environment|Preferences */
static char screenSizeText[] = "Screen Size         ";
static char lines25Text[] = "~25 lines       ";
static char lines43Text[] = "~43/50 lines    ";
static char sourceTrackingText[] = "Source Tracking     ";
static char newWindowText[] = "~New window     ";
static char currentWindowText[] = "~Current window ";
static char commandSetText[] = "Command Set         ";
static char cuaText[] = "C~UA            ";
static char alternateText[] = "~Alternate      ";
static char nativeText[] = "Na~tive         ";
static char autoSaveText[] = "Auto-Save              ";
static char editorFilesText[] = "~Editor files      ";
static char environmentText[] = "En~vironment       ";
static char desktopText[] = "~Desktop           ";
static char projectText[] = "~Project           ";
static char saveOldMessagesText[] = "~Save old messages ";
static caption screenSizeTitle = { 3, 2, 0, screenSizeText };
static choice screenSizeChoices[] = {
	{ { 3, 3, 0, HC_SCREEN_SIZE, hint25Lines }, lines25Text, 0 },
	{ { 3, 4, 0, HC_SCREEN_SIZE, hint4350Lines }, lines43Text, 1 }
};
static radioGroup screenSizeGroup = { &screenSmallLetters, 2, 2, screenSizeChoices, &screenSizeTitle };
static drawnControl preferencesDrawn = { beginScreenPreferences, screenSizeChoices };
static caption autoSaveTitle = { 25, 2, 0, autoSaveText };
static checkBox preferencesBoxes[] = {
	{ { 25, 3, 0, HC_EDITOR_FILES, hintEditorFiles }, editorFilesText,
	  &autoSaveFiles, 2, 1, 0, 3, 1, 3, 1 },
	{ { 25, 4, 0, HC_PREFERENCES_ENVIRONMENT, hintPreferencesEnvironment }, environmentText,
	  &autoSaveEnvironment, 2, 1, 0, 0, 2, 0, 2 },
	{ { 25, 5, 0, HC_PREFERENCES_DESKTOP, hintPreferencesDesktop }, desktopText,
	  &autoSaveDesktop, 2, 1, 0, 1, 3, 1, 3 },
	{ { 25, 6, 0, HC_PREFERENCES_PROJECT, hintPreferencesProject }, projectText,
	  &autoSaveProject, 2, 1, 0, 2, 0, 2, 0 }
};
static checkGroup preferencesChecks = { 0, 4, preferencesBoxes, &autoSaveTitle };
static caption sourceTrackingTitle = { 3, 6, 0, sourceTrackingText };
static choice sourceTrackingChoices[] = {
	{ { 3, 7, 0, HC_SOURCE_TRACKING, hintNewWindow }, newWindowText, 0 },
	{ { 3, 8, 0, HC_SOURCE_TRACKING, hintCurrentWindow }, currentWindowText, 1 }
};
static radioGroup sourceTrackingGroup = { &messageTracking, 1, 2, sourceTrackingChoices, &sourceTrackingTitle };
static caption commandSetTitle = { 3, 10, 0, commandSetText };
static choice commandSetChoices[] = {
	{ { 3, 11, 0, HC_COMMAND_SET, hintCommandSetCua }, cuaText, 0 },
	{ { 3, 12, 0, HC_COMMAND_SET, hintCommandSetAlternate }, alternateText, 1 },
	{ { 3, 13, 0, HC_COMMAND_SET, hintCommandSetNative }, nativeText, 2 }
};
static radioGroup commandSetGroup = { &commandSet, 2, 3, commandSetChoices, &commandSetTitle };
static checkBox saveOldMessagesBox[] = {
	{ { 25, 8, 0, HC_SAVE_OLD_MESSAGES, hintSaveOldMessages }, saveOldMessagesText,
	  &keepOldMessages, 2, 1, 0, 0, 0, 0, 0 }
};
static button preferencesOk = { { 15, 15, 0, HC_OK, hintOk }, okText, pressedOk };
static button preferencesCancel = { { 27, 15, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button preferencesHelp = { { 39, 15, 0, HC_PREFERENCES_HELP, hintDialogHelp }, helpText, pressHelp };
static control preferencesControls[] = {
	{ CK_DRAWN, &preferencesDrawn },
	{ CK_RADIO, &screenSizeGroup },
	{ CK_CHECKS, &preferencesChecks },
	{ CK_RADIO, &sourceTrackingGroup },
	{ CK_CHECK, saveOldMessagesBox },
	{ CK_RADIO, &commandSetGroup },
	{ CK_BUTTON, &preferencesOk },
	{ CK_BUTTON, &preferencesCancel },
	{ CK_BUTTON, &preferencesHelp }
};
static char preferencesWindowTitle[] = " Preferences ";
dialog preferencesDialog = { DIALOG_SHAPE(preferencesWindowTitle, 49, 16),
	&preferencesOk, 9, preferencesControls, donePreferencesDialog };

/* ---- a shorter form of it that no code uses */

static checkBox createBackupFilesBox[] = {
	{ { 3, 2, 0, HC_CREATE_BACKUP_FILES, hintCreateBackupFiles }, createBackupFilesText,
	  &createBackups, 2, 1, 0, 0, 0, 0, 0 }
};
static caption tabSizeTitle = { 3, 4, 0, shortPreferencesTabSizeText };
static inputField tabSizeField = { { 12, 4, 5, HC_TAB_SIZE, hintTabSize },
	tabSizeText, 4, 0, checkTabSize, 0, &tabSizeTitle };
static caption shortPreferencesScreenSizeTitle = { 3, 6, 0, screenSizeText };
static choice shortPreferencesScreenSizeChoices[] = {
	{ { 3, 7, 0, HC_SCREEN_SIZE, hint25Lines }, lines25Text, 0 },
	{ { 3, 8, 0, HC_SCREEN_SIZE, hint4350Lines }, lines43Text, 1 }
};
static radioGroup shortPreferencesScreenSizeGroup = { &screenSmallLetters, 2, 2, shortPreferencesScreenSizeChoices, &shortPreferencesScreenSizeTitle };
static drawnControl shortPreferencesDrawn = { beginScreenPreferences, shortPreferencesScreenSizeChoices };
static button shortPreferencesOk = { { 3, 10, 0, HC_OK, hintOk }, okText, pressedOk };
static button shortPreferencesCancel = { { 15, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button shortPreferencesHelp = { { 27, 10, 0, HC_SHORT_PREFERENCES_HELP, hintDialogHelp }, helpText, pressHelp };
static control shortPreferencesControls[] = {
	{ CK_DRAWN, &shortPreferencesDrawn },
	{ CK_CHECK, createBackupFilesBox },
	{ CK_INPUT, &tabSizeField },
	{ CK_RADIO, &shortPreferencesScreenSizeGroup },
	{ CK_BUTTON, &shortPreferencesOk },
	{ CK_BUTTON, &shortPreferencesCancel },
	{ CK_BUTTON, &shortPreferencesHelp }
};
dialog shortPreferencesDialog = { DIALOG_SHAPE(preferencesWindowTitle, 36, 11),
	&shortPreferencesOk, 7, shortPreferencesControls, donePreferencesDialog };

/* ---- Options|Environment|Editor */

static char editorOptionsText[] = "Editor Options                                       ";
char createBackupFilesText[] = "Create backup ~files   ";
static char insertModeText[] = "~Insert mode           ";
static char autoindentModeText[] = "~Autoindent mode       ";
static char useTabCharacterText[] = "~Use tab character     ";
static char optimalFillText[] = "~Optimal fill          ";
static char backspaceUnindentsText[] = "~Backspace unindents  ";
static char cursorThroughTabsText[] = "~Cursor through tabs  ";
static char groupUndoText[] = "~Group undo           ";
static char persistentBlocksText[] = "~Persistent blocks    ";
static char overwriteBlocksText[] = "Overwrite b~locks     ";
char shortPreferencesTabSizeText[] = "~Tab Size";
static char defaultExtensionText[] = "~Default Extension";
static caption editorOptionsTitle = { 3, 2, 0, editorOptionsText };
static checkBox editorBoxes[] = {
	{ { 3, 3, 0, HC_CREATE_BACKUP_FILES, hintCreateBackupFiles }, createBackupFilesText,
	  &createBackups, 2, 1, 0, 9, 1, 9, 1 },
	{ { 3, 4, 0, HC_INSERT_MODE, hintInsertMode }, insertModeText,
	  &isOverwriteMode, 2, 0, 1, 0, 2, 0, 2 },
	{ { 3, 5, 0, HC_AUTOINDENT_MODE, hintAutoindentMode }, autoindentModeText,
	  &editAuto, 2, 1, 0, 1, 3, 1, 3 },
	{ { 3, 6, 0, HC_USE_TAB_CHARACTER, hintUseTabCharacter }, useTabCharacterText,
	  &editUseTabs, 2, 1, 0, 2, 4, 2, 4 },
	{ { 3, 7, 0, HC_OPTIMAL_FILL, hintOptimalFill }, optimalFillText,
	  &optimalFill, 2, 1, 0, 3, 5, 3, 5 },
	{ { 30, 3, 0, HC_BACKSPACE_UNINDENTS, hintBackspaceUnindents }, backspaceUnindentsText,
	  &editBackspaceUnindents, 2, 1, 0, 4, 6, 4, 6 },
	{ { 30, 4, 0, HC_CURSOR_THROUGH_TABS, hintCursorThroughTabs }, cursorThroughTabsText,
	  &editThroughTabs, 2, 1, 0, 5, 7, 5, 7 },
	{ { 30, 5, 0, HC_GROUP_UNDO, hintGroupUndo }, groupUndoText,
	  &editGroupUndos, 2, 1, 0, 6, 8, 6, 8 },
	{ { 30, 6, 0, HC_PERSISTENT_BLOCKS, hintPersistentBlocks }, persistentBlocksText,
	  &keysReplace, 2, 0, 1, 7, 9, 7, 9 },
	{ { 30, 7, 0, HC_OVERWRITE_BLOCKS, hintOverwriteBlocks }, overwriteBlocksText,
	  &editOverwriteBlocks, 2, 1, 0, 8, 0, 8, 0 }
};
static checkGroup editorChecks = { 0, 10, editorBoxes, &editorOptionsTitle };
static caption editorTabSizeTitle = { 3, 9, 0, shortPreferencesTabSizeText };
static inputField editorTabSizeField = { { 12, 9, 5, HC_TAB_SIZE, hintTabSize },
	tabSizeText, 4, 0, checkTabSize, 0, &editorTabSizeTitle };
static caption defaultExtensionTitle = { 30, 9, 0, defaultExtensionText };
static inputField defaultExtensionField = { { 48, 9, 6, HC_DEFAULT_EXTENSION, hintDefaultExtension },
	defaultExtension, 4, 0, checkDefaultExtension, IF_CAPITALS, &defaultExtensionTitle };
static button editorOk = { { 23, 11, 0, HC_OK, hintOk }, okText, pressedOk };
static button editorCancel = { { 35, 11, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button editorHelp = { { 47, 11, 0, HC_EDITOR_HELP, hintDialogHelp }, helpText, pressHelp };
static drawnControl editorDrawn = { enterEditorOptions, 0 };
static control editorControls[] = {
	{ CK_DRAWN, &editorDrawn },
	{ CK_CHECKS, &editorChecks },
	{ CK_INPUT, &editorTabSizeField },
	{ CK_INPUT, &defaultExtensionField },
	{ CK_BUTTON, &editorOk },
	{ CK_BUTTON, &editorCancel },
	{ CK_BUTTON, &editorHelp }
};
static char editorWindowTitle[] = " Editor Options ";
dialog editorDialog = { DIALOG_SHAPE(editorWindowTitle, 57, 12),
	&editorOk, 7, editorControls, leaveEditOptions };

/* ---- Options|Environment|Mouse */

static char rightMouseButtonText[] = "Right Mouse Button";
static char nothingText[] = "~Nothing      ";
static char topicSearchText[] = "~Topic search ";
static char searchText[] = "~Search       ";
static char searchAgainText[] = "Search ~again ";
static char replaceText[] = "~Replace      ";
static char goToCursorText[] = "~Go to cursor ";
static char breakpointText[] = "~Breakpoint   ";
static char mouseInspectText[] = "~Inspect      ";
static char evaluateText[] = "~Evaluate     ";
static char addWatchText[] = "Add ~watch    ";
static char mouseDoubleClickText[] = "~Mouse Double Click         ";
static char reverseMouseButtonsText[] = "Re~verse mouse buttons ";
static caption rightMouseButtonTitle = { 3, 2, 0, rightMouseButtonText };
static choice rightMouseButtonChoices[] = {
	{ { 3, 3, 0, HC_RIGHT_MOUSE_BUTTON, hintRightNothing }, nothingText, -1 },
	{ { 3, 4, 0, HC_RIGHT_MOUSE_BUTTON, hintRightTopicSearch }, topicSearchText, -0x79L },
	{ { 3, 5, 0, HC_RIGHT_MOUSE_BUTTON, hintRightSearch }, searchText, -0x1dL },
	{ { 3, 6, 0, HC_RIGHT_MOUSE_BUTTON, hintRightSearchAgain }, searchAgainText, -0x1bL },
	{ { 3, 7, 0, HC_RIGHT_MOUSE_BUTTON, hintRightReplace }, replaceText, -0x19L },
	{ { 3, 8, 0, HC_RIGHT_MOUSE_BUTTON, hintRightGoToCursor }, goToCursorText, -0x64L },
	{ { 3, 9, 0, HC_RIGHT_MOUSE_BUTTON, hintRightBreakpoint }, breakpointText, -0x60L },
	{ { 3, 10, 0, HC_RIGHT_MOUSE_BUTTON, hintRightInspect }, mouseInspectText, -0x5aL },
	{ { 3, 11, 0, HC_RIGHT_MOUSE_BUTTON, hintRightEvaluate }, evaluateText, -0x62L },
	{ { 3, 12, 0, HC_RIGHT_MOUSE_BUTTON, hintRightAddWatch }, addWatchText, -0x5eL }
};
static radioGroup rightMouseButtonGroup = { &rightButtonDoes, 2, 10, rightMouseButtonChoices, &rightMouseButtonTitle };
static caption mouseDoubleClickTitle = { 2, 0, 0, mouseDoubleClickText };
static listPane mouseOwnList = { LIST_SHAPE(23, 2, 29, 1, WF_COLUMNS),
	HC_MOUSE_DOUBLE_CLICK_LIST, hintMouseDoubleClickList, 0, &mouseDoubleClickTitle };
static ownControl mouseOwn = { pressMouseSlider, letterMouseSpeed, enterMouseSpeed, drawMouseSpeed, &mouseOwnList };
static checkBox reverseMouseButtonsBox[] = {
	{ { 24, 9, 0, HC_REVERSE_MOUSE_BUTTONS, hintReverseMouseButtons }, reverseMouseButtonsText,
	  &mouseReversed, 2, 1, 0, 0, 0, 0, 0 }
};
static button mouseOk = { { 18, 14, 0, HC_OK, hintOk }, okText, pressedOk };
static button mouseCancel = { { 30, 14, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button mouseHelp = { { 42, 14, 0, HC_MOUSE_HELP, hintDialogHelp }, helpText, pressHelp };
static drawnControl mouseDrawn = { enterMouseOptions, 0 };
static control mouseControls[] = {
	{ CK_DRAWN, &mouseDrawn },
	{ CK_RADIO, &rightMouseButtonGroup },
	{ CK_OWN, &mouseOwn },
	{ CK_CHECK, reverseMouseButtonsBox },
	{ CK_BUTTON, &mouseOk },
	{ CK_BUTTON, &mouseCancel },
	{ CK_BUTTON, &mouseHelp }
};
static char mouseWindowTitle[] = " Mouse Options ";
dialog mouseDialog = { DIALOG_SHAPE(mouseWindowTitle, 52, 15),
	&mouseOk, 7, mouseControls, acceptMouseSettings };

/* ---- Options|Save */

static char saveOptionsEnvironmentText[] = "~Environment ";
static char saveOptionsDesktopText[] = "~Desktop     ";
static char saveOptionsProjectText[] = "~Project     ";
static checkBox saveOptionsBoxes[] = {
	{ { 11, 2, 0, HC_SAVE_OPTIONS_ENVIRONMENT, hintSaveOptionsEnvironment }, saveOptionsEnvironmentText,
	  &saveEnvironmentNow, 2, 1, 0, 2, 1, 2, 1 },
	{ { 11, 3, 0, HC_SAVE_OPTIONS_DESKTOP, hintSaveOptionsDesktop }, saveOptionsDesktopText,
	  &saveDesktopNow, 2, 1, 0, 0, 2, 0, 2 },
	{ { 11, 4, 0, HC_SAVE_OPTIONS_PROJECT, hintSaveOptionsProject }, saveOptionsProjectText,
	  &saveProjectNow, 2, 1, 0, 1, 0, 1, 0 }
};
static checkGroup saveOptionsChecks = { 0, 3, saveOptionsBoxes, 0 };
static button saveOptionsOk = { { 3, 6, 0, HC_OK, hintOk }, okText, pressedOk };
static button saveOptionsCancel = { { 15, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button saveOptionsHelp = { { 27, 6, 0, HC_SAVE_OPTIONS_HELP, hintDialogHelp }, helpText, pressHelp };
static control saveOptionsControls[] = {
	{ CK_CHECKS, &saveOptionsChecks },
	{ CK_BUTTON, &saveOptionsOk },
	{ CK_BUTTON, &saveOptionsCancel },
	{ CK_BUTTON, &saveOptionsHelp }
};
static char saveOptionsWindowTitle[] = " Save Options ";
dialog saveOptionsDialog = { DIALOG_SHAPE(saveOptionsWindowTitle, 36, 7),
	&saveOptionsOk, 4, saveOptionsControls };

/* ---- Options|Environment|Desktop */

static char historyListsText[] = "~History lists     ";
static char clipboardText[] = "~Clipboard         ";
static char watchExpressionsText[] = "~Watch expressions ";
static char breakpointsText[] = "~Breakpoints       ";
static char openWindowsText[] = "~Open windows      ";
static char closedWindowsText[] = "C~losed windows    ";
static checkBox desktopBoxes[] = {
	{ { 7, 2, 0, HC_HISTORY_LISTS, hintHistoryLists }, historyListsText,
	  &saveHistories, 2, 1, 0, 5, 1, 5, 1 },
	{ { 7, 3, 0, HC_CLIPBOARD, hintClipboard }, clipboardText,
	  &saveClipboard, 2, 1, 0, 0, 2, 0, 2 },
	{ { 7, 4, 0, HC_WATCH_EXPRESSIONS, hintWatchExpressions }, watchExpressionsText,
	  &saveWatches, 2, 1, 0, 1, 3, 1, 3 },
	{ { 7, 5, 0, HC_DESKTOP_BREAKPOINTS, hintDesktopBreakpoints }, breakpointsText,
	  &saveBreakpoints, 2, 1, 0, 2, 4, 2, 4 },
	{ { 7, 6, 0, HC_OPEN_WINDOWS, hintOpenWindows }, openWindowsText,
	  &saveOpenWindows, 2, 1, 0, 3, 5, 3, 5 },
	{ { 7, 7, 0, HC_CLOSED_WINDOWS, hintClosedWindows }, closedWindowsText,
	  &saveClosedWindows, 2, 1, 0, 4, 0, 4, 0 }
};
static checkGroup desktopChecks = { 0, 6, desktopBoxes, 0 };
static button desktopOk = { { 3, 9, 0, HC_OK, hintOk }, okText, pressedOk };
static button desktopCancel = { { 15, 9, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button desktopHelp = { { 27, 9, 0, HC_DESKTOP_HELP, hintDialogHelp }, helpText, pressHelp };
static control desktopControls[] = {
	{ CK_CHECKS, &desktopChecks },
	{ CK_BUTTON, &desktopOk },
	{ CK_BUTTON, &desktopCancel },
	{ CK_BUTTON, &desktopHelp }
};
static char desktopWindowTitle[] = " Desktop Preferences ";
dialog desktopDialog = { DIALOG_SHAPE(desktopWindowTitle, 36, 10),
	&desktopOk, 4, desktopControls };
