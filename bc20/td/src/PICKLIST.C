/* target: ovr166 */
/* opts: -mm -O -d -Y -Z */
/* PICKLIST.C: lets the user select a line of a list, in a dialog */
#include "B4.H"
#include "A3.H"

typedef struct {
	int chosen;			/* number of the line, from 1 on; 0 for none */
	message far *title;
	listSource source;
	char flags;
} request;

extern dialog listDialog;		/* 663Eh: the list, OK, Cancel and Help */

#define LEAST_WIDTH	21
#define MOST_WIDTH	60
#define MOST_LINES	15
#define LIST_LINE	231		/* number of the explanation in the last line of the screen */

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
		size->row = smaller(count, MOST_LINES);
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

int far pascal pickFromList(message far *title, char * (far *text)(int n, void far *context), void (far *unknown)(void),
	int (far *count)(void far *context), int (far *key)(listPane *l, int key), void far *context, char flags)
{
	request r;

	r.source.text = text;
	r.source.unknown4 = unknown;
	r.source.count = count;
	r.source.key = key;
	r.source.context = context;
	r.flags = flags;
	r.title = title;
	runDialogBox(&listDialog, (dialogHandler)listDialogEvent, &r);
	return r.chosen;
}
