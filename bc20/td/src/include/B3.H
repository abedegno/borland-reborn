/* B3.H: package B3: the list pane, seg038 (LISTPANE.C), and the dialog boxes, ovr117 (DIALOG.C).
   It reads B4.H, which has the tables that a dialog is made from and the events, and so TD.H, B1.H and B5.H */
#ifndef B3_H
#define B3_H

#ifndef B5_H
#define colourLine	colourLineOld		/* B5.H declares it with a char, but its callers pass an int */
#include "B4.H"
#undef colourLine
void far pascal colourLine(window *w, int line, int colour);
#else
#include "B4.H"
#endif

/* ---- list panes. A pane that shows lines and lets the user select one keeps one of these. Lines are numbered from 1.
   The lines are pairs (PAIRS.C) or a list (LIST.C), whose first pointers are texts or go through FORMAT, or they come from
   functions, which get CONTEXT */
typedef char * (far *lineText)(int n, void far *context);
typedef void * (far *lineValue)(void far *context, int n);
typedef int (far *lineCounter)(void far *context);
typedef int (far *lineColourer)(int n, void far *context);
typedef void (far *lineFormatter)(char *to, void *item, void far *second);	/* SECOND: of a pair; of a list, the line's number */

typedef struct {
	unsigned marked;		/* a line that stays coloured while another is the current one, or 0 */
	int top;			/* the first line that shows */
	int line;			/* the selected line */
	unsigned char typed;		/* how many of its characters were typed to find it: the cursor's column */
	unsigned char shift;		/* columns that are out of sight at the left */
	unsigned char kind;		/* LP_ */
	union {
		struct {
			void *lines;		/* a list or pairs */
			lineFormatter format;	/* or 0: the first pointers are texts */
		} items;
		struct {
			lineText text;
			lineValue value;	/* what selectedValue() gives back */
			lineCounter count;
			lineColourer colour;	/* or 0 */
			void far *context;
		} functions;
	} from;
} fullListPane;
#define listPane	fullListPane		/* B5.H has a listPane of which only LINE is known */
#define LP_PAIRS	0
#define LP_FUNCTIONS	1
#define LP_LIST		2

#define LONGEST_LINE	80		/* columns that a list can be shifted over */

/* ---- LISTPANE.C (seg038). WHAT is PM_ or a mouse's action as for useBars(), and the answer that of a pane's functions */
void far pascal firstLine(listPane *l);					/* 0008: select the first line */
listPane * far pascal newListPane(lineFormatter format, void *lines, int kind);	/* 0021: LP_PAIRS or LP_LIST */
listPane * far pascal newFunctionPane(lineText text, lineValue value, lineCounter count, void far *context);	/* 005E */
int far pascal lineCount(listPane *l);					/* 00B5 */
char * far pascal selectedItem(listPane *l);				/* 0140: the text, or what FORMAT makes one of; or 0 */
void * far pascal selectedValue(listPane *l);				/* 0153: of a pair, the second; of a list, the item */
void far pascal showLinesAndCursor(window *w, listPane *l, int what);	/* 04F8: SL_ */
void far pascal showList(window *w, listPane *l, int what);		/* 0514: the same without a cursor */
#define SL_ALL		0		/* draw every line */
#define SL_SELECTED	1		/* colour the selected line as selected ... */
#define SL_PLAIN	2		/* ... or as the others are */
int far pascal findSortedKey(window *w, listPane *l, int key);		/* 0BAA: a pane's key function; letters go to the line
									   that begins so. The lines are sorted */
int far pascal listKey(window *w, listPane *l, int key);		/* 0BC6: letters do nothing */
int far pascal findKey(window *w, listPane *l, int key);		/* 0BE2: as 0BAA, for lines in any order */
int far pascal historyKey(window *w, listPane *l, int key);		/* 0BFE: for the history of an input line, where some keys
									   belong to the text */
void far pascal markOneLine(listPane *l, int line);			/* 0C23: select it, and keep it coloured */
int far pascal markList(window *w, listPane *l, int what, int cursor);	/* 0C40: a pane's mark function */

/* ---- dialog boxes. What a dialog is made from, and the events, are in B4.H */

/* what an input line or a list has while the dialog is open; the item's text points to it then. B4.H has it without
   most of the fields */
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
	char editable;			/* 0: only a line of the history can be selected */
} fullItemState;
#define itemState	fullItemState
#define INPUT_ROOM	80
#define KEYOF(state)	(*(int (far **)(listPane *l, int key))&(state)->history)	/* gets the keys that the list does not
									   know, or 0. When it gives back -1, they do as Enter */

/* a list with DC_LIST has the address of the variable with the list where an input line has its first text */
#define LISTOF(item)	((list **)(item)->of.input.initial)
#define DC_LIST		0x80		/* item.of.choice.flags: the lines are a list; else SOURCE has functions */
#define DC_KEYS		0x7F		/* what letters do: 0 nothing, 1 find a line in sorted ones, 2 find a line */

/* more flags of items */
#define DF_AT_START	2		/* it is on when the dialog opens */
#define DF_STOP		4		/* Tab goes there */
#define DF_GROUP	8		/* the first item of a group; and a DI_TEXT before a group is its box and title */
#define DF_OWN_TEXT	0x80		/* the text is a block, made by setItemString() */
#define DF_FROM_HISTORY	0x100		/* nothing can be typed, only selected from the history */
#define DF_OWN_INITIAL	0x200		/* the first text is a block, made by setInputString() */
#define DF_ERASED	0x400		/* with DF_HIDDEN: there is a blank instead of it */
#define DF_CENTRED	0x1000
#define DF_OPEN		0x4000		/* the history shows */
#define DF_CHANGED	0x8000		/* draw it again */

/* ---- DIALOG.C (ovr117); more of its functions are in B4.H. The names are chosen to fit the order of its stubs.
   refreshItem() of B4.H does more than draw: the item can be reached again, after setItemOff() or hideTheItem() */
void far setItemString(dialog *d, int item, char *format, ...);	/* 3178: the text of any item but a list or an input line */
void far enterNumber(dialog *d, int item, int n);		/* 300C: into an input line */
int far inputNumber(dialog *d, int item);			/* 306D: from an input line; -1 when it does not fit an int */
void far rememberInput(dialog *d, int item, char *text, int flags);	/* 3438: as setInputString(), but with KEEP_TEXT the text
									   becomes the newest line of the history in any case */
void far selectRadioButton(dialog *d, int first, int which);	/* 2FB0: of the group that begins with FIRST; from 0 on */
int far whichIsOn(dialog *d, int first);			/* 314B */
void far setItemOff(dialog *d, int item);			/* 328E: it cannot be reached */
void far hideTheItem(dialog *d, int item);			/* 3272: and does not show either */
void far redrawLetters(void);					/* 3493: from the next key on, the letters that select items show */
/* what happens to a pane of a dialog */
typedef struct {
	int item;			/* the current one */
	dialog *d;
	void *context;
	dialogHandler handler;
} idleState;
void far paneAreas(window *w, rectangle *vertical, rectangle *horizontal, idleState *s);	/* 34A5: as barAreas(), for the
									   current item; the mouse (seg019) calls it */

/* names for fields of a colourSet, as the dialogs use them. Most belong into TD.H */
#define selectedText	unknown0
#define markedText	unknown4		/* of input lines, and of the line that a list has marked */
#define letterText	unknown6		/* the letter that selects an item */
#define inputBackground	unknown10
#define listBackground	barBackground		/* of lists, and of the marks of check boxes and radio buttons */
#define buttonBackground unknown12[0]
#define titleText	unknown12[2]		/* of boxes and buttons */
#define fieldText	unknown16[0]		/* of lists */
#define defaultText	unknown16[1]		/* the button that Enter presses */
#define arrowText	unknown16[2]		/* the ends of the arrow that opens a history */

/* ---- keys that B5.H does not have */
#define K_CTRL_C	3
#define K_CTRL_H	8
#define K_CTRL_R	0x12
#define K_CTRL_END	0x175
#define K_CTRL_PGDN	0x176
#define K_CTRL_HOME	0x177
#define K_BACKSPACE	0xE08
#define K_RIGHT_CLICK	0x4001		/* made up in seg019, as K_CLICK: a button other than the left one was released */
#define K_DOUBLE_CLICK	0x4002		/* the left one was pressed twice at one place */

/* ---- other packages */
int memcmp(void *a, void *b, unsigned n);
int far pascal stillPressed(int action, int again);	/* seg019_0A5A: waits a moment, for BA_PRESSED and BA_HELD; is the button
							   still down? AGAIN is 0 the first time, which waits longer */
extern unsigned char tabSize;				/* 2D41h: columns that a click into the horizontal bar goes on */

#ifndef B2_H						/* these are in B2.H, too */
typedef void (far *idler)(window *w, void *context);
int far pascal waitDialogKey(window *w, idler idle, void *context);	/* seg019_0932: calls IDLE until there is a key */
int far pascal keyAboveBelow(mouseEvent *e, window *w);	/* seg019_0ABA: Up or Down, while the mouse is held beyond the pane */
#define ME_LEFT_DOWN	2		/* mouseEvent.changed */
#define ME_RIGHT_DOWN	8
#endif
void far setItemHint(int line);				/* ovr076_050B: a text in the last line of the screen; its number */
int far itemHint(void);				/* ovr076_0552: the number of the one that shows */
extern unsigned char historyLength;			/* 2D27h: lines that a history keeps */
#ifndef E1_H
extern unsigned char nameCase;				/* 2D26h: CASE_ of E1.H */
list * far namesBeginning(char *with);			/* ovr142: numbers of names */
void far pascal farStrcpy(char far *to, char far *from);
#endif
int far upperCase(int c);				/* TOOLS.C */
char *strchr(char *s, int c);
#endif
