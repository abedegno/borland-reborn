/* STACKWIN.H: the Stack window (STACKWIN.C) */
#ifndef STACKWIN_H
#define STACKWIN_H

#include "VALUETXT.H"

/* ---- STACKWIN.C */
int far pascal openStack(place *size);
int far pascal placeOfCall(window *w, address *to);	/* where the selected function runs; 0 when there is none */
int far showCodeOfCall(window *w);			/* "Inspect" of the local menu */
int far showLocalsOfCall(window *w);			/* "Locals" */
int far pascal callInStack(window *w, activation **to);	/* the selected one; 0 when there is none */
#ifdef TD286
#define stackCalls theCalls		/* match: the name that puts it in its place there */
#endif
extern pairs *stackCalls;				/* the active functions: names, and activations */

/* ---- STACKWIN.C */
void far disposeCallPane(window *w);
void far dropHistory(void);				/* empties the list of active functions. Not of a history */
void far createCallList(void);
void far refreshStackWindows(void);			/* the program has stopped */
void far updateCalls(void);				/* finds the active functions, if staleStack is set */
void far addStackPane(window *w);
pairs * far callList(void);				/* stackCalls, up to date */
int far callStackKey(window *w, int key);
void far showActiveCalls(window *w, int what);		/* PS_ */
int far markCallLine(window *w, int what);		/* PM_ */

#endif
