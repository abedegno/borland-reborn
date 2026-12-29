/* COMMANDS.H: the main loop (MAINLOOP.C, ovr103), the commands of the menus (COMMANDS.C, ovr105) and the keys that work everywhere
   (HOTKEYS.C, ovr164) */
#ifndef COMMANDS_H
#define COMMANDS_H

#include "MENUS.H"

/* MAINLOOP.C (ovr103) */
int far mainMenuNumber(void);		/* the selected item of the menu line */
int far pascal lookUpMenu(int letter);	/* the item of the menu line with that letter, or -1 */
void far pascal chooseMenu(int n);
void far mainLoop(void);
int far menuBefore(void);
int far nextMainMenu(void);
extern menu *mainMenu;			/* 26BEh */
void far pascal updateScreen(int what);					/* ovr103_08F7 */

/* COMMANDS.C (ovr105). Most commands of its menus are used only there */
#ifdef PROFILER
int far toggleAnAreaAtThisLine(void);	/* the same key and click set an area here */
#define toggleBreakpointAtCursor toggleAnAreaAtThisLine
#else
int far toggleBreakpointAtCursor(void);	/* 005C: 1 when there is a place at the cursor */
#endif
void far disableMenuCommands(void);	/* 0029: those that a Windows program or a remote link does not have */
int far pascal pointerOfData(window *w, address *at, int *type);	/* 0235: what the current pane of W shows; 0 when that has
									   no address. TYPE is 0 when it is not known */
void far showACpu(window *w);		/* 02B2: opens a CPU window at the place that W shows */
void far loadNewTable(char *name, char tell);	/* 0813: the symbol table of that file. TELL: with a message if it fails */
void far loadDllInScratch(void);		/* 0963: its name is in scratch */
void far writeLanguage(void);		/* 0993: the name of the language into the Options menu */
void far restoreStandardLayout(void);			/* ovr105_03E2 */
void far setBreakpointAt(void);
void far closeCurrentWindow(void);
void far restoreClosedWindow(void);
int far askWatch(void);
int far showUserScreen(void);		/* USERSCRN.C */

/* HOTKEYS.C (ovr164) */
int far pascal takeHotKey(int key);	/* when it is a key that works in every window it waits: gives back KEY, or 0 */
int far kindOfHotKey(void);		/* 0: none waits; 2: one that lets the program run; 1: another */
void far pascal doHotKey(place *at);	/* runs its command. AT, where the caller wants the cursor, is kept up to date; or 0 */
int far pascal moveFreely(int key);	/* Shift and an arrow go to the pane on that side; 1 when KEY was one of them */
#ifdef PROFILER
#define hotKey keyWaiting		/* its name there has to fit another order of the variables */
#endif
extern int hotKey;			/* 9DB8h */

#endif
