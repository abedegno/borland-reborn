/* PROJWIN.H: the project window (125F, PROJWIN.C); its commands are in MENUCMDS.H, the functions of its dialogs in DLGFUNCS.H */
#ifndef PROJWIN_H
#define PROJWIN_H
#include "DIALOG.H"

/* match: in the order of the overlay's stub */
extern int commandNotes(void);				/* 125F:0347 */
extern int pressedAddButton(void);			/* 125F:0EAF */
extern int commandAddItem(void);			/* 125F:0FA8 */
extern int checkOutput(void far *field, int key, int event);	/* 125F:0A26 */
extern int commandDeleteItem(void);			/* 125F:1069 */
extern int commandShowIncludes(void);			/* 125F:11A1 */
extern void showItemsList(struct window near *window);	/* 125F:01B8 */
extern void listInclude(void far *list, int line, int event);	/* 125F:0C9E */
extern void startAddDialog(void far *control, int event);	/* 125F:0E37 */
extern void drawProjectTranslators(void far *list, int line, int event);	/* 125F:099C */
extern int commandOptionsOfItem(void);			/* 125F:03E9 */
extern int commandProjectItems(void);			/* 125F:0D89 */
extern int visitProject(void);				/* 125F:11DC */
extern int leaveAddItem(int answer);			/* 125F:0F65 */
extern void switchOptionsShown(void far *list, int chosen, int old);	/* 125F:0751 */
extern void showProjectAgain(void);			/* 125F:031C */

extern char far projectTitle[];				/* DS:9F50, in DGROUP all the same */

#endif
