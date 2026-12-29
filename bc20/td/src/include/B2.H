/* B2.H: package B2: the lines at the top and the bottom of the screen, menus, keys, macros and the mouse.
   It reads TD.H, B1.H and B5.H itself; include it before the headers of other packages */
#ifndef B2_H
#define B2_H

/* B5.H had incomplete structures for hints and menus. Until they are taken out of it, they get other names here */
#define hints		oldHints
#define hintTable	oldHintTable
#define setHints	oldSetHints
#define dragHints	oldDragHints
#define sizeHints	oldSizeHints
#define menuItem	oldMenuItem
#define menu		oldMenu
#define windowMenu	oldWindowMenu
#define addWindows	oldAddWindows
#define runMenu		oldRunMenu
#define mouseEvent	oldMouseEvent
#define lastMouseEvent	oldLastMouseEvent
#define nextMouseEvent	oldNextMouseEvent
#include "B5.H"
#undef hints
#undef hintTable
#undef setHints
#undef dragHints
#undef sizeHints
#undef menuItem
#undef menu
#undef windowMenu
#undef addWindows
#undef runMenu
#undef mouseEvent
#undef lastMouseEvent
#undef nextMouseEvent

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

/* HINTLINE.C (seg009) */
void far showHints(int shifts);		/* SHIFT_ */
void far updateHints(void);		/* when a shift key was pressed or released, or hintsStale is set */
void far drawMenuLine(void);
hintTable far pascal setHints(hintTable new);		/* gives back the old one */
int far pressHint(int column, int press);	/* the code of the hint at COLUMN; with PRESS 0, but it shows as pressed */
extern char hintsStale;			/* 8716h */

/* the BIOS's shift flags */
#define SHIFT_SHIFT	3
#define SHIFT_CTRL	4
#define SHIFT_ALT	8
#define SHIFT_ALL	(SHIFT_SHIFT | SHIFT_CTRL | SHIFT_ALT)

/* ---- colours. The menus, the hints and the state have the seventh set, which has fields of its own */
#define MENU_COLOURS		colourSets[6]
#define C_MENU			(MENU_COLOURS.text | MENU_COLOURS.background)
#define C_MENU_LETTER		(MENU_COLOURS.unknown6 | MENU_COLOURS.background)
#define C_MENU_DISABLED		(MENU_COLOURS.shadow | MENU_COLOURS.background)
#define C_MENU_SELECTED		(MENU_COLOURS.unknown4 | MENU_COLOURS.unknown12[0])
#define C_LETTER_SELECTED	(MENU_COLOURS.unknown6 | MENU_COLOURS.unknown12[0])
#define C_HINT_PRESSED		(MENU_COLOURS.text | MENU_COLOURS.background2)
#define C_KEY_PRESSED		(MENU_COLOURS.unknown6 | MENU_COLOURS.background2)
#define C_STATE			(MENU_COLOURS.unknown0 | MENU_COLOURS.background2)

/* ---- KEYS.C (seg015) */
/* The debugger waits with keyWaits(), which does all that goes on meanwhile and gives the keys that work everywhere to
   their commands; readKey() then takes the key. Macros put their keys between these and the BIOS */
int far pascal altCharacter(int key);		/* the letter or digit that was pressed together with Alt, or 0 */
void far askLeave(void);
int far pascal readMacros(int file, int size);	/* 1 when they were read */
int far pascal readMacroKeys(int file, int size);
int far pascal writeMacros(int file);
int far fetchKey(void);			/* waits; from waitingKey, a macro, or the BIOS */
int far takeKey(void);			/* the same, and does what macros need: records the key, or runs its macro */
int far createMacro(void);		/* commands of the Options menu */
int far stopRecordingMacro(void);
int far deleteMacro(void);
int far deleteAllMacros(void);
int far peekKey(void);			/* the next key stays where it is; or 0 */
int far shiftKeys(void);		/* the BIOS's flags, SHIFT_ among them */
int far pascal ownCode(int key);	/* the BIOS's key as a K_ */

extern char macroState;			/* MACRO_ */
#define MACRO_NONE	0
#define MACRO_ASKS	1		/* the next key gets the new macro */
#define MACRO_RECORDS	2
#define MACRO_PLAYS	3
#define MACRO_DELETES	4		/* the next key loses its macro */

/* keys that B5.H does not have. Alt and a letter: 110h for Q to 132h for M, in the order of the keyboard; Alt and a
   digit: 178h to 181h */
#define K_ALT_Q		0x110
#define K_ALT_X		0x12D
#define K_ALT_M		0x132
#define K_F1		0x13B
#define K_F10		0x144
#define K_DEL		0x153
#define K_CTRL_Y	0x19
#define K_SHIFT_F1	0x154
#define K_CTRL_F5	0x162
#define K_CTRL_F10	0x167
#define K_ALT_F1	0x168
#define K_ALT_F10	0x171
#define K_ALT_1		0x178
#define K_ALT_0		0x181
#define K_ALT_MINUS	0x182
#define K_ALT_EQUALS	0x183
#define K_BACKSPACE	0xE08
#define K_ALT_BLANK	0x2000		/* made up by ownCode() */

/* ---- MOUSE.C (seg019) */
typedef struct {
	place at;
	unsigned char changed;		/* ME_ */
	char buttons;			/* MB_: those that are down */
	unsigned char since;		/* ticks since the last event, or 255 */
} mouseEvent;
#define ME_MOVED	1		/* these six are the mouse driver's */
#define ME_LEFT_DOWN	2
#define ME_LEFT_UP	4
#define ME_RIGHT_DOWN	8
#define ME_RIGHT_UP	0x10
#define ME_DOUBLE	0x80		/* soon after the button was released before */
#define ME_DOWN		(ME_LEFT_DOWN | ME_RIGHT_DOWN)
#ifndef MB_LEFT
#define MB_LEFT		1
#endif
#define MB_RIGHT	2
void far pascal readMouseState(void *to);
void far pascal writeMouseState(void *from);
void far mouseHandler(void);
void far pascal readMouse(mouseEvent *to);
void far initMouse(void);
void far setPointer(int character);	/* 0: a cell in other colours, else that character */
void far showPointer(void);
void far hidePointer(void);
void far pascal moveMouse(place *to);
void far setMouseLimits(void);
void far waitForRelease(void);
void far pascal putBackEvent(mouseEvent *e);
void far waitForKey(void);		/* or for a button */
mouseEvent * far nextMouseEvent(void);	/* 0 when there is none, or when it was for the hints */
mouseEvent * far lastMouseEvent(void);
void far dropMouseEvents(void);
int far pascal isRelease(mouseEvent *e);
int far pascal isPress(mouseEvent *e);
int far pascal isDoubleClick(mouseEvent *e);
typedef void (far *idler)(window *w, void *context);
int far pascal waitPaneKey(window *w);	/* a key, or what the mouse does in W, as a K_: K_MOUSE with the place, K_CLICK ... */
int far pascal waitDialogKey(window *w, idler idle, void *context);
void far mouseToCursor(void);
void far clickPlace(place *p);		/* in the current window */
void far seg019_0A3F(void);		/* gives the driver back the state that it had when the debugger started */
int far pascal stillPressed(int action, int again);
int far pascal keyAboveBelow(mouseEvent *e, window *w);	/* K_UP or K_DOWN when the left button is held just outside of the */
int far pascal keyLeftRight(mouseEvent *e, window *w);	/* pane, K_LEFT or K_RIGHT; else 0 */
void far pascal clickBreakpoint(window *w, char *line);	/* on the edge of a line of code: *LINE is the selected one */
extern char hintHeld;		/* 9052h: a mouse button is down on a hint */
extern char mousePresent;		/* 2CFDh */
extern char mouseSetsPlace;		/* 904Fh: the key that a pane gets came from the mouse */
#define K_RIGHT_CLICK	0x4001		/* made up, as K_CLICK: a button other than the left one was released */
#define K_DOUBLE_CLICK	0x4002

/* ---- menus. A menu is a table of items with a structure that points to it */
struct menu;
typedef struct menuItem {
	char *text;			/* 0 ends the table */
	char key;			/* the letter that chooses it */
	union {
		int (far *command)(window *w);
		struct menu *menu;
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

typedef struct menu {
	menuItem *items;
	int (far *prepare)(window *w);	/* or 0. It fits the items to the window, and gives the one to begin with, or -1 */
	unsigned selected : 7;		/* number of an item, or NO_LINE */
	unsigned isBar : 1;		/* the menu line, whose items are menus */
	unsigned level : 3;		/* ML_ */
	unsigned typed : 5;		/* local menus: a letter or digit that is typed chooses the item with this Ctrl key */
} menu;
#define NO_LINE		0x7F		/* the mouse is on none */
#define ML_LOCAL	0		/* inferred */
#define ML_BAR		1		/* inferred */
#define ML_PULLED	2		/* it hangs from the menu line */

/* MENUS.C (ovr076) */
typedef int (far *menuCommand)(window *w);
int far onlyClose(void);
hint * far menuCtrlHints(void);
int far pascal previousItem(menu *m);
int far itemHint(void);			/* the number of the text in the last line */
void far closeMenu(void);
void far openMenuBar(void);		/* these four take effect as soon as the debugger waits again */
hint * far ctrlHints(void);		/* the keys of the current pane's local menu */
void far openPopup(void);		/* the local menu */
int far pascal nextItem(menu *m);
void far pascal openNumbered(int n);	/* a menu of the menu line, from 0 */
menuCommand far pickItem(menu *m, rectangle *line);	/* shows it and gives the command that was chosen, or 0 */
int far pascal itemSpacing(menu *m, int width);
int far pascal runMenu(menu *m);	/* shows it and runs the command */
int far menuPressed(void);		/* openMenuBar() or openNumbered() was called */
int far pascal runCommand(menuCommand command);
int far menuIsWanted(void);		/* one of the three, or a key of the program window */
void far setItemHint(int n);
int far paneMenuAsked(void);		/* openPopup() was called */
extern menu *windowMenu;		/* 26C0h */
void far addWindows(menuItem *items);	/* ICONS.C */

/* MAINLOOP.C (ovr103) */
int far mainMenuNumber(void);		/* the selected item of the menu line */
int far pascal lookUpMenu(int letter);	/* the item of the menu line with that letter, or -1 */
void far pascal chooseMenu(int n);
void far mainLoop(void);
int far menuBefore(void);
int far nextMainMenu(void);
extern menu *mainMenu;			/* 26BEh */

/* ---- other packages, whose files are not finished */
int far pascal ovr164_0390(int key);	/* is it a key of the program (F2, Ctrl-F2, Alt-1 ...)? It waits for ovr164_00A5() then */
int far ovr164_0360(void);		/* 0: no such key waits; 2: one that a menu passes on, 1: another */
void far pascal ovr164_00A5(place *at);	/* does what the key is for. AT: where the cursor belongs, or 0 */
int far pascal ovr164_0303(int key);	/* moves the window with Shift and an arrow? 1 when KEY was one of its four */
void far ovr163_0517(void);		/* the first dialog: "Turbo Debugger", unless a box shows */
int far pascal ovr127_014E(int file, int size, void *to);	/* reads a part of the configuration file; 1 when it is whole */
int far pascal ovr127_01AF(int file, int part, int size, void *from);
void far ovr117_34A5(window *w, rectangle *vertical, rectangle *horizontal, void *context);	/* barAreas() for a dialog */
int far toggleHere(void);		/* COMMANDS.C (ovr105): a breakpoint at the line of the cursor */

#endif
