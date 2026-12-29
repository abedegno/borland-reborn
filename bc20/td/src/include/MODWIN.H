/* MODWIN.H: the Module window (MODWIN.C, ovr175 to ovr177) */
#ifndef MODWIN_H
#define MODWIN_H

#include "FILEVIEW.H"
#include "DIALOG.H"

/* ---- MODWIN.C (ovr175): the window and the commands of its local menu. A module is given by its number, a place in it by a
   sourcePlace. A SIZE of 0 is the usual one */
int far pascal viewModuleNumber(int module);		/* 0455: in the Module window that is there, or a new one; 0 when it cannot */
int far pascal anotherModule(int module);		/* 0468: in another Module window */
int far pascal buildModuleWindow(int tile, sourcePlace *at, place *size);	/* 02CC: opens a Module window. TILE -1: it shares the
							   screen with the Watches window. 0 when the source is not found */
void far pascal leaveModuleWindow(window *w);		/* 047C: its cursor goes away, before the program runs */
char * far pascal symbolNameInModule(window *w);	/* 0617: wordAtCursor() for a Module window only */
fileView * far viewOfModuleWindow(window *w);		/* 065C */
int far pascal showSourceAt(sourcePlace *at, place *size);	/* 03B6: in the Module window that is there, or a new one */
#ifdef PROFILER
int far pascal chooseFileIn(int module);
#else
int far chooseFileIn(int module);			/* 04F4: the user picks a file of the module: from 0 on, or -1 */
#endif
void far modulesLoaded(char failed);			/* 0C86: there is a new symbol table, or none: the Module windows follow */
int far showOther(void);				/* 004D: "Module..." of the local menu */
char * far pascal wordAtCursor(window *w, int full);	/* 0555: of a Module or File window, a new block; 0 in other windows. FULL: an
							   overloaded function with its arguments (inferred) */
void far pascal shownPlace(window *w, sourcePlace *to);	/* 0494 */
int far pascal sourceLanguage(window *w);		/* 0645: LANGUAGE_ */
char * far dllListLine(int n);				/* 0AF2: for the list of DLLs, in scratch */
void far openItsAgain(window *w);			/* 066B: its file, after DOS has closed it */
void far forgetCursorPlace(void);			/* 063A: wordAtCursor() has been used */
int far updateModule(window *w, char *close);		/* 0C03: a windowTest that every window fails */
int far askForModuleOrDll(void);			/* 0B4C: "Module..." of the View menu */
void far viewPicked(int n);				/* 04BD: the N-th module in the order of their names */
int far editModuleFile(window *w);			/* 010B */
int far watchWord(window *w);				/* 0000 */
int far pascal checkFileFound(sourcePlace *place, char tell);	/* 027F: 1 when there is the source; TELL: a message if not */
int far moduleDialogHandler(dialog *d, int item, int event, void *context, int key);	/* 069B */
int far showAnyRoutine(window *w);			/* 01E9: "Goto" */
int far searchSource(window *w);			/* 01AD */
int far previousTo(window *w);				/* 005D */
int far jumpAnyLine(window *w);				/* 0147 */
int far searchNext(window *w);				/* 01CD */
int far showSourceOrigin(window *w);			/* 00A4 */
int far inspectExpressionInSource(window *w);		/* 00D4 */

/* ---- MODWIN.C (ovr176) */
int far askModule(void);				/* 010B: the user picks a module, and it shows. Always 0 */
int far pickModule(void);				/* 0118: the same, but only gives its number in the list; 0 for none */
void far pascal shrinkModuleLines(int lines);		/* 0124: the tiled Module window becomes so many lines lower */
int far switchSourceInWindow(window *w);		/* 0000: "File" of the local menu */

/* ---- MODWIN.C (ovr177): the window's pane, and finding the window */
int far chooseLineColour(window *w, int line);		/* 02AC: the pane's viewColourer */
void far freeModule(window *w);				/* 00BF: the window is closed */
void far arrangeSource(window *w);			/* 0092 */
int far isModule(window *w, int module);		/* 04C0: a windowTest: W shows that module */
void far pascal dropTextLines(window *w);		/* 006A: its lines are read again, as when tabs have another width */
void far pascal loadSource(window *w, sourcePlace *place, int toFront);	/* 0173: another file, or the same one again */
#ifdef PROFILER
#define findPlaceInModule bringSourceLine	/* its name there has to fit another order of the stubs */
#endif
int far pascal findPlaceInModule(sourcePlace *place, char toFront);	/* 04E4: 0 when there is no Module window for it */
int far pascal showCode(address *at, char inside);	/* 05EA: the source of the code at AT, or a CPU window. INSIDE: also when AT is
							   inside a line; 0 when nothing can be shown */
int far pascal codeAtCursor(window *w, address *to);	/* 0497: positionOfLine() of the cursor's line */
void far pascal updateArrowsIn(sourcePlace *place);	/* 05D0: the program has come to PLACE: draws the windows again that have the
							   arrow or get it */
void far pascal showModule(window *w);			/* 0481: draws it */
int far moduleWindowKey(window *w, int key);		/* 0000 */
void far showModulePane(window *w, int what);		/* 001B: PS_ */
int far redrawArrow(window *w, sourcePlace *place);	/* 0595: a windowTest that every window fails */
int far markInModule(window *w, int what);		/* 004F: PM_ */
int far pascal showLineInModule(window *w, sourcePlace *place, int toFront);	/* 0360: in W. 0 when the source is not found */
void far forgetSourceFile(void);			/* forgets the file of the Module window */

#endif
