/* STACKWIN.H: the Stack window (STACKWIN.C) */
#ifndef STACKWIN_H
#define STACKWIN_H

#include "VALUETXT.H"

/* ---- STACKWIN.C */
int far pascal placeOfCall(window *w, address *to);	/* where the selected function runs; 0 when there is none */
int far pascal openStack(place *size);
int far pascal callInStack(window *w, activation **to);	/* the selected one; 0 when there is none */
int far showCodeOfCall(window *w);			/* "Inspect" of the local menu */
int far showLocalsOfCall(window *w);			/* "Locals" */
#ifdef TD286
#define stackCalls theCalls		/* match: the name that puts it in its place there */
#endif

/* ---- STACKWIN.C */
#ifdef BC30					/* match: the order of the entries */
pairs * far callList(void);				/* stackCalls, up to date */
void far updateCalls(void);				/* finds the active functions, if staleStack is set */
void far dropHistory(void);				/* empties the list of active functions. Not of a history */
void far createCallList(void);
void far refreshStackWindows(void);			/* the program has stopped */
void far showActiveCalls(window *w, int what);		/* PS_ */
int far markCallLine(window *w, int what);		/* PM_ */
int far callStackKey(window *w, int key);
int far copyCall(int n, listPane *l);			/* copies line N */
void far clipCalls(window *w, int what);		/* PC_ */
void far disposeCallPane(window *w);
void far addStackPane(window *w);
#else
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

#endif
