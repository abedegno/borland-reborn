/* ROUTWIN.H: the Routines window, and the commands that load a program: ROUTWIN.C (ovr071) */
#ifndef ROUTWIN_H
#define ROUTWIN_H

#include "WINDOWS.H"

int far pascal openRoutineWindow(place *size);		/* 0438: 0 when there is no program or no memory; SIZE can be 0 */
int far pascal selectedRoutineAddress(window *w, address *to);	/* 0565: the selected routine: the number of its symbol, or 0 */
void far pascal listRoutinesOfModule(window *w, int module);	/* 03AA: the right pane gets the routines of that module; 0: none */
void far refreshRoutines(void);				/* 0419: it gets those of the module where the program is */

/* loading a program. LOADPROG.H has loadOther() 06FA, restartProgramNow() 082C and explainWhyFailed() 08A6 */
void far loadProgramNamed(char *name);			/* 0741: the same with the messages, and shows it. Disposes of NAME */
void far askProgram(void);				/* 0774: "Open" */
int far reloadTheProgram(void);				/* 0855: for another number of areas: 1 when it is loaded */

#endif
