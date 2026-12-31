/* COMMANDS.H: the main loop (MAINLOOP.C), the commands of the menus (COMMANDS.C) and the keys that work everywhere
   (HOTKEYS.C) */
#ifndef COMMANDS_H
#define COMMANDS_H

#include "MENUS.H"

/* MAINLOOP.C */
int far pascal lookUpMenu(int letter);	/* the item of the menu line with that letter, or -1 */
void far drawTopLine(void);		/* the menu line, but only into the image of the screen. In the installers it is their title */
int far nextMainMenu(void);
int far menuBefore(void);
int far mainMenuNumber(void);		/* the selected item of the menu line */
void far pascal chooseMenu(int n);
void far pascal updateScreen(int what);
extern menu MENU_FAR *menuBar;
void far mainLoop(void);

/* COMMANDS.C. Most commands of its menus are used only there */
void far showACpu(window *w);		/* opens a CPU window at the place that W shows */
int far pascal pointerOfData(window *w, address *at, int *type);	/* what the current pane of W shows; 0 when that has
									   no address. TYPE is 0 when it is not known */
void far closeCurrentWindow(void);
void far restoreStandardLayout(void);
void far writeLanguage(void);		/* the name of the language into the Options menu */
void far setBreakpointAt(void);
void far restoreClosedWindow(void);
int far askWatch(void);
void far loadNewTable(char *name, char tell);	/* the symbol table of that file. TELL: with a message if it fails */
void far disableMenuCommands(void);	/* those that a Windows program or a remote link does not have */
#ifdef PROFILER
int far toggleAnAreaAtThisLine(void);	/* the same key and click set an area here */
#define toggleBreakpointAtCursor toggleAnAreaAtThisLine
#else
int far toggleBreakpointAtCursor(void);	/* 1 when there is a place at the cursor */
#endif
#if defined(BC30) && !defined(TD286) && !defined(TDW)
int far openMessagesWindow(void);	/* MSGWIN.C. match: not in MSGWIN.H, which that file includes */
#endif
int far showUserScreen(void);		/* USERSCRN.C */

/* HOTKEYS.C */
int far pascal takeHotKey(int key);	/* when it is a key that works in every window it waits: gives back KEY, or 0 */
int far kindOfHotKey(void);		/* 0: none waits; 2: one that lets the program run; 1: another */
void far pascal doHotKey(place *at);	/* runs its command. AT, where the caller wants the cursor, is kept up to date; or 0 */
int far pascal moveFreely(int key);	/* Shift and an arrow go to the pane on that side; 1 when KEY was one of them */
#ifndef BC30				/* there KEYS.H has it */
#ifdef PROFILER
#define hotKey keyWaiting		/* its name there has to fit another order of the variables */
#endif
extern int hotKey;
#endif

#endif
