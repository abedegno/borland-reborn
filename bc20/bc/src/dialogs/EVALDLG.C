/* target: ovr144 */
/* opts: -mm -p -Y -O -Z -d -y -zREVALDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* in 3.0: 88 at 0000 */
/* opts in 3.0: -mm -zREVALDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* EVALDLG.C: dialogs of the debugger: evaluate, inspect, watch, call stack */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DLGVARS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"
#include "DEBUGGER.H"

/* ---- Debug|Evaluate/modify */
static char expressionText[] = "E~xpression                         ";
static char resultText[] = "~Result                             ";
static char newValueText[] = "~New Value                          ";
static char evaluateText[] = " ~Evaluate ";
static char modifyText[] = " ~Modify   ";
static char evaluateCancelText[] = " Cancel   ";
static char evaluateHelpText[] = " Help     ";
static caption expressionTitle = { 3, 2, 0, expressionText };
inputField expressionField = { { 3, 3, 35, HC_EXPRESSION, hintExpression },
	evalExpression, 256, 4, checkOperand, IF_WORD, &expressionTitle };
static caption resultTitle = { 3, 5, 0, resultText };
inputField resultField = { { 3, 6, 35, HC_RESULT, hintResult },
	resultLine, 256, 0, checkResult, IF_READ_ONLY, &resultTitle };
static caption newValueTitle = { 3, 8, 0, newValueText };
inputField newValueField = { { 3, 9, 35, HC_EVALUATE_NEW_VALUE, hintEvaluateNewValue },
	valueEntered, 256, 4, checkValueNew, 0, &newValueTitle };
button evaluateEvaluate = { { 43, 3, 0, HC_EVALUATE, hintEvaluate }, evaluateText, pressedEvaluateNow };
button evaluateModify = { { 43, 6, 0, HC_MODIFY_EXPRESSION, hintModifyExpression }, modifyText, modifyExpression };
static button evaluateCancel = { { 43, 9, 0, HC_CANCEL, hintCancel }, evaluateCancelText, pressedCancel };
static button evaluateHelp = { { 43, 12, 0, HC_EVALUATE_HELP, hintDialogHelp }, evaluateHelpText, pressHelp };
static control evaluateControls[] = {
	{ CK_INPUT, &expressionField },
	{ CK_INPUT, &resultField },
	{ CK_INPUT, &newValueField },
	{ CK_BUTTON, &evaluateEvaluate },
	{ CK_BUTTON, &evaluateModify },
	{ CK_BUTTON, &evaluateCancel },
	{ CK_BUTTON, &evaluateHelp }
};

static char evaluateWindowTitle[] = " Evaluate and Modify ";
dialog evaluateDialog = { DIALOG_SHAPE(evaluateWindowTitle, 55, 13),
	&evaluateEvaluate, 7, evaluateControls };

/* ---- Debug|Inspect */
static char inspectInspectText[] = "~Inspect                       ";
static caption inspectTitle = { 3, 2, 0, inspectInspectText };
static inputField inspectField = { { 3, 3, 30, HC_INSPECT_OBJECT, hintInspectObject },
	inspectText, 256, 2, 0, IF_WORD, &inspectTitle };
static button inspectOk = { { 3, 6, 0, HC_OK, hintOk }, okText, pressedInspectOk };
static button inspectCancel = { { 15, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button inspectHelp = { { 27, 6, 0, HC_INSPECT_HELP, hintDialogHelp }, helpText, pressHelp };
static control inspectControls[] = {
	{ CK_INPUT, &inspectField },
	{ CK_BUTTON, &inspectOk },
	{ CK_BUTTON, &inspectCancel },
	{ CK_BUTTON, &inspectHelp }
};

static char inspectWindowTitle[] = " Data Inspect ";
dialog inspectDialog = { DIALOG_SHAPE(inspectWindowTitle, 37, 7),
	&inspectOk, 4, inspectControls };

/* ---- a new value in an inspector window */
static char modifyNewValueText[] = "~New Value                     ";
static caption modifyNewValueTitle = { 3, 2, 0, modifyNewValueText };
static inputField modifyNewValueField = { { 3, 3, 30, HC_MODIFY_NEW_VALUE, hintModifyNewValue },
	inspectText, 256, 2, 0, IF_WORD, &modifyNewValueTitle };
static button modifyHelp = { { 27, 6, 0, HC_MODIFY_HELP, hintDialogHelp }, helpText, pressHelp };
static control modifyControls[] = {
	{ CK_INPUT, &modifyNewValueField },
	{ CK_BUTTON, &inspectOk },
	{ CK_BUTTON, &inspectCancel },
	{ CK_BUTTON, &modifyHelp }
};

static char modifyWindowTitle[] = " Modify Data ";
dialog modifyDialog = { DIALOG_SHAPE(modifyWindowTitle, 37, 7),
	&inspectOk, 4, modifyControls };

/* ---- which elements of an array an inspector window shows */
static char startingIndexText[] = "~Starting Index";
static char countText[] = "~Count         ";
static caption startingIndexTitle = { 3, 2, 0, startingIndexText };
static inputField startingIndexField = { { 3, 3, 14, HC_STARTING_INDEX, hintStartingIndex },
	rangeStart, 10, 2, 0, 0, &startingIndexTitle };
static caption countTitle = { 3, 6, 0, countText };
static inputField countField = { { 3, 7, 14, HC_COUNT, hintCount },
	rangeSize, 10, 2, 0, 0, &countTitle };
static button rangeOk = { { 22, 3, 0, HC_OK, hintOk }, okText, pressedOk };
static button rangeCancel = { { 22, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button rangeHelp = { { 22, 9, 0, HC_RANGE_HELP, hintDialogHelp }, helpText, pressHelp };
static control rangeControls[] = {
	{ CK_INPUT, &startingIndexField },
	{ CK_INPUT, &countField },
	{ CK_BUTTON, &rangeOk },
	{ CK_BUTTON, &rangeCancel },
	{ CK_BUTTON, &rangeHelp }
};

static char rangeWindowTitle[] = " Range Inspect ";
dialog rangeDialog = { DIALOG_SHAPE(rangeWindowTitle, 32, 10),
	&rangeOk, 5, rangeControls };

/* ---- a watch expression; the program sets the title */
#ifdef BC30
static char watchExpressionText[] = "~Watch Expression                               ";
#else
static char watchExpressionText[] = "~Watch Expression                                ";
#endif
static caption watchExpressionTitle = { 3, 2, 0, watchExpressionText };
inputField watchExpressionField = { { 3, 3, 47, HC_IN_WINDOW, hintNoText },
	0, 80, 3, 0, IF_WORD, &watchExpressionTitle };
static button watchOk = { { 22, 5, 0, HC_OK, hintOk }, okText, pressedOk };
static button watchCancel = { { 34, 5, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
button watchHelp = { { 45, 5, 0, HC_IN_WINDOW, hintDialogHelp }, helpText, pressHelp };
static control watchControls[] = {
	{ CK_INPUT, &watchExpressionField },
	{ CK_BUTTON, &watchOk },
	{ CK_BUTTON, &watchCancel },
	{ CK_BUTTON, &watchHelp }
};
dialog watchDialog = { DIALOG_SHAPE(0, 55, 6),
	&watchOk, 4, watchControls };

/* ---- Debug|Call stack */
static char callStackText[] = "~Call Stack                           ";
static caption callStackTitle = { 1, 0, 0, callStackText };
listBox callStackList = { { LIST_SHAPE(3, 2, 36, 10, WF_LIST), HC_CALL_STACK_LIST, hintCallStackList,
	  stackList, &callStackTitle } };
static button callStackOk = { { 42, 6, 0, HC_OK, hintOk }, okText, pressedOk };
static button callStackCancel = { { 42, 9, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button callStackHelp = { { 42, 12, 0, HC_CALL_STACK_HELP, hintDialogHelp }, helpText, pressHelp };
static control callStackControls[] = {
	{ CK_LIST, &callStackList },
	{ CK_BUTTON, &callStackOk },
	{ CK_BUTTON, &callStackCancel },
	{ CK_BUTTON, &callStackHelp }
};

static char callStackWindowTitle[] = " Call Stack ";
dialog callStackDialog = { DIALOG_SHAPE(callStackWindowTitle, 52, 13),
	&callStackOk, 4, callStackControls };
