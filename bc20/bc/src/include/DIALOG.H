/* DIALOG.H: the records that dialog boxes are made of. DIALOG.C (ovr149) shows them; the dialogs are data in overlays of their own.
   A pointer in these records can lead into another overlay: the number of its segment stands where the paragraph would be, and
   only farAddress() (HANDLES.H) makes an address of it, and loads the overlay.
   The texts and records of a dialog stay in the order in which they are written: the dialog itself is always the last */
#ifndef DIALOG_H
#define DIALOG_H

/* what each control begins with */
typedef struct {
	int column, row;		/* in the dialog, from its frame on */
	int width;			/* of an input field; else 0 */
	int help;			/* number of the topic in the help file: HC_, HELPNUMS.H */
	char far *hint;			/* for the last line of the screen: HINTS.H */
	int state;			/* CS_ */
} controlHead;
#define CS_DISABLED	0x818		/* any of these: it cannot be reached. With 10h it does not show either (read) */

/* a text that nothing can be done with: a title over other controls, or a line that the program fills */
typedef struct {
	int column, row;
	int width;			/* 0 when the text has its own */
	char far *text;			/* a ~ stands before the letter that selects the control */
} caption;

/* ---- the kinds of controls: control.kind, and the record that it points to */
#define CK_INPUT	0		/* inputField */
#define CK_RADIO	1		/* radioGroup */
#define CK_CHECK	2		/* checkBox: a single one */
#define CK_CHECKS	3		/* checkGroup */
#define CK_BUTTON	4		/* button */
#define CK_LIST		5		/* listBox */
#define CK_PICK_INPUT	6		/* a list with an input field; no dialog has one */
#define CK_FILES	7		/* listBox, with the functions of the file dialog */
#define CK_TEXT		8		/* caption */
#define CK_TEXT9	9		/* caption too, with another function to draw it (149:044B; what differs is not known) */
#define CK_DRAWN	12		/* drawnControl */
#define CK_OWN		13		/* ownControl */

typedef struct {
	int kind;			/* CK_ */
	void far *record;
} control;

typedef struct {
	controlHead head;
	char far *text;			/* the variable */
	int size;			/* bytes for it, with the 0; 0 here: the program sets it, and the variable, before it opens the dialog */
	int history;			/* number of the list with former inputs, or 0 */
	int (far *check)(void far *field, int key, int event);	/* or 0. Gets the key that leaves the field, and gives a key back; 0: stay in it */
	int flags;			/* IF_ */
	caption far *title;
	int unknown;
	int historyCount;		/* former inputs: how many */
	int unknown2;
	unsigned historyTexts, historyStarts;	/* handles, or 0; the desktop file keeps them (what the second one has is inferred) */
} inputField;
#define IF_CAPITALS	1		/* the text is put into capitals */
#define IF_WORD		4		/* a word can be taken from the editor window (inferred) */
#define IF_READ_ONLY	8		/* it can be looked at, not changed */
#define IF_BLANKS	0x10		/* keeps blanks at the start, and more than one in a row */
#define IF_LITERAL	0x20		/* Ctrl-P takes the next key as a character */

/* one of several possible values of a variable */
typedef struct {
	controlHead head;
	char far *text;
	int value;
} choice;

typedef struct {
	void far *variable;
	int size;			/* of the variable: 1 or 2 */
	int count;
	choice far *choices;
	caption far *title;
	int current, unused;
} radioGroup;

/* a switch: the variable has one of two values */
typedef struct {
	controlHead head;
	char far *text;
	void far *variable;
	int size;			/* 1 or 2 */
	int on, off;			/* the values */
	int up, down, left, right;	/* in a group: the numbers of the boxes that the arrow keys lead to */
} checkBox;

typedef struct {
	int current;
	int count;
	checkBox far *boxes;
	caption far *title;
	int unused[2];
} checkGroup;

typedef struct {
	controlHead head;
	char far *text;
	int (far *pressed)(void);	/* 0: the dialog stays; else it ends with this answer (inferred) */
} button;

/* ---- windows: dialogs and lists begin with it (WINDOWS.C, ovr186) */
typedef struct {
	void far *colours;
	char far *title;
	int number;			/* -1: none */
	int unused;
	unsigned char width, height;
	unsigned char column, row;	/* CENTRED: in the middle of the screen */
	unsigned char right, bottom;	/* the program fills them */
	unsigned flags;			/* WF_ */
	unsigned char colour, frameColour;
	char fill;
	void far *saved;
} windowShape;
#define CENTRED		0xFF
#define WF_DIALOG	0x502
#define WF_LIST		0x140
#define WF_COLUMNS	0x180		/* a list with several columns */
/* the shape of a dialog and of a list */
#define DIALOG_SHAPE(title, width, height) \
	{ dialogColours, title, -1, 0, width, height, CENTRED, CENTRED, CENTRED, CENTRED, WF_DIALOG, 5, 5, ' ', 0 }
#define LIST_SHAPE(column, row, width, height, flags) \
	{ dialogColours, 0, -1, 0, width, height, column, row, 0, 0, flags, 7, 7, ' ', 0 }
#define NUMBERED_SHAPE(title, number, width, height)	/* the frame shows the number (inferred) */ \
	{ dialogColours, title, number, 0, width, height, CENTRED, CENTRED, CENTRED, CENTRED, WF_DIALOG, 5, 5, ' ', 0 }
extern char dialogColours[];		/* DS:14AC: the program fills the table */

typedef struct {
	windowShape window;
	int help;
	char far *hint;
	int (far *does)(void far *list, int line, int event);	/* fills the lines, and hears what happens to them */
	caption far *title;
	int unused;
	int state;			/* CS_ */
	int current;			/* number of the line that the bar is on */
	int count;			/* of lines (inferred) */
	int top;			/* the first line that shows */
	int handle;			/* of the open window */
	int shift;			/* columns out of sight at the left */
} listPane;
typedef struct {
	listPane pane;
	int (far *key)(void far *list, int key);	/* or 0: changes the keys that are typed in the list */
} listBox;

/* a control that a function draws. Nothing can be done with it */
typedef struct {
	void (far *draw)(void far *control, int event);
	void far *data;
} drawnControl;

/* a control with functions for all that happens to it; each can be 0 */
typedef struct {
	int (far *hit)(void far *control, int column, int row);	/* 1 when the mouse was pressed inside of it */
	int (far *letter)(void far *control, char key);	/* 1 when the letter belongs to it */
	int (far *run)(void far *control);			/* it is current: gets keys, and gives back the one that leaves it */
	void (far *draw)(void far *control, int event);
	void far *data;
} ownControl;

typedef struct {
	windowShape window;
	button far *standard;		/* the button that Enter presses */
	int count;
	control far *controls;
	int (far *done)(int answer);	/* or 0: at the end. Gives the answer that the caller gets (inferred) */
	int unused[10];
} dialog;

/* the buttons that nearly every dialog has. They call functions of ovr149 */
extern int pressedOk(void);		/* 11D6:1476: gives 1 */
extern int pressedCancel(void);		/* 11D6:147E: gives -1 */
extern int pressedHelp(void);		/* 11D6:1486: opens the help, and gives 0 */
extern char okText[];			/* DS:0C24: "   O~K   " */
extern char cancelText[];		/* DS:0C12: " Cancel " */
extern char helpText[];			/* DS:0C1B: "  Help  " */

#endif
