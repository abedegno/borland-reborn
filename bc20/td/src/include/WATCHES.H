/* WATCHES.H: the Watches window (WATCHES.C, ovr067 and ovr068) and the Variables window (VARWIN.C, ovr180 and ovr181) */
#ifndef WATCHES_H
#define WATCHES_H

#include "WINDOWS.H"

/* ---- WATCHES.C (ovr067 and ovr068). A watch is a text, a 0, and the language that it is in: LANGUAGE_. The last one
   in the list is an empty line, where a new one can be typed */
extern list *watches;					/* 7DDCh */
int far pascal openWatchesWindow(place *size);		/* 0000: SIZE 0: as large as fits */
void far emptyWatchList(void);				/* 04D0 */
void far createWatches(void);				/* 05C7: makes the list */
char * far pascal askExpressionAt(window *w, message far *title, list **history);	/* 02F9: proposes the name at the cursor of W */
char * far askForWatch(void);				/* 032A: a text that can be worked out, or 0 */
int far storeWatchLine(char *text);			/* 01C6: disposes of TEXT; 1 when it is there */
int far pascal valueOfSelectedWatch(window *w, address *at, int *type, char **text, unsigned *mask);	/* 054F: of the selected
							   watch: AT_, or AT_NOWHERE. TEXT may be 0: then no message */
extern unsigned char watchLines;			/* 2D2Ah: "Max tiled watch" of the configuration */

/* ---- VARWIN.C (ovr180 and ovr181). A line of the Variables window's second pane is a symbol of the module, or behind
   those a local variable */
int far pascal openVariableWindow(place *size);		/* 02B4: opens it */
int far pascal selectedVariable(window *w, address *at, int *type);	/* 0201: 0 when there is none */
int far pascal hasFunctionLine(window *w, address *at);		/* 027D */
int far pascal scopeOfVariablesWindow(window *w, address *to);		/* 01E2: of the function whose variables show */
void far pascal showLocalsAt(window *w, address *at, unsigned bp, char toLocals);	/* ovr181_0245: of the function at AT.
							   BP: its frame, or 0. TOLOCALS: the second pane becomes the current one */
void far refreshVariables(void);				/* 0305: the same for the place where the program stands */
#ifdef PROFILER
#define resizeWatches arrangeTwoProfile	/* its name there has to fit another order of the stubs */
#endif
void far pascal resizeWatches(rectangle *screen);	/* ovr176_01AE: tiled windows for another number of lines */

#endif
