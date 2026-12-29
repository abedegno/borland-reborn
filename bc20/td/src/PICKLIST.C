/* target: ovr166 */
/* tprof: ovr123 */
/* tdw: seg033_0128 */
/* opts: -mm -O -d -Y -Z */
/* PICKLIST.C: lets the user select a line of a list, in a dialog */
#include "DIALOG.H"
#include "ASK.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

typedef struct {
	int chosen;			/* number of the line, from 1 on; 0 for none */
	message far *title;
	listSource source;
	char flags;
} request;

/* the list, OK, Cancel and Help */
extern dialogItem listItems[];
dialog listDialog = { { 0, 0 }, { 0, 0 }, 1, 0, 0, 0, noText, listItems };
dialogItem listItems[] = {
	{ DI_LIST, { 1, 0 }, { 0, 0 }, DF_STOP | DF_GROUP, noText },
	{ DI_BUTTON, { 1, 0 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, 33, HT_OK },
	{ DI_BUTTON, { 7, 0 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, 34, HT_CANCEL },
	{ DI_BUTTON, { 17, 0 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
	{ DI_END }
};

#define LEAST_WIDTH	21
#define MOST_WIDTH	60
#define MOST_ROWS	15
#ifdef PROFILER
#define LIST_LINE	180
#else
#define LIST_LINE	231		/* number of the text in the last line of the screen */
#endif

int far listDialogEvent(register dialog *d, int item, int event, register request *r)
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
		i->help = d->items[3].help = r->title->help;
		i->line = LIST_LINE;
		size->column = width;
		size->row = smaller(count, MOST_ROWS);
		WHOLE(d->size) = WHOLE(*size);
		WHOLE(d->size) += 0x404;
		d->title = r->title->text;
		i->of.choice.flags = r->flags;
		i->of.choice.source = &r->source;
		d->items[1].at.row = size->row + 2;
		d->items[2].at.row = size->row + 2;
		d->items[3].at.row = size->row + 2;
		break;
	case DE_DONE:
		if (item == NO_ITEM)
			r->chosen = 0;
		else
			r->chosen = chosenNumber(d, 0);
	}
	return 0;
}

int far pascal pickFromList(message far *title, char * (far *text)(int n, void far *context), lineValue value,
	int (far *count)(void far *context), int (far *key)(listPane *l, int key), void far *context, char flags)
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
