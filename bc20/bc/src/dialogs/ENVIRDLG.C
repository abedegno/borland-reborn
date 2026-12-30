/* target: ovr154 */
/* opts: -mm -p -Y -O -Z -d -y -zRENVIRDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* ENVIRDLG.C: dialogs of Options|Environment, and Options|Save */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "OPTIONS.H"
#include "DLGVARS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"
#include "PROJFILE.H"
#include "STATLINE.H"
#include "MAINLOOP.H"

/* used before they are defined */
extern char createBackupFilesText[];
extern char shortPreferencesTabSizeText[];

/* ---- Options|Environment|Preferences */
static char screenSizeText[] = "Screen Size         ";
static char lines25Text[] = "~25 lines       ";
static char lines43Text[] = "~43/50 lines    ";
static char sourceTrackingText[] = "Source Tracking     ";
static char newWindowText[] = "~New window     ";
static char currentWindowText[] = "~Current window ";
#ifdef TC101
static char autoSaveText[] = "Auto Save              ";
#else
static char autoSaveText[] = "Auto-save              ";
#endif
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
static checkBox oldMessagesBox[] = {
	{ { 25, 8, 0, HC_SAVE_OLD_MESSAGES, hintSaveOldMessages }, saveOldMessagesText,
	  &keepOldMessages, 2, 1, 0, 0, 0, 0, 0 }
};
static button preferencesOk = { { 15, 10, 0, HC_OK, hintOk }, okText, pressedOk };
static button preferencesCancel = { { 27, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button preferencesHelp = { { 39, 10, 0, HC_PREFERENCES_HELP, hintDialogHelp }, helpText, pressHelp };
static control preferencesControls[] = {
	{ CK_DRAWN, &preferencesDrawn },
	{ CK_RADIO, &screenSizeGroup },
	{ CK_CHECKS, &preferencesChecks },
	{ CK_RADIO, &sourceTrackingGroup },
	{ CK_CHECK, oldMessagesBox },
	{ CK_BUTTON, &preferencesOk },
	{ CK_BUTTON, &preferencesCancel },
	{ CK_BUTTON, &preferencesHelp }
};

static char shortPreferencesWindowTitle[] = " Preferences ";
dialog preferencesDialog = { DIALOG_SHAPE(shortPreferencesWindowTitle, 49, 11),
	&preferencesOk, 8, preferencesControls, donePreferencesDialog };

/* ---- a shorter form of it that no code uses */
static checkBox shortPreferencesBoxes[] = {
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
	{ CK_CHECK, shortPreferencesBoxes },
	{ CK_INPUT, &tabSizeField },
	{ CK_RADIO, &shortPreferencesScreenSizeGroup },
	{ CK_BUTTON, &shortPreferencesOk },
	{ CK_BUTTON, &shortPreferencesCancel },
	{ CK_BUTTON, &shortPreferencesHelp }
};
dialog shortPreferencesDialog = { DIALOG_SHAPE(shortPreferencesWindowTitle, 36, 11),
	&shortPreferencesOk, 7, shortPreferencesControls, donePreferencesDialog };

#ifdef TC101
#define EDITOR_DIALOG_HEIGHT 14
#else
#define EDITOR_DIALOG_HEIGHT 16
#endif

/* ---- Options|Environment|Editor */
static char editorOptionsText[] = "Editor Options           ";
char createBackupFilesText[] = "Create backup ~files ";
static char insertModeText[] = "~Insert mode         ";
static char autoindentModeText[] = "~Autoindent mode     ";
static char useTabCharacterText[] = "~Use tab character   ";
static char optimalFillText[] = "~Optimal fill        ";
static char backspaceUnindentsText[] = "~Backspace unindents ";
static char cursorThroughTabsText[] = "~Cursor through tabs ";
#ifndef TC101
static char groupUndoText[] = "~Group undo          ";
static char persistentBlocksText[] = "~Persistent blocks   ";
#endif
char shortPreferencesTabSizeText[] = "~Tab Size";
static char defaultExtensionText[] = "~Default Extension";
static caption editorOptionsTitle = { 3, 2, 0, editorOptionsText };
static checkBox editorBoxes[] = {
	{ { 3, 3, 0, HC_CREATE_BACKUP_FILES, hintCreateBackupFiles }, createBackupFilesText,
#ifdef TC101
	  &createBackups, 2, 1, 0, 6, 1, 6, 1 },
#else
	  &createBackups, 2, 1, 0, 8, 1, 8, 1 },
#endif
	{ { 3, 4, 0, HC_INSERT_MODE, hintInsertMode }, insertModeText,
	  &isOverwriteMode, 2, 0, 1, 0, 2, 0, 2 },
	{ { 3, 5, 0, HC_AUTOINDENT_MODE, hintAutoindentMode }, autoindentModeText,
	  &editAuto, 2, 1, 0, 1, 3, 1, 3 },
	{ { 3, 6, 0, HC_USE_TAB_CHARACTER, hintUseTabCharacter }, useTabCharacterText,
	  &editUseTabs, 2, 1, 0, 2, 4, 2, 4 },
	{ { 3, 7, 0, HC_OPTIMAL_FILL, hintOptimalFill }, optimalFillText,
	  &optimalFill, 2, 1, 0, 3, 5, 3, 5 },
	{ { 3, 8, 0, HC_BACKSPACE_UNINDENTS, hintBackspaceUnindents }, backspaceUnindentsText,
	  &editBackspaceUnindents, 2, 1, 0, 4, 6, 4, 6 },
#ifdef TC101
	{ { 3, 9, 0, HC_CURSOR_THROUGH_TABS, hintCursorThroughTabs }, cursorThroughTabsText,
	  &editThroughTabs, 2, 1, 0, 5, 0, 5, 0 },
#else
	{ { 3, 9, 0, HC_CURSOR_THROUGH_TABS, hintCursorThroughTabs }, cursorThroughTabsText,
	  &editThroughTabs, 2, 1, 0, 5, 7, 5, 7 },
#endif
#ifndef TC101
	{ { 3, 10, 0, HC_GROUP_UNDO, hintGroupUndo }, groupUndoText,
	  &editGroupUndos, 2, 1, 0, 6, 8, 6, 8 },
	{ { 3, 11, 0, HC_PERSISTENT_BLOCKS, hintPersistentBlocks }, persistentBlocksText,
	  &keysReplace, 2, 0, 1, 7, 0, 7, 0 }
#endif
};
#ifdef TC101
static checkGroup editorChecks = { 0, 7, editorBoxes, &editorOptionsTitle };
#else
static checkGroup editorChecks = { 0, 9, editorBoxes, &editorOptionsTitle };
#endif
#ifdef TC101
static caption editorTabSizeTitle = { 3, 11, 0, shortPreferencesTabSizeText };
static inputField editorTabSizeField = { { 12, 11, 5, HC_TAB_SIZE, hintTabSize },
#else
static caption editorTabSizeTitle = { 3, 13, 0, shortPreferencesTabSizeText };
static inputField editorTabSizeField = { { 12, 13, 5, HC_TAB_SIZE, hintTabSize },
#endif
	tabSizeText, 4, 0, checkTabSize, 0, &editorTabSizeTitle };
#ifdef TC101
static caption defaultExtensionTitle = { 3, 13, 0, defaultExtensionText };
static inputField defaultExtensionField = { { 21, 13, 6, HC_DEFAULT_EXTENSION, hintDefaultExtension },
#else
static caption defaultExtensionTitle = { 3, 15, 0, defaultExtensionText };
static inputField defaultExtensionField = { { 21, 15, 6, HC_DEFAULT_EXTENSION, hintDefaultExtension },
#endif
	defaultExtension, 4, 0, checkDefaultExtension, IF_CAPITALS, &defaultExtensionTitle };
#ifdef TC101
static button editorOk = { { 30, 7, 0, HC_OK, hintOk }, okText, pressedOk };
static button editorCancel = { { 30, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button editorHelp = { { 30, 13, 0, HC_EDITOR_HELP, hintDialogHelp }, helpText, pressHelp };
#else
static button editorOk = { { 30, 4, 0, HC_OK, hintOk }, okText, pressedOk };
static button editorCancel = { { 30, 8, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button editorHelp = { { 30, 12, 0, HC_EDITOR_HELP, hintDialogHelp }, helpText, pressHelp };
#endif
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
dialog editorDialog = { DIALOG_SHAPE(editorWindowTitle, 40, EDITOR_DIALOG_HEIGHT),
	&editorOk, 7, editorControls, leaveEditOptions };

/* ---- Options|Environment|Mouse */
static char rightMouseButtonText[] = "Right Mouse Button";
static char nothingText[] = "~Nothing      ";
static char topicSearchText[] = "~Topic search ";
static char goToCursorText[] = "~Go to cursor ";
static char breakpointText[] = "~Breakpoint   ";
static char mouseInspectText[] = "~Inspect      ";
static char evaluateText[] = "~Evaluate     ";
static char addWatchText[] = "~Add watch    ";
static char mouseDoubleClickText[] = "~Mouse Double Click         ";
static char reverseMouseButtonsText[] = "~Reverse mouse buttons ";
static caption rightMouseButtonTitle = { 3, 2, 0, rightMouseButtonText };
static choice rightMouseButtonChoices[] = {
	{ { 3, 3, 0, HC_RIGHT_MOUSE_BUTTON, hintRightNothing }, nothingText, SK_NONE },
	{ { 3, 4, 0, HC_RIGHT_MOUSE_BUTTON, hintRightTopicSearch }, topicSearchText, SK_HELP_RIGHT_BUTTON },
	{ { 3, 5, 0, HC_RIGHT_MOUSE_BUTTON, hintRightGoToCursor }, goToCursorText, ORDER_GO_TO_MOUSE },
	{ { 3, 6, 0, HC_RIGHT_MOUSE_BUTTON, hintRightBreakpoint }, breakpointText, ORDER_BREAKPOINT_AT_MOUSE },
	{ { 3, 7, 0, HC_RIGHT_MOUSE_BUTTON, hintRightInspect }, mouseInspectText, ORDER_INSPECT_AT_MOUSE },
	{ { 3, 8, 0, HC_RIGHT_MOUSE_BUTTON, hintRightEvaluate }, evaluateText, ORDER_EVALUATE_AT_MOUSE },
	{ { 3, 9, 0, HC_RIGHT_MOUSE_BUTTON, hintRightAddWatch }, addWatchText, ORDER_ADD_WATCH_AT_MOUSE }
};
static radioGroup rightMouseButtonGroup = { &rightButtonDoes, 2, 7, rightMouseButtonChoices, &rightMouseButtonTitle };
static caption mouseDoubleClickTitle = { 2, 0, 0, mouseDoubleClickText };
static listPane mouseDoubleClickList = { LIST_SHAPE(23, 2, 29, 1, WF_COLUMNS), HC_MOUSE_DOUBLE_CLICK_LIST, hintMouseDoubleClickList,
	  0, &mouseDoubleClickTitle };
static ownControl mouseOwn = { pressMouseSlider, letterMouseSpeed, enterMouseSpeed, drawMouseSpeed, &mouseDoubleClickList };
static checkBox mouseBoxes[] = {
	{ { 24, 6, 0, HC_REVERSE_MOUSE_BUTTONS, hintReverseMouseButtons }, reverseMouseButtonsText,
	  &mouseReversed, 2, 1, 0, 0, 0, 0, 0 }
};
static button mouseOk = { { 18, 11, 0, HC_OK, hintOk }, okText, pressedOk };
static button mouseCancel = { { 30, 11, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button mouseHelp = { { 42, 11, 0, HC_MOUSE_HELP, hintDialogHelp }, helpText, pressHelp };
static drawnControl mouseDrawn = { enterMouseOptions, 0 };
static control mouseControls[] = {
	{ CK_DRAWN, &mouseDrawn },
	{ CK_RADIO, &rightMouseButtonGroup },
	{ CK_OWN, &mouseOwn },
	{ CK_CHECK, mouseBoxes },
	{ CK_BUTTON, &mouseOk },
	{ CK_BUTTON, &mouseCancel },
	{ CK_BUTTON, &mouseHelp }
};

static char mouseWindowTitle[] = " Mouse Options ";
dialog mouseDialog = { DIALOG_SHAPE(mouseWindowTitle, 52, 12),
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

#ifndef TC101
/* ---- Options|Environment|Desktop */
static char historyListsText[] = "~History lists     ";
static char clipboardText[] = "~Clipboard         ";
static char watchExpressionsText[] = "~Watch expressions ";
static char breakpointsText[] = "~Breakpoints       ";
static checkBox desktopBoxes[] = {
	{ { 7, 2, 0, HC_HISTORY_LISTS, hintHistoryLists }, historyListsText,
	  &saveHistories, 2, 1, 0, 3, 1, 3, 1 },
	{ { 7, 3, 0, HC_CLIPBOARD, hintClipboard }, clipboardText,
	  &saveClipboard, 2, 1, 0, 0, 2, 0, 2 },
	{ { 7, 4, 0, HC_WATCH_EXPRESSIONS, hintWatchExpressions }, watchExpressionsText,
	  &saveWatches, 2, 1, 0, 1, 3, 1, 3 },
	{ { 7, 5, 0, HC_DESKTOP_BREAKPOINTS, hintDesktopBreakpoints }, breakpointsText,
	  &saveBreakpoints, 2, 1, 0, 2, 0, 2, 0 }
};
static checkGroup desktopChecks = { 0, 4, desktopBoxes, 0 };
static button desktopOk = { { 3, 7, 0, HC_OK, hintOk }, okText, pressedOk };
static button desktopCancel = { { 15, 7, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button desktopHelp = { { 27, 7, 0, HC_DESKTOP_HELP, hintDialogHelp }, helpText, pressHelp };
static control desktopControls[] = {
	{ CK_CHECKS, &desktopChecks },
	{ CK_BUTTON, &desktopOk },
	{ CK_BUTTON, &desktopCancel },
	{ CK_BUTTON, &desktopHelp }
};

static char desktopWindowTitle[] = " Desktop Preferences ";
dialog desktopDialog = { DIALOG_SHAPE(desktopWindowTitle, 36, 8),
	&desktopOk, 4, desktopControls };
#endif
