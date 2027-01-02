/* target: ovr137 */
/* opts: -mm -p -Y -O -Z -d -y -zRBREAKDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* in 3.0: 85 at 0000 */
/* opts in 3.0: -mm -zRBREAKDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* BREAKDLG.C: dialogs of Debug|Breakpoints */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"

/* ---- Debug|Breakpoints */
static char breakpointListLineConditionText[] = "~Breakpoint List             Line#  Condition                Pass    ";
static caption breakpointListLineConditionTitle = { 1, 0, 0, breakpointListLineConditionText };
listBox breakpointList = { { LIST_SHAPE(3, 2, 67, 8, WF_LIST), HC_BREAKPOINT_LIST, hintBreakpointList,
	  listBreaks, &breakpointListLineConditionTitle, 0, 0, 1 }, keyInBreaks };

static char breakpointsOkText[] = "  O~K  ";
static char editText[] = " ~Edit ";
static char deleteText[] = " ~Delete ";
static char viewText[] = " ~View ";
static char atText[] = "  ~At  ";
static button breakpointsOk = { { 3, 12, 0, HC_OK, hintOk }, breakpointsOkText, pressedBreakListOk };
static button breakpointsEdit = { { 12, 12, 0, HC_BREAKPOINTS_EDIT, hintBreakpointsEdit }, editText, pressedEditButton };
static button breakpointsDelete = { { 21, 12, 0, HC_BREAKPOINTS_DELETE, hintBreakpointsDelete }, deleteText, pressedBreakDelete };
static button breakpointsView = { { 32, 12, 0, HC_BREAKPOINTS_VIEW, hintBreakpointsView }, viewText, pressedViewInBreaks };
button breakpointsAt = { { 41, 12, 0, HC_AT, hintBreakAt }, atText, pressedAtBreaks };
static button breakpointsCancel = { { 50, 12, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button breakpointsHelp = { { 61, 12, 0, HC_BREAKPOINTS_HELP, hintDialogHelp }, helpText, pressHelp };
static control breakpointsControls[] = {
	{ CK_LIST, &breakpointList },
	{ CK_BUTTON, &breakpointsOk },
	{ CK_BUTTON, &breakpointsEdit },
	{ CK_BUTTON, &breakpointsDelete },
	{ CK_BUTTON, &breakpointsView },
	{ CK_BUTTON, &breakpointsAt },
	{ CK_BUTTON, &breakpointsCancel },
	{ CK_BUTTON, &breakpointsHelp }
};

static char breakpointsWindowTitle[] = " Breakpoints ";
dialog breakpointsDialog = { DIALOG_SHAPE(breakpointsWindowTitle, 71, 13),
	&breakpointsOk, 8, breakpointsControls };

/* ---- its buttons Edit and, for a new one, New */
static char conditionText[] = "~Condition                     ";
static char passCountText[] = "~Pass Count                    ";
static char fileNameText[] = "~File Name                     ";
static char lineNumberText[] = "~Line Number                   ";
static char modifyText[] = " ~Modify ";
static char newText[] = " ~New    ";
static char breakEditCancelText[] = " Cancel ";
static char breakEditHelpText[] = " Help   ";
static caption conditionTitle = { 3, 2, 0, conditionText };
inputField conditionField = { { 3, 3, 30, HC_CONDITION, hintCondition },
	0, 0, 8, 0, 0, &conditionTitle };
static caption passCountTitle = { 3, 5, 0, passCountText };
inputField passCountField = { { 3, 6, 30, HC_PASS_COUNT, hintPassCount },
	0, 0, 0, 0, 0, &passCountTitle };
static caption fileNameTitle = { 3, 8, 0, fileNameText };
inputField fileNameField = { { 3, 9, 30, HC_BREAK_FILE, hintBreakFile },
	0, 0, 0, testFileOfBreakpoint, IF_CAPITALS, &fileNameTitle };
static caption lineNumberTitle = { 3, 11, 0, lineNumberText };
inputField lineNumberField = { { 3, 12, 30, HC_BREAK_LINE, hintBreakLine },
	0, 0, 0, checkBreakLine, 0, &lineNumberTitle };
static button breakEditModify = { { 38, 3, 0, HC_BREAK_EDIT_MODIFY, hintBreakEditModify }, modifyText, changeBreakpoint };
static button breakEditNew = { { 38, 6, 0, HC_BREAK_EDIT_NEW, hintBreakEditNew }, newText, pressedNewBreakpoint };
static button breakEditCancel = { { 38, 9, 0, HC_CANCEL, hintCancel }, breakEditCancelText, pressedCancel };
static button breakEditHelp = { { 38, 12, 0, HC_BREAK_EDIT_HELP, hintDialogHelp }, breakEditHelpText, pressHelp };
static control breakEditControls[] = {
	{ CK_INPUT, &conditionField },
	{ CK_INPUT, &passCountField },
	{ CK_INPUT, &fileNameField },
	{ CK_INPUT, &lineNumberField },
	{ CK_BUTTON, &breakEditModify },
	{ CK_BUTTON, &breakEditNew },
	{ CK_BUTTON, &breakEditCancel },
	{ CK_BUTTON, &breakEditHelp }
};

static char breakEditWindowTitle[] = " Breakpoint Modify/New ";
dialog breakEditDialog = { DIALOG_SHAPE(breakEditWindowTitle, 48, 13),
	&breakEditModify, 8, breakEditControls };

/* ---- its button At: a breakpoint at a function */
static char symbolNameText[] = "Symbol Name                                ";
static caption symbolNameTitle = { 3, 2, 0, symbolNameText };
inputField symbolNameField = { { 3, 3, 43, HC_SYMBOL_NAME, hintBreakSymbol },
	0, 0, 2, 0, 0, &symbolNameTitle };
static button breakAtOk = { { 17, 6, 0, HC_OK, hintOk }, okText, pressedOk };
static button breakAtCancel = { { 29, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button breakAtHelp = { { 40, 6, 0, HC_BREAK_AT_HELP, hintDialogHelp }, helpText, pressHelp };
static control breakAtControls[] = {
	{ CK_INPUT, &symbolNameField },
	{ CK_BUTTON, &breakAtOk },
	{ CK_BUTTON, &breakAtCancel },
	{ CK_BUTTON, &breakAtHelp }
};

static char breakAtWindowTitle[] = " Breakpoint At Function ";
dialog breakAtDialog = { DIALOG_SHAPE(breakAtWindowTitle, 50, 7),
	&breakAtOk, 4, breakAtControls };
