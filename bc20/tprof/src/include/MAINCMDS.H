/* MAINCMDS.H: the commands of the main menu, the keys that work everywhere, and the statistics files: MAINCMDS.C */
#ifndef MAINCMDS_H
#define MAINCMDS_H

#include "WINDOWS.H"

/* COMMANDS.H declares menuBar, closeCurrentWindow(), doHotKey(), takeHotKey(), kindOfHotKey(), moveFreely(),
   toggleAnAreaAtThisLine(), showACpu() and the variable keyWaiting, which is hotKey there;
   GETINFO.H has showAbout() */
#ifdef BC30
/* match: MAINCMDS.C does not have COMMANDS.H, and gets the order of its stubs from here */
void far showACpu(window *w);
void far showAbout(void);
void far disableMenuCommands(void);
int far areasInThisMode(void);		/* 0, and a message, in MODE_COVERAGE, which has no areas */
void far runBatch(void);		/* runs the program with the areas that it gets at first, and leaves the profiler */
void far offerForMode(void);		/* the main menu gets what makes sense in this profileMode */
void far finishBatch(void);		/* writes the file, and leaves the profiler (inBatch is in CONFIG.H) */
int far changeToDirectory(char *name);	/* 0 when it worked */
#ifndef IN_MAINCMDS
void far areasForTable(char *name);	/* the symbols of a program or library were read: takes the areas from its file .tfa, or makes
					   the usual ones */
void far libraryLoaded(char *name);	/* a library with symbols has come: takes its areas from its file .tfa */
#endif

int far kindOfHotKey(void);
void far pascal doHotKey(place *at);
void far closeCurrentWindow(void);
int far pascal moveFreely(int key);
int far toggleAnAreaAtThisLine(void);
#endif
void far resetTheCounters(void);	/* everything that was collected goes away */
int far clearAllCounters(void);		/* the same as a command: draws all windows, too */
int far pascal addressOfThisWindow(window *w, address *to);	/* of what is selected in W: a CPU, Module, Routines, Areas or
							   Execution Profile window; 0 when there is none */
#ifndef BC30
int far changeToDirectory(char *name);	/* 0 when it worked */
#endif

#endif
