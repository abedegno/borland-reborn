/* B5.H: windows and their panes: seg020 (WINDOWS.C), ovr088 (ICONS.C), ovr106 (WINFRAME.C) and ovr169 (DRAG.C).
   Include this and not TD.H: it reads TD.H itself */
#ifndef B5_H
#define B5_H

/* ---- this hides the window of TD.H and what is declared with it, as long as TD.H has the old structure */
#define window		oldWindow
#define windowTest	oldWindowTest
#define currentWindow	oldCurrentWindow
#define findWindow	oldFindWindow
#define findKind	oldFindKind
#define bringToFront	oldBringToFront
#define windowAt	oldWindowAt
#define disposeWindow	oldDisposeWindow
#define takeNumber	oldTakeNumber
#define yieldNumber	oldYieldNumber
#define toggleIcon	oldToggleIcon
#include "TD.H"
#undef window
#undef windowTest
#undef currentWindow
#undef findWindow
#undef findKind
#undef bringToFront
#undef windowAt
#undef disposeWindow
#undef takeNumber
#undef yieldNumber
#undef toggleIcon
#define colourPart colourPartOld		/* B1.H has the colour as a char, but WINDOWS.C proves an int */
#include "B1.H"
#undef colourPart
void far pascal colourPart(int far *buffer, rectangle *area, rectangle *part, int colour);

/* ==== for TD.H, from here on ==== */

/* place, WHOLE, FIRST, LAST and CELL are in B1.H */

/* ---- colours. An attribute is one of the foregrounds with one of the backgrounds; a kind of window has a set */
typedef struct {
	unsigned char unknown0;
	unsigned char text;		/* foregrounds: text, and the frame of a window that is not the current one */
	unsigned char unknown2;
	unsigned char shadow;		/* of a button */
	unsigned char unknown4;
	unsigned char bar;		/* scroll bars */
	unsigned char unknown6;
	unsigned char frame;		/* the frame of the current window */
	unsigned char background;
	unsigned char background2;	/* of the first set: while a window is moved, the background of that window */
	unsigned char unknown10;
	unsigned char barBackground;	/* of scroll bars, while a dialog is open that the window is not */
	unsigned char unknown12[3];
	unsigned char symbol;		/* foreground of the symbols in the frame that the mouse can press */
	unsigned char unknown16[4];
	char flat;			/* the window throws no shadow */
} colourSet;
extern colourSet *colourSets;		/* DS:90C6 */

/* ---- panes: the parts of a window. They are numbered from 1 */
struct window;
struct menu;
typedef struct {
	void (far *show)(struct window *w, int what);		/* PS_ */
	int (far *key)(struct window *w, int key);
	int (far *click)(struct window *w, int row, int line);	/* called by the list pane */
	int (far *mark)(struct window *w, int what);		/* PM_: shows or moves the selected line */
	struct menu *localMenu;
	int help;			/* number of the help text */
} paneType;
typedef struct {
	rectangle area;			/* counted from the window's corner */
	paneType type;
} pane;
#define PS_DRAW		0
#define PS_ENTER	1		/* it becomes the current pane */
#define PS_LEAVE	2
#define PM_SHOW		0
#define PM_HIDE		1
#define PM_LINE		4		/* and more: go to that line less 4 */
#define PM_SIDEWAYS	0x8000		/* with the others: the column, not the line */

/* ---- windows */
typedef struct window {
	rectangle restored;		/* the frame it had before it was zoomed or made an icon */
	rectangle frame;
	rectangle inside;		/* the current pane, or all within the frame */
	place least;			/* the smallest size */
	list *panes;
	char pane;			/* number of the current one */
	char entered;			/* number of the one that got PS_ENTER, or 0 */
	char border;			/* WB_ */
	char attribute;			/* of the text */
	colourSet *colours;
	char flags;			/* WF_ */
	int kind;			/* W_ */
	unsigned char image;		/* what is in it: number of a block of seg012 */
	int *covered;			/* the cells that a window without kind covers */
	char *title;
	void (far *arrange)(struct window *w);	/* adds the panes, whenever the size is new */
	void (far *closed)(struct window *w);
	void *data;			/* the window's own */
	struct windowType *type;
	char *shadowed;			/* the attributes that its shadow covers */
} window;

#define WB_NONE		0
#define WB_BLANK	1
#define WB_SINGLE	2
#define WB_DOUBLE	3

#define WF_ZOOMED	1
#define WF_CENTRED	2		/* the title is in the middle */
#define WF_CLOSED	4		/* off the screen, kept for "undo close"; also while it is drawn */
#define WF_CHANGED	8		/* has to be drawn anew */
#define WF_ICON		0x10
#define WF_NOZOOM	0x20
#define WF_CLOSEBOX	0x40		/* there is a symbol to close it, and the title begins after it */

/* window.kind. A window without one (a menu, a dialog, a message) is not in the list of windows by itself */
#define W_NONE		0
#define W_CPU		1
#define W_FILE		2
#define W_MODULE	3
#define W_VARIABLES	4
#define W_LOG		5
#define W_INSPECTOR	7
#define W_WATCHES	8
#define W_COPROCESSOR	9
#define W_STACK		10
#define W_BREAKPOINTS	11
#define W_DUMP		12
#define W_REGISTERS	13
#define W_HIERARCHY	14
#define W_CLASS		15
#define W_HISTORY	16
#define W_MESSAGES	17		/* of Windows */
#define W_EVERY		18		/* for changedKind(): every window */

/* what buildWindow() makes a window from */
typedef struct windowType {
	place *least;
	char colours;			/* which of colourSets */
	char border;			/* WB_ */
	void (far *arrange)(window *w);
	void (far *closed)(window *w);
	int kind;			/* W_ */
	int dataSize;
	int help;
	rectangle last;			/* where the last one of them was, if there was one */
} windowType;

typedef int (far *windowTest)(window *w, void *context);
extern window *currentWindow;
window * far pascal findWindow(windowTest test, void *context);
void far pascal bringToFront(window *w);
window * far pascal windowAt(int number);	/* in the list of windows: the last one is in front */
void far pascal disposeWindow(window *w);
int far pascal takeNumber(window *w);
void far pascal yieldNumber(window *w);
void far toggleIcon(window *w);
window * far pascal findKind(int kind);

/* ==== end of the part for TD.H ==== */

extern window *numbers[9];		/* the windows that Alt-1 to Alt-9 go to */
extern window *closedWindow;		/* UNDOCLOS.C: the last one closed, or 0 */
extern char openingIcon;		/* 8783h: an icon becomes a window again */
extern char tiled;			/* 2D29h: the Module window and the Watches window share the screen ... */
extern window *tiledModule;		/* 9DD6h: ... and this is the Module window */
extern char dragging;			/* DR_ */
#define DR_NONE		0
#define DR_KEYS		1
#define DR_MOUSE	2
extern window *dialogWindow;		/* 9DBEh: the open dialog, or 0 (ovr117, ovr156) */
extern window *menuWindow;		/* 8084h: the open menu, or 0 (ovr076) */
extern char dialogDepth;		/* 95B0h: not 0 while a dialog is open */
extern int helpNumber;			/* 5DF0h: the help text for F1 */
extern char scratch[];
extern char placesGiven;		/* 90A7h: windows open where they are told to, not where they were last */
extern char menuHasNext;		/* 9DD2h (ovr076) */
extern char windowsDrawn;		/* 90A6h: redrawAll() is at work */
extern char staleStack;			/* 9EB2h: the Stack window has to look at the stack again */
extern char framed;			/* 90AAh: 0 when there was no memory for all panes of a window */
extern paneType emptyPane;		/* 2D02h: all 0 but for the help text */

#define CELLOF(colour, c)	((c) + ((colour) << 8))	/* CELL of B1.H for a character that is a variable */

/* which ways a line character goes, from B3h on, and the character that goes the ways of the number */
#define GOES_UP		1
#define GOES_RIGHT	2
#define GOES_DOWN	4
#define GOES_LEFT	8
#define FIRST_LINE	0xB3
extern unsigned char otherLines[];	/* 9FEh: a double line for a single one, and the other way round */
extern unsigned char lineWays[];	/* 0A36h */
extern unsigned char lineOfWays[];	/* 0A26h */

/* ---- names of windows: shared texts, 5770h to 5859h */
extern char breakpointsTitle[], messagesTitle[], watchesTitle[], moduleTitle[], variablesTitle[], stackTitle[], cpuTitle[];
extern char dumpTitle[], registersTitle[], logTitle[], fileTitle[], historyTitle[], hierarchyTitle[];

/* ---- characters of boxes, 9DDh and on */
extern unsigned char verticalLine;	/* 9DDh */
extern unsigned char horizontalLine, topLeftCorner, bottomLeftCorner, topRightCorner, bottomRightCorner;
extern unsigned char doubleTopLeft;	/* 9E3h */
extern unsigned char borders[][8];	/* 9E6h, from WB_BLANK on, in the order of a boxCells */

/* ---- keys: the BIOS's scan code and character; ordinary characters without their scan code */
#define K_CTRL_D	4
#define K_CTRL_E	5
#define K_CTRL_S	0x13
#define K_CTRL_X	0x18
#define K_ESC		0x1B
#define K_SHIFT_TAB	0x10F
#define K_HOME		0x147
#define K_UP		0x148
#define K_PGUP		0x149
#define K_LEFT		0x14B
#define K_RIGHT		0x14D
#define K_END		0x14F
#define K_DOWN		0x150
#define K_PGDN		0x151
#define K_TAB		0xF09
#define K_ENTER		0x1C0D
#define K_SHIFT_HOME	0x4737
#define K_SHIFT_UP	0x4838
#define K_SHIFT_PGUP	0x4939
#define K_SHIFT_LEFT	0x4B34
#define K_SHIFT_RIGHT	0x4D36
#define K_SHIFT_END	0x4F31
#define K_SHIFT_DOWN	0x5032
#define K_SHIFT_PGDN	0x5133
#define K_MENU		0x200		/* made up: a button was pressed that opens the menu */
#define K_MOUSE		0x8000		/* made up: the mouse was moved */

/* a menu and its items (ovr076) */
typedef struct menuItem {
	char *text;
	char key;
	int (far *command)(void);
	char unknown7[5];
	int unknown12;
	int help;
} menuItem;
typedef struct menu {
	menuItem *items;
	int unknown2[2];
	unsigned selected : 7;
	unsigned unknown6 : 1;
} menu;
extern menu *windowMenu;		/* 26C0h: Window of the menu line */

/* ---- WINDOWS.C (seg020). A line and a column of a pane are counted from 0 */
pane * far pascal currentPane(window *w);
window * far pascal numberedWindow(int n);		/* from 0 */
int far pascal windowNumber(window *w);			/* 1 to 9, or 0 */
int far pascal frameColour(window *w, int current);
void far pascal addCloseBox(window *w);
void far pascal setInside(window *w);
void far pascal joinPanes(window *w);
int far pascal isWithin(window *w, place *at);
window * far pascal windowAtPlace(place *at);
void far pascal addWindow(window *w);
void far bringSomeToFront(void);
int far pascal hasShadow(window *w);
void far pascal uncover(window *w);
void far pascal cover(window *w);
void far pascal setTitle(window *w, char *title);
void far pascal setTitleNote(window *w, char *note);
void far pascal setCurrentTitle(window *w, char *title);
void far pascal setOtherTitle(window *w, char *title);
void far pascal drawTitle(window *w, int current);
void far pascal showLines(window *w);
void far pascal showLine(window *w, int line);
int far pascal showWindow(window *w);
void far pascal showTitle(window *w);
int far pascal insideWidth(window *w);
int far pascal insideHeight(window *w);
void far pascal fillLine(window *w, char line, unsigned char c);
void far pascal putText(window *w, place *at, char *text);
int far pascal isCovered(window *w);
int far changeOfKind(window *w, int kind);
void far pascal changedKind(int kind);
void far nextPane(window *w);
int far pascal paneKey(window *w, int key);
int far pascal keyToPane(window *w, int key);
int far pascal keyToWindow(int key);
void far pascal scrollLines(window *w, int up);	/* below 0 the lines go down, else up */
int far runLocalMenu(void);
int far pascal takesClick(window *w);
int far pascal clickPane(window *w, int row, int line);
void far pascal clearInside(window *w);
void far pascal colourLine(window *w, char line, int colour);
int far pascal putCursor(window *w, int distance, char across);
int far pascal paneAt(window *w, place *at, int change);
void far pascal changePane(window *w, int n);
void far placePane(window *w, rectangle *area);
void far pascal selectPane(window *w, int n);
int far pascal drawPane(window *w, int n);
void far pascal tellPane(int what);
int far redrawAll(void);
void far redrawOrShow(void);
void far pascal lineBelowCursor(place *cursor, rectangle *r);
window * far activeWindow(void);
void far programChanged(void);
int far markLine(window *w, int what);
void far barAreas(window *w, rectangle *vertical, rectangle *horizontal);
int far pascal useBars(window *w, int action, place *at, rectangle *vertical, rectangle *horizontal, int line, int column);
#define BA_DRAW			0	/* useBars(): draw both; LINE and COLUMN are the places of the thumbs */
#define BA_BRING		1	/* bring both from the image to the screen */
#define BA_PRESSED		2	/* the mouse is on it: gives back a key */
#define BA_HELD			3
#define BA_DRAW_VERTICAL	0x4000
#define BA_BRING_VERTICAL	0x4001
#define BA_PRESSED_HORIZONTAL	0x8002
#define BA_HELD_HORIZONTAL	0x8003
#define K_PAGE_RIGHT		0x4003	/* made up for useBars() */
#define K_PAGE_LEFT		0x4004
#define K_NONE			0x7FFF	/* the key was dealt with */
void far pascal drawInnerBox(window *w, rectangle *r, int border, int colour);
void far pascal showNewWindow(window *w);
void far pascal shadowButton(window *w, rectangle *r);
void far pascal putCharacter(window *w, place *at, unsigned char c);

/* ---- ICONS.C (ovr088) */
void far noZoom(window *w);
int far countOpen(void);
void far bringWindow1(void);
void far bringWindow2(void);
void far bringWindow3(void);
void far bringWindow4(void);
void far bringWindow5(void);
void far bringWindow6(void);
void far bringWindow7(void);
void far bringWindow8(void);
void far bringWindow9(void);
void far addWindows(menuItem *items);
int far pascal noRoomForWindow(void *block);
int far kindName(window *w, char *to);
window * far pascal findNumber(int n);
window * far pickWindow(void);
char * far numberedName(int n);

/* ---- WINFRAME.C (ovr106) */
void far fitAllWindows(void);
int far pascal frameWindow(window *w);
int far pascal addPane(window *w, int split, place *size, paneType *type);
int far logContents(window *w);
int far pascal useRectangle(window *w, rectangle *to);
void far eraseAllWindows(void);
int far moveOrResize(int size);
void far rotateWindows(void);
void far fullOrNormal(void);
void far pascal moveTo(window *w, place *to);
window * far pascal buildWindow(rectangle *frame, windowType *type);
window * far pascal nthNumberSlot(int n);
window * far pascal nthBeyondNine(int n);
void far pascal restoreWindow(window *w);
void far pascal leaveTiling(window *w);
int far pascal changeRectangle(window *w, rectangle *to);

/* ---- DRAG.C (ovr169) */
int far pascal dragWindow(rectangle *to, rectangle *frame, place *least, int help, char hasShadow);

/* ---- other packages */
void far pascal fillWords(void *to, int value, unsigned n);		/* FARMEM.C */
typedef struct {
	place at;
	char changed;			/* MB_: buttons pressed or released since the last one; MB_LEFT also: moved */
	char buttons;			/* MB_ */
} mouseEvent;
#define MB_LEFT		1
mouseEvent * far lastMouseEvent(void);					/* seg019_056B */
mouseEvent * far nextMouseEvent(void);					/* seg019_0464: 0 when there is none */
void far pascal moveMouse(place *to);					/* seg019_0314 */
void far mouseToCursor(void);						/* seg019_094E */
int far keyWaits(void);							/* seg015_0228 */
int far readKey(void);							/* seg015_02B2 */
int far menuPressed(void);						/* ovr076_04C1: buttons 1 and 2 of the mouse */
struct hints {
	int unknown0;
};
char *strncpy(char *to, char *from, unsigned n);
char *strrchr(char *s, int c);
void far pascal farMemmove(void far *to, void far *from, unsigned n);	/* FARMEM.C */
void far drawMenuLine(void);						/* seg009_0333 */
void far drawState(void);						/* seg009_0391: at the right of the menu line */
int far pascal runMenu(menu *m);					/* ovr076_11F0 */
void far redrawCpu(void);						/* ovr100_0000 */
void far redrawDumps(void);						/* ovr100_0036 */
int far updateInspector(window *w, void *context);			/* ovr183_0848 */
typedef struct hints *hintTable;	/* keys and their texts, for the last line of the screen */
extern struct hints dragHints;		/* 683Ah */
extern struct hints sizeHints;		/* 6862h */
void far updateHints(void);						/* seg009_026C */
void far pascal logText(char *text);					/* ovr069_03F1 */
hintTable far pascal setHints(hintTable new);				/* seg009_034B: gives back the old one */
void far pascal pushAndDispose(list *l, void *item, int limit);		/* LIST.C */
int far pascal isDigit(char c);						/* TOOLS.C */
int far pascal isDeleteKey(int key);					/* seg015_08E7: Del or Ctrl-Y */
void far pascal updateScreen(int what);					/* ovr103_08F7 */
typedef struct {
	int module;
	int unknown2;
	int line;
} modulePlace;
void far pascal shownPlace(window *w, modulePlace *to);			/* ovr175_0494: of a Module window */
char * far pascal moduleNameAt(int module);				/* RECORDS.C */
char * far pascal shownFile(window *w);					/* ovr124_0377: of a File window */
char * far pascal nameIn(char *path);				/* ovr075_03A0: without the directory */
void far pascal dumpPlace(window *w, char *to);				/* ovr122_1302: of a Dump window */

/* choosing from a list in a dialog (ovr166, seg038) */
typedef struct {
	int unknown0[2];
	int line;			/* the selected one, from 1 on */
} listPane;
int far pascal pickFromList(message far *title, char * (far *text)(int n), void (far *unknown1)(void),
	int (far *count)(void), int (far *key)(listPane *l, int key), void (far *unknown2)(void), char unknown3);
extern message far listTitles[];	/* seg349 */
#define PICK_A_WINDOW	5
#endif
