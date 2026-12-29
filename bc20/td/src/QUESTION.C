/* target: ovr171 */
/* tprof: ovr122 */
/* opts: -mm -O -d -Y -Z */
/* QUESTION.C: a question with Yes, No and Help */
#include <stdarg.h>
#include "MESSAGES.H"
#include "DIALOG.H"

typedef struct {
	char *text;
	int help;
	char answer;
} question;

#define YES_BUTTON	1

extern dialog questionDialog;		/* 699Ch: the text, Yes, No, and Help */

int far questionDialogEvent(register dialog *d, int item, int event, question *q)
{
	switch (event) {
	case DE_PREPARE:
		d->size.column = larger(strlen(q->text) + 2, 28);
		d->items[1].help = d->items[2].help = d->items[3].help = q->help;
		d->items[0].text = q->text;
		return 1;
	case DE_DONE:
		if (item >= 0)
			q->answer = item == YES_BUTTON ? 1 : 0;
	}
	return 0;
}

int far askQuestion(message far *m, ...)
{
	register va_list arguments;
	question q;
	char text[132];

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
