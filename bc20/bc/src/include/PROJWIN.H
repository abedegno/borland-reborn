/* PROJWIN.H: the project window (125F, PROJWIN.C); its commands are in MENUCMDS.H, the functions of its dialogs in DLGFUNCS.H */
#ifndef PROJWIN_H
#define PROJWIN_H
#include "DIALOG.H"

/* match: in the order of the overlay's stub */
extern void showItemsList(struct window near *window);	/* 125F:01B8 */
extern int visitProject(void);				/* 125F:11DC */
extern void switchOptionsShown(void far *list, int chosen, int old);	/* 125F:0751 */
extern void showProjectAgain(void);			/* 125F:031C */

extern char far projectTitle[];				/* DS:9F50, in DGROUP all the same */

#endif
