/* PROJWIN.H: the project window (PROJWIN.C); its commands are in MENUCMDS.H, the functions of its dialogs in DLGFUNCS.H */
#ifndef PROJWIN_H
#define PROJWIN_H
#include "DIALOG.H"

/* match: in the order of the overlay's stub */
extern void showItemsList(struct window near *window);
extern int visitProject(void);
extern void switchOptionsShown(void far *list, int chosen, int old);
extern void showProjectAgain(void);
#ifdef BC30
extern char *fileWithBar(void);
#endif

extern char far projectTitle[];				/* declared far, but it is in DGROUP all the same */

#endif
