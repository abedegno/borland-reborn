/* target: ovr164 */
/* opts: -mm -O -d -Y -Z */
/* also at: 026A */
/* HOTKEYS.C: the keys that work in every window, such as F7 and Alt-1; and Shift with an arrow, which moves the cursor
   freely inside the window */
#include "B5.H"
#include "E1.H"
#include "A3.H"
#include "A4.H"
#include "C1.H"
#include "C3.H"
#include "C5.H"

#define K_F2		0x13C
#define K_F3		0x13D
#define K_F4		0x13E
#define K_F5		0x13F
#define K_F6		0x140
#define K_F7		0x141
#define K_F8		0x142
#define K_F9		0x143
#define K_SHIFT_F6	0x159
#define K_CTRL_F2	0x15F
#define K_CTRL_F4	0x161
#define K_CTRL_F5	0x162
#define K_CTRL_F7	0x164
#define K_CTRL_F8	0x165
#define K_CTRL_F9	0x166
#define K_ALT_F2	0x169
#define K_ALT_F3	0x16A
#define K_ALT_F4	0x16B
#define K_ALT_F5	0x16C
#define K_ALT_F6	0x16D
#define K_ALT_F7	0x16E
#define K_ALT_F8	0x16F
#define K_ALT_F9	0x170
#define K_ALT_1		0x178
#define K_ALT_9		0x180

/* commands of the menus */
int far setBreakpointAt(void);		/* "At..." of the Breakpoints menu */
int far toggleBreakpointAtCursor(void);		/* "Toggle" of the Breakpoints menu */
int far closeCurrentWindow(void);		/* closes the current window */
int far restoreClosedWindow(void);		/* opens the last closed window again */
int far askWatch(void);		/* asks for a watch and adds it */
int far askForModuleOrDll(void);		/* asks for a module and shows it; 0 when nothing was chosen (inferred) */
int far evaluateCommand(void);		/* "Evaluate/modify" */

static int runKeys[] = {		/* those that let the program run */
	K_F7, K_F8, K_F9, K_ALT_F7, K_ALT_F8, K_ALT_F9, K_CTRL_F2, K_CTRL_F9, 0
};

int hotKey;				/* waits for doHotKey(); 0: none */

static int near pascal isWindowKey(register int key)
{
	return key >= K_ALT_1 && key <= K_ALT_9;
}

/* before (PUT 1) and after the command of KEY. The commands that stay in the window, or change it, use the cursor of
   the pane, so it goes to AT, and what it is afterwards goes back there */
static void near pascal keepCursor(int key, register place *at, char put)
{
	register int needed;

	if (at) {
		needed = key >= K_ALT_1 && key <= K_ALT_9;
		if (!needed)
			switch (key) {
			case K_F3:
			case K_F5:
			case K_F6:
			case K_SHIFT_F6:
			case K_ALT_F3:
			case K_ALT_F6:
				needed = 1;
			}
		if (needed)
			if (put)
				placeCursor(at);
			else
				getPlace(at);
	}
}

void far pascal doHotKey(place *at)
{
	register int key = hotKey;
	int done = 1;
	register window *w;
	int shown;

	hotKey = 0;
	if (key != K_F3)
		keepCursor(key, at, 1);
	if (!menusOpen)
		tellPane(PS_LEAVE);
	if (isWindowKey(key)) {
		if ((w = numberedWindow(key - K_ALT_1)) != 0 && w != currentWindow)
			bringToFront(w);
	} else
		switch (key) {
		case K_F2:
		case K_CTRL_F8:
			toggleBreakpointAtCursor();
			break;
		case K_F3:
			done = askForModuleOrDll();
			break;
		case K_F4:
			runToCursor();
			break;
		case K_F5:
			fullOrNormal();
			break;
		case K_F6:
			bringSomeToFront();
			break;
		case K_F7:
			traceInto();
			break;
		case K_F8:
			stepOver();
			break;
		case K_F9:
		case K_CTRL_F9:
			runProgram();
			break;
		case K_ALT_F2:
			setBreakpointAt();
			break;
		case K_ALT_F3:
			closeCurrentWindow();
			break;
		case K_ALT_F4:
			stepBack();
			break;
		case K_ALT_F5:
			showUserScreen();
			break;
		case K_ALT_F6:
			restoreClosedWindow();
			break;
		case K_ALT_F7:
			traceIntoInts();
			break;
		case K_ALT_F8:
			runToReturn();
			break;
		case K_ALT_F9:
			runToText(askWhereTo());
			break;
		case K_CTRL_F2:
			startAgain();
			break;
		case K_CTRL_F4:
			evaluateCommand();
			break;
		case K_CTRL_F5:
			moveOrResize(1);
			break;
		case K_CTRL_F7:
			shown = cursorIsShown();
			askWatch();
			setCursorShown(shown);
			break;
		case K_SHIFT_F6:
			rotateWindows();
		}
	if (!menusOpen)
		tellPane(PS_ENTER);
	if (done)
		keepCursor(key, at, 0);
}

/* moves the cursor by ACROSS and DOWN until it is in another pane of the active window; not out of the window */
static void near pascal moveToPane(int across, int down)
{
	register window *w = activeWindow();
	register window *there;
	rectangle area;
	place at;
	int pane;

	getPlace(&at);
	windowsArea(&area);
	do {
		pane = w->pane;
		at.column += across;
		at.row += down;
		if (at.column < area.left || at.column > area.right || at.row < area.top || at.row > area.bottom)
			return;
		if ((there = windowAtPlace(&at)) != 0 && there != w && w != dialogWindow)
			return;
		paneAt(w, &at, 1);
	} while (w->pane == pane);
	changePane(w, w->pane);
}

/* 1 when KEY was one of those */
int far pascal moveFreely(int key)
{
	int arrow = key;	/* match: a copy, and no register; else the two registers are the other way round */

	switch (arrow) {
	case K_SHIFT_DOWN:
		moveToPane(0, 1);
		break;
	case K_SHIFT_LEFT:
		moveToPane(-1, 0);
		break;
	case K_SHIFT_RIGHT:
		moveToPane(1, 0);
		break;
	case K_SHIFT_UP:
		moveToPane(0, -1);
		break;
	default:
		return 0;
	}
	return 1;
}

/* 0: none waits; 2: one that lets the program run; 1: another */
int far kindOfHotKey(void)
{
	register int *p;

	if (hotKey) {
		for (p = runKeys; *p; )
			if (*p++ == hotKey)
				return 2;
		return 1;
	}
	return 0;
}

/* when KEY is a hot key it waits from now on. Gives back KEY, or 0 */
int far pascal takeHotKey(register int key)
{
	if (key >= K_F2 && key <= K_F9 || key >= K_ALT_F2 && key <= K_ALT_F9 || key == K_CTRL_F2 || key == K_CTRL_F4
	 || key == K_CTRL_F5 || key >= K_CTRL_F7 && key <= K_CTRL_F9 || isWindowKey(key) || key == K_SHIFT_F6)
		return hotKey = key;
	return 0;
}
