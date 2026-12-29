/* SHORTNAM.H: names of files made shorter (11AE, SHORTNAM.C) */
#ifndef SHORTNAM_H
#define SHORTNAM_H
#include "IDEWIN.H"

/* match: in the order of the overlay's stub */
extern void shortenDirectory(int width);		/* 11AE:00A5 */
extern void makeRelative(char *name);			/* 11AE:02AF */
extern void removeCurrentParts(void);			/* 11AE:0000 */
extern void shortPath(char *path, char *to, int width);	/* 11AE:01DC */
extern char *relativeTo(char *path, char *current);	/* 11AE:0215 */
extern void padTitle(struct window near *window, char far *title);	/* 11AE:02EF */

#endif
