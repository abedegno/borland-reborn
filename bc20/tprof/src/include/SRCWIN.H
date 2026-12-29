/* SRCWIN.H: the Module window: SRCWIN.C (ovr072 to ovr074). What Turbo Debugger's Module window has, too, is declared in MODWIN.H: here
   chooseFileIn() is 05FC, findPlaceInModule() is bringSourceLine() 0159, and showSourceAt() 0291 */
#ifndef SRCWIN_H
#define SRCWIN_H

#include "AREAS.H"
#include "WINDOWS.H"

/* ---- ovr072: the commands of its local menu, and printing modules */
void far pascal arrangeTwoProfile(rectangle *screen);	/* 065F: tiled windows: the Module window gets the upper half of the
							   screen, and the Execution Profile window the lower one */
char * far pascal copyNameHere(window *w);		/* 0073: the text at the cursor of a Module window, a new block, or 0 */
int far chooseModuleList(void);				/* 0885: "Module" of the Print menu: asks which, and prints. 1 when it did */

/* ---- ovr073: loading the source, and the pane */
int far pickWithSource(void);				/* 03DD: the user picks a module whose source is found: its number, or 0 */
int far pickModuleToUse(void);				/* 046C: picks any module: its number, or 0 */
int far moduleShown(void);				/* 050D: of the Module window, or 0; nothing calls it */
area far * far pascal areaSelectedAtLine(window *w);	/* 0000: the area that the cursor's line is in, or 0 */

/* ---- ovr074: finding the window, and showing a place in it */
int far pascal changeAtLine(window *w, int isAddress, int what);	/* 02FC: setArea() at the cursor's line; 1 when it did something */
int far pascal showSourceCode(address *at);		/* 034F: the source at AT, or a CPU window; 0 when nothing can be shown */
int far pascal inspectAreaCode(area far *a);		/* 03CE: the same for an area */

#define PICK_MODULE	5		/* headings: "Pick a module" */

#endif
