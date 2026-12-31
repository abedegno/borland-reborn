/* MENUS.H: the hints in the last line of the screen (HINTLINE.C) and the menus (MENUS.C) */
#ifndef MENUS_H
#define MENUS_H

#include "TDWNAMES.H"
#include "WINDOWS.H"
#include "LISTPANE.H"

/* ---- hints: the last line of the screen says what the function keys do */
typedef struct {
	char *key;			/* its name; 0 ends the table */
	char *text;			/* what it does; 0 when KEY says it all */
	int code;			/* what a click on it gives: a K_ */
} hint;
typedef struct hints {
	hint *plain;
	hint *alt;			/* while Alt is down, or 0 */
	hint * (far *ctrl)(void);	/* while Ctrl is down: made of the local menu */
	hint *shift;
} *hintTable;

/* ---- HINTLINE.C */
void far showHints(int shifts);		/* SHIFT_ */
void far drawHintLine(void);		/* the hints, but only into the image of the screen */
hintTable far pascal setHints(hintTable new);		/* gives back the old one */
int far pressHint(int column, int press);	/* the code of the hint at COLUMN; with PRESS 0, but it shows as pressed */
extern char hintsStale;
extern struct hints dragHints;
extern struct hints sizeHints;
extern struct hints mainHints;
extern hint itemKeys[], altKeys[], ctrlKeys[];	/* TEXTS.C */
extern hint mainKeys[];			/* the keys of the debugger itself, beside the table of the menu line */

/* ---- the state that shows at the end of the menu line */
void far pascal setState(char state);	/* at the right of the menu line. STATE_ */
#define STATE_READY	0
#define STATE_WAIT	1
#define STATE_RECORDING	2
#define STATE_RUNNING	3
#define STATE_MENU	4
#define STATE_PROMPT	5
#define STATE_ERROR	6
#define STATE_MOVE_RESIZE 7
#define STATE_MOVE	8
#define STATE_HELP	9
#define STATE_STATUS	10
#define STATE_PLAYBACK	11
#define STATE_READY_TASKS 12		/* "READY...": ready, while tasks run in the background */

void far drawState(void);
#define STATE_WIDTH	11		/* columns */
extern char messageShown;		/* RUN.C: a message about the program shows, so the state is STATE_STATUS */

/* ---- colours of the menus, the hints and the state, which share a set */
#define MENU_COLOURS		colourSets[SET_MENU]
#define C_MENU			(MENU_COLOURS.text | MENU_COLOURS.background)
#define C_MENU_LETTER		(MENU_COLOURS.letterText | MENU_COLOURS.background)
#define C_MENU_DISABLED		(MENU_COLOURS.shadow | MENU_COLOURS.background)
#define C_MENU_SELECTED		(MENU_COLOURS.markedText | MENU_COLOURS.buttonBackground)
#define C_LETTER_SELECTED	(MENU_COLOURS.letterText | MENU_COLOURS.buttonBackground)
#define C_HINT_PRESSED		(MENU_COLOURS.text | MENU_COLOURS.background2)
#define C_KEY_PRESSED		(MENU_COLOURS.letterText | MENU_COLOURS.background2)
#define C_STATE			(MENU_COLOURS.selectedText | MENU_COLOURS.background2)

/* ---- menus. A menu is a table of items with a structure that points to it */
typedef struct menuItem {
	char *text;			/* 0 ends the table */
	char key;			/* the letter that chooses it */
	union {
		int (far *command)(window *w);
		struct menu MENU_FAR *menu;
	} does;
	char * (far *setting)(void);	/* MI_SETTING: the value that shows at the right, or 0 */
	unsigned char flags;		/* MF_ */
	unsigned help : 10;		/* number of the help text */
	unsigned opensMenu : 1;		/* DOES is a menu */
	unsigned lineBelow : 1;
	unsigned kind : 3;		/* MI_ */
	int line;			/* number of the text for the last line of the screen, HT_ (HINTTEXT.C) */
} menuItem;
#define MF_ASKS		1		/* "..." follows: the command opens a dialog */
#define MF_ARROW	2		/* a menu opens: the arrow at the right */
#define MF_DISABLED	0x80
#define MI_CLOSES	0		/* the menus are closed, and the command runs then */
#define MI_RUNS		1		/* it runs at once, and its menu stays */
#define MI_ASKS		2		/* it runs at once, and closes the menus if it did something */
#define MI_SETTING	3		/* it changes a setting, which the menu shows */
#ifdef BC30
#define MI_HOTKEY	4		/* added to the others: a hot key does the same, and shows at the right. SETTING is its number, HK_ */
#define HOT_KEY(item)	(*(int MENU_FAR *)&(item)->setting)
#endif

typedef struct menu {
	menuItem MENU_FAR *items;
	int (far *prepare)(window *w);	/* or 0. It fits the items to the window, and gives the one to begin with, or -1 */
	unsigned selected : 7;		/* number of an item, or NO_LINE */
	unsigned isBar : 1;		/* the menu line, whose items are menus */
	unsigned level : 3;		/* ML_ */
	unsigned typed : 5;		/* local menus: a letter or digit that is typed chooses the item with this Ctrl key */
} menu;
#define NO_LINE		0x7F		/* the mouse is on none */
#define ML_LOCAL	0		/* a choice that is opened from a local menu */
#define ML_FIRST	1		/* a local menu */
#define ML_BAR		1		/* the menu line. Many local menus have this name for the number, too: only ML_PULLED makes a difference */
#define ML_PULLED	2		/* it hangs from the menu line */

/* ---- MENUS.C */
typedef int (far *menuCommand)(window *w);
menuCommand far pickItem(menu MENU_FAR *m, rectangle *line);	/* shows it and gives the command that was chosen, or 0 */
int far onlyClose(void);
int far pascal runMenu(menu MENU_FAR *m);	/* shows it and runs the command */
int far pascal runCommand(menuCommand command);
void far openPopup(void);		/* the local menu */
void far closeMenu(void);
int far menuPressed(void);		/* openMenuBar() or openNumbered() was called */
int far menuIsWanted(void);		/* one of the three, or a key of the program window */
void far pascal openNumbered(int n);	/* a menu of the menu line, from 0 */
void far openMenuBar(void);		/* these four take effect as soon as the debugger waits again */
int far paneMenuAsked(void);		/* openPopup() was called */
int far pascal nextItem(menu MENU_FAR *m);
int far pascal previousItem(menu MENU_FAR *m);
int far pascal itemSpacing(menu MENU_FAR *m, int width);
void far setItemHint(int n);
int far itemHint(void);			/* the number of the text in the last line */
hint * far menuCtrlHints(void);
hint * far ctrlHints(void);		/* the keys of the current pane's local menu */
extern menu MENU_FAR *windowMenu;
/* the names of these three have to fit the order of the variables in both programs, TD.EXE and TD286.EXE */
#define worksOn		givenWindow
#define menuWindow	menuFrame
#define menusOpen	openMenus
extern char menusOpen;			/* how many: the menu line and those that were opened from it, or from a local menu */
extern window *menuWindow;		/* the open menu, or 0 */
extern place cursorInMenu;		/* where the cursor was when an item was chosen */
extern window *worksOn;			/* the window that the next command gets, if not the current one */
#if defined(BC30) && defined(TDW) && !defined(PROFILER)
extern char boxShows;			/* MESSAGES.H. match: here, for the order of the variables */
#endif
extern char menuHasNext;		/* the window that moves has a menu in it, which has to move along. Nothing here sets it */
void far updateHints(void);		/* when a shift key was pressed or released, or hintsStale is set */

/* ICONS.C: the open windows in the Window menu, and in the list that has them all */
void far addWindows(menuItem MENU_FAR *items);	/* puts them into the menu */
#ifdef BC30					/* match: 2.0's TDW.EXE knows these functions only from their source */
char * far numberedName(int n);			/* a line of the list */
int far countOpen(void);
int far windowPickKey(listPane *l, int key);
#endif
void far bringWindow1(void);			/* the commands of their items */
void far bringWindow2(void);
void far bringWindow3(void);
void far bringWindow4(void);
void far bringWindow5(void);
void far bringWindow6(void);
void far bringWindow7(void);
void far bringWindow8(void);
void far bringWindow9(void);

#ifdef BC30
extern char menuAtMouse;		/* the right button opens the local menu: where the mouse is, not the cursor */
#endif
extern char ctrlShortcuts;		/* an option: Ctrl and a letter are the commands of the local menu */

/* how the tables of the menus name what an item does */
#define DO(f)		(menuCommand)(f), 0, 0		/* what an item does: a command, or a menu */
#define DO_ASKS(f)	(menuCommand)(f), 0, MF_ASKS
#define OPEN_ARROW(m)	(menuCommand)(void far *)&(m), 0, MF_ARROW

#endif
