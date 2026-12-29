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
	int format;			/* how numbers and members are shown, as formatFor() gives it */
	int typeRule, functionRule;	/* rows of the lines in the window over the type and over the functions; 0: none (inferred) */
	int lineRows;			/* height of the list of parts */
	int lineColumn, line, topLine;	/* its first column, the line with the bar, the line at its top */
	int functionRows;		/* and the same for the functions */
	int width;
	int functionColumn, function, topFunction;
	int notUsed[2];
};
#define IP_VALUE	0
#define IP_LINES	1
#define IP_FUNCTIONS	2

#define IK_ONE_LIST	0		/* a constant or a value without parts */
#define IK_WITH_ADDRESS	1
#define IK_BOTH_LISTS	2		/* address, parts and functions */
#define IK_NO_ADDRESS	3		/* parts and functions of a constant */

extern unsigned currentInspector;	/* DS:9B64 */
extern char quietInspectors;		/* DS:9B98: not 0: sizeInspector() and the like must not draw */

extern int inspectorHeight(int kind);				/* 123E:15EF */
extern void sizeInspector(struct window near *w);		/* 123E:1616 */
extern void titleInspector(struct window near *w);		/* 123E:187C */

extern void divideInspector(struct window near *w);		/* 123E:12C9: gives each list its rows */
extern int formatFor(unsigned inspector);			/* 123E:1735: sets the evaluator's format and returns it; -1: the options' */
extern void dropInspector(unsigned inspector);			/* 123E:267C */

/* ---- INSPCMD.C */
extern unsigned inspectAt;		/* DS:9B60: the cursor's place, by which a new window opens; defined in ovr164 (inferred) */
extern int screenCursor(void);		/* 0EE6:01DA, LOWSCR.ASM */
extern void setActivePart(struct window near *w);		/* 0000 */
extern void chooseListsShown(void);				/* 02D1 */
extern int makeInspector(char far *text, int follow, int line);	/* 0374: FOLLOW: for LINE of the current inspector */
extern int inspectWord(int withWord);				/* 0621 */
extern int inspectName(void);				/* 0749 */
extern int askWhatToInspect(int withWord);				/* 0756 */

#endif
