/* target: seg019 */
/* tprof: seg031 */
/* opts: -mm -O -d -Y -Z -Tm2 */
/* MOUSE.C: the mouse's events, its state for the debugger and for the program, and waiting for a key or for something that
   the mouse does in a window */
#include <dos.h>
#include "COMMANDS.H"
#include "HELP.H"
#include "REMOTE.H"
#include "CONFIG.H"
#ifdef PROFILER
#define BORDER_PARTS	3
#else
#define BORDER_PARTS	2
#endif

#define MOUSE		0x33		/* the driver's interrupt, and its functions */
#define M_RESET		0
#define M_SHOW		1
#define M_HIDE		2
#define M_READ		3
#define M_PLACE		4
#define M_ROWS		8		/* set the limits of the rows */
#define M_POINTER	0xA
#define M_SWAP_HANDLER	0x14
#define M_STATE_SIZE	0x15
#define M_SAVE		0x16
#define M_RESTORE	0x17
#define M_SOFT_RESET	0x21
#define CELLSIZE	8		/* the driver counts in points */

#define EVENTS		16
#define DOUBLE_TIME	6		/* ticks */

char handlerMissing = 1;
char mouseReady = 0;			/* initMouse() has been called */
char mouseAway = 0;			/* the program has the mouse, or the screen is changed */
mouseEvent *newestEvent = 0;		/* while it waits in the queue */
extern mouseEvent events[EVENTS];
mouseEvent *lastEvent = events;		/* the last one that was taken from the queue */
char mousePresent = 0;
char barUsed = 0;			/* a scroll bar was used: the pointer stays where the user has it */
int stateSize = 0;			/* of the driver's state; 0: it cannot save it */
char repeating = 0;			/* the button is held outside of the pane, and the pane has scrolled already */

int lastEventTime;
unsigned char lastEventFlags;		/* ME_ */
char onLastLine;			/* the button was pressed there and is still down */
unsigned eventsQueued;
unsigned putAt;				/* where the next one goes */
void *ownState;
unsigned oldest;			/* the one that is taken next */
mouseEvent theEvent;			/* a copy of the last one that was taken */
char mouseSetsPlace;
void *startState;
char hintHeld;
void *stateOfProgram;
mouseEvent events[EVENTS];

void far pascal readMouseState(register void *to)
{
	if (mousePresent && stateSize) {
		_BX = stateSize;
		_DX = (unsigned)to;
		_ES = _DS;
		_AX = M_SAVE;
		geninterrupt(MOUSE);
	}
}

void far pascal writeMouseState(register void *from)
{
	if (mousePresent && stateSize) {
		_BX = stateSize;
		_DX = (unsigned)from;
		_ES = _DS;
		_AX = M_RESTORE;
		geninterrupt(MOUSE);
	}
}

/* The driver calls this: AX is what has changed, BX the buttons, CX and DX the place */
void far mouseHandler(void)
{
	place at;
	unsigned since;
	unsigned char changed;
	char buttons;
	register mouseEvent *e;
	register int now;

	changed = _AL;
	buttons = _BL;
	at.row = _DX >> 3;
	at.column = _CX >> 3;
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	now = ticks();
	since = now - lastEventTime;
	if (changed == ME_MOVED && newestEvent && (WHOLE(newestEvent->at) == WHOLE(at) || newestEvent->changed == ME_MOVED)) {
		if (newestEvent->changed == ME_MOVED)
			e = newestEvent;
		else
			return;
	} else {
		if (eventsQueued >= EVENTS) {
			shortBeep();
			return;
		}
		if ((lastEventFlags & ME_DOUBLE) && ((changed & ME_LEFT_UP) || (changed & ME_RIGHT_UP)) && !buttons)
			lastEventFlags &= ~ME_DOUBLE;
		else if (((lastEventFlags & ME_LEFT_UP) && (changed & ME_LEFT_DOWN) || (lastEventFlags & ME_RIGHT_UP) && (changed & ME_RIGHT_DOWN)) && since < DOUBLE_TIME)
			changed |= ME_DOUBLE;
		e = newestEvent = &events[putAt];
		putAt++;
		lastEventFlags = e->changed = changed;
		e->buttons = buttons;
		eventsQueued++;
		putAt %= EVENTS;
	}
	e->at = at;
	e->since = since > 255 ? 255 : since;
	lastEventTime = now;
}

static void near installHandler(void)
{
	if (mousePresent && handlerMissing) {
		_BX = _CS;
		_ES = _BX;
		_DX = (unsigned)mouseHandler;
		_CX = ME_MOVED | ME_LEFT_DOWN | ME_LEFT_UP | ME_RIGHT_DOWN | ME_RIGHT_UP;
		_AX = M_SWAP_HANDLER;
		geninterrupt(MOUSE);
		handlerMissing = 0;
	}
}

void far pascal readMouse(register mouseEvent *to)
{
	char buttons;
	place at;

	_BX = 0;
	_AX = M_READ;
	geninterrupt(MOUSE);
	buttons = (_AX = _BX) & (MB_LEFT | MB_RIGHT);	/* match: the detour over AX */
	at.row = _DX >> 3;
	at.column = _CX >> 3;
	to->at = at;
	to->buttons = buttons;
}

#define VECTOR_OFFSET	(*(int far *)MK_FP(0, MOUSE * 4))
#define VECTOR_SEGMENT	(*(int far *)MK_FP(0, MOUSE * 4 + 2))
#define IRET		0xCF

/* find out whether there is a driver: its interrupt leads neither to nothing, nor to the BIOS, nor to an IRET */
void far initMouse(void)
{
	register int segment;

	lastEvent = events;
	if (useMouse && !mouseReady && (segment = VECTOR_SEGMENT) != (int)0xF000 && segment != 0
	&& *(char far *)MK_FP(segment, VECTOR_OFFSET) != (char)IRET) {
		_AX = M_STATE_SIZE;
		geninterrupt(MOUSE);
		stateSize = _BX;
		mousePresent = 1;
		hidePointer();
		mousePresent = 0;
		if (!mouseReady) {
			startState = newBlock(stateSize);
			stateOfProgram = newBlock(stateSize);
			ownState = newBlock(stateSize);
			mouseReady = mousePresent = 1;
			readMouseState(startState);
			readMouseState(stateOfProgram);
			mouseReady = mousePresent = 0;
		}
		_AX = M_RESET;
		geninterrupt(MOUSE);
		if (_AX) {
			mousePresent = 1;
			installHandler();
			setMouseLimits();
			readMouse(events);
			readMouseState(ownState);
		}
		showPointer();
		mouseReady = 1;
	}
}

void far setPointer(register int character)
{
	if (mousePresent) {
		if (character) {
			_CX = 0x7700;
			_DX = character | 0x7700;
		} else {
			_CX = 0x77FF;
			_DX = 0x7700;
		}
		_BX = 0;
		_AX = M_POINTER;
		geninterrupt(MOUSE);
	}
}

void far showPointer(void)
{
	if (mousePresent) {
		_AX = M_SHOW;
		geninterrupt(MOUSE);
	}
}

void far hidePointer(void)
{
	if (mousePresent) {
		_AX = M_HIDE;
		geninterrupt(MOUSE);
	}
}

void far pascal moveMouse(register place *to)
{
	if (mousePresent && !barUsed) {
		_CX = to->column << 3;
		_DX = to->row << 3;
		_AX = M_PLACE;
		geninterrupt(MOUSE);
	}
}

void far setMouseLimits(void)
{
	if (mousePresent) {
		_DX = (heightOf(&ownScreen) << 3) - 1;
		_CX = 0;
		_AX = M_ROWS;
		geninterrupt(MOUSE);
	}
}

void far waitForRelease(void)
{
	register mouseEvent *e;

	while ((e = nextMouseEvent()) == 0 || e->buttons)
		;
}

void far pascal putBackEvent(register mouseEvent *e)
{
	register mouseEvent *to;

	disable();
	to = newestEvent = &events[putAt];
	putAt++;
	*to = *e;
	if (eventsQueued < EVENTS)
		eventsQueued++;
	putAt %= EVENTS;
	enable();
}

/* the next event, which is in EVENT, too; or 0 */
static mouseEvent * near takeEvent(void)
{
	register mouseEvent *e;

	if (eventsQueued > 0) {
		if (--eventsQueued == 0)
			newestEvent = 0;
		e = &events[oldest];
		oldest++;
		oldest %= EVENTS;
		theEvent = *e;
		return e;
	}
	return 0;
}

void far waitForKey(void)
{
	while (biosKey(KEY_WAITS) == 0) {
		if (takeEvent() && isPress(&theEvent)) {
			while (!takeEvent() || theEvent.buttons)
				;
			return;
		}
	}
	fetchKey();
}

/* A click on the last line of the screen gives its key to waitingKey */
mouseEvent * far nextMouseEvent(void)
{
	mouseEvent *e;
	int isKey;
	int was;
	register int onHints;
	register int key;

	showMouseAgain();
	if ((e = takeEvent()) != 0) {
		isKey = 0;
		was = onLastLine;
		onHints = theEvent.at.row == ownScreen.bottom;
		if (isPress(&theEvent) && onHints && !dragging && !menusOpen && !dialogDepth)
			onLastLine = 1;
		if (isRelease(&theEvent)) {
			if (onHints && onLastLine) {
				if ((key = pressHint(theEvent.at.column, 0)) != 0) {
					waitingKey = key;
					isKey = 1;
				}
			}
			onLastLine = 0;
		}
		if (theEvent.buttons && onHints && onLastLine) {
			pressHint(theEvent.at.column, 1);
			hintHeld = 1;
		} else if (hintHeld == 1) {
			hintHeld = 0;
			pressHint(-1, 1);
		}
		lastEvent = e;
		return isKey || was ? 0 : &theEvent;
	}
	return 0;
}

mouseEvent * far lastMouseEvent(void)
{
	return lastEvent;
}

void far dropMouseEvents(void)
{
	disable();
	putAt = oldest;
	eventsQueued = 0;
	newestEvent = 0;
	enable();
}

int far pascal isRelease(register mouseEvent *e)
{
	register char changed = e->changed;

	return (changed & ME_LEFT_UP) || (changed & ME_RIGHT_UP);
}

int far pascal isPress(register mouseEvent *e)
{
	register char changed = e->changed;

	return (changed & ME_LEFT_DOWN) || (changed & ME_RIGHT_DOWN);
}

int far pascal isDoubleClick(register mouseEvent *e)
{
	register char changed = e->changed;

	return (changed & ME_LEFT_DOWN) && (changed & ME_DOUBLE);
}

static int near pascal onCloseBox(register mouseEvent *e, register window *w)
{
	return (w->flags & WF_CLOSEBOX) && e->at.row == w->frame.top && between(e->at.column, w->frame.left + 2, w->frame.left + 4);
}

/* see waitPaneKey(). IDLE is called again and again while nothing happens */
static int near pascal waitWindowKey(register window *w, idler idle, void *context)
{
	int key = 0;
	register mouseEvent *e;

	while (!keyWaits()) {
		if (idle)
			(*idle)(w, context);
		if ((e = nextMouseEvent()) != 0) {
			unsigned char changed;
			rectangle vertical, horizontal;
			int barKey;
			place at;
			rectangle area;

			changed = e->changed;
			repeating = 0;
			if ((changed & ME_MOVED) && e->buttons || (changed & ME_DOWN)) {
				barKey = 0;
				if (dialogDepth)
					paneAreas(w, &vertical, &horizontal, context);
				else
					barAreas(w, &vertical, &horizontal);
				if (changed & ME_DOWN) {
					if (isInside(&vertical, &e->at)) {
						barUsed++;
						barKey = markLine(w, changed & ME_LEFT_DOWN ? BA_PRESSED : BA_HELD);
					}
					if (barKey == 0 && isInside(&horizontal, &e->at)) {
						barUsed++;
						barKey = markLine(w, changed & ME_LEFT_DOWN ? BA_PRESSED_HORIZONTAL : BA_HELD_HORIZONTAL);
					} else if ((changed & ME_LEFT_DOWN) && isInside(&w->frame, &e->at) && !isWithin(w, &e->at) && !onCloseBox(e, w) && !dragging)
						moveOrResize(1);
					if (barKey && lastEvent->buttons)
						waitForRelease();
				}
				if (isWithin(w, &e->at) && !barKey) {
					at = e->at;
					if ((changed & ME_DOUBLE) && (changed & ME_LEFT_DOWN) && isInside(&w->inside, &at)) {
						waitForRelease();
						e = lastMouseEvent();
						if (WHOLE(e->at) == WHOLE(at))
							key = K_DOUBLE_CLICK;
						break;
					}
					if (dialogDepth) {
						area = w->frame;
						FIRST(&area) += 0x101;
						LAST(&area) -= 0x101;
						if (isInside(&area, &at)) {
							key = (at.row - area.top) + (at.column - area.left << 8) | K_MOUSE;
							break;
						}
					} else if ((key = paneAt(w, &at, 1)) >= 0) {
						key |= K_MOUSE;
						break;
					}
				}
			}
			if (isRelease(e)) {
				if (isWithin(dialogWindow, &e->at)) {
					key = changed & ME_LEFT_UP ? K_CLICK : K_RIGHT_CLICK;
					break;
				}
				if (onCloseBox(e, w)) {
					key = K_ESC;
					break;
				}
				if (!dialogDepth && !helpShows && e->at.row != ownScreen.bottom) {
					putBackEvent(e);
					key = K_ESC;
					break;
				}
				continue;
			}
		}
		if (dialogDepth) {
			int isNew = 1;

			if (!e) {
				isNew = 0;
				e = lastMouseEvent();
			}
			if (e) {
				if ((key = keyAboveBelow(e, w)) == 0)
					key = keyLeftRight(e, w);
				if (isNew == 0 && key) {
					waitTicks(repeating ? 1 : 4);
					repeating = 1;
				}
			}
		}
	}
	if (key == 0 && keyWaits()) {
		repeating = 0;
		key = readKey();
	}
	return key;
}

int far pascal waitPaneKey(register window *w)
{
	return waitWindowKey(w, 0L, 0);
}

int far pascal waitDialogKey(register window *w, idler idle, register void *context)
{
	return waitWindowKey(w, idle, context);
}

void far mouseToCursor(void)
{
	place p;

	getPlace(&p);
	moveMouse(&p);
}

void far clickPlace(register place *p)
{
	int at;

	if ((at = paneAt(currentWindow, p, 1)) >= 0) {
		mouseSetsPlace = 1;
		if (keyToWindow(at + K_MOUSE))
			placeCursor(p);
		mouseSetsPlace = 0;
	}
}

void far hideMouse(void)
{
	if (mouseReady && !mouseAway) {
		hidePointer();
		readMouseState(ownState);
		mouseAway++;
	}
}

void far programMouse(void)
{
	if (!linkOpen && mouseReady) {
		writeMouseState(stateOfProgram);
		showPointer();
	}
}

void far showMouse(void)
{
	if (mouseReady && mouseAway) {
		_AX = M_SOFT_RESET;
		geninterrupt(MOUSE);
		if (_AX != 0xFFFF || _BX != 2) {
			_AX = M_RESET;
			geninterrupt(MOUSE);
		}
		writeMouseState(ownState);
		showPointer();
		mouseAway--;
	}
}

void far keepProgramMouse(void)
{
	if (!linkOpen && mouseReady) {
		hidePointer();
		readMouseState(stateOfProgram);
	}
}

void far restoreStartMouse(void)
{
	if (mousePresent && mouseReady)
		writeMouseState(startState);
}

int far pascal stillPressed(int action, register int again)
{
	register mouseEvent *e;

	if (((unsigned)action & 0x3FFF) <= 4) {
		waitTicks(again ? 1 : 4);
		if ((e = nextMouseEvent()) != 0 && !(e->buttons & (MB_LEFT | MB_RIGHT))) {
			putBackEvent(e);
			return 0;
		}
		if (!e)
			e = lastMouseEvent();
		if (e && (e->buttons & (MB_LEFT | MB_RIGHT)))
			return 1;
	}
	return 0;
}

int far pascal keyAboveBelow(register mouseEvent *e, register window *w)
{
	int key = 0;

	if (e->changed == ME_MOVED && (e->buttons & MB_LEFT) && between(e->at.column, w->inside.left, w->inside.right)) {
		if (e->at.row == w->inside.top - 1) {
			if (!onCloseBox(e, w))
				key = K_UP;
		} else if (e->at.row == w->inside.bottom + 1)
			key = K_DOWN;
		if (key) {
			if ((e = nextMouseEvent()) != 0)
				putBackEvent(e);
			else
				putBackEvent(lastMouseEvent());
		}
	}
	return key;
}

int far pascal keyLeftRight(register mouseEvent *e, register window *w)
{
	int key = 0;

	if (e->changed == ME_MOVED && (e->buttons & MB_LEFT) && between(e->at.row, w->inside.top, w->inside.bottom)) {
		if (e->at.column == w->inside.left - 1)
			key = K_LEFT;
		else if (e->at.column == w->inside.right + 1)
			key = K_RIGHT;
		if (key) {
			if ((e = nextMouseEvent()) != 0)
				putBackEvent(e);
			else
				putBackEvent(lastMouseEvent());
		}
	}
	return key;
}

void far pascal clickBreakpoint(window *w, register char *line)
{
	place at;
	int found;
	char old = *line;
	register mouseEvent *e;

	waitForRelease();
	at = (e = lastMouseEvent())->at;
	if ((found = paneAt(w, &at, 0)) >= 0 && found >> 8 < BORDER_PARTS) {
		*line = found & 0xFF;
		toggleBreakpointAtCursor();
		*line = old;
	}
	putBackEvent(e);
}
