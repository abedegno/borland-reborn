/* target: ovr164 */
/* tdw: seg002_0A9A */
/* tdw bc30: seg003_09A2 */
/* td286: seg011 */
/* td286 bc30: seg011 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr171 */
/* also at: 026A */
/* HOTKEYS.C: the keys that work in every window, such as F7 and Alt-1; and Shift with an arrow, which moves the cursor
   freely inside the window */
#include "COMMANDS.H"
#include "RUN.H"
#include "LOADPROG.H"
#include "INSPECT.H"
#include "MODWIN.H"

#ifndef BC30
/* here a hot key is known by itself; in 3.0 its command has a number, and hotKeys[] says which key that has */
#define HK_ADD_WATCH		K_CTRL_F7
#define HK_BACK		K_ALT_F4
#define HK_BREAKPOINT		K_F2
#define HK_BREAKPOINT_AT	K_ALT_F2
#define HK_CLOSE		K_ALT_F3
#define HK_EVALUATE		K_CTRL_F4
#define HK_EXECUTE_TO		K_ALT_F9
#define HK_HERE		K_F4
#define HK_MODULE		K_F3
#define HK_MOVE_RESIZE		K_CTRL_F5
#define HK_NEXT_PANE		K_SHIFT_F6
#define HK_NEXT_WINDOW		K_F6
#define HK_RESET		K_CTRL_F2
#define HK_RUN		K_F9
#define HK_STEP		K_F8
#define HK_TRACE		K_F7
#define HK_TRACE_INSTRUCTION	K_ALT_F7
#define HK_UNDO_CLOSE		K_ALT_F6
#define HK_UNTIL_RETURN	K_ALT_F8
#define HK_USER_SCREEN		K_ALT_F5
#define HK_ZOOM		K_F5
#endif

#ifdef BC30
void far runReturn(void);		/* COMMANDS.C: "Until return" and "Back trace" of the Run menu */
void far stepBackOne(void);
#endif

static int runKeys[] = {		/* those that let the program run */
	HK_TRACE, HK_STEP, HK_RUN, HK_TRACE_INSTRUCTION, HK_UNTIL_RETURN, HK_EXECUTE_TO,
#ifdef BC30
	HK_HERE,
#else
	HK_RESET, K_CTRL_F9,
#endif
	0
};

#ifndef BC30
int hotKey;				/* waits for doHotKey(); 0: none */

static int near pascal isWindowKey(int key)
{
	return key >= K_ALT_1 && key <= K_ALT_9;
}
#endif

/* Some commands use the cursor of the pane: those of F3, F5, F6 and a few more, and the change to another window. Before
   them (PUT 1) the cursor goes to AT; after them (PUT 0) AT gets the place where it is then */
static void near pascal keepCursor(int key, place *at, char put)
{
	if (at) {
		int needed;

#ifdef BC30
		needed = key >= HK_WINDOW0 && key <= HK_WINDOW0 + 9;
#else
		needed = key >= K_ALT_1 && key <= K_ALT_9;
#endif
		if (!needed)
			switch (key) {
			case HK_MODULE:
			case HK_ZOOM:
			case HK_NEXT_WINDOW:
			case HK_NEXT_PANE:
			case HK_CLOSE:
			case HK_UNDO_CLOSE:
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
	if (key != HK_MODULE)
		keepCursor(key, at, 1);
	if (!menusOpen)
		tellPane(PS_LEAVE);
#ifndef BC30
	if (isWindowKey(key)) {
		w = numberedWindow(key - K_ALT_1);
		if (w && w != frontWindow)
			bringToFront(w);
	} else
#endif
		switch (key) {
#ifdef BC30
		case HK_WINDOW0:			/* 0 is no window's number */
		case HK_WINDOW0 + 1:
		case HK_WINDOW0 + 2:
		case HK_WINDOW0 + 3:
		case HK_WINDOW0 + 4:
		case HK_WINDOW0 + 5:
		case HK_WINDOW0 + 6:
		case HK_WINDOW0 + 7:
		case HK_WINDOW0 + 8:
		case HK_WINDOW0 + 9:
			w = numberedWindow(key - (HK_WINDOW0 + 1));
			if (w && w != frontWindow)
				bringToFront(w);
			break;
#endif
		case HK_BREAKPOINT:
#ifndef BC30
		case K_CTRL_F8:
#endif
			toggleBreakpointAtCursor();
			break;
		case HK_MODULE:
			done = askForModuleOrDll();
			break;
		case HK_HERE:
			runToCursor();
			break;
		case HK_ZOOM:
			fullOrNormal();
			break;
		case HK_NEXT_WINDOW:
			bringSomeToFront();
			break;
		case HK_TRACE:
			traceInto();
			break;
		case HK_STEP:
			stepOver();
			break;
		case HK_RUN:
#ifndef BC30
		case K_CTRL_F9:
#endif
			runProgram();
			break;
		case HK_BREAKPOINT_AT:
			setBreakpointAt();
			break;
		case HK_CLOSE:
			closeCurrentWindow();
			break;
		case HK_BACK:
#ifdef BC30
			stepBackOne();		/* this and "Until return" ask first whether it can be done */
#else
			stepBack();
#endif
			break;
		case HK_USER_SCREEN:
			showUserScreen();
			break;
		case HK_UNDO_CLOSE:
			restoreClosedWindow();
			break;
		case HK_TRACE_INSTRUCTION:
			traceIntoInts();
			break;
		case HK_UNTIL_RETURN:
#ifdef BC30
			runReturn();
#else
			runToReturn();
#endif
			break;
		case HK_EXECUTE_TO:
			runToText(askRunAddress());
			break;
		case HK_RESET:
			startAgain();
			break;
		case HK_EVALUATE:
			evaluateCommand();
			break;
		case HK_MOVE_RESIZE:
			moveOrResize(1);
			break;
		case HK_ADD_WATCH:
			shown = cursorIsShown();
			askWatch();
			setCursorShown(shown);
			break;
		case HK_NEXT_PANE:
			rotateWindows();
#ifdef BC30
			break;
		case HK_COPY:
			copyFromPane(frontWindow);
			break;
		case HK_PASTE:
			pasteIntoPane(frontWindow);
#endif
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

	getPlace(&at);
	windowsArea(&area);
	for (;;) {
		int pane = w->pane;

		at.column += across;
		at.row += down;
		if (at.column < area.left || at.column > area.right || at.row < area.top || at.row > area.bottom)
			return;
		there = windowAtPlace(&at);
		if (there && there != w && w != dialogWindow)
			return;
		paneAt(w, &at, 1);
		if (w->pane != pane) {
			changePane(w, w->pane);
			break;
		}
	}
}

/* 1 when KEY was one of those */
int far pascal moveFreely(int key)
{
	switch (key) {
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

#ifndef BC30
/* when KEY is a hot key it waits from now on. Gives back KEY, or 0 */
int far pascal takeHotKey(int key)
{
	if (key >= K_F2 && key <= K_F9 || key >= K_ALT_F2 && key <= K_ALT_F9 || key == K_CTRL_F2 || key == K_CTRL_F4
	 || key == K_CTRL_F5 || key >= K_CTRL_F7 && key <= K_CTRL_F9 || isWindowKey(key) || key == K_SHIFT_F6)
		return hotKey = key;
	return 0;
}
#endif
