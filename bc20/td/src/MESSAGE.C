/* target: ovr170 */
/* tprof: ovr121 */
/* opts: -mm -O -d -Y -Z */
/* MESSAGE.C: message boxes: errors, and questions that a key answers */
#include <stdarg.h>
#include "MESSAGES.H"
#include "MENUS.H"
#include "DIALOG.H"

typedef struct {
	char *text;
	int key;			/* for askForKey(): the answer */
	int help;
} messageText;

extern dialog keyDialog;		/* 68BAh: the text and Cancel */
extern dialog helpDialog;		/* 68FFh: the text, OK and Help */
extern dialog plainDialog;		/* 6957h: the text and OK, for a message without a help text */

int far messageEvent(dialog *d, int item, int event, register messageText *m, int key)
{
	register dialogItem *i;
	unsigned width;

	switch (event) {
	case DE_PREPARE:
		i = &d->items[1];
		width = d->size.column = larger(strlen(m->text) + 4, 24);
		i->help = m->help;
		if (waitsForAnswer || m->help == 0)
			i->at.column = (width - strlen(i->text)) / 2 - 1;
		else {
			i->at.column = width / 2 - strlen(i->text) - 5;
			i = &d->items[2];
			i->help = m->help;
			i->at.column = width / 2 + 4;
		}
		d->items[0].text = m->text;
		break;
	case DE_KEY:
		if (waitsForAnswer && key != K_ESC && !(key & K_MOUSE) && key != K_NONE && key != 0x4000 && key != 0x4001) {
			m->key = key;
			return 1;
		}
	}
	return 0;
}

static void near pascal showBox(message far *m, register int beep, register va_list arguments)
{
	messageText t;
	char oldBox, oldAsks;
	char text[132];

	oldBox = boxShows;
	oldAsks = waitsForAnswer;
	waitsForAnswer = 0;
	boxShows = BOX_MESSAGE;
	t.help = m->help;
	t.text = text;
	farStrcpy(scratch, m->text);
	vsprintf(text, scratch, arguments);
	if (beep)
		shortBeep();
	if (!waitsForAnswer)
		setState(STATE_ERROR);
	runDialogBox(m->help == 0 ? &plainDialog : &helpDialog, (dialogHandler)messageEvent, &t);
	boxShows = oldBox;
	waitsForAnswer = oldAsks;
}

void far showMessage(message far *m, ...)
{
	register va_list arguments;

	va_start(arguments, m);
	showBox(m, 1, arguments);
}

void far showWithoutBeep(message far *m, ...)
{
	register va_list arguments;

	va_start(arguments, m);
	showBox(m, 0, arguments);
}

int far askForKey(message far *m, ...)
{
	register va_list arguments;
	messageText t;
	char oldBox;
	char text[132];

	oldBox = boxShows;
	va_start(arguments, m);
	waitsForAnswer = 1;
	boxShows = BOX_MESSAGE;
	t.help = m->help;
	t.text = text;
	t.key = 0;
	farStrcpy(scratch, m->text);
	vsprintf(text, scratch, arguments);
	runDialogBox(&keyDialog, (dialogHandler)messageEvent, &t);
	boxShows = oldBox;
	waitsForAnswer = 0;
	return t.key;
}

/* the message gets the help text HELP for good */
void far pascal outOfRange(int least, register int most, register int help)
{
	messages[VALUE_RANGE].help = help;
	showMessage(&messages[VALUE_RANGE], least, most);
}
