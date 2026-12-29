/* IDEWIN.H: windows on the screen */
#ifndef IDEWIN_H
#define IDEWIN_H

/* a window; the records are in a segment of their own */
struct window { char place[4], shape[4]; int unused; char border; };
extern struct window _seg *windowSeg;	/* DS:A5A8 */
extern int windowColour;		/* DS:00A0 */
extern int activeWindow;		/* DS:A5AE: the offset of its record in windowSeg */
extern char far *lineColours;		/* DS:A5AA */
/* the page of video memory in the record of a window */
#define PAGE_OF(window)	(*(unsigned far *)MK_FP(windowSeg, (window) + 15))

/* the kinds of windows */
#define EDITOR_WINDOW	0
#define MESSAGE_WINDOW	2

extern int windowIsOpen(int kind);			/* 12C5:0BD7 */
extern int screenWindowOf(int kind);			/* 12C5:0C06: offset in windowSeg, or -1 */
extern void listWindow(int kind, int count, int current, int active, int *first, int *lines, int *width, int *column, int messages);	/* 12C5:0C49 */
extern void drawListLine(char *text, int row, int colour, int width, int *column);	/* 12C5:0D92 */
extern void moveScrollMark(int window, int part);	/* 12C5:17EB */
extern int scrollPart(int from, int size, int at);	/* 12C5:1BA1: in ten thousandths */

#endif
