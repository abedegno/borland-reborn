/* target: seg043 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 40 at 0000 */
/* opts101: -mm -p -Y -O -Z -d -y -TjNOSMART */
/* MOUSE.C: the mouse's driver: its state for the IDE and for the user's program, the pointer, and its place */
#include <dos.h>
#include "MOUSE.H"
#include "SCREEN.H"
#include "VIDEO.H"
#include "HANDLES.H"
#include "MAINLOOP.H"
#include "OPTIONS.H"
#include "STATLINE.H"
#ifdef BC30
#include <mem.h>
#endif

#define MOUSE		0x33		/* the driver's interrupt, and its functions */
#define M_RESET		0
#define M_SHOW		1
#define M_HIDE		2
#define M_READ		3
#define M_PLACE		4
#define M_COLUMNS	7		/* set the limits */
#define M_ROWS		8
#define M_POINTER	0xA
#define M_HANDLER	0xC
#define M_STATE_SIZE	0x15
#define M_SAVE_STATE		0x16
#define M_RESTORE	0x17

#define ALL_EVENTS	0x1F
#define CELL		8		/* the driver counts in points */
#define LAST_COLUMN	79
#define MIDDLE		4		/* of a cell */

/* the pointer: a cell's character and colours are ANDed with the first and XORed with the second */
#define KEEP_CHARACTER	0x77FF
#define TURN_COLOURS	0x7700

int rightButtonDoes = SK_HELP_RIGHT_BUTTON;	/* one of the orders in MAINLOOP.H */
int doubleClickTime = 7;
int buttonsSwapped = 0;
int mouseThere;
int allMoves;		/* mouseEvent() reports movements, too, while the left button is down */
unsigned usersMouse, mouseAtStart, ideMouse, savedMouse;

/* a function of the driver, with everything in registers */
void far mouseCall(void)
{
#ifdef BC30
	asm	push	di
	asm	push	si
	asm	cld
	geninterrupt(MOUSE);
	asm	pop	si
	asm	pop	di
#else
	asm	cld
	geninterrupt(MOUSE);
	_DI = _DI;		/* the driver may change DI: this makes the compiler save it */
#endif
}

static void near setHandler(void (far *handler)(void), int events)
{
	_BX = FP_SEG(handler);
	_ES = _BX;
	_DX = FP_OFF(handler);
	_CX = events;
	_AX = M_HANDLER;
	mouseCall();
}

/* the driver's state, and in front of it the place of the pointer */
static unsigned near stateSize(void)
{
	_AX = M_STATE_SIZE;
	mouseCall();
	return _BX + 2 * sizeof(int);
}

void far saveMouse(unsigned state)
{
	int far *p;
	int x, y;

	if (mouseThere) {
		_AX = M_READ;
		mouseCall();
		x = _CX;
		y = _DX;
		p = (int far *)handleAddress(state);
		p[0] = x;
		p[1] = y;
#ifdef BC30
		saveMouseState(0);
		p = (int far *)handleAddress(state);
		_fmemcpy(p + 2, mouseStateBuffer, stateSize() - 2 * sizeof(int));
#else
		_ES = FP_SEG(p);
		_DX = FP_OFF(p) + 2 * sizeof(int);
		_AX = M_SAVE_STATE;
		mouseCall();
#endif
	}
}

void far restoreMouse(unsigned state)
{
	int far *p;

	if (mouseThere) {
		if (state == mouseAtStart) hideMouse();
		p = (int far *)handleAddress(state);
#ifdef BC30
		_fmemcpy(mouseStateBuffer, p + 2, stateSize() - 2 * sizeof(int));
		restoreMouseState(0);
		p = (int far *)handleAddress(state);
#else
		_ES = FP_SEG(p);
		_DX = FP_OFF(p) + 2 * sizeof(int);
		_AX = M_RESTORE;
		mouseCall();
#endif
		_DX = p[1];
		_CX = p[0];
		_AX = M_PLACE;
		mouseCall();
	}
}

/* row and column, from 1 on, as in the queue of keys: the row in the high byte */
static int near cellAt(int x, int y)
{
	x /= CELL;
	y /= CELL;
	return ++y << 8 | ++x;
}

int far mousePlace(void)
{
	if (!mouseThere) return 0;
	_AX = M_READ;
	mouseCall();
	return cellAt(_CX, _DX);
}

void far setMousePlace(int column, int row)
{
	if (mouseThere) {
		row = --row * CELL;
		column = --column * CELL;
		_CX = column;
		_DX = row;
		_AX = M_PLACE;
		mouseCall();
	}
}

void far hideMouse(void)
{
	if (mouseThere) {
		_AX = M_HIDE;
		mouseCall();
	}
}

void far showMouse(void)
{
	if (mouseThere) {
		_AX = M_SHOW;
		mouseCall();
	}
}

/* puts mouseEvent() in, and tells it whether movements without a button are wanted */
void far watchMoves(int wanted)
{
	if (mouseThere) {
#ifndef BC30
		setHandler(mouseEvent, ALL_EVENTS);
#endif
		allMoves = wanted ? 1 : 0;
	}
}

/* a block for the state of the driver: its handle, or NO_HANDLE */
static unsigned near newState(void)
{
	register unsigned state = allocHandle(stateSize());

	if (state != NO_HANDLE) unlockHandle(state);
	return state;
}

/* returns 0 if there is no memory */
int far initMouse(void)
{
	if (!(mouseThere = originalScreen.mouse)) return 1;
	return (usersMouse = newState()) != NO_HANDLE && (ideMouse = newState()) != NO_HANDLE
			&& (savedMouse = newState()) != NO_HANDLE && (mouseAtStart = newState()) != NO_HANDLE;
}

/* the mouse as the IDE wants it */
void far startMouse(void)
{
	register int lastRow;

	if (mouseThere) {
		_AX = M_RESET;
		mouseCall();
		saveMouse(mouseAtStart);
		if (ideScreen.rows == VGA_ROWS) lastRow = (VGA_ROWS - 1) * CELL + MIDDLE;
		else if (ideScreen.rows == EGA_ROWS) lastRow = (EGA_ROWS - 1) * CELL + MIDDLE;
		else lastRow = (USUAL_ROWS - 1) * CELL + MIDDLE;
		_BX = 0;
		_CX = KEEP_CHARACTER;
		_DX = TURN_COLOURS;
		_AX = M_POINTER;
		mouseCall();
#ifdef BC30
		setHandler(mouseEvent, ALL_EVENTS);
#endif
		watchMoves(0);
		_BX = 0;
		_CX = 3;
		_DX = LAST_COLUMN * CELL;
		_AX = M_COLUMNS;
		mouseCall();
		_DX = lastRow;
		_BX = 0;
		_CX = MIDDLE;
		_AX = M_ROWS;
		mouseCall();
		_BX = 0;
		_CX = 0;
		_DX = 253 * CELL;
		_AX = M_PLACE;
		mouseCall();
		_BX = 0;
		_CX = 2;
		_DX = 0;
		_AX = M_PLACE;
		mouseCall();
		showMouse();
		saveMouse(savedMouse);
	}
}
