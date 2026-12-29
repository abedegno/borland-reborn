/* target: ovr164 */
/* tdw: seg002_0A9A */
/* opts: -mm -O -d -Y -Z */
/* also at: 026A */
/* HOTKEYS.C: the keys that work in every window, such as F7 and Alt-1; and Shift with an arrow, which moves the cursor
   freely inside the window */
#include "COMMANDS.H"
#include "RUN.H"
#include "LOADPROG.H"
#include "INSPECT.H"
#include "MODWIN.H"

static int runKeys[] = {		/* those that let the program run */
	K_F7, K_F8, K_F9, K_ALT_F7, K_ALT_F8, K_ALT_F9, K_CTRL_F2, K_CTRL_F9, 0
};

int hotKey;				/* waits for doHotKey(); 0: none */

static int near pascal isWindowKey(int key)
{
	return key >= K_ALT_1 && key <= K_ALT_9;
}

/* Some commands use the cursor of the pane: those of F3, F5, F6 and a few more, and the change to another window. Before
   them (PUT 1) the cursor goes to AT; after them (PUT 0) AT gets the place where it is then */
static void near pascal keepCursor(int key, place *at, char put)
{
	int needed;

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
	register int key = hotKey;	/* match: register */
	int done = 1;
	window *w;
	int shown;

	hotKey = 0;
	if (key != K_F3)
		keepCursor(key, at, 1);
	if (!menusOpen)
		tellPane(PS_LEAVE);
	if (isWindowKey(key)) {
		if ((w = numberedWindow(key - K_ALT_1)) != 0 && w != frontWindow)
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
			runToText(askRunAddress());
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

/* moves the cursor by steps of ACROSS and DOWN until it is in another pane of the active window. At the edge of the screen or on
   another window that is no dialog it gives up */
static void near pascal moveToPane(int across, int down)
{
	register window *w = activeWindow();	/* match: register */
	register window *there;	/* match: register */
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
	int *p;

	if (hotKey) {
		for (p = runKeys; *p; )
			if (*p++ == hotKey)
				return 2;
		return 1;
	}
	return 0;
}

/* when KEY is a hot key it waits from now on. Gives back KEY, or 0 */
int far pascal takeHotKey(int key)
{
	if (key >= K_F2 && key <= K_F9 || key >= K_ALT_F2 && key <= K_ALT_F9 || key == K_CTRL_F2 || key == K_CTRL_F4
	 || key == K_CTRL_F5 || key >= K_CTRL_F7 && key <= K_CTRL_F9 || isWindowKey(key) || key == K_SHIFT_F6)
		return hotKey = key;
	return 0;
}
