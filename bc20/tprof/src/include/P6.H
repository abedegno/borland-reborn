/* P6.H: the Routines window with the commands that load a program (ROUTWIN.C, ovr071), and the Module window (SRCWIN.C, ovr072 to
   ovr074). What Turbo Debugger's Module window has, too, is declared in MODWIN.H */
#ifndef P6_H
#define P6_H

#include "ACTIVITY.H"
#include "P3.H"
/* the placeholders of ACTIVITY.H and P5.H for functions that have their names here */
#undef showSourceAt
#undef showAreaInSource
#undef printModuleList
#undef chooseModule
#include "MODWIN.H"

/* ---- the Routines window: ROUTWIN.C (ovr071) */
#define W_ROUTINES	W_VARIABLES	/* TD's Variables window became this one */
int far pascal openRoutineWindow(place *size);		/* 0438: 0 when there is no program or no memory; SIZE can be 0 */
int far pascal selectedRoutineAddress(window *w, address *to);	/* 0565: the selected routine: the number of its symbol, or 0 */
void far pascal listRoutinesOfModule(window *w, int module);	/* 03AA: the right pane gets the routines of that module; 0: none */
void far refreshRoutines(void);				/* 0419: it gets those of the module where the program is */

/* loading a program */
int far loadOther(char *command);			/* 06FA: LOADED, or the number of a message */
void far loadProgramNamed(char *name);			/* 0741: the same with the messages, and shows it. Disposes of NAME */
void far askProgram(void);				/* 0774: "Open" */
int far restartProgramNow(void);			/* 082C: "Program reset": 1 when it is loaded */
int far reloadTheProgram(void);				/* 0855: for another number of areas: 1 when it is loaded */
void far pascal explainWhyFailed(int number);		/* 08A6: the number of a message */

/* ---- the Module window: SRCWIN.C. ovr072: the commands of its local menu, and printing modules */
void far pascal arrangeTwoProfile(rectangle *screen);	/* 065F: tiled windows: the Module window gets the upper half of the
							   screen, and the Execution Profile window the lower one */
char * far pascal copyNameHere(window *w);		/* 0073: the text at the cursor of a Module window, a new block, or 0 */
int far chooseModuleList(void);				/* 0885: "Module" of the Print menu: asks which, and prints. 1 when it did */

/* ovr073: loading the source, and the pane */
int far pickWithSource(void);				/* 03DD: the user picks a module whose source is found: its number, or 0 */
int far pickModuleToUse(void);				/* 046C: picks any module: its number, or 0 */
int far moduleShown(void);				/* 050D: of the Module window, or 0; nothing calls it */
area far * far pascal areaSelectedAtLine(window *w);	/* 0000: the area that the cursor's line is in, or 0 */
extern char sourceMark;					/* 6E2Ah: what stands before the line that is drawn: see chooseLineColour() */

/* ovr074: finding the window, and showing a place in it */
int far pascal bringSourceLine(sourcePlace *place, char toFront);	/* 0159: 0 when there is no Module window for it. This is TD's
							   findPlaceInModule(); that name does not fit the order of the stubs here */
int far pascal changeAtLine(window *w, int isAddress, int what);	/* 02FC: setArea() at the cursor's line; 1 when it did something */
int far pascal showSourceCode(address *at);		/* 034F: the source at AT, or a CPU window; 0 when nothing can be shown */
int far pascal inspectAreaCode(area far *a);		/* 03CE: the same for an area */

/* ---- of other packages. The names in the object files are placeholders */
#define openCpuAt	ovr085_1524
#define findLabelIn	ovr086_0556
#define printFileLine	ovr108_027F
int far pascal openCpuAt(address *at, place *size, int how);
int far pascal findLabelIn(char *text, int module, address *at, char complain);	/* -1: nothing was found; AT: where to begin (inferred) */
int far pascal printFileLine(fileView *v, int line, char *text);	/* a line from 0, behind TEXT; 0 at the end of the file */

#endif
