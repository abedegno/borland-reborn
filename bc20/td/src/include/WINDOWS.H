/* WINDOWS.H: windows and their panes: WINDOWS.C, ICONS.C, WINOPEN.C, DRAG.C and UNDOCLOS.C */
#ifndef WINDOWS_H
#define WINDOWS_H

#include "TDWNAMES.H"
#include "SCREEN.H"
#include "KEYS.H"

/* ---- colours. An attribute is one of the foregrounds with one of the backgrounds; a kind of window has a set */
typedef struct {
	unsigned char selectedText;	/* foreground of the selected line, and of the state in the menu line */
	unsigned char text;		/* foregrounds: text, and the frame of a window that is not the current one */
	unsigned char sourceText;	/* foreground of the text in the Module and File windows */
	unsigned char shadow;		/* of a button; in a menu, the foreground of an item that is disabled */
	unsigned char markedText;	/* of input lines, of the line that a list has marked, of the selected item of a menu */
	unsigned char bar;		/* scroll bars */
	unsigned char letterText;	/* the letter that selects an item */
	unsigned char frame;		/* the frame of the current window */
	unsigned char background;
	unsigned char background2;	/* of the first set: while a window is moved, the background of that window */
	unsigned char inputBackground;	/* of input lines */
	unsigned char barBackground;	/* of scroll bars, while a dialog is open that the window is not; in a dialog, of lists
					   and of the marks of check boxes and radio buttons */
	unsigned char buttonBackground;	/* and of the selected item of a menu */
	unsigned char breakpointBackground; /* of a line with a breakpoint */
	unsigned char titleText;	/* of boxes and buttons */
	unsigned char symbol;		/* foreground of the symbols in the frame that the mouse can press */
	unsigned char fieldText;	/* of lists */
	unsigned char defaultText;	/* of the button that Enter presses */
	unsigned char arrowText;	/* the ends of the arrow that opens a history */
	unsigned char unused;
	char flat;			/* the window throws no shadow */
} colourSet;
extern colourSet *colourSets;		/* DS:90C6 */
extern colourSet *secondColours;

/* which set: windowType.colours. TDINST lets the user change them */
#define SET_SCREEN	0		/* the desktop */
#define SET_DIALOG	1		/* dialogs, messages and the help */
#define SET_TEXT	2		/* Module and File windows */
#define SET_DATA	3		/* inspectors, Watches, Variables, Stack and the like */
#define SET_CODE	4		/* CPU, Dump, Registers and coprocessor */
#define SET_OTHER	5		/* Log, Breakpoints, Execution history, Windows messages */
#define SET_MENU	6		/* the menus, the hints and the state: MENUS.H */

/* ---- panes: the parts of a window. They are numbered from 1 */
struct window;
struct menu;
typedef struct {
	void (far *show)(struct window *w, int what);		/* PS_ */
	int (far *key)(struct window *w, int key);
#ifdef BC30
	void (far *clip)(struct window *w, int what);		/* PC_: copies the selected lines to the clipboard, or pastes from it */
#else
	int (far *click)(struct window *w, int row, int line);	/* called by the list pane */
#endif
	int (far *mark)(struct window *w, int what);		/* PM_: shows or moves the selected line */
	struct menu *localMenu;
#ifdef BC30
	char takesClick;		/* the list pane passes Enter and double clicks on to KEY */
#endif
	int help;			/* number of the help text */
} paneType;
#ifdef BC30				/* the last two values of a paneType */
#define CLICK_AND_HELP(takes, help)	takes, help
#else
#define CLICK_AND_HELP(takes, help)	help
#endif
typedef struct {
	rectangle area;			/* counted from the window's corner */
	paneType type;
} pane;
#define PS_DRAW		0
#define PS_ENTER	1		/* it becomes the current pane */
#define PS_LEAVE	2
#ifdef BC30
#define PC_COPY		0		/* for paneType.clip: what is selected goes to the clipboard ... */
#define PC_PASTE	1		/* ... or comes from it */
#endif
#define PM_SHOW		0
#define PM_HIDE		1
#define PM_LINE		4		/* and more: go to that line less 4 */
#define PM_SIDEWAYS	0x8000		/* with the others: the column, not the line */
#define PM_VALUE	0x3FFF		/* what is left without PM_SIDEWAYS and the bit 4000h of BA_ */
#define PM_VALUE_U	0x3FFFU		/* the same without a sign, for comparisons */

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
	unsigned char image;		/* what is in it: the number of an area of CELLMEM.C */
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
#ifdef PROFILER
#define W_ROUTINES	W_VARIABLES	/* this window became Turbo Profiler's Routines window */
#define W_COVERAGE	0x5D		/* nothing here opens such a window */
#define W_FILES		0x5E
#define W_INTERRUPTS	0x5F
#define W_OVERLAYS	0x60
#define W_CALLERS	0x61
#define W_AREAS		0x62
#define W_PROFILE	0x63		/* "Execution Profile" */
#define W_WATCHES	W_PROFILE	/* WINOPEN.C and WINDOWS.C do with it what they do with the Watches window of the debugger */
#else
#define W_WATCHES	8
#endif
#define W_COPROCESSOR	9
#define W_STACK		10
#define W_BREAKPOINTS	11
#define W_DUMP		12
#define W_REGISTERS	13
#define W_HIERARCHY	14
#define W_CLASS		15
#define W_HISTORY	16
#define W_MESSAGES	17		/* of Windows */
#if defined(BC30) && defined(TD286)		/* it has no window for the messages */
#define W_CLIPBOARD	17
#define W_EVERY		18
#elif defined(BC30)
#define W_CLIPBOARD	18		/* (inferred) */
#define W_EVERY		19
#else
#if defined(PROFILER) || defined(TD286)	/* these two have no window for the messages */
#define W_EVERY		17
#else
#define W_EVERY		18		/* for changedKind(): every window */
#endif
#endif

/* what buildWindow() makes a window from */
typedef struct windowType {
	place *least;
	char colours;			/* SET_ */
	char border;			/* WB_ */
	void (far *arrange)(window *w);
	void (far *closed)(window *w);
	int kind;			/* W_ */
	int dataSize;
	int help;
	rectangle last;			/* where the last one of them was, if there was one */
} windowType;

typedef int (far *windowTest)(window *w, void *context);
extern window *frontWindow;
window * far pascal findWindow(windowTest test, void *context);
void far pascal bringToFront(window *w);
window * far pascal windowAt(int number);	/* in the list of windows: the last one is in front */
void far pascal disposeWindow(window *w);
int far pascal takeNumber(window *w);
void far pascal yieldNumber(window *w);
void far toggleIcon(window *w);

/* some variables have a second name, the one that puts them into their place */
extern list *windows;
#define redraw		drawEverything
extern char redraw;			/* the windows have to be drawn anew; until then they are not brought to the screen one by one */
void far outOfMemory(void);
extern window *closedWindow;		/* UNDOCLOS.C: the last one closed, or 0 */
extern char openingIcon;		/* an icon becomes a window again */
extern unsigned char tiled;		/* the Module window and the Watches window share the screen ... */
extern window *moduleWhenTiled;		/* ... and this is the Module window */
extern char dragging;			/* DR_ */
#define DR_NONE		0
#define DR_KEYS		1
#define DR_MOUSE	2
extern window *dialogWindow;		/* the open dialog, or 0 */
extern int helpId;			/* the help text for F1 */
extern char rectanglesGiven;		/* windows open where they are told to, not where they were last */
#define windowsDrawn	updatingIsActive
extern char windowsDrawn;		/* redrawAll() is at work */
extern char staleStack;			/* the Stack window has to look at the stack again */
#define framesDrawn	layoutIsComplete
extern char framesDrawn;		/* 0 when there was no memory for all panes of a window */
#define ALT_WINDOWS	9
#define altWindows	windowNumbersTable
extern window *altWindows[ALT_WINDOWS];	/* the windows that Alt-1 to Alt-9 go to: only these have a number in the frame */
extern paneType emptyPane;		/* all 0 but for the help text */

/* which ways a line character goes, from B3h on, and the character that goes the ways of the number */
#define GOES_UP		1
#define GOES_RIGHT	2
#define GOES_DOWN	4
#define GOES_LEFT	8
#define FIRST_LINE	0xB3
extern unsigned char otherLines[];	/* a double line for a single one, and the other way round */
extern unsigned char lineWays[];
extern unsigned char lineOfWays[];

/* ---- characters of boxes (SCREENS.C) */
extern unsigned char verticalLine;
extern unsigned char horizontalLine, topLeftCorner, bottomLeftCorner, topRightCorner, bottomRightCorner;
extern unsigned char doubleTopLeft;
extern unsigned char borders[][8];	/* from WB_BLANK on, in the order of a boxCells */
extern unsigned char lineArrow;		/* marks the line where the program stands */
extern char arrowCharacter;

#define PANE(w)		((pane *)listItem((w)->panes, (w)->pane))
#define COLOUR(w, n)	(((unsigned char *)(w)->colours)[n])
#define TO_LEFT		0x11
#define TO_RIGHT	0x10

/* ---- WINDOWS.C. A line and a column of a pane are counted from 0 */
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
int far pascal showWindow(window *w);
void far pascal showTitle(window *w);
int far pascal insideWidth(window *w);
int far pascal insideHeight(window *w);
void far pascal putText(window *w, place *at, char *text);
int far pascal isCovered(window *w);
int far changeOfKind(window *w, int kind);
void far pascal changedKind(int kind);
void far nextPane(window *w);
int far pascal paneKey(window *w, int key);
int far pascal keyToPane(window *w, int key);
int far pascal keyToWindow(int key);
void far pascal scrollLines(window *w, int up);	/* by one line; with UP below 0 they go down */
int far runLocalMenu(void);
int far pascal takesClick(window *w);
int far pascal clickPane(window *w, int row, int line);
void far pascal clearInside(window *w);
void far pascal colourLine(window *w, int line, int colour);
int far pascal putCursor(window *w, int distance, char across);
int far pascal paneAt(window *w, place *at, int change);
void far pascal changePane(window *w, int n);
#ifdef BC30
void far pascal copyFromPane(window *w);	/* these two call paneType.clip of the current pane */
void far pascal pasteIntoPane(window *w);
#endif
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
void far pascal drawInnerBox(window *w, rectangle *r, int border, int colour);
void far pascal showNewWindow(window *w);
void far pascal shadowButton(window *w, rectangle *r);
void far pascal putCharacter(window *w, place *at, unsigned char c);

int far pascal showKind(int kind);
void far pascal showLine(window *w, int line);
window * far pascal findKind(int kind);
#ifdef PROFILER
window * far pascal openWindowOfKind(int kind);	/* the same, but no window that is an icon */
#endif
void far pascal fillLine(window *w, int line, int c);

/* ---- UNDOCLOS.C. The window that was closed last is kept */
void far closeCurrent(void);
int far undoClose(void);		/* the last one that was closed comes back; 0 when there is none */
void far forgetClosed(void);		/* gives up the one that is kept */

/* ---- ICONS.C */
void far noZoom(window *w);
void far bringWindow1(void);
void far bringWindow2(void);
void far bringWindow3(void);
void far bringWindow4(void);
void far bringWindow5(void);
void far bringWindow6(void);
void far bringWindow7(void);
void far bringWindow8(void);
void far bringWindow9(void);
int far pascal noRoomForWindow(void *block);
int far kindName(window *w, char *to);
window * far pascal findNumber(int n);
window * far pickWindow(void);

/* ---- WINOPEN.C */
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

/* ---- DRAG.C */
int far pascal dragWindow(rectangle *to, rectangle *frame, place *least, int help, char hasShadow);

#endif
