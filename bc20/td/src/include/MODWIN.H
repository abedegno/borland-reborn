/* MODWIN.H: the Module window (MODWIN.C) */
#ifndef MODWIN_H
#define MODWIN_H

#include "FILEVIEW.H"
#include "DIALOG.H"

#if defined(BC30) && !defined(TD286) && !defined(INSTALLER)	/* match: the order of the entries */
void far forgetCursorPlace(void);
int far pascal viewModuleNumber(int module);
int far showOther(void);
int far pascal anotherModule(int module);
void far pascal shownPlace(window *w, sourcePlace *to);
int far pascal buildModuleWindow(int tile, sourcePlace *at, place *size);
void far pascal leaveModuleWindow(window *w);
int far pascal sourceLanguage(window *w);
int far pascal showSourceAt(sourcePlace *at, place *size);
char * far pascal wordAtCursor(window *w, int full);
char * far pascal symbolNameInModule(window *w);
fileView * far viewOfModuleWindow(window *w);
void far openItsAgain(window *w);
void far modulesLoaded(char failed);
int far askForModuleOrDll(void);
#ifndef PROFILER
int far chooseFileIn(int module);
#endif
int far pascal checkFileFound(sourcePlace *place, char tell);
void far viewPicked(int n);
int far jumpAnyLine(window *w);
int far searchSource(window *w);
int far searchNext(window *w);
int far editModuleFile(window *w);
int far inspectExpressionInSource(window *w);
int far showSourceOrigin(window *w);
int far showAnyRoutine(window *w);
int far watchWord(window *w);
int far previousTo(window *w);

void far showModuleTitle(window *w);
int far pascal showCode(address *at, char inside);
int far pascal findPlaceInModule(sourcePlace *place, char toFront);
int far pascal codeAtCursor(window *w, address *to);
int far pascal codesAtCursor(window *w, list *all);
void far pascal updateArrowsIn(sourcePlace *place);
void far pascal dropTextLines(window *w);
int far moduleWindowKey(window *w, int key);
void far showModulePane(window *w, int what);
int far markInModule(window *w, int what);
void far clipModule(window *w, int what);
void far arrangeSource(window *w);
void far freeModule(window *w);
void far pascal loadSource(window *w, sourcePlace *place, int toFront);
int far chooseLineColour(window *w, int line);
int far pascal showLineInModule(window *w, sourcePlace *place, int toFront);
void far pascal showModule(window *w);
int far isModule(window *w, int module);
int far redrawArrow(window *w, sourcePlace *place);
#endif

/* ---- MODWIN.C: the window and the commands of its local menu. A module is given by its number, a place in it by a
   sourcePlace. A SIZE of 0 is the usual one */
int far pascal viewModuleNumber(int module);		/* in the Module window that is there, or a new one; 0 when it cannot */
int far pascal anotherModule(int module);		/* in another Module window */
int far pascal buildModuleWindow(int tile, sourcePlace *at, place *size);	/* opens a Module window. TILE -1: it shares the
							   screen with the Watches window. 0 when the source is not found */
void far pascal leaveModuleWindow(window *w);		/* its cursor goes away, before the program runs */
char * far pascal symbolNameInModule(window *w);	/* wordAtCursor() for a Module window only */
fileView * far viewOfModuleWindow(window *w);
int far pascal showSourceAt(sourcePlace *at, place *size);	/* in the Module window that is there, or a new one */
#ifdef PROFILER
int far pascal chooseFileIn(int module);
#else
int far chooseFileIn(int module);			/* the user picks a file of the module: from 0 on, or -1 */
#endif
void far modulesLoaded(char failed);			/* there is a new symbol table, or none: the Module windows follow */
int far showOther(void);				/* "Module..." of the local menu */
char * far pascal wordAtCursor(window *w, int full);	/* of a Module or File window, a new block; 0 in other windows. FULL: an
							   overloaded function with its arguments (inferred) */
void far pascal shownPlace(window *w, sourcePlace *to);
int far pascal sourceLanguage(window *w);		/* LANGUAGE_ */
void far openItsAgain(window *w);			/* its file, after DOS has closed it */
void far forgetCursorPlace(void);			/* wordAtCursor() has been used */
int far askForModuleOrDll(void);			/* "Module..." of the View menu */
#if !defined(BC30) || defined(INSTALLER)
void far viewPicked(int n);				/* the N-th module in the order of their names */
#endif
int far editModuleFile(window *w);
int far watchWord(window *w);
int far pascal checkFileFound(sourcePlace *place, char tell);	/* 1 when there is the source; TELL: a message if not */
int far showAnyRoutine(window *w);			/* "Goto" */
int far searchSource(window *w);
int far previousTo(window *w);
int far jumpAnyLine(window *w);
int far searchNext(window *w);
int far showSourceOrigin(window *w);
int far inspectExpressionInSource(window *w);

/* ---- MODWIN.C: choosing a module or a file, and the tiled windows */
int far askModule(void);				/* the user picks a module, and it shows. Always 0 */
int far pickModule(void);				/* the same, but only gives its number in the list; 0 for none */
void far pascal shrinkModuleLines(int lines);		/* the tiled Module window becomes so many lines lower */
int far switchSourceInWindow(window *w);		/* "File" of the local menu */

/* ---- MODWIN.C: the window's pane, and finding the window */
int far pascal showCode(address *at, char inside);	/* the source of the code at AT, or a CPU window. INSIDE: also when AT is
							   inside a line; 0 when nothing can be shown */
#ifdef PROFILER
#define findPlaceInModule bringSourceLine	/* its name there has to fit another order of the stubs */
#endif
int far pascal findPlaceInModule(sourcePlace *place, char toFront);	/* 0 when there is no Module window for it */
int far pascal codeAtCursor(window *w, address *to);	/* positionOfLine() of the cursor's line */
void far pascal updateArrowsIn(sourcePlace *place);	/* the program has come to PLACE: draws the windows again that have the
							   arrow or get it */
void far pascal dropTextLines(window *w);		/* its lines are read again, as when tabs have another width */
int far moduleWindowKey(window *w, int key);
void far showModulePane(window *w, int what);		/* PS_ */
#ifdef BC30
int far pascal codesAtCursor(window *w, list *all);	/* and with all the places where the line has code, a lineCode for each */
#endif
int far markInModule(window *w, int what);		/* PM_ */
void far arrangeSource(window *w);
void far freeModule(window *w);				/* the window is closed */
#ifdef BC30
void far clipModule(window *w, int what);		/* PC_ */
#endif
void far pascal loadSource(window *w, sourcePlace *place, int toFront);	/* another file, or the same one again */
int far pascal showLineInModule(window *w, sourcePlace *place, int toFront);	/* in W. 0 when the source is not found */
void far pascal showModule(window *w);			/* draws it */
void far forgetSourceFile(void);			/* forgets the file of the Module window */

#endif
