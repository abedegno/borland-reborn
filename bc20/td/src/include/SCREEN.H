/* SCREEN.H: the screen as cells, rectangles of cells, what the windows cover, the two screens and the cursor */
#ifndef SCREEN_H
#define SCREEN_H

#include "TD.H"

/* ---- cells: a character with its colour above it, as in the screen's memory */
#define COLUMNS		80
#define ROWS		25
#define CELL(colour, c)		(((colour) << 8) + (c))		/* for a constant character */
#define CELLOF(colour, c)	((c) + ((colour) << 8))		/* for a character that is a variable: the compiler makes other code of it */
#define GREY_BLANK	0x720			/* a blank of an empty DOS screen */

/* the characters and colours of a box, in the order in which drawBox() uses them */
typedef struct {
	int topLeft, top, topRight, right, bottomRight, bottom, bottomLeft, left;
} boxCells;

/* RECTS.C. A buffer has the cells of the rectangle AREA, row by row. PART is measured from the
   same origin as AREA, and AT is counted from the corner of AREA */
void far pascal fillBuffer(int far *buffer, rectangle *area, int cell);
void far pascal fillPart(int far *buffer, rectangle *area, rectangle *part, int cell);
void far pascal colourPart(int far *buffer, rectangle *area, rectangle *part, int colour);
void far pascal copyPart(int far *buffer, rectangle *area, int far *from, rectangle *part);
int far pascal widthOf(rectangle *r);
int far pascal heightOf(rectangle *r);
int far pascal cellsOf(rectangle *r);
void far pascal putColumn(int far *buffer, rectangle *area, place *at, int cell, int n);
void far pascal putRow(int far *buffer, rectangle *area, place *at, int cell, int n);
void far pascal putCell(int far *buffer, rectangle *area, place *at, int cell);
int far pascal getCell(int far *buffer, rectangle *area, place *at);
void far pascal drawBox(int far *buffer, rectangle *area, boxCells *cells);
void far pascal keepInside(rectangle *r);
void far pascal subtractPlace(rectangle *to, rectangle *r, place *origin);
void far pascal addPlace(rectangle *to, rectangle *r, place *origin);
int far pascal limitPlace(place *p, rectangle *r);
void far pascal moveRectangle(rectangle *r, place *to);
int far pascal isInside(rectangle *r, place *p);
void far pascal centreRectangle(rectangle *r, int width, int height);
void far pascal placeAtCursor(rectangle *r, place *size);

/* ---- CELLMEM.C: memory for what the windows show. An area is a number from 1 on, 0 is none */
unsigned char far pascal takeArea(int cells);
void far pascal freeArea(unsigned char area, int cells);
void far * far pascal areaAt(unsigned char area);

/* ---- BLIT.C: between a buffer and the screen */
void far showMouseAgain(void);		/* the pointer, which the other two have hidden */
void far pascal toScreen(int far *cells, rectangle *r);
void far pascal fromScreen(int far *cells, rectangle *r);

/* ---- CURSTATE.C: where the cursor is, the state at the end of the menu line, and which screen shows */
void far showState(void);
void far cursorOff(void);
int far hideCursor(void);		/* gives back whether it was shown, for setCursorShown() */
void far showCursor(void);
int far cursorIsShown(void);
void far pascal setCursorShown(int show);
void far pascal placeCursor(place *p);
void far pascal getPlace(place *p);
void far pascal cellToScreen(int cell, place *at);
void far pascal borderToScreen(int *cells, rectangle *area, place *at, int save);
#ifdef TDW
void far restoreOwnMode(void);		/* 0022:1B10: the mode and the page of the debugger, without clearing the screen */
#endif
void far giveScreen(void);
#ifdef PROFILER
void far advanceCursorPlace(void);	/* the next window, which begins at the cursor, begins one place further */
#endif
void far giveScreenIfNeeded(void);
void far takeScreenBack(void);
extern char cursorShown;
extern char programShown;		/* the program's screen is on */
extern place origin;			/* 0, 0 */
void far saveOwnScreen(void);
void far showProgramScreen(void);
void far showOwnScreen(void);

/* ---- SCREENS.C */
int far isTall(void);
int far pascal isWritable(address *at);
int far ownColours(void);		/* as videoState.colours */
void far pascal windowsArea(rectangle *r);
void far clearDesktop(void);
void far pascal takeScreen(int save);
void far showStartScreen(void);
void far saveProgramScreen(void);
void far clearOwnScreen(void);
void far parkCursor(void);
void far pascal moveCursor(place *p);
void far pascal readCursor(place *p);
void far maskKeyboard(void);		/* the interrupts of the timer and the keyboard off, and on again */
void far unmaskKeyboard(void);
void far pascal drawPart(int far *cells, rectangle *r);	/* only into the buffer */
void far showWindowsArea(void);
void far showScreen(void);		/* from the buffer */
void far setLines(int small);
void far setFewLines(void);
int far canBeTall(void);
int far setManyLines(void);

extern rectangle ownScreen;		/* the debugger's */
extern rectangle largestScreen;		/* the same with as many lines as the adapter can show */
extern unsigned screenSegment;		/* of the page that shows */
extern char waitRetrace;		/* or there is snow */
extern char irqOff;			/* the interrupts of the timer and the keyboard are masked, see maskKeyboard() */
extern char resizing;			/* the number of lines is being changed */
#ifdef TDW
extern char drawingPointer;		/* MOUSE.C draws or erases the pointer: it is not to be hidden for that */
#endif
extern char mouseHidden;		/* the pointer is off, because something is copied to the screen */

/* ---- SCRNINIT.C */
void far beginOwnScreen(void);
int far initScreen(void);		/* gives the monitor: VD_ */
void far freeScreens(void);

/* ---- CURSOR.C */
void far pascal setCursor(int page, int row, int column);
int far pascal getCursor(int page);
void far pascal showPage(int page);
void far pascal setCursorShape(int lines);
int far getCursorShape(void);

#define redraw		drawEverything
extern char redraw;			/* the windows have to be drawn anew; until then they are not brought to the screen one by one */

/* ---- how the two screens share the adapter */
extern char screenSwapping;		/* SWAP_ */
#define SWAP_NONE	0
#define SWAP_SMART	1
#define SWAP_ALWAYS	2
extern char displayMode;		/* DISPLAY_ */
#define DISPLAY_TWO	0		/* the debugger has a screen of its own */
#define DISPLAY_FLIP	1		/* both have pages of one adapter */
#define DISPLAY_SWAP	2		/* one screen, whose contents are copied */

extern unsigned char desktopCharacter;

#endif
