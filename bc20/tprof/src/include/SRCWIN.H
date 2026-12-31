/* SRCWIN.H: the Module window: SRCWIN.C. What Turbo Debugger's Module window has, too, is declared in MODWIN.H; its
   findPlaceInModule() is bringSourceLine() here */
#ifndef SRCWIN_H
#define SRCWIN_H

#include "AREAS.H"
#include "WINDOWS.H"

#ifdef BC30
#include "DIALOG.H"
#include "FILEVIEW.H"
#include "SYMBOLS.H"

/* match: the functions of SRCWIN.C get their stubs in this order, so it takes those of MODWIN.H from here */
/* ---- the commands of its local menu, and printing modules */
void far pascal arrangeTwoProfile(rectangle *screen);	/* tiled windows: the Module window gets the upper half of the
							   screen, and the Execution Profile window the lower one */
int far askForModuleOrDll(void);
int far pascal buildModuleWindow(int tile, sourcePlace *at, place *size);
int far pascal chooseFileIn(int module);
void far pascal shownPlace(window *w, sourcePlace *to);
int far chooseModuleList(void);				/* "Module" of the Print menu: asks which, and prints. 1 when it did */
void far allowAreaItems(void);				/* the local menu goes with profileMode */
int far pascal checkFileFound(sourcePlace *place, char tell);

/* ---- loading the source, and the pane */
void far showModuleTitle(window *w);
void far pascal dropTextLines(window *w);
int far pickWithSource(void);				/* the user picks a module whose source is found: its number, or 0 */
int far pickModuleToUse(void);				/* picks any module: its number, or 0 */
int far pickLoadedModule(void);				/* pickWithSource(), but it does not matter whether the source is found */
int far moduleShown(void);				/* of the Module window, or 0; nothing calls it */
int far pascal sourceLanguage(window *w);
area far * far pascal areaSelectedAtLine(window *w);	/* the area that the cursor's line is in, or 0 */

/* ---- finding the window, and showing a place in it */
int far pascal bringSourceLine(sourcePlace *place, char toFront);
int far pascal showSourceAt(sourcePlace *at, place *size);
int far pascal viewModuleNumber(int module);
int far pascal anotherModule(int module);
int far pascal codeAtCursor(window *w, address *to);
#else
/* ---- the commands of its local menu, and printing modules */
void far pascal arrangeTwoProfile(rectangle *screen);	/* tiled windows: the Module window gets the upper half of the
							   screen, and the Execution Profile window the lower one */
char * far pascal copyNameHere(window *w);		/* the text at the cursor of a Module window, a new block, or 0 */
int far chooseModuleList(void);				/* "Module" of the Print menu: asks which, and prints. 1 when it did */

/* ---- loading the source, and the pane */
int far pickWithSource(void);				/* the user picks a module whose source is found: its number, or 0 */
int far pickModuleToUse(void);				/* picks any module: its number, or 0 */
int far moduleShown(void);				/* of the Module window, or 0; nothing calls it */
area far * far pascal areaSelectedAtLine(window *w);	/* the area that the cursor's line is in, or 0 */

/* ---- finding the window, and showing a place in it */
#endif
int far pascal changeAtLine(window *w, int isAddress, int what);	/* setArea() at the cursor's line, and carries it
									   out; 1 when it did something */
int far pascal showSourceCode(address *at);		/* the source at AT, or a CPU window; 0 when nothing can be shown */
int far pascal inspectAreaCode(area far *a);		/* the same for an area */

#define PICK_MODULE	5		/* headings: "Pick a module" */

#endif
