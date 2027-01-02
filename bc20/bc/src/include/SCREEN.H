/* SCREEN.H: the text pages of the screen library, a part of which is always in memory,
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
#ifndef TC101
	unsigned bottomShadow, rightShadow;				/* pages */
#endif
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
extern unsigned openPage(char left, char top, char right, char bottom, char border, char borderColour, char colour, char cursor, char withBlock, char swappable);	/* on top and in use, not shown yet; NO_PAGE: no memory */
extern void closePage(void);
extern unsigned usePage(unsigned page);		/* returns the one before */
extern unsigned currentPage(void);
extern struct page far *pageRecord(void);
/* what the library knows of the screen; the IDE reads only the rows. PAGES.INC has all of it */
struct screens {
	char notRead[0x14];
	unsigned char columns, rows;
};

extern unsigned pageOfCursor(void);		/* the highest one that is shown */
extern unsigned pageAt(unsigned at, unsigned far *place);	/* the page under a place, from 1; the place in it, border 0, text from 1 */
/* the page that keys and clicks are for */
#ifdef TC101
#define frontPage	pageOfCursor
#else
#define frontPage	currentPage
#endif
extern int pageError(void);			/* the last error, 0 for none */
extern int takePageError(void);			/* and forgets it */
extern void showPage(char withText);		/* 0: the screen stays as it is, and somebody writes the text */
extern void hidePage(char keep);		/* 0: the text is lost */
extern void raisePage(char draw);		/* over all others; 0: as for showPage */
extern void putOver(unsigned lowerPage);	/* the page in use, which is hidden, directly over another one */
extern void movePage(char direction, char distance);
extern void movePageEdge(char edge, char amount);	/* outwards, or inwards when negative */
extern void castAShadow(char colour);
extern void closeBothShadows(void);
#ifdef BC30
extern void takeMouseAway(void);		/* hides the mouse pointer until bringMouseBack(), so that the pages need not do it each time */
extern void bringMouseBack(void);
#endif

/* ---- border and text */
extern void setBorder(char kind, char colour);
extern void setTitle(char far *title, char colour);
extern char setColour(char colour, char repaint);	/* returns the old one */
extern int setWriteOptions(int options);	/* likewise */
extern void clearPage(void);
extern void typeText(char far *text);		/* at the cursor */
extern void writeAt(char column, char line, char far *text);	/* column or line 0: the cursor's */
extern void writeInColour(char column, char line, char far *text, char colour);
extern void writeWithOptions(char column, char line, char far *text, unsigned options);	/* high byte the colour */
extern void rollPart(char from, char to, char down);	/* moves lines by one; from 0: the first, to 0: the last */
extern void writeCells(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);
extern void readCells(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);
extern void startLineDrawing(char line, char down);	/* for drawLine: the first line, and the direction */
extern void drawLine(char count, char far *text);	/* text and colours; the segment is a handle */
extern void stopLineDrawing(void);

/* ---- cursor */
extern unsigned cursorPlace(void);		/* in the page, from 1 */
extern void moveCursor(char column, char line);	/* 0 leaves the column or line */
extern int cursorShape(char kind);		/* the shape for setCursor */
extern void setCursor(int shape);
extern int cursorNow(void);			/* the shape */

/* ---- the screen itself */
extern void readScreen(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);
extern void writeScreen(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);
extern void exchangeScreen(unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, void far *cells, char onlyCharacters);
extern unsigned placeInPage(unsigned place);
extern unsigned placeOnScreen(unsigned place);	/* the other way */
extern struct screens far *startPages(void far *kinds, int count);
extern void endPages(void);
extern struct screens far *pagesLibrary;

/* the characters of each kind of border */
struct borderKind { unsigned char leftTop, rightTop, leftBottom, rightBottom, across, down, leftTee, rightTee; };
extern struct borderKind borderKinds[8];

#endif
