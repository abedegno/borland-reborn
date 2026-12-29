/* target: ovr171 */
/* tprof: ovr122 */
/* tdw: seg031_1176 */
/* opts: -mm -O -d -Y -Z */
/* QUESTION.C: a question with Yes, No and Help */
#include <stdarg.h>
#include "MESSAGES.H"
#include "DIALOG.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

typedef struct {
	char *text;
	int help;
	char answer;
} question;

#define TEXT_ROOM	132			/* for the question with its arguments */
#define LEAST_WIDTH	28

/* the items of the dialog */
#define TEXT_ITEM	0
#define YES_BUTTON	1
#define NO_BUTTON	2
#define HELP_BUTTON	3

/* the text, Yes, No, and Help */
extern dialogItem questionItems[];
dialog questionDialog = { { 0, 0 }, { 0, 5 }, 1, 0, 0, 1, noText, questionItems };
dialogItem questionItems[] = {
	{ DI_LINE, { 1, 1 }, { 0, 0 }, DF_HIDDEN | DF_STOP | DF_GROUP, noText },
	{ DI_BUTTON, { 1, 3 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, yesWord, 'Y' },
	{ DI_BUTTON, { 11, 3 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, noWord, 'N' },
#ifndef INSTALLER
	{ DI_BUTTON, { 19, 3 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
#endif
	{ DI_END }
};

#ifdef INSTALLER
int far questionDialogEvent(dialog *d, int item, int event, register question *q)
{
#else
int far questionDialogEvent(register dialog *d, int item, int event, question *q)
{
#endif
	switch (event) {
	case DE_PREPARE:
		d->size.column = larger(strlen(q->text) + 2, LEAST_WIDTH);
		d->items[YES_BUTTON].help = d->items[NO_BUTTON].help =
#ifndef INSTALLER
			d->items[HELP_BUTTON].help =
#endif
			q->help;
		d->items[TEXT_ITEM].text = q->text;
		return 1;
	case DE_DONE:
		if (item >= 0)
			q->answer = item == YES_BUTTON ? 1 : 0;
	}
	return 0;
}

/* 1 for Yes; 0 for No and Esc. M is a format for vsprintf() */
int far askQuestion(message far *m, ...)
{
	register va_list arguments;
	question q;
	char text[TEXT_ROOM];

	va_start(arguments, m);
	q.help = m->help;
	q.text = text;
	q.answer = 0;
	farStrcpy(scratch, m->text);
	vsprintf(text, scratch, arguments);
	showPointer();
	runDialogBox(&questionDialog, (dialogHandler)questionDialogEvent, &q);
	hidePointer();
	return q.answer;
}
