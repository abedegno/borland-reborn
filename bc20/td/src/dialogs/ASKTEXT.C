/* target: ovr168 */
/* tprof: ovr119 */
/* tdw: seg031_0656 */
/* td286: seg100 */
/* td286 opts: -Z- */
/* opts: -mm -O -d -Y -Z */
/* ASKTEXT.C: asks for a line of text, in a dialog with one input line. The dialog is as wide as the lines of the history need, within
   limits, and shows a few of them */
#include "DIALOG.H"
#include "ASK.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

/* variables that the headers declare */
window *dialogWindow;
#ifdef TD286
char unused;				/* match: a byte that nothing uses; only its place is known */
#endif

/* what the handler of the dialog needs to know */
typedef struct {
	list **history;			/* or 0 */
	char *initial;			/* the text at the start, or 0 */
	message TEXT_FAR *title;
	char *answer;
} request;

/* the keys of an input line */
hint lineHints[] = {
	{ f1Text, helpTitle, K_F1 },
	{ "Ctrl: L", "Restore line", K_CTRL_L },
	{ "Y", "Delete line", K_CTRL_Y },
	{ 0 }
};

/* the input line, OK, Cancel and Help */
extern dialogItem textItems[];
dialog textDialog = { { 0, 0 }, { 0, 0 }, 1, 0, 0, 0, noText, textItems };
dialogItem textItems[] = {
	{ DI_INPUT, { 1, 0 }, { 0, 0 }, DF_STOP | DF_GROUP, noText },
	{ DI_BUTTON, { 1, 0 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 9, 0 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
#ifndef INSTALLER
	{ DI_BUTTON, { 21, 0 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
#endif
	{ DI_END }
};

#define LEAST_WIDTH	30
#define MOST_WIDTH	74
#define HISTORY_WIDTH	50		/* longer lines do not make it wider */
#define HISTORY_LINES	5

/* the items of the dialog */
#define INPUT_ITEM	0
#define OK_BUTTON	1
#define CANCEL_BUTTON	2
#define HELP_BUTTON	3

hint * far textHints(void)
{
	return lineHints;
}

/* for forEach(): make *WIDTH as large as TEXT needs */
int far widestText(char *text, int *width)
{
	int n;

	if ((n = strlen(text) + 1) > *width)
		*width = smaller(n, HISTORY_WIDTH);
	return 1;
}

int far textDialogEvent(dialog *d, int item, int event, request *r)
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
		i->help = d->items[HELP_BUTTON].help = r->title->help;
#endif
		i->line = HT_ENTER_ITEM;
		if (r->history)
			forEach(*r->history, (visitor)widestText, &width);
		width = smaller(larger(larger(width + 2, farStrlen(r->title->text) + 5), LEAST_WIDTH), MOST_WIDTH);
		/* bug (read, not run): askLine() and askMaybeEmpty() have no history, and this reads the word at address 0 then */
		size->row = smaller(listCount(*r->history) + 1, HISTORY_LINES);
		size->column = width;
		i->of.input.history = r->history;
		i->of.input.initial = r->initial;
		WHOLE(d->size) = WHOLE(*size);
		WHOLE(d->size) += 4 * FRAME_EDGE;
		d->title = r->title->text;
		d->items[OK_BUTTON].at.row = size->row + 2;
		d->items[CANCEL_BUTTON].at.row = size->row + 2;
#ifndef INSTALLER
		d->items[HELP_BUTTON].at.row = size->row + 2;
#endif
		break;
	case DE_DONE:
		if (item == NO_ITEM)
			r->answer = 0;
		else
			r->answer = itemText(d, INPUT_ITEM);
	}
	return 0;
}

/* ---- a new block with the text, or 0 after Esc; and 0 for an empty text, too, unless EMPTYTOO */
char * far pascal askTextDialog(message TEXT_FAR *title, list **history, char *initial, char emptyToo)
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

char * far pascal editWithHistory(message TEXT_FAR *title, list **history, char *initial)
{
	return askTextDialog(title, history, initial, 0);
}

char * far pascal askMaybeEmpty(message TEXT_FAR *title, char *initial)
{
	return askTextDialog(title, 0, initial, 1);
}

char * far pascal askLine(message TEXT_FAR *title, char *initial)
{
	return askTextDialog(title, 0, initial, 0);
}

char * far pascal askText(message TEXT_FAR *title, list **history)
{
	return askTextDialog(title, history, 0, 0);
}
