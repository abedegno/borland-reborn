/* SHORTNAM.H: names of files made shorter (SHORTNAM.C) */
#ifndef SHORTNAM_H
#define SHORTNAM_H
#include "IDEWIN.H"

/* match: in the order of the overlay's stub */
extern void shortenDirectory(int width);
extern void makeRelative(char *name);
extern void removeCurrentParts(void);
extern void shortPath(char *path, char *to, int width);
extern char *relativeTo(char *path, char *current);
extern void padTitle(struct window near *window, char far *title);

#endif
