/* SCREEN.H: the text pages of the screen library (15B6, 15D2, 15E8, 15FB, 1604, 160B, 1628, and in memory always 0ED6 to 0F1E),
   whose modules are in assembler; src/pages and PAGES.INC explain them.  A page is a rectangle of the screen with text of its
   own and perhaps a border; pages lie one over another.  Its number is the offset of its record.  Most functions work on the
   page in use.  Columns and lines count from 1.  A "place" is a word, the column in the low byte and the line in the high
   byte, and counts from 0 unless something else is said. */
#ifndef SCREEN_H
#define SCREEN_H

struct page {
	unsigned char textLeft, textTop, textRight, textBottom;		/* inside of the border; on the screen, from 0 */
	char borderKind, borderColour;
	unsigned char outerLeft, outerTop, outerRight, outerBottom;	/* with the border */
	unsigned char titleLength, textColour;
	unsigned cursorAt, cursorForm, writeOptions;
	unsigned savedCells;						/* handle: the text while hidden, what is under it while shown */
	unsigned above, below;
	unsigned unused[2];
	char state, flags;						/* state: 1 hidden, 2 shown */
	unsigned bottomShadow, rightShadow;				/* pages */
};
#define NO_PAGE		0xFFFF

/* the border of openPage: the kind, 0 for none, with */
#define WIDE_BORDER	0x10		/* an empty column on its left and right */
#define SAME_COLOUR	0xFF		/* for a colour: leave it as it is */

/* write options; WRITE_TEXT and WRITE_COLOUR both missing: both, in the page's colour */
#define WRITE_NEWLINE	1		/* go to the next line afterwards */
#define WRITE_STAY	2		/* do not move the cursor */
#define WRITE_TEXT	4		/* the characters */
#define WRITE_COLOUR	8		/* the colour given.  Without WRITE_TEXT the first byte of the text is the number of columns */
#define WRITE_WRAP	0x10		/* after the last line on in the first one, do not scroll */
#define WRITE_CUT	0x20		/* end at the right border */

/* for cursorShape */
#define CURSOR_HIDDEN	0
#define CURSOR_LINE	1
#define CURSOR_BLOCK	2

/* errors */
#define BAD_PLACE	3
#define PAGE_MEMORY	4
#define NOT_POSSIBLE	7

/* for movePage and movePageEdge */
#define MOVE_UP		0
#define MOVE_DOWN	1
#define MOVE_LEFT	2
#define MOVE_RIGHT	3
#define TOP_EDGE	0
#define BOTTOM_EDGE	1
#define LEFT_EDGE	2
#define RIGHT_EDGE	3

/* ---- pages */
extern unsigned openPage(char left, char top, char right, char bottom, char border, char borderColour, char colour, char cursor, char withBlock, char swappable);	/* 15D2:03EA: on top and in use, not shown yet; NO_PAGE: no memory */
extern void closePage(void);			/* 15D2:0000 */
extern unsigned usePage(unsigned page);		/* 15B6:04B9: returns the one before */
extern unsigned currentPage(void);		/* 15B6:0000 */
extern struct page far *pageRecord(void);	/* 15B6:000E */
/* what the library knows of the screen; the IDE reads only the rows. PAGES.INC has all of it */
struct screens {
	char notRead[0x14];
	unsigned char columns, rows;
};

extern unsigned pageOfCursor(void);		/* 15B6:0264: the highest one that is shown */
extern unsigned pageAt(unsigned at, unsigned far *place);	/* 15B6:041A: the page under a place, from 1; the place in it, border 0, text from 1 */
extern int pageError(void);			/* 15B6:0542: the last error, 0 for none */
extern int takePageError(void);			/* 15B6:0272: and forgets it */
extern void showPage(char withText);		/* 15B6:04FC: 0: the screen stays as it is, and somebody writes the text */
extern void hidePage(char keep);		/* 15B6:03BF: 0: the text is lost */
extern void raisePage(char draw);		/* 15D2:00A8: over all others; 0: as for showPage */
extern void putOver(unsigned lowerPage);	/* 15D2:0535: the page in use, which is hidden, directly over another one */
extern void movePage(char direction, char distance);	/* 15FB:0000 */
extern void movePageEdge(char edge, char amount);	/* 1604:0000: outwards, or inwards when negative */
extern void castAShadow(char colour);		/* 15D2:0363 */
extern void closeBothShadows(void);			/* 15D2:027E */

/* ---- border and text */
extern void setBorder(char kind, char colour);	/* 15B6:0223 */
extern void setTitle(char far *title, char colour);	/* 15B6:0154 */
extern char setColour(char colour, char repaint);	/* 15B6:00E7: returns the old one */
extern int setWriteOptions(int options);	/* 15B6:049D: likewise */
extern void clearPage(void);			/* 15B6:0254 */
extern void typeText(char far *text);		/* 15E8:0125: at the cursor */
extern void writeAt(char column, char line, char far *text);	/* 15E8:033A: column or line 0: the cursor's */
extern void writeInColour(char column, char line, char far *text, char colour);	/* 15E8:014D */
extern void writeWithOptions(char column, char line, char far *text, unsigned options);	/* 15E8:0183: high byte the colour */
extern void rollPart(char from, char to, char down);	/* 160B:0000: moves lines by one; from 0: the first, to 0: the last */
extern void writeCells(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);	/* 15B6:002A */
extern void readCells(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);	/* 15B6:0020 */
extern void startLineDrawing(char line, char down);	/* 15B6:0284: for drawLine: the first line, and the direction */
extern void drawLine(char count, char far *text);	/* 15B6:031A: text and colours; the segment is a handle */
extern void stopLineDrawing(void);			/* 15B6:0394 */

/* ---- cursor */
extern unsigned cursorPlace(void);		/* 15E8:0000: in the page, from 1 */
extern void moveCursor(char column, char line);	/* 15E8:0024: 0 leaves the column or line */
extern int cursorShape(char kind);		/* 15B6:0405: the shape for setCursor */
extern void setCursor(int shape);		/* 15B6:04D4 */
extern int cursorNow(void);			/* 15B6:03AB: the shape */

/* ---- the screen itself */
extern void readScreen(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);	/* 0ED6:000C */
extern void writeScreen(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);	/* 0ED6:0017 */
extern void exchangeScreen(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);	/* 0ED6:0022 */
extern unsigned placeInPage(unsigned place);	/* 15B6:0550 */
extern unsigned placeOnScreen(unsigned place);	/* 1628:0000: the other way */
extern struct screens far *startPages(void far *kinds, int count);	/* 15DA:0561 */
extern void endPages(void);			/* 15DA:0518 */
extern struct screens far *savedScreens;		/* DS:A59A */

/* the characters of each kind of border */
struct borderKind { unsigned char leftTop, rightTop, leftBottom, rightBottom, across, down, leftTee, rightTee; };
extern struct borderKind borderKinds[8];	/* DS:131C */

#endif
