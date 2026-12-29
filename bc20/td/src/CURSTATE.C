/* target: seg035 */
/* tprof: seg019 */
/* opts: -mm -O -d -Y -Z */
/* CURSTATE.C: where the cursor is and whether it shows, the state at the right of the menu line, and which of the two
   screens is on */
#include "MESSAGES.H"
#include "MOUSE.H"
#include "MENUS.H"
#include "HELP.H"
#include "TASKS.H"
#include "KEYLOG.H"
#include "RUN.H"
#include "LOADPROG.H"
#include "REMOTE.H"

char cursorShown = 1;
char programShown = 1;
char mouseIsNew = 0;			/* the mouse was reset for the debugger: there is no state of the program's */

char cursorVisible;		/* 9992h: not while the debugger is busy */
place cursorPlace;		/* 9994h */

#define MACRO_RECORDING	2
#ifndef PROFILER
extern struct {
	unsigned stepping : 1;		/* the program does one instruction */
} runFlags;				/* 9A0Fh */
#endif

/* the debugger waits for a key: the cursor may show, and the state says what kind of input is wanted */
void far showState(void)
{
	cursorVisible = 1;
	setCursorShown(cursorShown);
	setState(taskCount() > 0 ? STATE_READY_TASKS
		: macroState == MACRO_RECORDING ? STATE_RECORDING
		: dragging ? (dragging == DR_KEYS ? STATE_MOVE_RESIZE : STATE_MOVE)
		: dialogWindow && boxShows != BOX_PROMPT && !helpActive && !messageShown ? (boxShows && !waitsForAnswer ? STATE_ERROR : STATE_PROMPT)
		: messageShown ? STATE_STATUS
		: helpActive ? STATE_HELP
#ifndef PROFILER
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

/* what cursorShown was, for setCursorShown() */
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
	placeCursor(&cursorPlace);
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
		moveCursor(&cursorPlace);
}

void far pascal placeCursor(register place *p)
{
	if (cursorShown && cursorVisible)
		moveCursor(p);
	cursorPlace = *p;
}

void far pascal getPlace(register place *p)
{
	*p = cursorPlace;
}

#ifdef PROFILER
/* the next window, which begins at the cursor, is to begin one place further */
void far advanceCursorPlace(void)
{
	rectangle r;

	windowsArea(&r);
	if (cursorPlace.row < r.bottom)
		cursorPlace.row++;
	if (cursorPlace.column < r.right)
		cursorPlace.column++;
}
#endif

void far pascal cellToScreen(int cell, register place *at)
{
	rectangle r;

	FIRST(&r) = LAST(&r) = WHOLE(*at);
	toScreen(&cell, &r);
}

/* only the edges of AREA, with its corner AT: CELLS has the top, the bottom, the left edge and the right one. With SAVE
   the cells are read from the screen */
void far pascal borderToScreen(register int *cells, register rectangle *area, place *at, int save)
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

/* the program's screen on */
void far giveScreen(void)
{
	if (screenSwapping && !programShown && !linkOpen) {
		saveOwnScreen();
		showProgramScreen();
		if (!mouseIsNew)
			programMouse();
		programShown = 1;
	}
}

#ifdef PROFILER
void far giveScreenIfNeeded(void)
{
	if (screenSwapping)
		giveScreen();
}
#else
/* before the program goes on. With "smart" swapping a single instruction gets the screen only when it needs it */
void far giveScreenIfNeeded(void)
{
	if (!programShown)
		hideMouse();
	if (screenSwapping == SWAP_ALWAYS || !runFlags.stepping || writesToScreen())
		giveScreen();
}
#endif

void far takeScreenBack(void)
{
	if (programShown) {
		if (!startingUp)
			keepProgramMouse();
		showOwnScreen();
		programShown = 0;
		mouseIsNew = 0;
	}
	if (!startingUp)
		showMouse();
	else {
		initMouse();
		mouseIsNew = 1;
	}
}
