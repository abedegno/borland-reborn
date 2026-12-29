/* ROUTWIN.H: the Routines window, and the commands that load a program: ROUTWIN.C */
#ifndef ROUTWIN_H
#define ROUTWIN_H

#include "WINDOWS.H"

int far pascal openRoutineWindow(place *size);		/* 0 when there is no program or no memory; SIZE can be 0 */
int far pascal selectedRoutineAddress(window *w, address *to);	/* the selected routine: the number of its symbol, or 0 */
void far pascal listRoutinesOfModule(window *w, int module);	/* the right pane gets the routines of that module; 0: none */
void far refreshRoutines(void);				/* it gets those of the module where the program is */

/* loading a program. LOADPROG.H has loadOther(), restartProgramNow() and explainWhyFailed() */
void far loadProgramNamed(char *name);			/* the same with the messages, and shows it. Disposes of NAME */
void far askProgram(void);				/* "Open" */
int far reloadTheProgram(void);				/* for another number of areas: 1 when it is loaded */

#endif
