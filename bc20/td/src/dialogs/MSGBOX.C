/* target: ovr170 */
/* tprof: ovr121 */
/* tdw: seg031_0EE6 */
/* td286: seg102 */
/* td286 bc30: seg106 */
/* td286 opts: -Z- */
/* opts: -mm -O -d -Y -Z */
/* opts30: -mm -O -Z -d */
/* td bc30: ovr177 */
/* td bc30 opts: -mm -O -d -Y */
/* tprof bc30: ovr130 */
/* tdw bc30: seg039_12F0 */
/* tdw bc30 opts: -mm -2 -WS -O -d -v -Fc */
/* tprofw bc30: seg030_156C */
/* tprofw bc30 opts: -mm -2 -WS -O -d -Z -v */
/* MSGBOX.C: message boxes: errors, which the user acknowledges with OK, and questions that a key answers. All are dialogs with a
   line of text and one button or two */
#include <stdarg.h>
#ifdef INSTALLER
#define NEAR_MESSAGES
#endif
#include "MENUS.H"
#include "MESSAGES.H"
#include "DIALOG.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

/* variables that the headers declare */
char asksForKey, boxShows, menuHasNext;

#define TEXT_ROOM	131			/* for a message with its arguments */
#define LEAST_WIDTH	24

/* the items of the dialogs */
#define TEXT_ITEM	0
#define MAIN_BUTTON	1
#define HELP_BUTTON	2

typedef struct {
	char *text;
	int key;			/* for askForKey(): the answer */
	int help;
} messageText;

/* the text and Cancel */
extern dialogItem keyItems[];
dialog keyDialog = { { 0, 0 }, { 0, 5 }, 1, 0, 0, 1, noText, keyItems };
dialogItem keyItems[] = {
	{ DI_LINE, { 2, 1 }, { 0, 0 }, DF_HIDDEN | DF_STOP | DF_GROUP, noText },
	{ DI_BUTTON, { 1, 3 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, cancelText },
	{ DI_END }
};

/* the text, OK and Help */
extern dialogItem helpBoxItems[];
dialog helpDialog = { { 0, 0 }, { 0, 5 }, 1, 0, 0, 1, noText, helpBoxItems };
dialogItem helpBoxItems[] = {
	{ DI_LINE, { 2, 1 }, { 0, 0 }, DF_HIDDEN | DF_STOP | DF_GROUP, noText },
#ifdef BC30
	{ DI_BUTTON, { 1, 3 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K' },
#else
	{ DI_BUTTON, { 1, 3 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k' },
#endif
	{ DI_BUTTON, { 1, 3 }, { 4, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 0, HT_HELP },
	{ DI_END }
};

/* the text and OK, for a message without a help text */
extern dialogItem plainItems[];
dialog plainDialog = { { 0, 0 }, { 0, 5 }, 1, 0, 0, 1, noText, plainItems };
dialogItem plainItems[] = {
	{ DI_LINE, { 2, 1 }, { 0, 0 }, DF_HIDDEN | DF_STOP | DF_GROUP, noText },
#ifdef BC30
	{ DI_BUTTON, { 1, 3 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K' },
#else
	{ DI_BUTTON, { 1, 3 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k' },
#endif
	{ DI_END }
};

/* the handler of all three: puts the text in and the buttons in the middle; and when a key is the answer, it is kept, and the dialog
   ends */
int far messageEvent(dialog *d, int item, int event, messageText *m, int key)
{
#ifdef BC30
	unsigned width;
	dialogItem *i;
#else
	dialogItem *i;
	unsigned width;
#endif

	switch (event) {
	case DE_PREPARE:
		i = &d->items[MAIN_BUTTON];
		width = d->size.column = larger(strlen(m->text) + 4, LEAST_WIDTH);
		i->help = m->help;
#ifndef INSTALLER
		if (asksForKey || m->help == 0)
#endif
			i->at.column = (width - strlen(i->text)) / 2 - 1;
#ifndef INSTALLER
		else {
			i->at.column = width / 2 - strlen(i->text) - 5;
			i = &d->items[HELP_BUTTON];
			i->help = m->help;
			i->at.column = width / 2 + 4;
		}
#endif
		d->items[TEXT_ITEM].text = m->text;
		break;
	case DE_KEY:
		if (asksForKey && key != K_ESC && !(key & K_MOUSE) && key != K_NONE && key != K_CLICK && key != K_RIGHT_CLICK) {
			m->key = key;
			return 1;
		}
	}
	return 0;
}

/* M is a format for vsprintf(). bug (read, not run): the text of a file name or an expression that is longer than TEXT_ROOM is written over the
   stack (read) */
static void near pascal showBox(message TEXT_FAR *m, int beep, va_list arguments)
{
	char text[TEXT_ROOM];
	messageText t;
	char oldBox, oldAsks;

	oldBox = boxShows;
	oldAsks = asksForKey;
	asksForKey = 0;
	boxShows = BOX_MESSAGE;
	t.help = m->help;
	t.text = text;
	farStrcpy(scratch, m->text);
	vsprintf(text, scratch, arguments);
	if (beep)
		shortBeep();
	if (!asksForKey)
		setState(STATE_ERROR);
	runDialogBox(m->help == 0 ? &plainDialog : &helpDialog, (dialogHandler)messageEvent, &t);
	boxShows = oldBox;
	asksForKey = oldAsks;
}

/* the box, with a beep, until the user closes it */
void far showMessage(message TEXT_FAR *m, ...)
{
	va_list arguments;

	va_start(arguments, m);
	showBox(m, 1, arguments);
}

void far showWithoutBeep(message TEXT_FAR *m, ...)
{
	va_list arguments;

	va_start(arguments, m);
	showBox(m, 0, arguments);
}

/* the box stays until a key is pressed, which is the answer; 0 for Esc and the button */
int far askForKey(message TEXT_FAR *m, ...)
{
#if defined(BC30) && !defined(TD286)	/* match: the order that suits each compiler */
	messageText t;
	char oldBox;
	va_list arguments;
	char text[TEXT_ROOM];
#else
	va_list arguments;
	messageText t;
	char text[TEXT_ROOM];
	char oldBox;
#endif

	oldBox = boxShows;
	va_start(arguments, m);
	asksForKey = 1;
	boxShows = BOX_MESSAGE;
	t.help = m->help;
	t.text = text;
	t.key = 0;
	farStrcpy(scratch, m->text);
	vsprintf(text, scratch, arguments);
	runDialogBox(&keyDialog, (dialogHandler)messageEvent, &t);
	boxShows = oldBox;
	asksForKey = 0;
	return t.key;
}

/* "Value must be between ...". The message gets the help text HELP for good */
void far pascal outOfRange(int least, int most, int help)
{
	messages[VALUE_RANGE].help = help;
	showMessage(&messages[VALUE_RANGE], least, most);
}
