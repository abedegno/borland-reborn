/* WATCHES.H: the Watches window (WATCHES.C) and the Variables window (VARWIN.C) */
#ifndef WATCHES_H
#define WATCHES_H

#include "WINDOWS.H"

/* ---- WATCHES.C. A watch is a text, a 0, and the language that it is in: LANGUAGE_. The last one
   in the list is an empty line, where a new one can be typed */
int far storeWatchLine(char *text);			/* disposes of TEXT; 1 when it is there */
char * far askForWatch(void);				/* a text that can be worked out, or 0 */
void far emptyWatchList(void);
int far pascal openWatchesWindow(place *size);		/* SIZE 0: as large as fits */
void far createWatches(void);				/* makes the list */
int far pascal valueOfSelectedWatch(window *w, address *at, int *type, char **text, unsigned *mask);	/* of the selected
							   watch: AT_, or AT_NOWHERE. TEXT may be 0: then no message */
char * far pascal askExpressionAt(window *w, message TEXT_FAR *title, list **history);	/* proposes the name at the cursor of W */
extern unsigned char watchLines;			/* "Max tiled watch" of the configuration */

/* ---- VARWIN.C. A line of the Variables window's second pane is a symbol of the module, or behind
   those a local variable */
#ifdef BC30						/* match: the order of the entries */
int far pascal scopeOfVariablesWindow(window *w, address *to);
#endif
int far pascal openVariableWindow(place *size);		/* opens it */
int far pascal selectedVariable(window *w, address *at, int *type);	/* 0 when there is none */
int far pascal hasFunctionLine(window *w, address *at);
int far pascal scopeOfVariablesWindow(window *w, address *to);		/* of the function whose variables show */
void far pascal showLocalsAt(window *w, address *at, unsigned bp, char toLocals);	/* of the function at AT.
							   BP: its frame, or 0. TOLOCALS: the second pane becomes the current one */
void far refreshVariables(void);				/* the same for the place where the program stands */
#ifdef PROFILER
#define resizeWatches arrangeTwoProfile	/* its name there has to fit another order of the stubs */
#endif
void far pascal resizeWatches(rectangle *screen);	/* tiled windows for another number of lines */

#endif
