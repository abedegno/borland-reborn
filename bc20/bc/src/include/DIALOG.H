/* DIALOG.H: the records that dialog boxes are made of. DIALOG.C shows them; the dialogs are data in overlays of their own.
   A pointer in these records can lead into another overlay: the number of its segment stands where the paragraph would be, and
   only farAddress() (HANDLES.H) makes an address of it, and loads the overlay.
   The texts and records of a dialog stay in the order in which they are written: the dialog itself is always the last */
#ifndef DIALOG_H
#define DIALOG_H
#include "IDEWIN.H"
#include "SCREEN.H"
#include "SCRCOLRS.H"
#include "IDETEXT.H"		/* okText, cancelText, helpText */

/* what each control begins with */
typedef struct {
	int column, row;		/* in the dialog, from its frame on */
	int width;			/* of an input field; the others get the column behind them when they are drawn */
	int help;			/* number of the topic in the help file: HC_, HELPNUMS.H */
	char far *hint;			/* for the last line of the screen: HINTS.H */
	int state;			/* CS_ */
} controlHead;
#define CS_DISABLED	0x818		/* any of these: it cannot be reached. The dialogs have no other value than 8 */
#define CS_GREY		8		/* in the colour for that */
#define CS_HIDDEN	0x10		/* it does not show either */

/* a text that nothing can be done with: a title over other controls, or a line that the program fills */
typedef struct {
	int column, row;
	int width;			/* of CK_TEXT and CK_TEXT9; a title gets the column behind it when it is drawn */
	char far *text;			/* a ~ stands before the letter that selects the control */
} caption;

/* how a control is drawn: the low byte of EVENT, here and in the functions below */
#define CD_KIND		0xFF
#define CD_NORMAL	1
#define CD_SECOND	2		/* the button that Enter presses; the line with the bar while the list is not active */
#define CD_ACTIVE	4		/* it gets the keys */
#define CD_DISABLED	8
/* and what happens, one bit each */
#define CD_TITLE	0x100		/* draw the title, too */
#define CD_BEGIN	0x200		/* it is drawn for the first time, or gets the keys now */
#define CD_END		0x400		/* it was left */
#define CD_ENTERED	(CD_BEGIN | CD_TITLE | CD_ACTIVE)
#define CD_LEFT		(CD_END | CD_TITLE | CD_NORMAL)

/* ---- the kinds of controls: control.kind, and the record that it points to */
#define CK_INPUT	0		/* inputField */
#define CK_RADIO	1		/* radioGroup */
#define CK_CHECK	2		/* checkBox: a single one */
#define CK_CHECKS	3		/* checkGroup */
#define CK_BUTTON	4		/* button */
#define CK_LIST		5		/* listBox */
#define CK_PICK_INPUT	6		/* pickInput; no dialog has one */
#define CK_FILES	7		/* listBox, with the functions of the file dialog */
#define CK_TEXT		8		/* caption */
#define CK_TEXT9	9		/* caption, in the colour for information */
#define CK_BOX		10		/* titledBox; no dialog has one */
#define CK_RULE		11		/* rule; no dialog has one */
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
	int history;			/* lines of the window with the former inputs, or 0: they are not kept */
	int (far *check)(void far *field, int key, int event);	/* or 0. Called with CD_ENTERED, and with CD_LEFT and the key that
					   leaves the field; gives back the key that counts: 0 keeps the user in the field */
#ifdef TC101
	unsigned flags;			/* IF_ */
#else
	int flags;			/* IF_ */
#endif
	caption far *title;
	/* former inputs; the desktop file keeps them, too */
	int historyLine;		/* the one with the bar, */
	int historyCount;
	int historyTop;			/* and the first one in their window */
	unsigned historyStarts, historyTexts;	/* handles, or 0: where each text begins, and the texts */
} inputField;
#define IF_CAPITALS	1		/* the text is put into capitals */
#define IF_WORD		4		/* the right arrow at the end takes the text at the cursor of the editor window */
#define IF_READ_ONLY	8		/* it can be looked at, not changed */
#define IF_HISTORY	0x8000		/* the dialog sets it when there are former inputs */
#define IF_BLANKS	0x10		/* keeps blanks at the start, and more than one in a row */
#define IF_LITERAL	0x20		/* Ctrl-P takes the next key as a character */

/* the value of a radio button or a switch: in 3.0 the variable can also be a long */
#ifdef BC30
typedef long controlValue;
#else
typedef int controlValue;
#endif

/* one of several possible values of a variable */
typedef struct {
	controlHead head;
	char far *text;
	controlValue value;
} choice;

typedef struct {
	void far *variable;
	int size;			/* of the variable: 1 or 2, in 3.0 also 4 */
	int count;
	choice far *choices;
	caption far *title;
	int current;			/* number of the choice; the dialog sets it */
	int state;			/* CS_, for all of them */
} radioGroup;

/* a switch: the variable has one of two values */
typedef struct {
	controlHead head;
	char far *text;
	void far *variable;
	int size;			/* as in a radioGroup */
	controlValue on, off;			/* the values */
	int up, down, left, right;	/* in a group: the numbers of the boxes that the arrow keys lead to */
} checkBox;

typedef struct {
	int unused;
	int count;
	checkBox far *boxes;
	caption far *title;
	int current;
	int state;			/* CS_, for all of them */
} checkGroup;

typedef struct {
	controlHead head;
	char far *text;
	int (far *pressed)(void);	/* 0: the dialog stays; else it ends with this answer */
} button;

/* ---- windows: dialogs and lists begin with a kind of window (IDEWIN.H); the program fills in place.right and place.bottom */
#ifdef BC30
#define CENTRED		(-1)		/* place.left: in the middle of the screen */
#else
#define CENTRED		0xFF
#endif
#define WF_DIALOG	(CAN_MOVE | NO_NUMBER | HAS_CLOSE_BOX)
#define WF_LIST		(NO_NUMBER | HAS_DOWN_BAR)
#define WF_COLUMNS	(NO_NUMBER | HAS_ACROSS_BAR)	/* a list with several columns */
/* in a list only: */
#define WF_AS_INPUT	0x4000		/* the lines have the colours of an input field */
#define WF_IN_FRONT	0x8000		/* it hides what is behind it: the list of former inputs */
/* the shape of a dialog and of a list */
#define DIALOG_SHAPE(title, width, height) \
	{ dialogColours, title, -1, 0, width, height, { CENTRED, CENTRED, CENTRED, CENTRED }, WF_DIALOG, 5, 5, WRITE_CUT, 0 }
#define LIST_SHAPE(column, row, width, height, flags) \
	{ dialogColours, 0, -1, 0, width, height, { column, row, 0, 0 }, flags, 7, 7, WRITE_CUT, 0 }
#define NUMBERED_SHAPE(title, number, width, height)	/* it has a page of its own in the help file */ \
	{ dialogColours, title, number, 0, width, height, { CENTRED, CENTRED, CENTRED, CENTRED }, WF_DIALOG, 5, 5, WRITE_CUT, 0 }
/* places in dialogColours. Of two for a text, the second is for the letter that selects the control */
#define DC_TEXT		0x03
#define DC_BORDER	0x07
#define DC_TITLE_ACTIVE	0x0F		/* the title of a control */
#define DC_TITLE	0x11
#define DC_CHECK	0x13
#define DC_CHECK_ACTIVE	0x15
#define DC_GREY		0x17		/* what cannot be reached */
#define DC_INFORMATION	0x18		/* the frame of this kind of dialog, and of messages; the next three too */
#define DC_NOTICE	0x19
#define DC_WARNING	0x1A
#define DC_ERROR	0x1B
#define DC_BUTTON_ACTIVE 0x1C
#define DC_BUTTON_MARKED 0x1E
#define DC_BUTTON	0x20
#define DC_BUTTON_GREY	0x22
#define DC_INPUT	0x23
#define DC_INPUT_ACTIVE	0x24
#define DC_INPUT_OTHER	0x25		/* an active field's text that is not marked; a list like an input field that is grey */
#define DC_HISTORY_TITLE_ACTIVE 0x27	/* in the list of former inputs */
#define DC_HISTORY_TITLE 0x29
#define DC_HISTORY_TITLE_GREY 0x2B
#define DC_HISTORY_BORDER 0x2C
#define DC_LIST		0x2E
#define DC_LIST_SECOND	0x2F
#define DC_LIST_ACTIVE	0x30
#define DC_LIST_GREY	0x31
#define DC_GROUP_ACTIVE	0x32		/* the buttons and switches of a group */
#define DC_GROUP	0x34
#define DC_GROUP_GREY	0x36

typedef struct {
	struct windowKind window;
	int help;
	char far *hint;
	void (far *does)(void far *list, int line, int event);	/* fills the lines, and hears what happens to them */
	caption far *title;
#ifdef TC101
	unsigned inputFlags;		/* IF_: of a pickInput */
#else
	int inputFlags;			/* IF_: of a pickInput */
#endif
	int state;			/* CS_ */
	int current;			/* number of the line that the bar is on, from 1 on */
	int count;			/* of lines */
	int top;			/* the first line that shows */
	struct window near *record;	/* while it is on the screen */
	int shift;			/* columns out of sight at the left */
} listPane;
typedef struct {
	listPane pane;
	int (far *key)(void far *list, int key);	/* or 0: changes the keys that are typed in the list */
} listBox;

/* a list with an input field in its line with the bar; the lines are the former inputs */
typedef struct {
	listPane pane;
	int (far *key)(void far *list, int key);
	unsigned offsets, texts;	/* the handles, as in an inputField */
	char far *text;			/* the variable */
	int size;
	int (far *check)(void far *list, int key);	/* or 0: gets the key that leaves the list */
} pickInput;

/* a frame around other controls */
typedef struct {
	int left, top, width, height;
	char far *title;
	int state;			/* CS_ */
} titledBox;

/* a line across the dialog */
typedef struct { int row; } rule;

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
	struct windowKind window;
	button far *standard;		/* the button that Enter presses */
	int count;
	control far *controls;
	int (far *done)(int answer);	/* or 0: at the end. Gives the answer that the caller gets */
	int windowNumber;		/* read only for a dialog in a window of the IDE, which no call asks for */
	button far *marked;		/* the button that Enter presses now */
	struct window near *record;
	control far *keptControl;		/* the dialog Add item keeps here which control got the keys (PROJWIN.C) */
	int keptIndex;
	int unused[3];
} dialog;

/* what a dialog gives back, or what a button's function says for it */
#define ANSWER_OK	1
#define ANSWER_LEFT	(-1)		/* Cancel, Esc or the close box */

/* ---- DIALOG.C. RECORD, FIELD, LIST and so on are the records above, which can be in an overlay */
/* the functions for each kind of control; the file dialog has its own for CK_FILES (FILEBOX.H). Draw it: */
extern void displayInputField(void far *field, int event);
extern void displayRadioItems(void far *group, int event);
extern void writeCheckField(void far *box, int event);
extern void showChecks(void far *group, int event);
extern void drawDownButton(void far *button);
extern void drawPushButton(void far *button, int event);
extern void drawOneList(void far *list, int event);
extern void showPick(void far *list, int event);
extern void paintFixedText(void far *text, int event);
extern void putInformationLine(void far *text, int event);
extern void paintTitledBox(void far *box, int event);
extern void showRule(void far *rule, int event);
extern void showOwn(void far *control, int event);
extern void writeDrawnRecord(void far *control, int event);
extern void dragRadioButtons(void far *group);
extern void writeHistoryLine(void far *list, int line, int event);
/* let the user work with it; gives the key that left it */
extern int handleInputField(void far *field);
extern int handleRadioControl(void far *group);
extern int workCheck(void far *box);
extern int doCheckGroup(void far *group);
extern int runOneButton(void far *button);
extern int runListBox(void far *list);
extern int enterInputList(void far *list);
extern int enterCustom(void far *control);
/* is the mouse on it */
extern int findClickedControl(unsigned at);		/* on any of them: its kind + 1, or 0; it gets the keys */
extern int insideAnyList(void far *list, unsigned column, unsigned row);
extern int hitsInputField(void far *field, unsigned column, unsigned row);
extern int hitRadioGroup(void far *group, unsigned column, unsigned row);
extern int insideLoneCheck(void far *box, unsigned column, unsigned row);
extern int insideCheckList(void far *group, unsigned column, unsigned row);
extern int clickedSingleButton(void far *button, unsigned column, unsigned row);
extern int hitsListPane(void far *list, unsigned column, unsigned row);
extern int hitsListWithInput(void far *list, unsigned column, unsigned row);
extern int mouseOnCustomControl(void far *control, unsigned column, unsigned row);
/* does the letter select it */
extern int shortcutOfInputLine(void far *field, char key);
extern int selectsRadioBox(void far *group, char key);
extern int findSingleCheckBox(void far *box, char key);
extern int letterForCheckGroup(void far *group, char key);
extern int shortcutOfPushButton(void far *button, char key);
extern int letterOfCustom(void far *control, char key);
extern int lettersListBox(void far *list, char key);

/* the buttons that nearly every dialog has */
extern int pressedOk(void);		/* gives ANSWER_OK */
extern int pressedCancel(void);		/* gives ANSWER_LEFT */
extern int pressHelp(void);		/* opens the help, and gives 0 */

#define CONTROL_KINDS	14
extern int (far *controlHits[])(void far *control, unsigned column, unsigned row);
extern int (far *controlLetters[])(void far *control, char key);
extern int (far *controlRuns[])(void far *control);
extern void (far *controlDraws[])(void far *control, int event);

/* dialogs */
extern int showDialog(dialog far *what);
extern int askDialog(dialog far *what, int keepMenus);	/* KEEPMENUS: the menus that are open stay */
extern int askInDialog(dialog far *what);		/* they stay */
extern void paintControls(void);			/* all of them, after the program has changed the records */
#ifdef BC30
extern void findCurrentChoice(void far *group);		/* radio buttons, after the program has changed the variable */
#endif
extern int selectThisControl(void far *record);		/* the next one to get the keys; gives its number */
extern void showButtonAs(void far *button, int event);	/* the marked button changes with it */
extern void setButtonForEnter(void far *button);
extern void useHelpAndHint(int help, char far *hint);	/* for the control that gets the keys */
extern int isMouseDown(void);				/* the last event was a click */
/* a letter after a ~ in a text of the dialog that is open */
extern void addLetter(unsigned c);
extern int letterKnownHere(unsigned c);

extern void writeHotText(char column, char row, char far *text, int colour, int letterColour);
extern void displayTitle(caption far *title, int event);
extern void showTextInWidth(caption far *text, char colour);
/* lists: the window, a line of it, and the window away again */
extern void openWindowForList(void far *list, char borderColour, char colour, int event);
extern void displayListText(void far *list, char far *text, int line, int event);
extern void endListPane(void far *list, int how);
extern char *fetchHistoryItem(char *to, void far *field, int line);
extern int editInputLine(void far *field, char *text, int event);	/* shows it, or lets the user change it and gives the last key */

extern dialog far *theDialog;		/* the one that runs */
extern int currentIndex;		/* number of the control that gets the keys */
extern int isHistoryOpen;		/* the list of former inputs is open, over its field */
extern struct window near *pageOwner(void);		/* the window of the current page */


#endif
