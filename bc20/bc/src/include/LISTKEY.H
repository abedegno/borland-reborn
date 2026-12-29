/* LISTKEY.H: lists with a bar (LISTKEY.C) */
#ifndef LISTKEY_H
#define LISTKEY_H

#define HELP_AT_ONCE	4		/* in KIND: F1 shows the help here, as in a dialog; without it F1 comes back as a key.
					   The other bits, 1 and 2, have no use there */

/* takes a key and moves the bar: 0, or a key that means nothing here */
extern int listKey(int count, int lines, int columns, int far *column, int far *current, int far *top, int width, int kind, int from, int sliders);
extern int moveInList(int count, int lines, int columns, int far *column, int far *current, int far *top, int from, int sliders);

#endif
