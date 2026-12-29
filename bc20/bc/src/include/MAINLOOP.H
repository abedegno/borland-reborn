/* MAINLOOP.H: which part of the IDE has the keyboard and the mouse (MAINLOOP.C), and the commands of the menus (COMMANDS.C) */
#ifndef MAINLOOP_H
#define MAINLOOP_H
#include "EDITOR.H"
#include "MENUS.H"

/* A part gives back what comes next: the number of another part, or an order, or DONE (IDEMAIN.H): the active window.
   windowKind.help has the part for each kind of window */
#define STAY		(-1)		/* a command: the menu stays. The main loop goes to the active window, too */
#define PART_EDITOR	1
#define PART_MENUS	3
#define PART_MESSAGES	4
#define PART_OUTPUT	5
#define PART_WATCHES	6
#define PART_WINDOW	7		/* the active one */
#define PART_HELP		8		/* the page that was there last; and with another one: */
#define PART_HELP_ON_HELP	10
#define PART_HELP_CONTENTS 11
#define PART_HELP_F1	12		/* about helpNumber */
#define PART_PREVIOUS_TOPIC 13
#define PART_HELP_INDEX	14
#define PART_TOPIC_SEARCH	15		/* the word at the cursor */
#define PART_REGISTERS	16
#define PART_INSPECTOR	17		/* shownInspector */
#define PART_PROJECT	18

/* Orders are the numbers of keys that no part uses itself; the table at DS:235E gives them, statusItem.key and
   rightButtonDoes have them, too. STATLINE.H has the names of those that stand in the last line of the screen,
   DEBUGGER.H and TRANSFER.H of others */
#define ORDER_QUIT		(-126)
#define ORDER_NEXT_WINDOW	(-125)
#define ORDER_ZOOM		(-117)
#define ORDER_USER_SCREEN	(-108)
#define ORDER_GO_TO_MOUSE	(-103)		/* right button */
#define ORDER_EVALUATE		(-102)
#define ORDER_EVALUATE_AT_MOUSE	(-101)		/* right button */
#define ORDER_TOGGLE_BREAKPOINT	(-100)
#define ORDER_BREAKPOINT_AT_MOUSE (-99)		/* right button */
#define ORDER_ADD_WATCH		(-98)
#define ORDER_ADD_WATCH_AT_MOUSE (-97)		/* right button */
#define ORDER_RESET		(-96)
#define ORDER_CALL_STACK	(-95)
#define ORDER_INSPECT		(-94)
#define ORDER_INSPECT_AT_MOUSE	(-93)		/* right button */
#define ORDER_WINDOW_1		(-91)		/* to ORDER_WINDOW_1 + 8: Alt-1 to Alt-9 */
#define ORDER_WINDOW_LIST	(-82)
/* -81 is PRESSED_OUTSIDE (KEYS.H) */
#define ORDER_NOTHING		(-80)
#define ORDER_DRAG_TOP_LEFT	(-79)		/* these five: the mouse is down on a part of the active window's frame */
#define ORDER_DRAG_TOP_RIGHT	(-78)
#define ORDER_DRAG_BOTTOM_LEFT	(-77)
#define ORDER_DRAG_CORNER	(-76)		/* at the bottom right */
#define ORDER_DRAG_TITLE	(-75)		/* the window moves */
#define ORDER_SIZE_MOVE		(-74)
#define ORDER_MENU		(-73)		/* and up: opens the item of this number in the menu bar: */
#define BAR_SYSTEM	0
#define BAR_FILE	1
#define BAR_EDIT	2
#define BAR_SEARCH	3
#define BAR_RUN		4
#define BAR_COMPILE	5
#define BAR_DEBUG	6
#define BAR_PROJECT	7
#define BAR_OPTIONS	8
#define BAR_WINDOW	10		/* 9 is the gap before it */
#define BAR_HELP	11
#define ORDER_CUT		(-61)
#define ORDER_PASTE		(-60)
#define ORDER_COPY		(-59)
#define ORDER_CLEAR		(-58)
#define ORDER_SHOW_CLIPBOARD	(-57)
/* -56 to -48: the hot keys of the transfer programs */
#define ORDER_EVALUATE_EMPTY	(-46)		/* as the three before, but there was no text under the mouse */
#define ORDER_ADD_WATCH_EMPTY	(-45)
#define ORDER_INSPECT_EMPTY	(-44)

/* ---- MAINLOOP.C (1268). match: in the order of the overlay's stub */
extern int doOrder(int order);				/* 024B: gives what comes next */
extern int isSpecialWindow(windowHandle window);	/* 1486: clipboard, notes, or the output of a transfer program */
extern int shiftActiveWindow(int top, int bottom, int left, int right);	/* 0E04: moves its edges, down or to the right. 1: draw its contents */
extern int moveWindow(int order);			/* 0E5A: follows the mouse, that is down on the frame: one of ORDER_DRAG_ */
extern void runMenusAndWindows(int part);		/* 17AB: does not return */

/* ---- COMMANDS.C (1270); MENUCMDS.H has the others */
extern int toErrorLine(int step);			/* 000A: the next message (1) or the one before (-1), and its place in the editor */
extern void fillTransfers(menu far *opening);		/* 007C */
extern int switchOptionCommand(void);			/* 00C6 */

#endif
