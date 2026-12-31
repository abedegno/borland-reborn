/* MAINCMDS.H: the commands of the main menu, the keys that work everywhere, and the statistics files: MAINCMDS.C */
#ifndef MAINCMDS_H
#define MAINCMDS_H

#include "WINDOWS.H"

/* COMMANDS.H declares menuBar, closeCurrentWindow(), doHotKey(), takeHotKey(), kindOfHotKey(), moveFreely(),
   toggleAnAreaAtThisLine(), showACpu() and the variable keyWaiting, which is hotKey there;
   GETINFO.H has showAbout() */
int far pascal addressOfThisWindow(window *w, address *to);	/* of what is selected in W: a CPU, Module, Routines, Areas or
							   Execution Profile window; 0 when there is none */
void far resetTheCounters(void);	/* everything that was collected goes away */
int far clearAllCounters(void);		/* the same as a command: draws all windows, too */
int far changeToDirectory(char *name);	/* 0 when it worked */
#ifdef BC30
extern char inBatch;			/* the option -b: no windows; the program runs, and what was found goes into a file */
void far finishBatch(void);		/* writes the file, and leaves the profiler */
void far libraryLoaded(char *name);	/* a library with symbols has come: takes its areas from its file .tfa */
void far offerForMode(void);		/* the main menu gets what makes sense in this profileMode */
#endif

#endif
