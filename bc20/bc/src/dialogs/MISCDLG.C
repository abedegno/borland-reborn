/* target: ovr147 */
/* opts: -mm -p -Y -O -Z -d -y -zRMISCDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* MISCDLG.C: About, errors and questions, the transfer programs, the help window and the list of windows */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DLGVARS.H"
#include "DLGFUNCS.H"
#include "TRANSFER.H"
#include "DIALOGS.H"

/* ---- System menu|About */
#ifdef TC101
static char byMwDjLfText[] = "By: MW, PG, DJ, LF, SD, SM, ES,";
static char bjPkJsPbText[] = "    BJ, PK, DS, LC, RS, PW & BC";
static char borlandCppText[] = "Turbo C++";
static char copyrightC19901991Text[] = "Copyright (c) 1990 by";
static char borlandInternationalIncText[] = "Borland International, Inc.";
static caption borlandCppTitle = { 14, 2, 10, borlandCppText };
static caption versionTitle = { 11, 4, 16, versionText };
static caption copyrightC19901991Title = { 8, 6, 22, copyrightC19901991Text };
static caption borlandInternationalIncTitle = { 5, 8, 28, borlandInternationalIncText };
static caption byMwDjLfTitle = { 3, 4, 32, byMwDjLfText };
static caption bjPkJsPbTitle = { 3, 6, 32, bjPkJsPbText };
#else
static char byMwDjLfText[] = "By: MW,DJ,LF,SD,SM,ES,DC,BC,";
static char bjPkJsPbText[] = "    BJ,PK,JS,PB,LC,RS,PW,PG";
static char borlandCppText[] = "Borland C++";
static char copyrightC19901991Text[] = "Copyright (c) 1990, 1991 by";
static char borlandInternationalIncText[] = "Borland International, Inc.";
static caption borlandCppTitle = { 13, 2, 12, borlandCppText };
static caption versionTitle = { 11, 4, 16, versionText };
static caption copyrightC19901991Title = { 5, 6, 28, copyrightC19901991Text };
static caption borlandInternationalIncTitle = { 5, 8, 28, borlandInternationalIncText };
static caption byMwDjLfTitle = { 5, 4, 29, byMwDjLfText };
static caption bjPkJsPbTitle = { 5, 6, 28, bjPkJsPbText };
#endif
static ownControl aboutOwn = { 0, letterInAbout, 0, drawAbout, &byMwDjLfTitle };
static button aboutOk = { { 14, 10, 0, HC_ABOUT_OK, hintOk }, okText, pressedOk };
static control aboutControls[] = {
	{ CK_TEXT, &borlandCppTitle },
	{ CK_TEXT, &versionTitle },
	{ CK_TEXT, &copyrightC19901991Title },
	{ CK_TEXT, &borlandInternationalIncTitle },
	{ CK_BUTTON, &aboutOk },
	{ CK_OWN, &aboutOwn }
};

static char aboutWindowTitle[] = " About ";
dialog aboutDialog = { DIALOG_SHAPE(aboutWindowTitle, 35, 11),
	&aboutOk, 6, aboutControls };

/* ---- an error with one or two lines and a button; the program sets its kind and size */
caption errorLine1Title = { 1, 2, 0, 0 };
caption errorLine2Title = { 1, 4, 0, 0 };
button errorOk = { { 20, 6, 0, HC_MESSAGE_OK, hintOk }, okText, pressedOk };
static control errorControls[] = {
	{ CK_BUTTON, &errorOk },
	{ CK_TEXT, &errorLine1Title },
	{ CK_TEXT, &errorLine2Title }
};

static char errorWindowTitle[] = " Error ";
dialog errorDialog = { DIALOG_SHAPE(errorWindowTitle, 40, 6),
	&errorOk, 2, errorControls };

/* ---- Options|Transfer: the list of programs */
static button transferOk = { { 30, 2, 0, HC_OK, hintOk }, okText, pressedOk };

static char editText[] = " ~Edit   ";
static button transferEdit = { { 30, 4, 0, HC_TRANSFER_EDIT, hintTransferEdit }, editText, pressedEditProgram };

static char deleteText[] = " ~Delete ";
static button transferDelete = { { 30, 6, 0, HC_TRANSFER_DELETE, hintTransferDelete }, deleteText, pressedDeleteProgram };
static button transferCancel = { { 30, 8, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button transferHelp = { { 30, 10, 0, HC_TRANSFER_HELP, hintDialogHelp }, helpText, pressHelp };

static char programTitlesText[] = "Program ~Titles         ";
static caption programTitlesTitle = { 1, 0, 0, programTitlesText };
listBox programTitlesList = { { LIST_SHAPE(3, 2, 22, 10, WF_LIST), HC_PROGRAM_TITLES_LIST, hintProgramTitlesList,
	  showPrograms, &programTitlesTitle, 0, 0, 0, 10 }, keyDel };
static control transferControls[] = {
	{ CK_LIST, &programTitlesList },
	{ CK_BUTTON, &transferOk },
	{ CK_BUTTON, &transferEdit },
	{ CK_BUTTON, &transferDelete },
	{ CK_BUTTON, &transferCancel },
	{ CK_BUTTON, &transferHelp }
};

static char transferWindowTitle[] = " Transfer ";
dialog transferDialog = { DIALOG_SHAPE(transferWindowTitle, 40, 13),
	&transferEdit, 6, transferControls };

/* ---- its buttons Edit and New */
static char programTitleText[] = "Program ~Title                          ";
static char programPathText[] = "Program ~Path                           ";
static char commandLineText[] = "~Command Line                           ";
static caption programTitleTitle = { 3, 2, 0, programTitleText };
inputField programTitleField = { { 3, 3, 39, HC_PROGRAM_TITLE, hintProgramTitle },
	0, 0, 0, 0, 0, &programTitleTitle };
static caption programPathTitle = { 3, 5, 0, programPathText };
inputField programPathField = { { 3, 6, 39, HC_PROGRAM_PATH, hintProgramPath },
	0, 0, 0, verifyProgramPath, IF_CAPITALS, &programPathTitle };
static caption commandLineTitle = { 3, 8, 0, commandLineText };
inputField commandLineField = { { 3, 9, 39, HC_COMMAND_LINE, hintCommandLine },
	0, 0, 0, 0, 0, &commandLineTitle };

static char hotKeyText[] = "Hot key         ";
static char unassignedText[] = "~Unassigned ";
static char shiftF2Text[] = "Shift F~2   ";
static char shiftF3Text[] = "Shift F~3   ";
static char shiftF4Text[] = "Shift F~4   ";
static char shiftF5Text[] = "Shift F~5   ";
static char shiftF6Text[] = "Shift F~6   ";
static char shiftF7Text[] = "Shift F~7   ";
static char shiftF8Text[] = "Shift F~8   ";
static char shiftF9Text[] = "Shift F~9   ";
static char shiftF10Text[] = "Shift F~10  ";
static caption hotKeyTitle = { 45, 2, 0, hotKeyText };
static choice hotKeyChoices[] = {
	{ { 45, 3, 0, HC_HOT_KEY, hintHotKey }, unassignedText, 0 },
	{ { 45, 4, 0, HC_HOT_KEY, hintHotKey }, shiftF2Text, SHIFT_F2 },
	{ { 45, 5, 0, HC_HOT_KEY, hintHotKey }, shiftF3Text, SHIFT_F3 },
	{ { 45, 6, 0, HC_HOT_KEY, hintHotKey }, shiftF4Text, SHIFT_F4 },
	{ { 45, 7, 0, HC_HOT_KEY, hintHotKey }, shiftF5Text, SHIFT_F5 },
	{ { 45, 8, 0, HC_HOT_KEY, hintHotKey }, shiftF6Text, SHIFT_F6 },
	{ { 45, 9, 0, HC_HOT_KEY, hintHotKey }, shiftF7Text, SHIFT_F7 },
	{ { 45, 10, 0, HC_HOT_KEY, hintHotKey }, shiftF8Text, SHIFT_F8 },
	{ { 45, 11, 0, HC_HOT_KEY, hintHotKey }, shiftF9Text, SHIFT_F9 },
	{ { 45, 12, 0, HC_HOT_KEY, hintHotKey }, shiftF10Text, SHIFT_F10 }
};
radioGroup hotKeyGroup = { 0, 0, 10, hotKeyChoices, &hotKeyTitle };

static char newText[] = " ~New    ";
static char modifyText[] = " ~Modify ";
static char transferEditCancelText[] = " Cancel ";
static char transferEditHelpText[] = " Help   ";
button transferEditNew = { { 11, 14, 0, HC_TRANSFER_EDIT_NEW, hintTransferEditNew }, newText, pressedTransferNew };
button transferEditModify = { { 24, 14, 0, HC_TRANSFER_EDIT_MODIFY, hintTransferEditModify }, modifyText, pressedModifyTransfer };
static button transferEditCancel = { { 37, 14, 0, HC_CANCEL, hintCancel }, transferEditCancelText, pressedCancel };
static button transferEditHelp = { { 50, 14, 0, HC_TRANSFER_EDIT_HELP, hintDialogHelp }, transferEditHelpText, pressHelp };

static char translatorText[] = "T~ranslator ";
checkBox transferEditBoxes[] = {
	{ { 3, 11, 0, HC_TRANSLATOR, hintTranslator }, translatorText,
	  0, 1, 1, 0, 0, 0, 0, 0 }
};
static control transferEditControls[] = {
	{ CK_INPUT, &programTitleField },
	{ CK_INPUT, &programPathField },
	{ CK_INPUT, &commandLineField },
	{ CK_CHECK, transferEditBoxes },
	{ CK_RADIO, &hotKeyGroup },
	{ CK_BUTTON, &transferEditNew },
	{ CK_BUTTON, &transferEditModify },
	{ CK_BUTTON, &transferEditCancel },
	{ CK_BUTTON, &transferEditHelp }
};

static char transferEditWindowTitle[] = " Modify/New Transfer Item ";
dialog transferEditDialog = { DIALOG_SHAPE(transferEditWindowTitle, 62, 15),
	&transferEditNew, 9, transferEditControls };

/* ---- asks for parameters of a transfer program ($PROMPT, inferred) */
static char enterProgramParametersText[] = "~Enter Program Parameters                       ";
static caption enterProgramParametersTitle = { 3, 3, 0, enterProgramParametersText };
inputField enterProgramParametersField = { { 3, 4, 47, HC_PROGRAM_PARAMETERS, hintEnterProgramParameters },
	0, 80, 3, 0, 0, &enterProgramParametersTitle };
static button parametersOk = { { 22, 6, 0, HC_OK, hintOk }, okText, pressedOk };
static button parametersCancel = { { 34, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button parametersHelp = { { 45, 6, 0, HC_PARAMETERS_HELP, hintDialogHelp }, helpText, pressHelp };
static control parametersControls[] = {
	{ CK_INPUT, &enterProgramParametersField },
	{ CK_BUTTON, &parametersOk },
	{ CK_BUTTON, &parametersCancel },
	{ CK_BUTTON, &parametersHelp }
};

static char parametersWindowTitle[] = " Program Arguments ";
dialog parametersDialog = { DIALOG_SHAPE(parametersWindowTitle, 55, 7),
	&parametersOk, 4, parametersControls };

/* ---- messages and questions (NOTICE.C): four dialogs with the same title and the same text, which noticeDrawn
   draws. The title, */
static char noticeWindowTitle[] = " Message ";

/* the buttons Yes and No, */
static char askYesNoYesText[] = " ~Yes ";
static char askYesNoNoText[] = " ~No ";

/* Retry, */
static char retryText[] = " ~Retry ";

/* Enter and Cancel; then the dialogs: with Cancel alone, with Yes, No and Cancel, with Retry and Cancel, and with
   Enter and Cancel */
static char enterText[] = " Enter ";
static char noticeCancelText[] = " Cancel ";
drawnControl noticeDrawn = { drawNoticeInDialog, 0 };
static button askYesNoYes = { { 10, 6, 0, HC_YES, hintYes }, askYesNoYesText, pressedYesButton };
static button askYesNoNo = { { 20, 6, 0, HC_NO, hintNo }, askYesNoNoText, pressedNoButton };
static button askRetryRetry = { { 20, 6, 0, HC_RETRY, hintRetry }, retryText, pressedRetryButton };
static button askEnterButton = { { 20, 6, 0, HC_ENTER, hintEnter }, enterText, pressedReturnButton };
static button askYesNoCancel = { { 30, 6, 0, HC_CANCEL, hintCancel }, noticeCancelText, pressedNeitherButton };
static button askCancelButton = { { 16, 6, 0, HC_CANCEL, hintCancel }, noticeCancelText, pressedNeitherButton };
static control askCancelControls[] = {
	{ CK_DRAWN, &noticeDrawn },
	{ CK_BUTTON, &askCancelButton }
};
dialog askCancelDialog = { DIALOG_SHAPE(noticeWindowTitle, 40, 7),
	&askCancelButton, 2, askCancelControls };
static control askYesNoControls[] = {
	{ CK_DRAWN, &noticeDrawn },
	{ CK_BUTTON, &askYesNoYes },
	{ CK_BUTTON, &askYesNoNo },
	{ CK_BUTTON, &askYesNoCancel }
};
dialog askYesNoDialog = { DIALOG_SHAPE(noticeWindowTitle, 40, 7),
	&askYesNoYes, 4, askYesNoControls };
static control askRetryControls[] = {
	{ CK_DRAWN, &noticeDrawn },
	{ CK_BUTTON, &askRetryRetry },
	{ CK_BUTTON, &askYesNoCancel }
};
dialog askRetryDialog = { DIALOG_SHAPE(noticeWindowTitle, 40, 7),
	&askRetryRetry, 3, askRetryControls };
static control askEnterOrCancelControls[] = {
	{ CK_DRAWN, &noticeDrawn },
	{ CK_BUTTON, &askEnterButton },
	{ CK_BUTTON, &askYesNoCancel }
};
dialog askEnterOrCancelDialog = { DIALOG_SHAPE(noticeWindowTitle, 40, 7),
	&askEnterButton, 3, askEnterOrCancelControls };

/* ---- the help window */
static char crossRefText[] = " Cross ~Ref ";
button helpWindowCrossRef = { { 53, 3, 0, HC_IN_WINDOW, hintCrossRef }, crossRefText, pressHelpCrossRef };

static char previousText[] = " ~Previous  ";
static button helpWindowPrevious = { { 53, 6, 0, HC_IN_WINDOW, hintPrevious }, previousText, pressedPrevious };

static char contentsText[] = " ~Contents  ";
button helpWindowContents = { { 53, 8, 0, HC_IN_WINDOW, hintHelpWindowContents }, contentsText, pressHelpContents };

static char indexText[] = " ~Index     ";
static button helpWindowIndex = { { 53, 10, 0, HC_IN_WINDOW, hintHelpWindowIndex }, indexText, pressedIndex };

static char helpWindowCancelText[] = " Cancel    ";
static button helpWindowCancel = { { 53, 15, 0, HC_IN_WINDOW, hintCancel }, helpWindowCancelText, pressedCancel };
ownControl helpWindowOwn = { hitOnHelp, letterHelp, runPane, showHelpPage, hintHelpPage };
static control helpWindowControls[] = {
	{ CK_OWN, &helpWindowOwn },
	{ CK_BUTTON, &helpWindowCrossRef },
	{ CK_BUTTON, &helpWindowPrevious },
	{ CK_BUTTON, &helpWindowContents },
	{ CK_BUTTON, &helpWindowIndex },
	{ CK_BUTTON, &helpWindowCancel }
};

static char helpWindowWindowTitle[] = " Turbo Help ";
dialog helpWindowDialog = { DIALOG_SHAPE(helpWindowWindowTitle, 66, 17),
	&helpWindowCrossRef, 6, helpWindowControls };

/* ---- Window|List */
static char windowsText[] = "~Windows                              ";
static caption windowsTitle = { 1, 0, 0, windowsText };
listBox windowsList = { { LIST_SHAPE(3, 2, 36, 10, WF_LIST), HC_WINDOWS_LIST, hintWindowsList,
	  drawWindowLine, &windowsTitle }, keyDel };
static button windowListOk = { { 42, 3, 0, HC_OK, hintOk }, okText, pressedOk };
static button windowListDelete = { { 42, 6, 0, HC_WINDOW_LIST_DELETE, hintWindowListDelete }, deleteText, pressedDelete };
static button windowListCancel = { { 42, 9, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button windowListHelp = { { 42, 12, 0, HC_WINDOW_LIST_HELP, hintDialogHelp }, helpText, pressHelp };
static control windowListControls[] = {
	{ CK_LIST, &windowsList },
	{ CK_BUTTON, &windowListOk },
	{ CK_BUTTON, &windowListDelete },
	{ CK_BUTTON, &windowListCancel },
	{ CK_BUTTON, &windowListHelp }
};

static char windowListWindowTitle[] = " Window List ";
dialog windowListDialog = { DIALOG_SHAPE(windowListWindowTitle, 52, 13),
	&windowListOk, 5, windowListControls };
