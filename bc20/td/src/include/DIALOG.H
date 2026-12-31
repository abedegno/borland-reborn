/* DIALOG.H: dialog boxes (DIALOG.C) */
#ifndef DIALOG_H
#define DIALOG_H

#include "TDWNAMES.H"
#include "LISTPANE.H"
#include "MOUSE.H"

/* ---- A dialog is a table of items. Its handler is called for all that happens, with the number of the item it happens to, from 0 on,
   or NO_ITEM. The items are filled in when it gets DE_PREPARE, and their values are read when it gets DE_DONE */
struct dialog;

/* what an input line or a list has while the dialog is open; the item's text points to it then */
typedef struct {
	char *title;			/* the item's text */
	listPane *lines;		/* an input line has one for its history */
	unsigned isInput : 1;
	unsigned ownHistory : 1;	/* the item has no variable for the history: the list goes away with the dialog */
	list *history;			/* of an input line, as all that follows. A list has KEYOF() here instead */
	char added;			/* the first line of the history was put there by the dialog */
	unsigned shift;			/* characters out of sight at the left */
	char *text;			/* what is typed; INPUT_ROOM characters and the 0 */
	char *cursor;
	char untouched;			/* nothing was typed yet: the text is the selected line of the history */
#ifdef BC30
	char pasteAs;		/* the item's; 0: only a line of the history can be selected */
#define editable	pasteAs
#else
	char editable;			/* 0: only a line of the history can be selected */
#endif
} itemState;

#define INPUT_ROOM	80
#ifdef BC30
/* what a piece of the clipboard becomes in an input line; the user can choose otherwise, but for PASTE_TEXT and PASTE_BYTES */
#define PASTE_ANY	1		/* its text, address or contents */
#define PASTE_TEXT	2		/* its text */
#define PASTE_LOCATION	3		/* its address, if it has one */
#define PASTE_BYTES	4		/* its contents as numbers */
#define PASTE_ENTERS	0x80		/* pasting can enter the line at once (inferred: the clipboard's dialog does not look at it) */
#define INPUT_OF(history, pasteAs)	{ history, 0, pasteAs }		/* what an input line has in the table of a dialog */
#else
#define INPUT_OF(history, pasteAs)	{ history }
#endif
#define KEYOF(state)	(*(int (far **)(listPane *l, int key))&(state)->history)	/* gets the keys that the list does not
									   know, or 0. When it gives back -1, they do as Enter */

typedef struct {
#ifdef BC30
	char kind;			/* DI_ */
#else
	int kind;			/* DI_ */
#endif
	place at;
	place size;
	unsigned flags;			/* DF_ */
	char *text;			/* a title, or the text itself */
	char key;			/* the letter that selects it */
	union {
		struct {
			list **history;		/* or 0 */
			char *initial;		/* the text at the start, or 0. A list with DC_LIST has LISTOF() here */
#ifdef BC30
			char pasteAs;	/* PASTE_: what the clipboard gives here. 0: nothing can be typed, only selected from the
						   history */
#endif
		} input;
		struct {
			char flags;
			listSource *source;
		} choice;
	} of;
	int help;			/* number of the help text */
	int line;			/* number of the text in the last line of the screen: HT_ */
} dialogItem;
#define HELP_OK		33		/* help texts: of the buttons OK ... */
#define HELP_CANCEL	34		/* ... and Cancel */
#ifdef BC30
#define HELP_PASTE	53		/* ... Paste ... */
#define HELP_CLIP	54		/* ... and Clip: paste from the clipboard */
#endif
#define STATEOF(item)	((itemState *)(item)->text)

#define DI_END		0		/* the last one */
#define DI_CHECK	1
#define DI_RADIO	2
#define DI_LINE		3		/* a line of text that is written over a rectangle */
#define DI_LIST		4
#define DI_INPUT	5
#define DI_BUTTON	6
#define DI_TEXT		7

/* item.flags */
#define DF_ON		1
#define DF_AT_START	2		/* it is on when the dialog opens */
#define DF_STOP		4		/* Tab goes there */
#define DF_GROUP	8		/* the first item of a group; and a DI_TEXT before a group is its box and title */
#define DF_DEFAULT	0x10		/* the button that Enter presses */
#define DF_CANCEL	0x20
#define DF_HIDDEN	0x40		/* cannot be reached */
#define DF_OWN_TEXT	0x80		/* the text is a block, made by setItemString() */
#ifdef BC30
#define DF_FIXED_LINES	0x100		/* the lines of the history are the choices: what is typed does not become one */
#else
#define DF_FROM_HISTORY	0x100		/* nothing can be typed, only selected from the history */
#endif
#define DF_OWN_INITIAL	0x200		/* the first text is a block, made by setInputString() */
#define DF_ERASED	0x400		/* with DF_HIDDEN: there is a blank instead of it */
#define DF_HELP		0x800		/* the button that shows the help */
#define DF_CENTRED	0x1000
#define DF_NO_LINE	0x2000		/* of a list: the selected line does not show yet */
#define DF_OPEN		0x4000		/* the history shows */
#define DF_CHANGED	0x8000		/* draw it again */

/* flags of dialogItem that go together */
#define BOX		(DF_HIDDEN | DF_STOP | DF_GROUP)	/* a DI_TEXT round a group */
#define INFO_LINE	(DF_HIDDEN | DF_STOP | DF_GROUP)	/* a DI_LINE */

/* a list with DC_LIST has the address of the variable with the list where an input line has its first text */
#define LISTOF(item)	((list **)(item)->of.input.initial)
#define DC_LIST		0x80		/* item.of.choice.flags: the lines are a list; else SOURCE has functions */
#define DC_KEYS		0x7F		/* what letters do: FIND_ */

typedef struct dialog {
	place at;
	place size;
	unsigned atCursor : 1;		/* AT is counted from the cursor; else 0, 0 is the middle */
	unsigned open : 1;
	unsigned marked : 1;		/* set in a few dialogs, but nothing reads it */
	char first;			/* the item that is current at the start */
	char far *title;
	dialogItem *items;
} dialog;

/* the handler gives back 0, except where another meaning is told here */
typedef int (far *dialogHandler)(dialog *d, int item, int event, void *context, int key);
#define DE_CHANGED	0		/* a box was checked, or the check was taken away */
#define DE_PRESSED	1		/* a button that does not close the dialog */
#define DE_PREPARE	2		/* before it is opened: the place to fill in the texts */
#define DE_DONE		3		/* a button that closes it: ITEM is -1 for Esc, and KEY the item that was the current
					   one. The number of an item, plus 1: stay open, and go there */
#define DE_IDLE		4		/* no key waits. The answer is as with DE_DONE */
#define DE_CLOSED	6
#define DE_OPENED	7
#define DE_KEY		8		/* 1: end as with Esc */
#define DE_ENTERED	9		/* ITEM is now the current one */
#define NO_ITEM		(-1)

int far runDialogBox(dialog *d, dialogHandler handler, void *context);	/* 0 when Esc closed it */
void far selectRadioButton(dialog *d, int first, int which);	/* of the group that begins with FIRST; from 0 on */
void far switchBoxOn(dialog *d, int item, int on);
int far whichIsOn(dialog *d, int first);
void far setItemString(dialog *d, int item, char *format, ...);	/* the text of any item but a list or an input line */
char * far itemText(dialog *d, int item);				/* what was typed, or the selected line of a
									   list. It is a new block */
int far chosenNumber(dialog *d, int item);				/* of the selected line, from 1 on; 0 if none */
void far setInputString(dialog *d, int item, char *text, int flags);	/* of an input line; copies TEXT. With
									   KEEP_TEXT it goes to the history, and TEXT is not copied */
#define KEEP_TEXT	(-1)
void far enterNumber(dialog *d, int item, int n);		/* into an input line */

/* refreshItem() does more than draw: the item can be reached again, after setItemOff() or hideTheItem() */
int far inputNumber(dialog *d, int item);			/* from an input line; -1 when it does not fit an int */
int far isChecked(dialog *d, int item);
void far changeList(dialog *d, int item);				/* the variable of a list has another list now */
void far hideTheItem(dialog *d, int item);			/* and does not show either */
#ifdef BC30
void far setItemOn(dialog *d, int item);			/* it can be reached again */
#endif
void far setItemOff(dialog *d, int item);			/* it cannot be reached */
void far refreshItem(dialog *d, int item);				/* draw it again, after a change */
void far resetChoice(dialog *d, int item);				/* no line of a list is selected */
#ifdef BC30
void far setItemsOn(dialog *d, int from, int to);		/* the items FROM to TO can be reached; */
void far setItemsOff(dialog *d, int from, int to);		/* they cannot */
#endif
#ifdef INSTALLER
void far redrawLetters(int unused);
#else
void far redrawLetters(void);					/* from the next key on, the letters that select items show */
#endif
/* what happens to a pane of a dialog */
typedef struct {
	int item;			/* the current one */
	dialog *d;
	void *context;
	dialogHandler handler;
} idleState;
void far paneAreas(window *w, rectangle *vertical, rectangle *horizontal, idleState *s);	/* as barAreas(), for the
									   current item; MOUSE.C calls it */
#ifdef BC30
void far replaceLine(dialog *d, int item, char *text, int line);	/* of the history of an input line. TEXT, a block, is kept */
void far removeLine(dialog *d, int item, int line);
#endif
#define dialogState	boxState	/* the linker's name: it gives the variables of DIALOG.C their order in all programs */
extern char dialogState;		/* DIALOG_ */
#define DIALOG_NONE	0
#define DIALOG_OPEN	1
#define DIALOG_HISTORY	2		/* and the open history of an input line is being drawn: only the text of its lines is coloured */
extern unsigned char historyLength;	/* lines that a history keeps */

#define GO_TO(item)	((item) + 1)	/* an answer to DE_DONE */

#endif
