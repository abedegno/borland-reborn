/* MOUSE.H: the mouse (MOUSE.C, seg019) */
#ifndef MOUSE_H
#define MOUSE_H

#include "WINDOWS.H"

typedef struct {
	place at;
	unsigned char changed;		/* ME_ */
	char buttons;			/* MB_: those that are down */
	unsigned char since;		/* ticks since the last event, or 255 */
} mouseEvent;
#define ME_MOVED	1		/* these six are the mouse driver's */
#define ME_LEFT_DOWN	2
#define ME_LEFT_UP	4
#define ME_RIGHT_DOWN	8
#define ME_RIGHT_UP	0x10
#define ME_DOUBLE	0x80		/* soon after the button was released before */
#define ME_DOWN		(ME_LEFT_DOWN | ME_RIGHT_DOWN)
#define MB_LEFT		1
#define MB_RIGHT	2
void far pascal readMouseState(void *to);
void far pascal writeMouseState(void *from);
void far mouseHandler(void);
void far pascal readMouse(mouseEvent *to);
void far initMouse(void);
void far setPointer(int character);	/* 0: a cell in other colours, else that character */
void far showPointer(void);
void far hidePointer(void);
void far pascal moveMouse(place *to);
void far setMouseLimits(void);
void far waitForRelease(void);
void far pascal putBackEvent(mouseEvent *e);
void far waitForKey(void);		/* or for a button */
mouseEvent * far nextMouseEvent(void);	/* 0 when there is none, or when it was for the hints */
mouseEvent * far lastMouseEvent(void);
void far dropMouseEvents(void);
int far pascal isRelease(mouseEvent *e);
int far pascal isPress(mouseEvent *e);
int far pascal isDoubleClick(mouseEvent *e);
typedef void (far *idler)(window *w, void *context);
int far pascal waitPaneKey(window *w);	/* a key, or what the mouse does in W, as a K_: K_MOUSE with the place, K_CLICK ... */
int far pascal waitDialogKey(window *w, idler idle, void *context);
void far mouseToCursor(void);
void far clickPlace(place *p);		/* in the current window */
void far restoreStartMouse(void);		/* gives the driver back the state that it had when the debugger started */
int far pascal stillPressed(int action, int again);
int far pascal keyAboveBelow(mouseEvent *e, window *w);	/* K_UP or K_DOWN when the left button is held just outside of the */
int far pascal keyLeftRight(mouseEvent *e, window *w);	/* pane, K_LEFT or K_RIGHT; else 0 */
void far pascal clickBreakpoint(window *w, char *line);	/* on the edge of a line of code: *LINE is the selected one */
extern char hintHeld;		/* 9052h: a mouse button is down on a hint */
extern char mousePresent;		/* 2CFDh */
extern char mouseSetsPlace;		/* 904Fh: the key that a pane gets came from the mouse */
void far hideMouse(void);
void far showMouse(void);
void far programMouse(void);		/* seg019_09C9: back to the state in which the program had the mouse */
void far keepProgramMouse(void);	/* seg019_0A1F */

#endif
