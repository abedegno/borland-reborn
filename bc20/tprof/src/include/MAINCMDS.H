/* MAINCMDS.H: the commands of the main menu, the keys that work everywhere, and the statistics files: MAINCMDS.C (ovr066 to ovr068) */
#ifndef MAINCMDS_H
#define MAINCMDS_H

#include "WINDOWS.H"

/* COMMANDS.H declares mainMenu, closeCurrentWindow() (ovr067_047D), doHotKey() (034A), takeHotKey() (0147), kindOfHotKey() (0117),
   moveFreely() (0099), toggleAnAreaAtThisLine() (033B), showACpu() (ovr066_087C) and the variable keyWaiting, which is hotKey there;
   GETINFO.H has showAbout() (ovr066_003E) */
int far pascal addressOfThisWindow(window *w, address *to);	/* ovr067_0202: of what is selected in W: a CPU, Module, Routines, Areas or
							   Execution Profile window; 0 when there is none */
void far resetTheCounters(void);	/* ovr067_049E: everything that was collected goes away */
int far clearAllCounters(void);		/* ovr067_058B: the same as a command: draws all windows, too */
int far changeToDirectory(char *name);	/* ovr066_0302: 0 when it worked */

#endif
