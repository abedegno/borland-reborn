/* CALLWIN.H: the Callers window: CALLWIN.C (ovr083 and ovr084) */
#ifndef CALLWIN_H
#define CALLWIN_H

#include "WINDOWS.H"

int far pascal showTheCallersOfArea(place *size, int number);	/* 0198: at the area with this number, or 0 */
int far openACallersWindow(place *size);	/* 0291 */
void far pascal printCallers(window *w);	/* 0323 */
void far noteAllCallers(void);		/* 0610: "Callers" was switched on: if no area notes them, all routines do now */
void far refreshCallersWindow(window *w);	/* 063B */
extern char staleCallers;		/* 70BEh: the window has to find its lines anew */

#endif
