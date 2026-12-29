/* SAVEDWIN.H: windows that are kept while they are not on the screen: for each of the lists one block, with one record behind the other */
#ifndef SAVEDWIN_H
#define SAVEDWIN_H

struct saved { int size; unsigned char state; int colour; unsigned char zoomed; struct place place, unzoomed; int kind; };
extern int savedList;			/* DS:2017 */
extern int savedSize[];			/* DS:9220 */
extern unsigned savedHandle[];		/* DS:9236 */

/* ---- SCREENS.C */
extern void dropRecord(struct saved far *p);
extern struct saved far *nthRecord(int n, int kind, int state);
extern struct saved far *visibleRecord(int n, int kind);
extern int shownCount(int kind);

#endif
