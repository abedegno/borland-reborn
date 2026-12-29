/* WATCH.H: the Watch window (WATCH.C) */
#ifndef WATCH_H
#define WATCH_H
#include "IDEWIN.H"

extern int firstWatch;			/* DS:2ABC: the line at the top of the window */
extern unsigned watchTextsUsed;		/* DS:A588: bytes of watchBlock */
extern int chosenWatch;		/* DS:A58A: the one with the bar, from 1 on */
extern int lastWatch;			/* DS:A58C: the empty line at the end */
extern unsigned watchBlock, watchIndex;	/* DS:A58E A590: handles: the texts one behind another, and the offset of each */

extern int initWatches(void);			/* 1: there was room */
extern void readWatch(char far *to, int number);
extern void showOneWatch(int line, int colour);
extern void drawWatchLines(struct window near *w);
extern void redrawWatches(void);
extern int enterWatchExpression(int withWord);	/* WITHWORD: begins with the word at the cursor */
extern int visitWatches(void);			/* the window has the keyboard; returns the key that ends that */

/* commands of the menu: commandAddWatch() and others, in MENUCMDS.H */

#endif
