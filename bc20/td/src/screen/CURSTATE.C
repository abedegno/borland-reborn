/* target: seg035 */
/* tprof: seg019 */
/* td286: seg070 */
/* td286 bc30: seg074 */
/* tdw: seg021_0982 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg024 */
/* tdw bc30: seg025_0EA2 */
/* tprofw bc30: seg020_00DC */
/* td bc30: seg034 */
/* CURSTATE.C: where the cursor is and whether it shows, the state at the right of the menu line, and which of the two
   screens is on */
#if defined(BC30) && defined(TDW) && !defined(PROFILER)		/* match: before MESSAGES.H, for the order of the variables */
#include "PROGRAM.H"
#include "WINDOWS.H"
#endif
#include "MESSAGES.H"
#include "MOUSE.H"
#include "MENUS.H"
#include "HELP.H"
#include "TASKS.H"
#include "KEYLOG.H"
#include "RUN.H"
#include "LOADPROG.H"
#include "REMOTE.H"
#include "PROGRAM.H"
#if defined(BC30) && defined(TDW)
#include "WINSELF.H"
#endif

char cursorShown = 1;			/* the debugger wants it to show; it does when cursorVisible is set, too */
char programShown = 1;
char mouseIsNew = 0;			/* the mouse was reset for the debugger: there is no state of the program's */

static place cursorPosition;
static char cursorVisible;		/* not while the debugger is busy */

/* the debugger waits for a key: the cursor may show, and the state says what kind of input is wanted */
void far showState(void)
{
	cursorVisible = 1;
	setCursorShown(cursorShown);
	setState(taskCount() > 0 ? STATE_READY_TASKS
		: macroState == MACRO_RECORDS ? STATE_RECORDING
		: dragging ? (dragging == DR_KEYS ? STATE_MOVE_RESIZE : STATE_MOVE)
		: dialogWindow && boxShows != BOX_PROMPT && !helpActive && !messageShown ? (boxShows && !asksForKey ? STATE_ERROR : STATE_PROMPT)
		: messageShown ? STATE_STATUS
		: helpActive ? STATE_HELP
#if !defined(PROFILER) && !defined(INSTALLER)
		: playsBack() ? STATE_PLAYBACK
#endif
		: menusOpen ? STATE_MENU
		: STATE_READY);
}

void far cursorOff(void)
{
	cursorVisible = 0;
	setCursorShown(cursorShown);
}

/* gives back what cursorShown was, for setCursorShown() */
int far hideCursor(void)
{
	char was = cursorShown;

	parkCursor();
	cursorShown = 0;
	return was;
}

void far showCursor(void)
{
	cursorShown = 1;
	placeCursor(&cursorPosition);
}

int far cursorIsShown(void)
{
	return cursorShown;
}

void far pascal setCursorShown(int show)
{
	if ((cursorShown = show) == 0 || !cursorVisible)
		parkCursor();
	else
		moveCursor(&cursorPosition);
}

void far pascal placeCursor(place *p)
{
	if (cursorShown && cursorVisible)
		moveCursor(p);
	cursorPosition = *p;
}

void far pascal getPlace(place *p)
{
	*p = cursorPosition;
}

#ifdef PROFILER
/* the next window, which begins at the cursor, is to begin one place further */
void far advanceCursorPlace(void)
{
	rectangle r;

	windowsArea(&r);
	if (cursorPosition.row < r.bottom)
		cursorPosition.row++;
	if (cursorPosition.column < r.right)
		cursorPosition.column++;
}
#endif

void far pascal cellToScreen(int cell, place *at)
{
	rectangle r;

	FIRST(&r) = LAST(&r) = WHOLE(*at);
	toScreen(&cell, &r);
}

/* only the edges of AREA, with its corner AT: CELLS has the top, the bottom, the left edge and the right one. With SAVE
   the cells are read from the screen */
void far pascal borderToScreen(int *cells, rectangle *area, place *at, int save)
{
	void (far pascal *copy)(int far *cells, rectangle *r);
	rectangle r;

	copy = save ? fromScreen : toScreen;
	FIRST(&r) = LAST(&r) = WHOLE(*at);
	r.right += widthOf(area) - 1;
	copy(cells, &r);
	cells += widthOf(area);
	r.bottom = r.top += heightOf(area) - 1;
	copy(cells, &r);
	cells += widthOf(area);
	FIRST(&r) = LAST(&r) = WHOLE(*at);
	r.top++;
	r.bottom += heightOf(area) - 2;
	copy(cells, &r);
	cells += heightOf(area) - 2;
	r.left = r.right += widthOf(area) - 1;
	copy(cells, &r);
}

/* shows the program's screen, and gives the program the mouse as it had it */
void far giveScreen(void)
{
#ifdef TDW
	if (screenSwapping && !programShown && displayMode != DISPLAY_TWO) {
#else
	if (screenSwapping && !programShown && !linkOpen) {
#endif
		saveOwnScreen();
		showProgramScreen();
		if (!mouseIsNew)
			programMouse();
		programShown = 1;
	}
#if defined(BC30) && defined(TDW)
	else if (displayMode == DISPLAY_TWO)
		giveWindowsPointer();
#endif
}

#ifdef PROFILER
void far giveScreenIfNeeded(void)
{
	if (screenSwapping)
		giveScreen();
#ifdef TDW
	else if (displayMode == DISPLAY_TWO)
		giveWindowsPointer();
#endif
}
#else
/* before the program goes on. With "smart" swapping a single instruction gets the screen only when it needs it */
void far giveScreenIfNeeded(void)
{
#ifdef TDW
	if (!programShown || displayMode == DISPLAY_TWO)
		hideMouse();
#ifndef BC30
	if (displayMode == DISPLAY_TWO)
		return;
#endif
#else
	if (!programShown)
		hideMouse();
#endif
#if defined(BC30) && defined(TDW)
	if (displayMode != DISPLAY_TWO && (screenSwapping == SWAP_ALWAYS || !regsOfDebuggee.flags.trap || writesToScreen()))
		giveScreen();
	else if (displayMode == DISPLAY_TWO)
		giveWindowsPointer();
#else
	if (screenSwapping == SWAP_ALWAYS || !regsOfDebuggee.flags.trap || writesToScreen())
		giveScreen();
#endif
}
#endif

/* the program has stopped: shows the debugger's screen */
void far takeScreenBack(void)
{
	if (programShown) {
		if (!startingUp)
			keepProgramMouse();
		showOwnScreen();
#ifdef TDW
		if (displayMode != DISPLAY_TWO)
			restoreOwnMode();
#endif
		programShown = 0;
		mouseIsNew = 0;
	}
#if defined(BC30) && defined(TDW)
	else if (displayMode == DISPLAY_TWO)
		hideWindowsPointer();
#endif
	if (!startingUp)
		showMouse();
	else {
		initMouse();
		mouseIsNew = 1;
	}
}
