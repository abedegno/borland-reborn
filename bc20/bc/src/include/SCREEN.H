/* SCREEN.H: windows of text on the screen (15B6, 15D2, 15E8). The library knows them by a number, here called page; most
   functions work on the current page. Rows and columns count from 1 */
#ifndef SCREEN_H
#define SCREEN_H

struct region {
	unsigned char left, top, right, bottom;	/* inside the frame */
	unsigned char cursorColumn, cursorRow;	/* inferred */
	unsigned char frameLeft, frameTop;
};

extern unsigned currentPage(void);		/* 15B6:0000 */
extern struct region far *pageRegion(void);	/* 15B6:000E: the place of the current page */
extern void writeCells(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char how);	/* 15B6:002A: characters and colours */
extern void setColour(char colour, char how);	/* 15B6:00E7 */
extern void setTitle(char far *title, char colour);	/* 15B6:0154 */
extern void setBorder(char border, char colour);	/* 15B6:0223 */
extern void clearPage(void);			/* 15B6:0254 */
extern void hidePage(char how);			/* 15B6:03BF (inferred) */
extern unsigned pageAt(unsigned at, unsigned far *place);	/* 15B6:041A: the page under a row (high byte) and a column */
extern void fillPage(int fill);			/* 15B6:049D (inferred) */
extern void showPage(char on);			/* 15B6:04FC */
extern int screenShort(void);			/* 15B6:0542: the last work failed (inferred) */
extern void closePage(void);			/* 15D2:0000 */
extern void raisePage(char toFront);	/* 15D2:00A8: in front of the others */
extern void addShadow(char how);		/* 15D2:0363 (inferred) */
extern unsigned openPage(char left, char top, char right, char bottom, char border, char borderColour, char colour, char a, char b, char c);	/* 15D2:03EA */
extern void putBehind(unsigned page);		/* 15D2:0535: the current page */
extern void hideCursor(char a, char b);		/* 15E8:0024 (inferred) */
extern void typeText(char far *text);		/* 15E8:0125: at the cursor (inferred) */
extern void writeAt(char column, char line, char far *text);	/* 15E8:033A */
extern void writeInColour(char column, char line, char far *text, char colour);	/* 15E8:014D */
extern void readCells(char left, char top, char right, char bottom, void far *cells, char how);	/* 0ED6:000C: from the screen */
extern void far *startPages(char far *colours, int count);	/* 15DA:0561 */
extern void endPages(void);			/* 15DA:0518 */
extern unsigned screenColumns;			/* DS:A536 */
extern unsigned char screenRows;		/* DS:A57F */
extern void far *screenState;			/* DS:A59A */

extern unsigned usePage(unsigned page);		/* 15B6:04B9: returns the one before */
extern int cursorShape(char hidden);		/* 15B6:0405 */
extern void setCursor(int shape);		/* 15B6:04D4 */
extern void paintMark(char a, char b, char far *text, unsigned colour);	/* 15E8:0183 */

#endif
