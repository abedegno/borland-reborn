/* MOUSE.H: the mouse (MOUSE.C). The driver tells mouseHandler() what happens, which puts it into a queue of events. The rest of the
   debugger takes them from there, and most of it waits with waitPaneKey(), which turns what the mouse does into keys */
#ifndef MOUSE_H
#define MOUSE_H

#include "TDWNAMES.H"
#include "WINDOWS.H"

typedef struct {
	place at;
	unsigned char changed;		/* ME_ */
	char buttons;			/* MB_: those that are down */
	unsigned char since;		/* ticks since the last event, or 255 */
} mouseEvent;
/* TD286.EXE has the events in the block that it shares with its part in real mode, where the handler is (PROTECT.H) */
#ifdef TD286
#define EVENT_FAR	far
#else
#define EVENT_FAR
#endif
#define EVENTS		16		/* places in the queue */
#define ME_MOVED	1		/* these six are the mouse driver's */
#define ME_LEFT_DOWN	2
#define ME_LEFT_UP	4
#define ME_RIGHT_DOWN	8
#define ME_RIGHT_UP	0x10
#define ME_DOUBLE	0x80		/* soon after the button was released before */
#define ME_DOWN		(ME_LEFT_DOWN | ME_RIGHT_DOWN)
#define MB_LEFT		1
#define MB_RIGHT	2

/* ---- the driver and its state */
void far pascal readMouseState(void *to);
void far pascal writeMouseState(void *from);
#ifndef TDW
void far mouseHandler(void);
void far pascal readMouse(mouseEvent EVENT_FAR *to);
#endif
void far initMouse(void);
void far setPointer(int character);	/* 0: a cell in other colours, else that character */
void far showPointer(void);
void far hidePointer(void);
void far pascal moveMouse(place *to);
void far setMouseLimits(void);

/* ---- the events */
void far waitForRelease(void);
void far pascal putBackEvent(mouseEvent *e);
void far waitForKey(void);		/* or for a button */
mouseEvent * far nextMouseEvent(void);	/* 0 when there is none, or when it was for the hints */
mouseEvent * far lastMouseEvent(void);
void far dropMouseEvents(void);
int far pascal isRelease(mouseEvent *e);
int far pascal isPress(mouseEvent *e);
int far pascal isDoubleClick(mouseEvent *e);

/* ---- waiting for a key or the mouse in a window */
typedef void (far *idler)(window *w, void *context);
int far pascal waitPaneKey(window *w);	/* a key, or what the mouse does in W, as a K_: K_MOUSE with the place, K_CLICK ... */
int far pascal waitDialogKey(window *w, idler idle, void *context);	/* the same; IDLE is called while nothing happens */
void far mouseToCursor(void);		/* the pointer goes to where the cursor is */
void far clickPlace(place *p);		/* the pane of the current window that is at P gets K_MOUSE */
void far restoreStartMouse(void);	/* gives the driver back the state that it had when the debugger started */
int far pascal stillPressed(int action, int again);	/* waits a moment, longer unless AGAIN: is a button still down? ACTION is
							   what a pane's mark() got: 0 at once if that was a line to go to */
int far pascal keyAboveBelow(mouseEvent *e, window *w);	/* K_UP or K_DOWN when the left button is held just outside of the */
int far pascal keyLeftRight(mouseEvent *e, window *w);	/* pane, K_LEFT or K_RIGHT; else 0 */
void far pascal clickBreakpoint(window *w, char *line);	/* on the edge of a line of code: *LINE is the selected one */
extern char hintHeld;			/* a mouse button is down on a hint */
extern char mousePresent;		/* there is a driver that works */
#define mouseSetsPlace	placeCame	/* the name has to fit the order of the variables in TD.EXE and TD286.EXE */
extern char mouseSetsPlace;		/* the key that a pane gets came from the mouse */

/* ---- who has the mouse, the debugger or the program */
void far hideMouse(void);		/* the debugger stops using it, and its state is kept */
void far showMouse(void);		/* the debugger has it again */
void far programMouse(void);		/* back to the state in which the program had the mouse */
void far keepProgramMouse(void);	/* and that state is kept */

#endif
