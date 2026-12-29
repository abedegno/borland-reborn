/* SAVEDWIN.H: windows that are kept while they are not on the screen (SCREENS.C): for each of the lists one block, with
   one record behind the other */
#ifndef SAVEDWIN_H
#define SAVEDWIN_H
#include "EDITOR.H"
#include "IDEWIN.H"

/* where a window was */
struct savedView {
	int lines;			/* of the screen: screenSize at that time */
	unsigned char zoomed;
	struct place place, unzoomed;
};

/* behind it: for a file its name and a struct windowState; for the other texts only that; for the help window what
   helpPlace() gave; for an inspector its record and the value */
struct saved {
	int size;			/* of the whole record */
	unsigned char state;		/* SAVED_ */
	struct savedView view;
	int kind;
	int flags;			/* of the editor window: BLOCK_HIDDEN */
};
#define SAVED_FILE	0		/* and all windows without a text */
#define SAVED_CLIPBOARD	1
#define SAVED_OUTPUT	2		/* what a transfer program wrote (inferred) */
#define SAVED_NOTES	3		/* of the project */

extern char restoring;			/* DS:2016: all windows open again: no questions about files that have changed */
extern int savedList;			/* DS:2017: the list that is in use */
extern int savedSize[2];		/* DS:9220 */
extern char keepNothing;		/* DS:9224 */
extern char reopening;			/* DS:9225: a new window takes its place from keptView */
extern char far *keptState;		/* DS:9226: a struct windowState for the next editor window, or 0 */
extern struct savedView keptView;	/* DS:922A */
extern char specialText;		/* DS:9235: SAVED_ of the text whose window opens now */
extern unsigned savedHandle[2];		/* DS:9236 */

/* ---- SCREENS.C */
extern void forgetRecord(struct saved far *p);
extern struct saved far *getRecord(int n, int kind, int state);
extern struct saved far *usualRecord(int n, int kind);		/* state is SAVED_FILE */
extern int recordCount(int kind);
extern void keepWindow(struct window near *w);
extern void takeOldPlace(struct window near *w);
extern void saveAll(int close);
extern int reopenAllKept(void);
extern void reopenRecord(int n, int kind);
extern void dropLists(int from);
extern void takeState(struct windowState *to);

#endif
