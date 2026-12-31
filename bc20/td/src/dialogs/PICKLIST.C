/* target: ovr166 */
/* tprof: ovr123 */
/* tdw: seg033_0128 */
/* td286: seg003 */
/* td286 bc30: seg003 */
/* td286 opts: -Z- */
/* opts: -mm -O -d -Y -Z */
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
	{ DI_BUTTON, { 1, 0 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 7, 0 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 17, 0 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
	{ DI_END }
};

#define LEAST_WIDTH	21
#define MOST_WIDTH	60
#define MOST_ROWS	15

/* the items of the dialog */
#define LIST_ITEM	0
#define OK_BUTTON	1
#define CANCEL_BUTTON	2
#define HELP_BUTTON	3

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
		clamp(&width, larger(LEAST_WIDTH, farStrlen(r->title->text) + 1), MOST_WIDTH);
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

/* the number of the line, from 1 on, or 0 when none was chosen. KEY gets the keys that the list does not know, or is 0; the functions
   get CONTEXT */
int far pascal pickFromList(message TEXT_FAR *title, lineText text, lineValue value, lineCounter count,
	int (far *key)(listPane *l, int key), void far *context, char flags)
{
	request r;

	r.source.text = text;
	r.source.value = value;
	r.source.count = count;
	r.source.key = key;
	r.source.context = context;
	r.flags = flags;
	r.title = title;
	runDialogBox(&listDialog, (dialogHandler)listDialogEvent, &r);
	return r.chosen;
}
