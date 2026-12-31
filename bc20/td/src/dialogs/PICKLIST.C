/* target: ovr166 */
/* tprof: ovr123 */
/* tdw: seg033_0128 */
/* td286: seg003 */
/* td286 bc30: seg003 */
/* td286 opts: -Z- */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr173 */
/* td bc30 opts: -mm -O -d -Y */
/* tprof bc30: ovr132 */
/* tprof bc30 opts: -mm -O -d -Y */
/* tdw bc30: seg042_0122 */
/* tdw bc30 opts: -mm -2 -WS -O -d -v -Fc */
/* tprofw bc30: seg030_18E2 */
/* tprofw bc30 opts: -mm -2 -WS -O -d -v */
/* PICKLIST.C: lets the user select a line of a list, in a dialog that is as large as the list needs. The lines come from functions of the
   caller */
#include "DIALOG.H"
#include "ASK.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

typedef struct {
	int chosen;			/* number of the line, from 1 on; 0 for none */
	message TEXT_FAR *title;
	listSource source;
	char flags;			/* how letters find a line: FIND_ */
} request;

/* the list, OK, Cancel and Help */
extern dialogItem listItems[];
dialog listDialog = { { 0, 0 }, { 0, 0 }, 1, 0, 0, 0, noText, listItems };
dialogItem listItems[] = {
	{ DI_LIST, { 1, 0 }, { 0, 0 }, DF_STOP | DF_GROUP, noText },
	{ DI_BUTTON, { 1, 0 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 7, 0 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 17, 0 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
	{ DI_END }
};
#ifdef BC30
/* the same with a button that makes the answer negative */
extern dialogItem pasteItems[];
dialog pasteDialog = { { 0, 0 }, { 0, 0 }, 1, 0, 0, 0, noText, pasteItems };
dialogItem pasteItems[] = {
	{ DI_LIST, { 1, 0 }, { 0, 0 }, DF_STOP | DF_GROUP, noText },
	{ DI_BUTTON, { 1, 0 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 7, 0 }, { 0, 0 }, DF_DEFAULT | DF_STOP | DF_GROUP, pasteWord, 'P', { 0 }, HELP_PASTE, HT_CLIP_PASTE_AND_ACCEPT },
	{ DI_BUTTON, { 16, 0 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 26, 0 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
	{ DI_END }
};
#endif

#define LEAST_WIDTH	21
#ifdef BC30
#define PASTE_WIDTH	31			/* with the other button */
#endif
#define MOST_WIDTH	60
#define MOST_ROWS	15

/* the items of the dialog */
#define LIST_ITEM	0
#define OK_BUTTON	1
#define CANCEL_BUTTON	2
#define HELP_BUTTON	3
#ifdef BC30
/* and of the one with "Paste" */
#define PASTE_BUTTON	2
#define PL_CANCEL	3
#define PL_HELP		4
#endif

int far listDialogEvent(dialog *d, int item, int event, request *r)
{
	int n;
	int width;
	int count;
	dialogItem *i;
	place *size;

	switch (event) {
	case DE_PREPARE:
		width = 0;
		count = r->source.count(r->source.context);
		i = d->items;
		size = &i->size;
		for (n = 1; n <= count; n++) {
			int length;

			if ((length = strlen(r->source.text(n, r->source.context))) >= width)
				width = length + 1;
		}
		clamp(&width, larger(LEAST_WIDTH, farStrlen(r->title->text) + BY_VERSION(1, 3)), MOST_WIDTH);
		i->help = d->items[HELP_BUTTON].help = r->title->help;
		i->line = HT_PICK_ITEM;
		size->column = width;
		size->row = smaller(count, MOST_ROWS);
		WHOLE(d->size) = WHOLE(*size);
		WHOLE(d->size) += 4 * FRAME_EDGE;
		d->title = r->title->text;
		i->of.choice.flags = r->flags;
		i->of.choice.source = &r->source;
		d->items[OK_BUTTON].at.row = size->row + 2;
		d->items[CANCEL_BUTTON].at.row = size->row + 2;
		d->items[HELP_BUTTON].at.row = size->row + 2;
		break;
	case DE_DONE:
		if (item == NO_ITEM)
			r->chosen = 0;
		else
			r->chosen = chosenNumber(d, LIST_ITEM);
	}
	return 0;
}

#ifdef BC30
int far pasteDialogEvent(dialog *d, int item, int event, request *r)
{
	int n;
	int width;
	int count;
	dialogItem *i;
	place *size;

	switch (event) {
	case DE_PREPARE:
		width = 0;
		count = r->source.count(r->source.context);
		i = d->items;
		size = &i->size;
		for (n = 1; n <= count; n++) {
			int length;

			if ((length = strlen(r->source.text(n, r->source.context))) >= width)
				width = length + 1;
		}
		clamp(&width, larger(PASTE_WIDTH, farStrlen(r->title->text) + 1), MOST_WIDTH);
		i->help = d->items[PL_HELP].help = r->title->help;
		i->line = HT_PICK_ITEM;
		size->column = width;
		size->row = smaller(count, MOST_ROWS);
		WHOLE(d->size) = WHOLE(*size);
		WHOLE(d->size) += 4 * FRAME_EDGE;
		d->title = r->title->text;
		i->of.choice.flags = r->flags;
		i->of.choice.source = &r->source;
		d->items[OK_BUTTON].at.row = size->row + 2;
		d->items[PASTE_BUTTON].at.row = size->row + 2;
		d->items[PL_CANCEL].at.row = size->row + 2;
		d->items[PL_HELP].at.row = size->row + 2;
		break;
	case DE_DONE:
		switch (item) {
		case LIST_ITEM:
		case OK_BUTTON:
			r->chosen = chosenNumber(d, LIST_ITEM);
			break;
		case PASTE_BUTTON:
			r->chosen = -chosenNumber(d, LIST_ITEM);
			break;
		default:
			r->chosen = 0;
		}
	}
	return 0;
}

#endif
/* the number of the line, from 1 on, or 0 when none was chosen. KEY gets the keys that the list does not know, or is 0; the functions
   get CONTEXT */
#ifdef BC30
static int far pascal pickWithButtons(message TEXT_FAR *title, lineText text, lineCounter count,
	int (far *key)(listPane *l, int key), void far *context, char flags, int withPaste)
#else
int far pascal pickFromList(message TEXT_FAR *title, lineText text, lineValue value, lineCounter count,
	int (far *key)(listPane *l, int key), void far *context, char flags)
#endif
{
	request r;

	r.source.text = text;
#ifdef BC30
	r.source.count = count;
	r.source.colour = 0L;
#else
	r.source.value = value;
	r.source.count = count;
#endif
	r.source.key = key;
	r.source.context = context;
	r.flags = flags;
	r.title = title;
#ifdef BC30
	if (withPaste)
		runDialogBox(&pasteDialog, (dialogHandler)pasteDialogEvent, &r);
	else
#endif
	runDialogBox(&listDialog, (dialogHandler)listDialogEvent, &r);
	return r.chosen;
}
#ifdef BC30

int far pascal pickFromList(message TEXT_FAR *title, lineText text, lineCounter count, int (far *key)(listPane *l, int key), void far *context,
	char flags)
{
	return pickWithButtons(title, text, count, key, context, flags, 0);
}

int far pascal pickToPaste(message TEXT_FAR *title, lineText text, lineCounter count, int (far *key)(listPane *l, int key), void far *context,
	char flags)
{
	return pickWithButtons(title, text, count, key, context, flags, 1);
}
#endif
