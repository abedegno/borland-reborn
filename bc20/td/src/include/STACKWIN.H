/* STACKWIN.H: the Stack window (STACKWIN.C, ovr184 and ovr185) */
#ifndef STACKWIN_H
#define STACKWIN_H

#include "VALUETXT.H"

/* ---- STACKWIN.C (ovr184) */
int far pascal openStack(place *size);			/* 0076 */
int far pascal placeOfCall(window *w, address *to);	/* 0107: where the selected function runs; 0 when there is none */
int far showCodeOfCall(window *w);			/* 002F: "Inspect" of the local menu */
int far showLocalsOfCall(window *w);			/* 013E: "Locals" */
int far pascal callInStack(window *w, activation **to);	/* 0000: the selected one; 0 when there is none */
extern pairs *stackCalls;				/* 9EB4h: the active functions: names, and activations */

/* ---- STACKWIN.C (ovr185) */
void far disposeCallPane(window *w);			/* 006F */
void far dropHistory(void);				/* 011E: empties the list of active functions. Not of a history */
void far createCallList(void);				/* 010D */
void far refreshStackWindows(void);			/* 00EC: the program has stopped */
void far updateCalls(void);				/* 00CA: finds the active functions, if staleStack is set */
void far addStackPane(window *w);			/* 008D */
pairs * far callList(void);				/* 0101: stackCalls, up to date */
int far renewStack(window *w);				/* 00A5: a windowTest: the first Stack window is drawn again */
int far callStackKey(window *w, int key);		/* 0042 */
void far showActiveCalls(window *w, int what);		/* 0000: PS_ */
int far markCallLine(window *w, int what);		/* 0024: PM_ */

#endif
