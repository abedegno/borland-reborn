/* CALLWIN.H: the Callers window: CALLWIN.C */
#ifndef CALLWIN_H
#define CALLWIN_H

#include "WINDOWS.H"

int far pascal showTheCallersOfArea(place *size, int number);	/* at the area with this number, or 0 */
int far openACallersWindow(place *size);
void far pascal printCallers(window *w);
void far noteAllCallers(void);		/* "Callers" was switched on: if no area notes them, all routines do now */
void far refreshCallersWindow(window *w);
extern char staleCallers;		/* the window has to find its lines anew */

#endif
