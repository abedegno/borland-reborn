/* target: seg019 */
/* tprof: seg031 */
/* tdw: seg025_0000 */
/* tdw bc30: seg032_0000 */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -Tm2 -B */
/* td286: seg090 */
/* td286 bc30: seg094 */
/* opts: -mm -O -d -Y -Z -Tm2 */
/* opts30: -mm -O -Z -d -B -Tm2 */
/* td286 opts: -Tm5 -TjNOSMART */
/* tprof bc30: seg036 */
/* tprofw bc30: seg028_0000 */
/* td bc30: seg019 */
/* MOUSE.C: the mouse's events, its state for the debugger and for the program, and waiting for a key or for something that
   the mouse does in a window */
#include <dos.h>
#include "COMMANDS.H"
#include "HELP.H"
#include "REMOTE.H"
#include "CONFIG.H"
#ifdef TD286
#include "PROTECT.H"
#include "TOOLS.H"
#endif
#ifdef TDW
#include "WINMOUSE.H"
#include "WINSELF.H"
#endif

/* columns at the left edge of a line of code in which a click sets a breakpoint */
#ifdef PROFILER
#define MARK_COLUMNS	3
#else
#define MARK_COLUMNS	2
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
#define CELL_SHIFT	3		/* the driver counts in points, 8 to a cell */

/* how setPointer() changes a cell: it is ANDed with the first and XORed with the second. All but the bits for
   brightness and blinking change, so the colours are the other way round */
#define KEEP_CHARACTER	0x77FF
#define OTHER_CHARACTER	0x7700
#define TURN_COLOURS	0x7700

#define DOUBLE_TIME	6		/* ticks: a second press that comes sooner makes a double click */
#define FIRST_DELAY	4		/* ticks before a button that is held counts again, and then each time */
#define NEXT_DELAY	1

/* the names of these have to fit the order of the variables in both programs, TD.EXE and TD286.EXE */
#define onLastLine	isHeld
#define oldest		firstOf
#define lastEvent	recentOne

#ifdef TDW
char pointerOff = 1;			/* the pointer shows only at 0: hidePointer() adds one */
#else
#ifdef TD286
#define DOS		0x21
#define mouseRegisters	callTo		/* the name has to fit the order of the variables */
realRegisters mouseRegisters;
#define SAVED_DS	14		/* the offsets of ds and es in it: the assembler of the compiler knows several members of these names */
#define SAVED_ES	16

/* the mouse driver is a real-mode program: its interrupt, with AX, BX, CX, DX, SI, DI, DS and ES from here and back */
static void near callMouse(void)
{
	asm	push	ds
	asm	push	ax
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	pop	mouseRegisters.ax
	asm	pop	word ptr mouseRegisters + SAVED_DS
	mouseRegisters.bx = _BX;
	mouseRegisters.cx = _CX;
	mouseRegisters.dx = _DX;
	mouseRegisters.si = _SI;
	mouseRegisters.di = _DI;
	asm	mov	word ptr mouseRegisters + SAVED_ES, es
	_BX = sizeof(mouseRegisters);
	_AX = REAL_INTERRUPT << 8 | MOUSE;
	_DX = (unsigned)&mouseRegisters;
	geninterrupt(DOS);
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	_AX = mouseRegisters.ax;
	_BX = mouseRegisters.bx;
	_CX = mouseRegisters.cx;
	_DX = mouseRegisters.dx;
	_SI = mouseRegisters.si;
	_DI = mouseRegisters.di;
	_ES = mouseRegisters.es;
	_DS = mouseRegisters.ds;
}
#define MOUSE_CALL	callMouse()
/* in the block that the handler in real mode fills */
#define putAt		real->putAt
#define eventsQueued	real->eventsQueued
#define events		real->events
#define newestEvent	real->newestEvent
#else
#define MOUSE_CALL	geninterrupt(MOUSE)
#endif

char handlerMissing = 1;
#endif
char mouseReady = 0;			/* initMouse() has been called */
char mouseAway = 0;			/* the program has the mouse, or the screen is changed */
void *debuggerOwnState;
#if defined(TDW) && defined(BC30)
static int screenXInPoints, screenYInPoints;	/* of Windows' screen, in points */
static int andMask, xorMask;	/* as KEEP_CHARACTER and TURN_COLOURS: how setPointer() has the cell changed */
static int belowPointer;		/* what the pointer covers: the cell as it was */
static place mouseAt;			/* its cell */
#endif
#ifdef TD286
mouseEvent far *lastEvent;		/* the last one that was taken from the queue */
#else
mouseEvent *newestEvent = 0;		/* while it waits in the queue */
static mouseEvent events[EVENTS];
mouseEvent *lastEvent = events;		/* the last one that was taken from the queue */
#endif
char mousePresent = 0;
char barUsed = 0;			/* a scroll bar was used: the pointer stays where the user has it */
int stateSize = 0;			/* of the driver's state; 0: it cannot save it */
char repeating = 0;			/* the button is held outside of the pane, and the pane has scrolled already */

#ifndef TD286
unsigned putAt;				/* where the next one goes */
unsigned eventsQueued;
#endif
unsigned oldest;			/* the one that is taken next */
static void *stateOfProgram;
static void *startState;
char hintHeld;				/* a mouse button is down on a hint */
static mouseEvent theEvent;			/* a copy of the last one that was taken */
char mouseSetsPlace;
static char onLastLine;			/* the button was pressed there and is still down */
#ifndef TD286
static unsigned char lastEventFlags;		/* ME_ */
static int lastEventTime;
#endif
#ifndef TD286
static mouseEvent events[EVENTS];
#endif
#if defined(TDW) && !defined(BC30)
static int screenXInPoints, screenYInPoints;	/* of Windows' screen, in points */
static place mouseAt;			/* its cell */
static int belowPointer;		/* what the pointer covers: the cell as it was */
static int andMask, xorMask;	/* as KEEP_CHARACTER and TURN_COLOURS: how setPointer() has the cell changed */
#endif

#ifdef TDW
/* Windows has no such state */
void far pascal readMouseState(void *to)
{
	if (mousePresent && stateSize)
		;
}

void far pascal writeMouseState(void *from)
{
	if (mousePresent && stateSize)
		;
}

/* the debugger draws its pointer itself, as a cell in other colours */
static void far erasePointer(void)
{
	rectangle r;

	FIRST(&r) = LAST(&r) = WHOLE(mouseAt);
	drawingPointer++;
	toScreen(&belowPointer, &r);
	drawingPointer--;
}

static void far drawPointer(void)
{
	rectangle r;
	int cell;

	FIRST(&r) = LAST(&r) = WHOLE(mouseAt);
	drawingPointer++;
	fromScreen(&belowPointer, &r);
	cell = belowPointer & andMask;
	cell ^= xorMask;
	toScreen(&cell, &r);
	drawingPointer--;
}

/* The hook in WINKEYS.C calls this: CHANGED is what has changed, WHERE the place in points of Windows' screen. A movement is only put
   into the queue when the newest event is no movement; else that one gets the new place. When the queue is full the event is lost,
   with a beep. Nothing is taken while the pointer is hidden */
void far windowsMouse(char changed, char buttons, POINT where)
{
	place at;
#ifdef BC30
	int now;
	unsigned since;
	mouseEvent *e;
#else
	unsigned since;
	mouseEvent *e;
	int now;
#endif

	if (!mousePresent || pointerOff || mouseHidden)
		return;
	at.row = (long)where.y * heightOf(&ownScreen) / screenYInPoints;
	at.column = (long)where.x * COLUMNS / screenXInPoints;
	if (changed == ME_MOVED) {
		erasePointer();
		mouseAt = at;
		drawPointer();
	}
#ifdef BC30
	since = (now = ticks()) - lastEventTime;
#else
	now = ticks();
	since = now - lastEventTime;
#endif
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
		e = newestEvent = &events[putAt++];
		lastEventFlags = e->changed = changed;
		e->buttons = buttons;
		eventsQueued++;
		putAt %= EVENTS;
	}
	e->at = at;
	e->since = since > 255 ? 255 : since;
	lastEventTime = now;
}

#ifdef BC30
/* What is left of the two functions that ask the driver to begin anew. No interrupt is called here, and nothing calls them */
static char far resetDriver(void)
{
	_AX = M_RESET;
	return _AX == 0xFFFF;
}

static char far softReset(void)
{
	_AX = M_SOFT_RESET;
	return _AX == 0xFFFF && _BX == 2;
}
#endif

void far initMouse(void)
{
	mousePresent = useMouse && startPointer(&screenXInPoints, &screenYInPoints);
	mouseAt.row = heightOf(&ownScreen) / 2;
	mouseAt.column = COLUMNS / 2;
}

void far setPointer(int character)
{
	if (mousePresent) {
		if (character) {
			andMask = OTHER_CHARACTER;
			xorMask = character | TURN_COLOURS;
		} else {
			andMask = KEEP_CHARACTER;
			xorMask = TURN_COLOURS;
		}
	}
}

void far showPointer(void)
{
	if (mousePresent && pointerOff > 0 && --pointerOff == 0)
		drawPointer();
}

void far hidePointer(void)
{
	if (mousePresent && pointerOff++ == 0)
		erasePointer();
}

/* not when a scroll bar was used: the pointer would jump away from it */
void far pascal moveMouse(place *to)
{
	if (mousePresent && !barUsed)
		movePointer((long)to->column * screenXInPoints / COLUMNS, (long)to->row * screenYInPoints / heightOf(&ownScreen));
}

#ifdef BC30
void far pascal whereIsMouse(place *at)
{
	*at = mouseAt;
}
#endif

void far setMouseLimits(void)
{
}
#else
void far pascal readMouseState(void *to)
{
	if (mousePresent && stateSize) {
#ifdef TD286
		readRealMouse(to, stateSize);
#else
		_BX = stateSize;
		_DX = (unsigned)to;
		_ES = _DS;
		_AX = M_SAVE;
		geninterrupt(MOUSE);
#endif
	}
}

void far pascal writeMouseState(void *from)
{
	if (mousePresent && stateSize) {
#ifdef TD286
		writeRealMouse(from, stateSize);
#else
		_BX = stateSize;
		_DX = (unsigned)from;
		_ES = _DS;
		_AX = M_RESTORE;
		geninterrupt(MOUSE);
#endif
	}
}

#ifndef TD286
/* The driver calls this: AX is what has changed, BX the buttons, CX and DX the place. A movement is only put into the queue when
   the newest event is no movement; else that one gets the new place. When the queue is full the event is lost, with a beep */
void far mouseHandler(void)
{
	place at;
#ifdef BC30
	int now;
	unsigned since;
	unsigned char changed;
	char buttons;
	mouseEvent *e;
#else
	unsigned since;
	unsigned char changed;
	char buttons;
	mouseEvent *e;
	int now;
#endif

	changed = _AL;
	buttons = _BL;
	at.row = _DX >> CELL_SHIFT;
	at.column = _CX >> CELL_SHIFT;
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
#ifdef BC30
	since = (now = ticks()) - lastEventTime;
#else
	now = ticks();
	since = now - lastEventTime;
#endif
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
		e = newestEvent = &events[putAt++];
		lastEventFlags = e->changed = changed;
		e->buttons = buttons;
		eventsQueued++;
		putAt %= EVENTS;
	}
	e->at = at;
	e->since = since > 255 ? 255 : since;
	lastEventTime = now;
}
#endif

/* the driver is to call mouseHandler() for all five kinds of events */
static void near installHandler(void)
{
	if (mousePresent && handlerMissing) {
#ifdef TD286
		hookRealMouse();
#else
		_BX = _CS;
		_ES = _BX;
		_DX = (unsigned)mouseHandler;
		_CX = ME_MOVED | ME_LEFT_DOWN | ME_LEFT_UP | ME_RIGHT_DOWN | ME_RIGHT_UP;
		_AX = M_SWAP_HANDLER;
		geninterrupt(MOUSE);
#endif
		handlerMissing = 0;
	}
}

/* where the mouse is and which buttons are down, without the queue */
void far pascal readMouse(mouseEvent EVENT_FAR *to)
{
	char buttons;
	place at;

	_BX = 0;
	_AX = M_READ;
	MOUSE_CALL;
	_AX = _BX;
	buttons = _AL & (MB_LEFT | MB_RIGHT);
	at.row = _DX >> CELL_SHIFT;
	at.column = _CX >> CELL_SHIFT;
	to->at = at;
	to->buttons = buttons;
}

#ifdef TD286
#define VECTOR_OFFSET	wordAt(0, MOUSE * 4)
#define VECTOR_SEGMENT	wordAt(0, MOUSE * 4 + 2)
#define firstByteAt(segment, offset) byteAt(segment, offset)
#else
#define VECTOR_OFFSET	(*(int far *)MK_FP(0, MOUSE * 4))
#define VECTOR_SEGMENT	(*(int far *)MK_FP(0, MOUSE * 4 + 2))
#define firstByteAt(segment, offset) (*(char far *)MK_FP(segment, offset))
#endif
#define IRET		0xCF
#define IN_BIOS		0xF000			/* a segment */

#ifdef BC30
/* the driver as after the start of the computer: 0 when there is none, or no mouse */
static char far resetDriver(void)
{
	_AX = M_RESET;
	MOUSE_CALL;
	return _AX == 0xFFFF;
}

/* the same without touching the mouse itself; 0 when the driver is too old for it */
static char far softReset(void)
{
	_AX = M_SOFT_RESET;
	MOUSE_CALL;
	return _AX == 0xFFFF && _BX == 2;
}
#endif

/* finds out whether there is a driver: its interrupt leads neither to nothing, nor to the BIOS, nor to an IRET */
void far initMouse(void)
{
	int segment;

	lastEvent = events;
	if (useMouse && !mouseReady && (segment = VECTOR_SEGMENT) != (int)IN_BIOS && segment != 0
	&& firstByteAt(segment, VECTOR_OFFSET) != (char)IRET) {
#ifdef TD286
		stateSize = realMouseStateSize();
		lastEvent = events;
#else
		_AX = M_STATE_SIZE;
		geninterrupt(MOUSE);
		stateSize = _BX;
#endif
		mousePresent = 1;
		hidePointer();
		mousePresent = 0;
		if (!mouseReady) {
			startState = newBlock(stateSize);
			stateOfProgram = newBlock(stateSize);
			debuggerOwnState = newBlock(stateSize);
			mouseReady = mousePresent = 1;
			readMouseState(startState);
			readMouseState(stateOfProgram);
			mouseReady = mousePresent = 0;
		}
#ifdef BC30
		if (resetDriver()) {
#else
		_AX = M_RESET;
		MOUSE_CALL;
		if (_AX) {
#endif
			mousePresent = 1;
			installHandler();
			setMouseLimits();
			readMouse(events);
			readMouseState(debuggerOwnState);
		}
		showPointer();
		mouseReady = 1;
	}
}

void far setPointer(int character)
{
	if (mousePresent) {
		if (character) {
			_CX = OTHER_CHARACTER;
			_DX = character | TURN_COLOURS;
		} else {
			_CX = KEEP_CHARACTER;
			_DX = TURN_COLOURS;
		}
		_BX = 0;
		_AX = M_POINTER;
		MOUSE_CALL;
	}
}

void far showPointer(void)
{
	if (mousePresent) {
		_AX = M_SHOW;
		MOUSE_CALL;
	}
}

void far hidePointer(void)
{
	if (mousePresent) {
		_AX = M_HIDE;
		MOUSE_CALL;
	}
}

/* not when a scroll bar was used: the pointer would jump away from it */
void far pascal moveMouse(place *to)
{
	if (mousePresent && !barUsed) {
		_CX = to->column << CELL_SHIFT;
		_DX = to->row << CELL_SHIFT;
		_AX = M_PLACE;
		MOUSE_CALL;
	}
}

#ifdef BC30
/* the cell that the pointer is on, asked of the driver. Nothing in the installers calls it */
void far pascal whereIsMouse(place *at)
{
	_AX = M_READ;
#if defined(BC30) && !defined(INSTALLER)
	geninterrupt(MOUSE);			/* the driver's answer to this one comes back without callMouse() */
#else
	MOUSE_CALL;
#endif
	at->row = _DX >> CELL_SHIFT;
	at->column = _CX >> CELL_SHIFT;
}
#endif

void far setMouseLimits(void)
{
	if (mousePresent) {
		_DX = (heightOf(&ownScreen) << CELL_SHIFT) - 1;
		_CX = 0;
		_AX = M_ROWS;
		MOUSE_CALL;
	}
}
#endif

/* until no button is down */
void far waitForRelease(void)
{
	mouseEvent *e;

#ifdef BC30
	for (;;)
		if ((e = nextMouseEvent()) != 0 && e->buttons == 0)
			break;
#else
	while ((e = nextMouseEvent()) == 0 || e->buttons)
		;
#endif
}

/* E goes to the end of the queue: it is taken again after those that wait */
void far pascal putBackEvent(mouseEvent *e)
{
	mouseEvent EVENT_FAR *to;

	disable();
	to = newestEvent = &events[putAt++];
	*to = *e;
	if (eventsQueued < EVENTS)
		eventsQueued++;
	putAt %= EVENTS;
	enable();
}

/* the next event, which is in EVENT, too; or 0 */
static mouseEvent EVENT_FAR * near takeEvent(void)
{
	mouseEvent EVENT_FAR *e;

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
			for (;;)
				if (takeEvent() && theEvent.buttons == 0)
					return;
		}
	}
	fetchKey();
}

/* Takes an event out of the queue. Those on the last line of the screen are dealt with here: a hint shows as pressed while the button
   is down, and when it is released there its key goes to waitingKey, which readKey() gives next */
mouseEvent * far nextMouseEvent(void)
{
	mouseEvent EVENT_FAR *e;

	showMouseAgain();
	if ((e = takeEvent()) != 0) {
		int isKey;
		int was;
		int onHints;

		isKey = 0;
		was = onLastLine;
		onHints = theEvent.at.row == ownScreen.bottom;
		if (isPress(&theEvent) && onHints && !dragging && !menusOpen && !dialogState)
			onLastLine = 1;
		if (isRelease(&theEvent)) {
			if (onHints && onLastLine) {
				int key;

				key = pressHint(theEvent.at.column, 0);
				if (key) {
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
#ifdef TD286
	if (lastEvent)
		theEvent = *lastEvent;
	return &theEvent;
#else
	return lastEvent;
#endif
}

void far dropMouseEvents(void)
{
	disable();
	putAt = oldest;
	eventsQueued = 0;
	newestEvent = 0;
	enable();
}

int far pascal isRelease(mouseEvent *e)
{
	char changed = e->changed;

	return (changed & ME_LEFT_UP) || (changed & ME_RIGHT_UP);
}

int far pascal isPress(mouseEvent *e)
{
	char changed = e->changed;

	return (changed & ME_LEFT_DOWN) || (changed & ME_RIGHT_DOWN);
}

int far pascal isDoubleClick(mouseEvent *e)
{
	char changed = e->changed;

	return (changed & ME_LEFT_DOWN) && (changed & ME_DOUBLE);
}

/* is E on the symbol that closes W? */
static int near pascal onCloseBox(mouseEvent *e, window *w)
{
	return (w->flags & WF_CLOSEBOX) && e->at.row == w->frame.top && between(e->at.column, w->frame.left + 2, w->frame.left + 4);
}

/* Waits until there is a key, or something that the mouse does in W, which becomes a key. A press on a scroll bar is dealt with
   by markLine(), one on the frame moves the window or changes its size, and one outside of W ends the wait with K_ESC when
   the button is released, after the event was put back for the window that is there. In a dialog, which has CONTEXT for
   paneAreas(), a button that is held outside of the pane scrolls it again and again */
static int near pascal waitWindowKey(window *w, idler idle, void *context)
{
	int key = 0;
	mouseEvent *e;

	while (!keyWaits()) {
		if (idle)
			(*idle)(w, context);
		if ((e = nextMouseEvent()) != 0) {
			unsigned char changed;

			changed = e->changed;
			repeating = 0;
			if ((changed & ME_MOVED) && e->buttons || (changed & ME_DOWN)) {
				rectangle vertical, horizontal;
				int barKey;

				barKey = 0;
				if (dialogState)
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
					place at;

					at = e->at;
					if ((changed & ME_DOUBLE) && (changed & ME_LEFT_DOWN) && isInside(&w->inside, &at)) {
						waitForRelease();
						e = lastMouseEvent();
						if (WHOLE(e->at) == WHOLE(at))
							key = K_DOUBLE_CLICK;
						break;
					}
					if (dialogState) {
						rectangle area;

						area = w->frame;
						FIRST(&area) += FRAME_EDGE;
						LAST(&area) -= FRAME_EDGE;
						if (isInside(&area, &at)) {
							key = (at.row - area.top) + (at.column - area.left << 8) | K_MOUSE;
							break;
						}
					} else if ((key = paneAt(w, &at, 1)) >= 0) {
#if defined(TDW) && !defined(BC30)
						key = key | K_MOUSE;	/* match: only 2.0's TDW needs this form */
#else
						key |= K_MOUSE;
#endif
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
#if defined(TDW) && !defined(BC30)
				/* match: the original jumps over a jump here, which only a switch leaves */
				switch (dialogState) {
				case 0:
				if (!helpActive && e->at.row != ownScreen.bottom) {
#else
				if (!dialogState && !helpActive && e->at.row != ownScreen.bottom) {
#endif
					putBackEvent(e);
					key = K_ESC;
#ifdef BC30
					break;
				} else
					continue;
				break;			/* match: never reached, but it is in the original */
#else
					goto decided;
				}
#ifdef TDW
				}
#endif
				continue;
#endif
			}
		}
		if (dialogState) {
			int isNew = 1;

			if (!e) {
				isNew = 0;
				e = lastMouseEvent();
			}
			if (e) {
				if ((key = keyAboveBelow(e, w)) == 0)
					key = keyLeftRight(e, w);
				if (isNew == 0 && key) {
					waitTicks(repeating ? NEXT_DELAY : FIRST_DELAY);
					repeating = 1;
#ifdef BC30
					markLine(w, PM_SHOW);
#endif
				}
			}
		}
	}
decided:
	if (key == 0 && keyWaits()) {
		repeating = 0;
		key = readKey();
	}
	return key;
}

int far pascal waitPaneKey(window *w)
{
	return waitWindowKey(w, 0L, 0);
}

int far pascal waitDialogKey(window *w, idler idle, void *context)
{
	return waitWindowKey(w, idle, context);
}

void far mouseToCursor(void)
{
	place p;

	getPlace(&p);
	moveMouse(&p);
}

void far clickPlace(place *p)
{
	int at;

	if ((at = paneAt(frontWindow, p, 1)) >= 0) {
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
		readMouseState(debuggerOwnState);
		mouseAway++;
	}
}

void far programMouse(void)
{
#ifdef TDW
	if (mouseReady) {
#else
	if (!linkOpen && mouseReady) {
#endif
		writeMouseState(stateOfProgram);
		showPointer();
	}
}

void far showMouse(void)
{
	if (mouseReady && mouseAway) {
#if defined(BC30) && !defined(TDW)
		if (!softReset())
			resetDriver();
#else
#ifndef TDW
		_AX = M_SOFT_RESET;
		MOUSE_CALL;
		if (_AX != 0xFFFF || _BX != 2) {
			_AX = M_RESET;
			MOUSE_CALL;
		}
#endif
#endif
		writeMouseState(debuggerOwnState);
		showPointer();
		mouseAway--;
	}
}

void far keepProgramMouse(void)
{
#ifdef TDW
	if (mouseReady) {
#else
	if (!linkOpen && mouseReady) {
#endif
		hidePointer();
		readMouseState(stateOfProgram);
	}
}

void far restoreStartMouse(void)
{
	if (mousePresent && mouseReady)
		writeMouseState(startState);
}

int far pascal stillPressed(int action, int again)
{
	mouseEvent *e;

	if (((unsigned)action & PM_VALUE) <= PM_LINE) {
		waitTicks(again ? NEXT_DELAY : FIRST_DELAY);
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

/* the event is put back, so that the key comes again while the button is held */
int far pascal keyAboveBelow(mouseEvent *e, window *w)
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

int far pascal keyLeftRight(mouseEvent *e, window *w)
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

/* the command works on the selected line, so *LINE is the line of the click while it runs */
void far pascal clickBreakpoint(window *w, char *line)
{
	place at;
#ifdef BC30
	mouseEvent *e;
	int found;
#else
	int found;
	mouseEvent *e;
#endif
	char old = *line;

	waitForRelease();
	at = (e = lastMouseEvent())->at;
	if ((found = paneAt(w, &at, 0)) >= 0 && found >> 8 < MARK_COLUMNS) {
		*line = found & 0xFF;
		toggleBreakpointAtCursor();
		*line = old;
	}
	putBackEvent(e);
}
