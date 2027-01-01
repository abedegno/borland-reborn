/* IDEWIN.H: windows on the screen (WINDOW.C) */
#ifndef IDEWIN_H
#define IDEWIN_H

/* a window's place on the screen: the columns and rows of its frame, from 0 on */
#ifdef BC30
struct place { unsigned left, top, right, bottom; };
#else
struct place { unsigned char left, top, right, bottom; };
#endif

/* a kind of window; there may be several editor windows and inspectors, but one of the others */
struct windowKind {
	unsigned char far *colours;		/* see below */
	char far *title;		/* 0: the window writes its own */
	int part;			/* PART_ (MAINLOOP.H): what the main loop does while a window of this kind is the active one */
	int count;			/* how many are open */
	unsigned char width, height;	/* the least size */
	struct place place;		/* where the first one opens */
	int flags;
	char border, activeBorder;	/* the kind of line, also when it is the active window */
	unsigned char writeOptions;	/* WRITE_ (SCREEN.H), for all that is written into it */
	void (far *open)(struct window near *w);	/* draws the contents */
};
extern struct windowKind windowKinds[];

#define EDITOR_WINDOW	0
#define OUTPUT_WINDOW	1
#define MESSAGE_WINDOW	2
#define WATCH_WINDOW	3
#define HELP_WINDOW	4
#define HELP_PANE	5		/* the page in the dialog that F1 opens */
#define REGISTER_WINDOW	6
#define INSPECTOR_WINDOW 7
#define PROJECT_WINDOW	8
#define WINDOW_KINDS	9

/* a window's flags */
#define HAS_CLOSE_BOX	0x0002
#define HAS_CORNER	0x0008		/* it can be moved and its size changed */
#define HAS_ZOOM_BOX	0x0020
#define HAS_DOWN_BAR	0x0040		/* the scroll bars */
#define HAS_ACROSS_BAR	0x0080
#define NO_NUMBER	0x0100
#define CAN_MOVE	0x0400		/* with the mouse, at its upper edge */
#define HAS_SHADOW	0x0800
#define USUAL_FLAGS	(CAN_MOVE | HAS_ACROSS_BAR | HAS_DOWN_BAR | HAS_ZOOM_BOX | 0x0010 | HAS_CORNER | HAS_CLOSE_BOX)
					/* 0x0010 and 0x0200 have no use in WINDOW.C */

/* the colours of a kind of window */
#define TITLE_COLOUR	0
#define BORDER_COLOUR	1
#define SELECTED_COLOUR	2
#define TEXT_COLOUR	3
#define ACTIVE_TITLE	6
#define ACTIVE_BORDER	7
#define ICON_COLOUR	8
#define BAR_COLOUR	9
#define SLIDER_COLOUR	10
#define ARROW_COLOUR	11

/* how a line of a list is drawn */
#define PLAIN		0
#define SELECTED	1
#define SELECTED_ACTIVE	2		/* the window has the keyboard */

/* a window that is open; the records are in a segment of their own, the active window's is the last */
struct window {
	struct place unzoomed;		/* the place to go back to */
	struct place place;
	int flags;			/* those of its kind */
	unsigned char zoomed;
	unsigned down, across;		/* where the sliders of the scroll bars are, in ten thousandths */
	unsigned page;			/* the window of the screen library */
	struct windowKind *kind;
	unsigned number;		/* the number in the frame, from 1 on, or 0 */
	void far *editor;		/* the editor's record, or 0 */
	unsigned inspector;		/* the inspector's handle, or 0 */
};
#ifdef TC101
#define windowSegment	windowRecords		/* it is the last in WINDOW.C's _BSS there */
#endif
extern struct window _seg *windowSegment;
extern struct window near *activeWindow;	/* or NO_WINDOW */
#define NUMBERS	9			/* so many windows can have a number */
extern unsigned char numbersInUse[NUMBERS];	/* from number 1 on */
extern unsigned windowCount;
#define NO_WINDOW	((struct window near *)-1)
/* a member of a window's record */
#define OF(w, member)	(*((void _seg *)windowSegment + &(w)->member))

#define PAGE_OF(w)	OF(w, page)

extern int screenSize;		/* the rows of the IDE's screen */
extern char far *windowColours;		/* the colours of the window whose lines are drawn */

/* a small window without scroll bars, one of three: the bottom line of the screen, the list in a dialog (inferred),
   and what the compiler is doing (COMPRUN.C) */
#define BOXES		3
#define STATUS_LINE_BOX	0		/* the bottom line */
#define STATUS_WINDOW	2		/* what the compiler or the linker is doing; not the status line */
struct box {
	unsigned char far *colours;
	char far *title;
	int page;			/* -1: closed */
	unsigned char left, top, right, bottom;
	char border;
	unsigned char writeOptions;	/* WRITE_, SCREEN.H */
#ifndef TC101
	char shadow;
#endif
};
extern unsigned char windowsOpen;	/* the IDE's screen is shown (EVENTS.C) */
extern struct box boxes[];

extern void checkDisplay(void);
extern int openSimpleWindow(int number);
extern void hideSides(struct window near *w, unsigned which, unsigned near *strips);
extern void uncoverSides(unsigned near *strips);
extern void showLastWindow(void);
extern void showActive(void);
extern void makeInactive(struct window near *w);
extern struct window near *makeWindowRecord(void);
extern void removeThenActivateNext(struct window near *w);
extern void removeRecordQuiet(struct window near *w);
extern struct window near *fillNew(struct window near *w, struct windowKind *kind);
extern struct window near *addWindow(int number);
extern unsigned putOnScreen(struct window near *w);
extern unsigned makeNewWindow(int kind);
extern void dropOpenBox(int number);
extern void closeAndQuiet(struct window near *w, int quiet);
extern void closeKeeping(struct window near *w, int quiet);
extern void endOneWindow(struct window near *w);
extern void quietClose(struct window near *w);
extern void beginScreen(void);
extern void endAll(void);
extern void putWindowOnTop(struct window near *w);
extern struct window near *drawInTopmostOfKind(int kind);
extern void closeAndOpen(struct window near *w);
extern int goToBottomWindow(void);
extern void toggleZoom(void);
extern int drawWindows(void);
extern int kindIsOpen(int kind);
extern void clearTail(void);
extern struct window near *topOfKind(int number);
extern void redrawLines(int kind, int count, int current, int active, int *first, int *height, int *width, int *column, int messages);
extern void paintEntryLine(char *text, int row, int colour, int width, int *column);
extern void takeWordAtCursor(char *to, int size);
extern unsigned insideOf(unsigned at, unsigned page);
extern unsigned isInWindow(unsigned at);
extern int windowWidth(struct window near *w);
extern int windowLines(struct window near *w);
extern void drawFrameText(int left, int top, int right, int bottom, char *text, char colour);
extern int keyForClick(int key);
extern void changeSliderDown(struct window near *w, unsigned part);
extern void writeDownScrollBar(struct window near *w);
extern void changeAcrossSlider(struct window near *w, unsigned part);
extern void drawLowerScrollBar(struct window near *w);
extern void drawScrollBars(struct window near *w);
extern void writeNumber(struct window near *w);
extern void drawFrameIcons(void);
extern unsigned sliderAt(unsigned from, unsigned to, unsigned part);
extern unsigned partAt(unsigned from, unsigned to, unsigned at);
extern int shareOut(void);
extern int staggerAll(void);
extern void sendWindowAbove(struct window near *w, struct window near *other, int move);
extern unsigned fitListWindow(int number, int left, int top, int *width, int height, char far *title);

#endif
