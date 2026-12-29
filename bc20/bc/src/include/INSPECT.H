/* INSPECT.H: the inspector windows (123E) */
#ifndef INSPECT_H
#define INSPECT_H
#include "IDEWIN.H"

/* An inspector: what its window shows, and where. Its handle is in the record of the window. It has up to three parts: the address
   and value, the list of the parts of the value, and the list of the functions of its class. The numbers of lines count from 1 */
struct inspector {
	unsigned value;			/* handle of the inspectedItem (INSPITEM.H) */
	unsigned page;			/* of the window */
	int part;			/* where the bar is: IP_ */
	int kind;			/* IK_ */
	int format;			/* how numbers and members are shown, as setInspectorFormat() gives it */
	int functionRule, typeRule;	/* rows of the lines in the window over the functions and over the type; 0: none */
	int lineRows;			/* height of the list of parts */
	int lineColumn, line, topLine;	/* its first column, the line with the bar, the line at its top */
	int functionRows;		/* and the same for the functions */
	int width;
	int functionColumn, function, topFunction;
	struct window near *linesPane, *functionsPane;	/* the small windows over the lists, or 0 (INSPWIN.C) */
};
#define IP_VALUE	0
#define IP_LINES	1
#define IP_FUNCTIONS	2

#define IK_ONE_LIST	0		/* a constant or a value without parts */
#define IK_WITH_ADDRESS	1
#define IK_BOTH_LISTS	2		/* address, parts and functions */
#define IK_NO_ADDRESS	3		/* parts and functions of a constant */

/* ---- INSPWIN.C (123E). match: in the order of the overlay's stub */
#define INSPECT_DECIMAL	1		/* inspectNumbers; both bits: 10 (0xA) */
#define INSPECT_HEX	2
extern unsigned newInspectorAt;		/* DS:9B60: the place on the screen by which the next window opens */
extern unsigned shownInspector;		/* DS:9B64: the inspector that is worked in, or was last; or 0 */

extern void divideInspector(struct window near *w);	/* 12C9: gives each list its rows */
extern int setInspectorFormat(int inspector);		/* 1735: tells the evaluator and returns it; -1: the options' */
extern void adjustInspectorWindow(struct window near *w);	/* 1616: the size has changed */
extern void dropInspector(unsigned inspector);		/* 267C: only the memory, not the window */
extern void drawTitleOfItem(unsigned inspector, char colour);	/* 0431 */
extern int inspectorHeight(int kind);			/* 15EF */
extern void closeInvalidInspectors(void);		/* 260F: their program is gone */
extern void paintInspectorFrame(struct window near *w, int active);	/* 14E3 */
extern void paintWholeInspector(struct window near *w);	/* 1717 */
extern void redrawAllInspectors(void);			/* 25D0: with new values */
extern void renewInspectorValue(struct window near *w);	/* 187C: works out the value again */
extern void fillListsOfInspector(struct window near *w);	/* 0DED */
extern int useInspector(void);				/* 1B10: shownInspector has the keyboard */

/* ---- INSPCMD.C */
extern char quietInspectors;		/* DS:9B98: not 0: paintWholeInspector() does nothing */
extern char inspectText[256];		/* DS:9B99: the expression in the dialogs */
extern int screenCursor(void);		/* 0EE6:01DA, LOWSCR.ASM */
extern void setActivePart(struct window near *w);		/* 0000 */
extern void chooseListsShown(void);				/* 02D1 */
extern int makeInspector(char far *text, int follow, int line);	/* 0374: FOLLOW: for LINE of the current inspector */
extern int inspectWord(int withWord);				/* 0621 */
extern int inspectName(void);				/* 0749 */
extern int askWhatToInspect(int withWord);				/* 0756 */

#endif
