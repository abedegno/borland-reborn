/* COLOURS.H: the tables of colours */
#ifndef COLOURS_H
#define COLOURS_H

#define COLOURS		241
#define FOR_COLOUR	0
#define FOR_MONOCHROME	1
#define FOR_BLACK_WHITE	2
extern unsigned char far colourTables[3][COLOURS];	/* 11A5:0000, COLOURS.C */

/* ---- SETCOLRS.C (01E0) */
extern void setColours(unsigned char screen);	/* 0005 */

#endif
