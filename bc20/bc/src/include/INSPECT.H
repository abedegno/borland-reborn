/* INSPECT.H: the inspector windows (123E) */
#ifndef INSPECT_H
#define INSPECT_H
#include "IDEWIN.H"

/* its handle is in the record of the window (inferred, as all of it) */
struct inspector {
	unsigned value;			/* handle of what it shows, or 0 */
	unsigned page;			/* of the window */
	int unused;
	int kind;
	char unused2[28];
};
extern unsigned currentInspector;	/* DS:9B64 */
extern char inspectorsQuiet;		/* DS:9B98: do not draw */

extern int inspectorHeight(int kind);				/* 123E:15EF */
extern void sizeInspector(struct window near *w);		/* 123E:1616 */
extern void titleInspector(struct window near *w);		/* 123E:187C */

#endif
