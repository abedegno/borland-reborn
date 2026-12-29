/* D2.H: package D2: the Watches window (WATCHES.C), the Variables window (VARWIN.C), the Inspector windows (INSPECT.C) and
   the dialog "Evaluate/modify" (EVALDLG.C). It reads the headers of the other packages itself */
#ifndef D2_H
#define D2_H

#include "B2.H"
#include "B3.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "E8.H"
#include "E3.H"
#include "E2.H"

#define K_INS		0x152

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

/* ---- INSPECT.C (ovr182 and ovr183) */
int far pascal assignSymbol(int number, int module);	/* 0C61 */
int far pascal inspectTheSymbol(int number, int module);	/* 0C97 */
int far pascal showInspectorWindow(address *at, int type, char *title, char where, char again, unsigned mask);	/* 034F: WHERE: AT_;
							   AGAIN: TITLE is an expression that is worked out each time */
int far pascal assignValueAt(address *at, int type, char *title, int inRegister, unsigned mask);	/* 02A6: asks for a new value */

int far pascal findSelectedPartValue(window *w, address *at, int *type, unsigned *mask);	/* 0000: AT_ (but 1 for AT_MEMORY, too), or 0 */
int far pascal scopeOfNames(address *to);		/* 01F3: where the current window stands; 0 when it has no place */
int far pascal inspectExpression(char *text);			/* 0BF3: opens a window for an expression, and disposes of TEXT */
char * far getInspectedVariable(void);			/* 0C47 */
void far removeInspectors(void);				/* 1096 */
int far refreshInspectorValue(window *w);			/* ovr183_0848: for forEach(), after the program has run */

/* ---- elsewhere */
#define POINTER(at)	(*(void far **)&(at))		/* an address that is one of the debugger's own */
int far pascal instructionAddress(window *w, address *to);	/* these four: the place that a window of theirs shows; 0 for none */
int far pascal codeAtCursor(window *w, address *to);
int far pascal placeOfCall(window *w, address *to);
int far pascal addressOfCurrentEntry(window *w, address *to);
int far pascal showCode(address *at, char inside);	/* shows the source of a function */
int far pascal openHierarchyWindow(place *size, int class);	/* opens the Hierarchy window */
extern char *logPlaceTexts[];				/* 5AA0h: "No", "Yes" */
void far pascal shrinkModuleLines(int lines);			/* the Module window becomes so many lines lower (inferred) */
int far pickModule(void);				/* lets the user pick a module; its number, or 0 */
char * far pascal wordAtCursor(window *w, int full);	/* the name at the cursor of a Module window, or 0 */
extern char blankText[];
extern char okText[], cancelText[];
extern char hasSymbolTable;				/* SYMLOAD.C */
extern char inspectText[], changeText[], watchText[];	/* 5737h: "Inspect", 5746h: "Change", 57B2h: "Watch" */
#endif
