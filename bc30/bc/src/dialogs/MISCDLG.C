/* in 3.0: 89 at 0000 */
/* opts in 3.0: -mm -zRMISCDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* MISCDLG.C: About, errors and questions, the transfer programs, the help window and the list of windows */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "DLGVARS.H"

/* used before they are defined */
extern drawnControl noticeDrawn;

/* ---- System menu|About */
static char teamText[] = "~~~Borland C++~team members~~Don Ahn~Mark Alexander~Bob Arnson~James Bach~Pete Becker~Latesh Bhatia~Eli Boling~Keimpe Bronkhorst~Lee Cantey~Garnet Chaney~Liang-Jye Chang~David Ching~Bonnie Cohen~Michael Cuff~Charles Dickerson~Steve Drake~David Draper~Peter Eden~Greg Ellison~Judy Fitzgerald~Lynn Flink~Lars Frid-Nielsen~Paul Fussell~Carol Geary~Bret Gillis~Julie Gray~Laura Grenyo~Paul Gross~Arthur Guo~Craig Hansen-Sturm~John Ho~Dan Horn~Jon Howell~David Intersimone~Dana Jeffries~Linda Jeffries~S. JeyaRajan~Philippe Kahn~Spencer Kimball~Peter Kukol~Alex Lane~G\240bor Ligeti~Sin Lew~Linda Lowther~Scott Lund~Susan Marfield~Sidney Markowitz~K.A. McCord~Mike Malone~Marina Michaels~Kathy Money~Sekaran Nanja~Rob Pearson~Dirk Pellett~Matt Pietrek~Loan Pham~Christine Phan~Brian Russel~Phil Rose~Robin Rosenberg~Jeff Stock~Rick Schell~Tamra Selfridge~Tayloe Stansbury~Eric Swenson~Tamah Swenson~David Taylor~Abel Torres~Bruce Tribbensee~Eugene Wang~Mike Weisert~Pat Williams~Nancy Wood~Chopin Yen~~~~~~";
static char borlandCppText[] = "Borland C++";
static char copyrightC19901991Text[] = "Copyright (c) 1990, 1991 by";
static char borlandInternationalIncText[] = "Borland International, Inc.";
static caption borlandCTitle = { 13, 2, 12, borlandCppText };
static caption aboutTitle = { 12, 4, 16, versionText };
static caption copyrightC19901991ByTitle = { 5, 6, 28, copyrightC19901991Text };
static caption borlandInternationalIncTitle = { 5, 8, 28, borlandInternationalIncText };
static caption teamTitle = { 6, 4, 26, teamText };
static ownControl aboutOwn = { 0, letterInAbout, 0, drawAbout, &teamTitle };
static button aboutOk = { { 14, 10, 0, HC_ABOUT_OK, hintOk }, okText, pressedOk };
static control aboutControls[] = {
	{ CK_TEXT, &borlandCTitle },
	{ CK_TEXT, &aboutTitle },
	{ CK_TEXT, &copyrightC19901991ByTitle },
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
listBox programTitlesList = { { LIST_SHAPE(3, 2, 22, 10, WF_LIST),
	HC_PROGRAM_TITLES_LIST, hintProgramTitlesList, showPrograms, &programTitlesTitle, 0, 0, 0, 10, 0, 0, 0 }, keyDel };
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

/* ---- its buttons Edit and New, with the keys of the command set Alternate */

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
static choice alternateHotKeyChoices[] = {
	{ { 45, 3, 0, HC_HOT_KEY, hintHotKey }, unassignedText, 0 },
	{ { 45, 4, 0, HC_HOT_KEY, hintHotKey }, shiftF2Text, -0x35L },
	{ { 45, 5, 0, HC_HOT_KEY, hintHotKey }, shiftF3Text, -0x34L },
	{ { 45, 6, 0, HC_HOT_KEY, hintHotKey }, shiftF4Text, -0x33L },
	{ { 45, 7, 0, HC_HOT_KEY, hintHotKey }, shiftF5Text, -0x32L },
	{ { 45, 8, 0, HC_HOT_KEY, hintHotKey }, shiftF6Text, -0x31L },
	{ { 45, 9, 0, HC_HOT_KEY, hintHotKey }, shiftF7Text, -0x30L },
	{ { 45, 10, 0, HC_HOT_KEY, hintHotKey }, shiftF8Text, -0x2fL },
	{ { 45, 11, 0, HC_HOT_KEY, hintHotKey }, shiftF9Text, -0x2eL },
	{ { 45, 12, 0, HC_HOT_KEY, hintHotKey }, shiftF10Text, -0x2dL }
};
radioGroup alternateHotKeyGroup = { 0, 0, 10, alternateHotKeyChoices, &hotKeyTitle };
static char newText[] = " ~New    ";
static char modifyText[] = " ~Modify ";
static char noticeCancelText[] = " Cancel ";
static char transferEditHelpText[] = " Help   ";
button alternateEditNew = { { 11, 14, 0, HC_TRANSFER_EDIT_NEW, hintTransferEditNew }, newText, pressedTransferNew };
button alternateEditModify = { { 24, 14, 0, HC_TRANSFER_EDIT_MODIFY, hintTransferEditModify }, modifyText, pressedModifyTransfer };
static button alternateEditCancel = { { 37, 14, 0, HC_CANCEL, hintCancel }, noticeCancelText, pressedCancel };
static button alternateEditHelp = { { 50, 14, 0, HC_TRANSFER_EDIT_HELP, hintDialogHelp }, transferEditHelpText, pressHelp };
static char translatorText[] = "T~ranslator ";
checkBox transferEditBoxes[] = {
	{ { 3, 11, 0, HC_TRANSLATOR, hintTranslator }, translatorText,
	  0, 1, 1, 0, 0, 0, 0, 0 }
};
static control alternateEditControls[] = {
	{ CK_INPUT, &programTitleField },
	{ CK_INPUT, &programPathField },
	{ CK_INPUT, &commandLineField },
	{ CK_CHECK, transferEditBoxes },
	{ CK_RADIO, &alternateHotKeyGroup },
	{ CK_BUTTON, &alternateEditNew },
	{ CK_BUTTON, &alternateEditModify },
	{ CK_BUTTON, &alternateEditCancel },
	{ CK_BUTTON, &alternateEditHelp }
};
static char alternateEditWindowTitle[] = " Modify/New Transfer Item ";
dialog alternateEditDialog = { DIALOG_SHAPE(alternateEditWindowTitle, 62, 15),
	&alternateEditNew, 9, alternateEditControls };

/* ---- the same with the keys of CUA */

static char transferEditUnassignedText[] = "~Unassigned    ";
static char altShiftF2Text[] = "Alt+Shift F~2  ";
static char altShiftF3Text[] = "Alt+Shift F~3  ";
static char altShiftF4Text[] = "Alt+Shift F~4  ";
static char altShiftF5Text[] = "Alt+Shift F~5  ";
static char altShiftF6Text[] = "Alt+Shift F~6  ";
static char altShiftF7Text[] = "Alt+Shift F~7  ";
static char altShiftF8Text[] = "Alt+Shift F~8  ";
static char altShiftF9Text[] = "Alt+Shift F~9  ";
static char altShiftF10Text[] = "Alt+Shift F~10 ";
static choice hotKeyChoices[] = {
	{ { 45, 3, 0, HC_HOT_KEY, hintHotKey }, transferEditUnassignedText, 0 },
	{ { 45, 4, 0, HC_HOT_KEY, hintHotKey }, altShiftF2Text, -0x35L },
	{ { 45, 5, 0, HC_HOT_KEY, hintHotKey }, altShiftF3Text, -0x34L },
	{ { 45, 6, 0, HC_HOT_KEY, hintHotKey }, altShiftF4Text, -0x33L },
	{ { 45, 7, 0, HC_HOT_KEY, hintHotKey }, altShiftF5Text, -0x32L },
	{ { 45, 8, 0, HC_HOT_KEY, hintHotKey }, altShiftF6Text, -0x31L },
	{ { 45, 9, 0, HC_HOT_KEY, hintHotKey }, altShiftF7Text, -0x30L },
	{ { 45, 10, 0, HC_HOT_KEY, hintHotKey }, altShiftF8Text, -0x2fL },
	{ { 45, 11, 0, HC_HOT_KEY, hintHotKey }, altShiftF9Text, -0x2eL },
	{ { 45, 12, 0, HC_HOT_KEY, hintHotKey }, altShiftF10Text, -0x2dL }
};
radioGroup hotKeyGroup = { 0, 0, 10, hotKeyChoices, &hotKeyTitle };
button transferEditNew = { { 15, 14, 0, HC_TRANSFER_EDIT_NEW, hintTransferEditNew }, newText, pressedTransferNew };
button transferEditModify = { { 28, 14, 0, HC_TRANSFER_EDIT_MODIFY, hintTransferEditModify }, modifyText, pressedModifyTransfer };
static button transferEditCancel = { { 41, 14, 0, HC_CANCEL, hintCancel }, noticeCancelText, pressedCancel };
static button transferEditHelp = { { 54, 14, 0, HC_TRANSFER_EDIT_HELP, hintDialogHelp }, transferEditHelpText, pressHelp };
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
dialog transferEditDialog = { DIALOG_SHAPE(alternateEditWindowTitle, 66, 15),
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

static char askCancelWindowTitle[] = " Message ";
static char askYesNoYesText[] = " ~Yes ";
static char askYesNoNoText[] = " ~No ";
static char retryText[] = " ~Retry ";
static char enterText[] = " Enter ";
static char askCancelNoticeCancelText[] = " Cancel ";
drawnControl noticeDrawn = { drawNoticeInDialog, 0 };
static button askYesNoYes = { { 10, 6, 0, HC_YES, hintYes }, askYesNoYesText, pressedYesButton };
static button askYesNoNo = { { 20, 6, 0, HC_NO, hintNo }, askYesNoNoText, pressedNoButton };
static button askRetryRetry = { { 20, 6, 0, HC_RETRY, hintRetry }, retryText, pressedRetryButton };
static button askEnterOrCancelEnter = { { 20, 6, 0, HC_ENTER, hintEnter }, enterText, pressedReturnButton };
static button askYesNoCancel = { { 30, 6, 0, HC_CANCEL, hintCancel }, askCancelNoticeCancelText, pressedNeitherButton };
static button askCancelCancel = { { 16, 6, 0, HC_CANCEL, hintCancel }, askCancelNoticeCancelText, pressedNeitherButton };
static control askCancelControls[] = {
	{ CK_DRAWN, &noticeDrawn },
	{ CK_BUTTON, &askCancelCancel }
};
dialog askCancelDialog = { DIALOG_SHAPE(askCancelWindowTitle, 40, 7),
	&askCancelCancel, 2, askCancelControls };

static control askYesNoControls[] = {
	{ CK_DRAWN, &noticeDrawn },
	{ CK_BUTTON, &askYesNoYes },
	{ CK_BUTTON, &askYesNoNo },
	{ CK_BUTTON, &askYesNoCancel }
};
dialog askYesNoDialog = { DIALOG_SHAPE(askCancelWindowTitle, 40, 7),
	&askYesNoYes, 4, askYesNoControls };

static control askRetryControls[] = {
	{ CK_DRAWN, &noticeDrawn },
	{ CK_BUTTON, &askRetryRetry },
	{ CK_BUTTON, &askYesNoCancel }
};
dialog askRetryDialog = { DIALOG_SHAPE(askCancelWindowTitle, 40, 7),
	&askRetryRetry, 3, askRetryControls };

static control askEnterOrCancelControls[] = {
	{ CK_DRAWN, &noticeDrawn },
	{ CK_BUTTON, &askEnterOrCancelEnter },
	{ CK_BUTTON, &askYesNoCancel }
};
dialog askEnterOrCancelDialog = { DIALOG_SHAPE(askCancelWindowTitle, 40, 7),
	&askEnterOrCancelEnter, 3, askEnterOrCancelControls };

/* ---- without Cancel */

static control askYesOrNoControls[] = {
	{ CK_DRAWN, &noticeDrawn },
	{ CK_BUTTON, &askYesNoYes },
	{ CK_BUTTON, &askYesNoNo }
};
dialog askYesOrNoDialog = { DIALOG_SHAPE(askCancelWindowTitle, 40, 7),
	&askYesNoYes, 3, askYesOrNoControls };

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
listBox windowsList = { { LIST_SHAPE(3, 2, 36, 10, WF_LIST),
	HC_WINDOWS_LIST, hintWindowsList, drawWindowLine, &windowsTitle }, keyDel };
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
