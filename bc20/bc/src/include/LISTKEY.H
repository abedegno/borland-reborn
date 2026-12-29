/* LISTKEY.H: lists with a bar (12A1) */
#ifndef LISTKEY_H
#define LISTKEY_H

/* moves the bar until another key comes */
extern int listKey(int count, int lines, int columns, int far *column, int far *current, int far *top, int width, int kind, int from, int first);	/* 12A1:030A */

#endif
