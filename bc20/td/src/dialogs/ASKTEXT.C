/* target: ovr168 */
/* tprof: ovr119 */
/* tdw: seg031_0656 */
/* td286: seg100 */
/* td286 bc30: seg104 */
/* td286 opts: -Z- */
/* opts: -mm -O -d -Y -Z */
/* opts30: -mm -O -Z -d */
/* td bc30: ovr175 */
/* tprof bc30: ovr128 */
/* tprof bc30 opts: -mm -O -d -Y */
/* td bc30 opts: -mm -O -d -Y */
/* tdw bc30: seg039_09F0 */
/* tdw bc30 opts: -mm -2 -WS -O -d -v -Fc */
/* tprofw bc30: seg030_0CB2 */
/* tprofw bc30 opts: -mm -2 -WS -O -d -v */
/* tfinst30: -mm -O -d */
/* ASKTEXT.C: asks for a line of text, in a dialog with one input line. The dialog is as wide as the lines of the history need, within
   limits, and shows a few of them */
#include "DIALOG.H"
#include "ASK.H"
#include "HINTTEXT.H"
#include "TEXTS.H"
#if defined(BC30) && !defined(INSTALLER)
#ifndef PROFILER
#define HAS_CLIP_BUTTON			/* Turbo Profiler has no clipboard */
#include "KEYS.H"
#include "CLIPBRD.H"
#endif
#endif

/* variables that the headers declare */
window *dialogWindow;
#ifdef TD286
char unused;				/* match: a byte that nothing uses; only its place is known */
#endif
#if defined(BC30) && !defined(TD286) && (!defined(TDW) || defined(PROFILER))
static char unusedText[7];		/* nothing uses it. In 2.0 there are 7 bytes behind the variables of DRAG.C */
#endif

/* what the handler of the dialog needs to know */
typedef struct {
	list **history;			/* or 0 */
	char *initial;			/* the text at the start, or 0 */
#ifdef BC30
	int pasteAs;			/* PASTE_ */
#endif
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
#ifdef BC30
	{ DI_INPUT, { 1, 0 }, { 0, 0 }, DF_STOP | DF_GROUP, noText, 0, { 0, 0, PASTE_ANY } },
#else
	{ DI_INPUT, { 1, 0 }, { 0, 0 }, DF_STOP | DF_GROUP, noText },
#endif
#ifdef BC30
	{ DI_BUTTON, { 1, 0 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
#else
	{ DI_BUTTON, { 1, 0 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, HELP_OK, HT_OK },
#endif
#if defined(BC30) && !defined(INSTALLER)
#ifdef HAS_CLIP_BUTTON
	{ DI_BUTTON, { 7, 0 }, { 0, 0 }, DF_STOP | DF_GROUP, "Clip...", 'C', { 0 }, HELP_CLIP, HT_CLIP_PASTE },
	{ DI_BUTTON, { 18, 0 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 28, 0 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
#else
	{ DI_BUTTON, { 7, 0 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 17, 0 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
#endif
#else
	{ DI_BUTTON, { 9, 0 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
#ifndef INSTALLER
	{ DI_BUTTON, { 21, 0 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
#endif
#endif
	{ DI_END }
};

#ifdef BC30
#define LEAST_WIDTH	35
#else
#define LEAST_WIDTH	30
#endif
#define MOST_WIDTH	74
#ifdef BC30
#define HISTORY_WIDTH	55
#else
#define HISTORY_WIDTH	50		/* longer lines do not make it wider */
#endif
#define HISTORY_LINES	5

/* the items of the dialog */
#define INPUT_ITEM	0
#define OK_BUTTON	1
#ifdef HAS_CLIP_BUTTON
#define CLIP_BUTTON	2		/* paste from the clipboard */
#define CANCEL_BUTTON	3
#define HELP_BUTTON	4
#else
#define CANCEL_BUTTON	2
#define HELP_BUTTON	3
#define WITH_CLIP	0		/* the button is there */
#define CLIP_BUTTON	4		/* match: behind the others, where nothing uses it */
#endif
#if defined(BC30) && defined(INSTALLER)
#define WITH_HELP	0		/* the button is there */
#endif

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
#ifdef BC30
		i->of.input.pasteAs = r->pasteAs;
#endif
		WHOLE(d->size) = WHOLE(*size);
		WHOLE(d->size) += 4 * FRAME_EDGE;
		d->title = r->title->text;
#ifdef HAS_CLIP_BUTTON
		if (canPaste())
			refreshItem(d, CLIP_BUTTON);
		else
			setItemOff(d, CLIP_BUTTON);
#endif
		d->items[OK_BUTTON].at.row = size->row + 2;
#if defined(BC30) && !defined(INSTALLER)
#ifdef HAS_CLIP_BUTTON
		d->items[CLIP_BUTTON].at.row = size->row + 2;
#endif
		d->items[HELP_BUTTON].at.row = size->row + 2;
		d->items[CANCEL_BUTTON].at.row = size->row + 2;
#ifndef HAS_CLIP_BUTTON
		if (WITH_CLIP)			/* match: never true, but 3.0's compiler leaves a jump */
			d->items[CLIP_BUTTON].at.row = size->row + 2;
#endif
#else
		d->items[CANCEL_BUTTON].at.row = size->row + 2;
#ifdef BC30
		if (WITH_HELP)
			d->items[HELP_BUTTON].at.row = size->row + 2;
#else
#ifndef INSTALLER
		d->items[HELP_BUTTON].at.row = size->row + 2;
#endif
#endif
#endif
		break;
#ifdef HAS_CLIP_BUTTON
	case DE_PRESSED:		/* the input line gets the key then */
		if (item == CLIP_BUTTON) {
			waitingKey = K_PASTE;
			return 1;
		}
		break;
#endif
	case DE_DONE:
		if (item == NO_ITEM)
			r->answer = 0;
		else
			r->answer = itemText(d, INPUT_ITEM);
	}
	return 0;
}

/* ---- a new block with the text, or 0 after Esc; and 0 for an empty text, too, unless EMPTYTOO */
#ifdef BC30
char * far pascal askTextDialog(message TEXT_FAR *title, list **history, char *initial, char emptyToo, int pasteAs)
#else
char * far pascal askTextDialog(message TEXT_FAR *title, list **history, char *initial, char emptyToo)
#endif
{
	request r;

	r.history = history;
	r.initial = initial;
	r.title = title;
	r.answer = 0;
#ifdef BC30
	r.pasteAs = pasteAs;
#endif
	if (runDialogBox(&textDialog, (dialogHandler)textDialogEvent, &r) == 0 || (r.answer && !*r.answer && !emptyToo)) {
		dispose(r.answer);
		return 0;
	}
	return r.answer;
}

#ifdef BC30
char * far pascal editWithHistory(message TEXT_FAR *title, list **history, char *initial, int pasteAs)
{
	return askTextDialog(title, history, initial, 0, pasteAs);
}

char * far pascal askMaybeEmpty(message TEXT_FAR *title, char *initial)
{
	return askTextDialog(title, 0, initial, 1, PASTE_ANY | PASTE_ENTERS);
}

char * far pascal askLine(message TEXT_FAR *title, char *initial)
{
	return askTextDialog(title, 0, initial, 0, PASTE_ANY | PASTE_ENTERS);
}

char * far pascal askText(message TEXT_FAR *title, list **history)
{
	return askTextDialog(title, history, 0, 0, PASTE_ANY | PASTE_ENTERS);
}
#else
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
#endif
