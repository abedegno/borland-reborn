/* target: ovr168 */
/* tprof: ovr119 */
/* opts: -mm -O -d -Y -Z */
/* ASKTEXT.C: asks for a line of text, in a dialog with one input line */
#include "DIALOG.H"
#include "ASK.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

/* variables that the headers declare */
window *dialogWindow;

typedef struct {
	list **history;
	char *initial;
	message far *title;
	char *answer;
} request;

#if !defined(PROFILER) && !defined(INSTALLER)
/* ERRTEXT.C uses it. It may be of STRINGS.C, whose data would lie before this file's */
char enterConditionText[] = "Enter expression for conditional breakpoint";
#endif

/* the keys of an input line */
hint lineHints[] = {
	{ f1Text, helpTitle, K_F1 },
	{ "Ctrl: L", "Restore line", 12 },
	{ "Y", "Delete line", K_CTRL_Y },
	{ 0 }
};

/* the input line, OK, Cancel and Help */
extern dialogItem textItems[];
dialog textDialog = { { 0, 0 }, { 0, 0 }, 1, 0, 0, 0, noText, textItems };
dialogItem textItems[] = {
	{ DI_INPUT, { 1, 0 }, { 0, 0 }, DF_STOP | DF_GROUP, noText },
	{ DI_BUTTON, { 1, 0 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, 33, HT_OK },
	{ DI_BUTTON, { 9, 0 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, 34, HT_CANCEL },
#ifndef INSTALLER
	{ DI_BUTTON, { 21, 0 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
#endif
	{ DI_END }
};

#define LEAST_WIDTH	30
#define MOST_WIDTH	74
#define HISTORY_WIDTH	50		/* longer lines do not make it wider */
#define HISTORY_LINES	5
#ifdef PROFILER
#define TEXT_LINE	176
#else
#define TEXT_LINE	232		/* number of the text in the last line of the screen */
#endif

hint * far textHints(void)
{
	return lineHints;
}

/* for forEach(): make *WIDTH as large as TEXT needs */
int far widestText(char *text, register int *width)
{
	int n;

	if ((n = strlen(text) + 1) > *width)
		*width = smaller(n, HISTORY_WIDTH);
	return 1;
}

int far textDialogEvent(register dialog *d, int item, int event, register request *r)
{
	int width;
	dialogItem *i;
	place *size;

	switch (event) {
	case DE_PREPARE:
		width = 0;
		i = d->items;
		size = &i->size;
#ifndef INSTALLER
		i->help = d->items[3].help = r->title->help;
#endif
		i->line = TEXT_LINE;
		if (r->history)
			forEach(*r->history, (visitor)widestText, &width);
		width = smaller(larger(larger(width + 2, farStrlen(r->title->text) + 5), LEAST_WIDTH), MOST_WIDTH);
		size->row = smaller(listCount(*r->history) + 1, HISTORY_LINES);
		size->column = width;
		i->of.input.history = r->history;
		i->of.input.initial = r->initial;
		WHOLE(d->size) = WHOLE(*size);
		WHOLE(d->size) += 0x404;
		d->title = r->title->text;
		d->items[1].at.row = size->row + 2;
		d->items[2].at.row = size->row + 2;
#ifndef INSTALLER
		d->items[3].at.row = size->row + 2;
#endif
		break;
	case DE_DONE:
		if (item == NO_ITEM)
			r->answer = 0;
		else
			r->answer = itemText(d, 0);
	}
	return 0;
}

char * far pascal askTextDialog(message far *title, register list **history, register char *initial, char emptyToo)
{
	request r;

	r.history = history;
	r.initial = initial;
	r.title = title;
	r.answer = 0;
	if (runDialogBox(&textDialog, (dialogHandler)textDialogEvent, &r) == 0 || (r.answer && !*r.answer && !emptyToo)) {
		dispose(r.answer);
		return 0;
	}
	return r.answer;
}

char * far pascal editWithHistory(message far *title, register list **history, register char *initial)
{
	return askTextDialog(title, history, initial, 0);
}

char * far pascal askMaybeEmpty(message far *title, register char *initial)
{
	return askTextDialog(title, 0, initial, 1);
}

char * far pascal askLine(message far *title, register char *initial)
{
	return askTextDialog(title, 0, initial, 0);
}

char * far pascal askText(message far *title, register list **history)
{
	return askTextDialog(title, history, 0, 0);
}
