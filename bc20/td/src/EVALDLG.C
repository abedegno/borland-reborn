/* target: ovr101 */
/* opts: -mm -O -d -Y -Z */
/* EVALDLG.C: "Evaluate/modify" of the Data menu: works out an expression, and changes the variable that it names */
#include "D2.H"

#define EXPRESSION	0		/* the items of the dialog */
#define RESULT		1
#define NEW_VALUE	2
#define EVALUATE	3
#define CANCEL		4
#define HELP		5
#define MODIFY		6
#define GO_TO(item)	((item) + 1)	/* answers of the handler: stay open, and go to that item */

#define CAN_BE_CHANGED	2		/* evaluateText(): the expression is a variable */

/* the variable that the expression names, for the next "Modify" */
int resultIsInDebugger;
address resultAt;
unsigned evaluatedBitMask;
list *oldTexts;
int resultType;

extern char cannotChangeText[];		/* 5B8Dh: "Cannot be changed" */
extern char cText[], pascalText[], assemblerText[], cancelText[];

extern dialogItem evaluateItems[];
dialog evaluateDialog = { { 0, 0 }, { 61, 13 }, 1, 0, 0, 0, evaluateItems };
dialogItem evaluateItems[] = {
	{ DI_INPUT, { 1, 0 }, { 46, 3 }, DF_STOP | DF_GROUP, "Expression", 'p', { &oldTexts }, 167, 4 },
	{ DI_INPUT, { 1, 5 }, { 46, 1 }, DF_STOP | DF_GROUP | DF_FROM_HISTORY, "Result", 'R', { 0 }, 168, 5 },
	{ DI_INPUT, { 1, 8 }, { 46, 3 }, DF_STOP | DF_GROUP, "New value", 'N', { 0 }, 169, 3 },
	{ DI_BUTTON, { 51, 1 }, { 6, 0 }, DF_AT_START | DF_STOP | DF_GROUP, "Eval", 'E', { 0 }, 170, 2 },
	{ DI_BUTTON, { 51, 4 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, 34, 0xE3 },
	{ DI_BUTTON, { 51, 6 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 166, 0xE4 },
	{ DI_BUTTON, { 51, 9 }, { 6, 0 }, DF_STOP | DF_GROUP, "Modify", 'M', { 0 }, 171, 1 },
	{ DI_END }
};
char *languageTitles[] = { cText, cText, pascalText, 0, assemblerText, "C++" };	/* by LANGUAGE_ */

static void near pascal modify(register dialog *d)
{
	char *text;
	char *expression;

	text = itemText(d, NEW_VALUE);
	setInputString(d, NEW_VALUE, 0, KEEP_TEXT);
	if (assignValueRefresh(&resultAt, resultType, text, resultIsInDebugger, evaluatedBitMask)) {
		expression = itemText(d, EXPRESSION);
		evaluateText(expression, 1);
		dispose(expression);
	}
	dispose(text);
	updateScreen(1);
	farStrcpy(scratch, shownResult.text);
	setInputString(d, RESULT, scratch, DF_FROM_HISTORY);
}

static void near pascal evaluate(register dialog *d)
{
	char *text;
	register int answer;

	text = itemText(d, EXPRESSION);
	answer = evaluateText(text, 1);
	dispose(text);
	placeOfResult(&resultAt, &resultType, &resultIsInDebugger, &evaluatedBitMask);
	updateScreen(1);
	setInputString(d, EXPRESSION, 0, KEEP_TEXT);
	farStrcpy(scratch, shownResult.text);
	setInputString(d, RESULT, scratch, DF_FROM_HISTORY);
	if (answer == CAN_BE_CHANGED && isScalarType(resultType)) {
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

int far evaluateDialogEvent(register dialog *d, register int item, int event, window *w)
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

int far evaluateCommand(void)
{
	char title[40];

	sprintf(title, "Evaluate/modify (%s)", languageTitles[language]);
	evaluateDialog.title = title;
	runDialogBox(&evaluateDialog, (dialogHandler)evaluateDialogEvent, currentWindow);
	return 0;
}
