/* target: ovr101 */
/* td286: seg052 */
/* td286 bc30: seg055 */
/* tdw: seg016_0F82 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr105 */
/* tdw bc30: seg017_1122 */
/* EVALDLG.C: "Evaluate/modify" of the Data menu: works out an expression, and changes the variable that it names */
#include "COMMANDS.H"
#include "EXPR.H"
#include "INSPECT.H"
#include "MODWIN.H"
#include "CONFIG.H"
#include "TEXTS.H"
#include "HINTTEXT.H"

#ifdef BC30
#define DF_FROM_HISTORY	0		/* no longer a flag: an item that names no kind to paste cannot be typed in */
#endif

#define EXPRESSION	0		/* the items of the dialog */
#define RESULT		1
#define NEW_VALUE	2
#define EVALUATE	3
#define CANCEL		4
#define HELP		5
#define MODIFY		6

/* the variable that the expression names, for the next "Modify" */
static list *oldExpressions;
static int resultType;
static address resultAt;
static int resultIsInDebugger;
static unsigned evaluatedBitMask;

extern dialogItem evaluateItems[];
dialog evaluateDialog = { { 0, 0 }, { 61, 13 }, 1, 0, 0, 0, 0, evaluateItems };
dialogItem evaluateItems[] = {
	{ DI_INPUT, { 1, 0 }, { 46, 3 }, DF_STOP | DF_GROUP, "Expression", 'p', INPUT_OF(&oldExpressions, PASTE_ANY), BY_VERSION(167, 169), HT_ENTER_EXPRESSION },
	{ DI_INPUT, { 1, 5 }, { 46, 1 }, DF_STOP | DF_GROUP | DF_FROM_HISTORY, "Result", 'R', { 0 }, BY_VERSION(168, 170), HT_RESULT },
	{ DI_INPUT, { 1, 8 }, { 46, 3 }, DF_STOP | DF_GROUP, "New value", 'N', INPUT_OF(0, PASTE_ANY), BY_VERSION(169, 171), HT_ENTER_VALUE },
	{ DI_BUTTON, { 51, 1 }, { 6, 0 }, DF_AT_START | DF_STOP | DF_GROUP, "Eval", 'E', { 0 }, BY_VERSION(170, 172), HT_EVALUATE },
	{ DI_BUTTON, { 51, 4 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 51, 6 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(166, 168), HT_HELP },
	{ DI_BUTTON, { 51, 9 }, { 6, 0 }, DF_STOP | DF_GROUP, "Modify", 'M', { 0 }, BY_VERSION(171, 173), HT_NEW_VALUE },
	{ DI_END }
};
char *languageTitles[] = { cText, cText, pascalText, 0, assemblerText, "C++" };	/* by LANGUAGE_ */

/* the button Modify: gives the variable the new value, and shows what the expression is then */
static void near pascal modify(dialog *d)
{
	char *text;

	text = itemText(d, NEW_VALUE);
	setInputString(d, NEW_VALUE, 0, KEEP_TEXT);
	if (assignValueRefresh(&resultAt, resultType, text, resultIsInDebugger, evaluatedBitMask)) {
		char *expression;

		expression = itemText(d, EXPRESSION);
		evaluateText(expression, 1);
		dispose(expression);
	}
	dispose(text);
	updateScreen(1);
	farStrcpy(scratch, shownResult.text);
	setInputString(d, RESULT, scratch, DF_FROM_HISTORY);
}

/* the button Eval: works out the expression and shows the result, or the message about an error. A new value can only be
   typed when the expression is a variable and holds a single value */
static void near pascal evaluate(dialog *d)
{
	char *text;
	int answer;

	text = itemText(d, EXPRESSION);
	answer = evaluateText(text, 1);
	dispose(text);
	placeOfResult(&resultAt, &resultType, &resultIsInDebugger, &evaluatedBitMask);
	updateScreen(1);
	setInputString(d, EXPRESSION, 0, KEEP_TEXT);
	farStrcpy(scratch, shownResult.text);
	setInputString(d, RESULT, scratch, DF_FROM_HISTORY);
	if (answer == RESULT_IS_VARIABLE && isScalarType(resultType)) {
		setInputString(d, NEW_VALUE, noText, 0);
		refreshItem(d, MODIFY);
	} else {
		if (answer)
			setInputString(d, NEW_VALUE, cannotChangeText, DF_HIDDEN);
		else
			setInputString(d, NEW_VALUE, noText, DF_HIDDEN);
		setItemOff(d, MODIFY);
	}
}

/* the events of the dialog. At the start it offers the word at the cursor of window W, and only the first item shows */
int far evaluateDialogEvent(dialog *d, int item, int event, window *w)
{
	switch (event) {
	case DE_PREPARE:
		d->items[EXPRESSION].of.input.initial = wordAtCursor(w, 0);
		d->items[RESULT].flags |= DF_HIDDEN;
		d->items[NEW_VALUE].flags |= DF_HIDDEN;
		d->items[MODIFY].flags |= DF_HIDDEN;
		break;
	case DE_PRESSED:
		switch (item) {
		case EVALUATE:
			evaluate(d);
			return GO_TO(EVALUATE);
		case MODIFY:
			modify(d);
			return GO_TO(MODIFY);
		}
		break;
	case DE_DONE:
		switch (item) {
		case EXPRESSION:
		case EVALUATE:
			evaluate(d);
			return GO_TO(EXPRESSION);
		case RESULT:
			return GO_TO(RESULT);
		case NEW_VALUE:
		case MODIFY:
			modify(d);
			return GO_TO(NEW_VALUE);
		}
	}
	return 0;
}

/* the command: runs the dialog, whose title has the name of the language */
int far evaluateCommand(void)
{
	char title[40];

	sprintf(title, "Evaluate/modify (%s)", languageTitles[language]);
	evaluateDialog.title = title;
	runDialogBox(&evaluateDialog, (dialogHandler)evaluateDialogEvent, frontWindow);
	return 0;
}
