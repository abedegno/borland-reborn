/* B1.H: package B1: the two screens, rectangles of cells, the cursor, and the video state */
#ifndef B1_H
#define B1_H

/* ---- cells: a character with its colour above it, as in the screen's memory */
#define COLUMNS		80
#define ROWS		25
#define CELL(colour, c)	(((colour) << 8) + (c))		/* for a constant character; CELLOF of B5.H for a variable */
#define GREY_BLANK	0x720

/* ---- places and rectangles. Both corners of a rectangle belong to it. The code often handles a place, or a
   corner, as one int, with the row in the high byte: so two places are added, too */
typedef struct {
	char column, row;
} place;
#define WHOLE(p)	(*(int *)&(p))			/* a place as one int */
#define FIRST(r)	(*(int *)&(r)->left)		/* the corners of a rectangle */
#define LAST(r)		(*(int *)&(r)->right)

/* the characters and colours of a box, in the order in which drawBox() uses them */
typedef struct {
	int topLeft, top, topRight, right, bottomRight, bottom, bottomLeft, left;
} boxCells;

/* RECTS.C (seg031). A buffer has the cells of the rectangle AREA, row by row. PART is measured from the
   same origin as AREA, and AT is counted from the corner of AREA */
void far pascal fillBuffer(int far *buffer, rectangle *area, int cell);
void far pascal fillPart(int far *buffer, rectangle *area, rectangle *part, int cell);
void far pascal colourPart(int far *buffer, rectangle *area, rectangle *part, char colour);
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

/* ---- COVERED.C (seg012): memory for what the windows show. An area is a number from 1 on, 0 is none */
unsigned char far pascal takeArea(int cells);
void far pascal freeArea(unsigned char area, int cells);
void far * far pascal areaAt(unsigned char area);

/* ---- BLIT.C (seg014): between a buffer and the screen */
void far showMouseAgain(void);
void far pascal toScreen(int far *cells, rectangle *r);
void far pascal fromScreen(int far *cells, rectangle *r);

/* ---- CURSTATE.C (seg035): where the cursor is, the state at the end of the menu line, and which screen shows */
void far showState(void);
void far cursorOff(void);
int far hideCursor(void);
void far showCursor(void);
int far cursorIsShown(void);
void far pascal setCursorShown(int show);
void far pascal placeCursor(place *p);
void far pascal getPlace(place *p);
void far pascal cellToScreen(int cell, place *at);
void far pascal borderToScreen(int *cells, rectangle *area, place *at, int save);
void far giveScreen(void);
void far giveScreenIfNeeded(void);
void far takeScreenBack(void);
extern char cursorShown;
extern char programShown;		/* the program's screen is on */
extern place origin;			/* 0, 0 */

/* ---- what the BIOS, and a look at the adapter, say of a screen. A3.H uses this, and has more of the flags */
typedef struct {
	unsigned adapter;		/* VA_: the one in use */
	unsigned display;		/* VD_ */
	unsigned otherAdapter;		/* the same of a second adapter, or 0 */
	unsigned otherDisplay;
	int equipment;			/* 0040:0010 */
	/* 30 bytes from 0040:0049 on */
	unsigned char mode;
	int columns;
	int pageSize;
	unsigned pageStart;
	place cursors[8];		/* for each page */
	int cursorShape;
	unsigned char page;
	int port;			/* the CRT controller's index register */
	char modeRegister;
	char palette;
	/* 12 bytes from 0040:0084 on */
	char lastRow;
	int characterHeight;
	unsigned char egaInfo;		/* 0040:0087 */
	char unknown2C[8];
	/* found out by seg030 */
	unsigned segment;		/* of the screen's memory */
	unsigned char realMode;		/* the mode, but some modes of EGA cards have a number of their own; NO_CLEAR */
	unsigned char rows;
	int shape;			/* the cursor's */
	unsigned scanLines;
	unsigned char colours;		/* 0: a monochrome adapter; 1: a mode without colours; 2: colours */
	unsigned char displayCode;	/* the computer: A3.H's PC_ */
	char snow;			/* a CGA that shows snow unless one waits for the retrace */
	int far *cells;			/* where the screen is kept while it is not shown */
} videoState;
#define VA_MDA		1
#define VA_CGA		2
#define VA_EGA		4
#define VA_MCGA		8
#define VA_VGA		0x10
#define VA_SPECIAL	0x20		/* A3.H's VA_ATI */
#define VD_MONO		1
#define NO_CLEAR	0x80		/* in realMode: the BIOS is to leave the screen's memory as it is */
#define MONO_MODE	7

extern videoState program, own;		/* the program's screen and the debugger's */
extern videoState started;		/* the screen as it was when the debugger started */

/* ---- SCREENS.C (seg010); more of it is in TD.H */
int far isTall(void);
int far pascal isWritable(address *at);
int far ownColours(void);
void far pascal windowsArea(rectangle *r);
void far clearDesktop(void);
void far pascal takeScreen(int save);
void far showStartScreen(void);
void far saveProgramScreen(void);
void far clearOwnScreen(void);
void far parkCursor(void);
void far pascal moveCursor(place *p);
void far pascal readCursor(place *p);
void far maskKeyboard(void);
void far unmaskKeyboard(void);
void far pascal drawPart(int far *cells, rectangle *r);
void far showWindowsArea(void);
void far showScreen(void);
void far setLines(int small);		/* cdecl */
void far setFewLines(void);
int far canBeTall(void);
int far setManyLines(void);

extern rectangle ownScreen;		/* the debugger's */
extern rectangle largestScreen;		/* the same with as many lines as the adapter can show */
extern unsigned screenSegment;		/* of the page that shows */
extern char waitForRetrace;		/* or there is snow */
extern char keyboardMasked;
extern char resizing;			/* the number of lines is being changed */
extern char mouseHidden;		/* by BLIT.C, for the time of a copy */

/* ---- VIDEO.C (seg029): saves and restores the state of the adapter */
void far dropPalettes(void);
void far keepEgaPalette(void);
void far pascal videoToOwn(int save);
void far videoToProgram(void);
void far clearOnShell(void);
int far sameAdapter(void);
void far resetProgramScreen(void);
void far pascal usePage(videoState *v);	/* SCREENS.C */
void far pascal setBiosData(videoState *v);
void far pascal readVideo(videoState *v);
void far pascal changeMode(videoState *from, videoState *to);
int far pascal switchVideo(videoState *from, videoState *to);
void far pascal restoreVideo(videoState *v);

/* CURSOR.C, which TD.H does not have */
void far pascal setCursor(int page, int row, int column);
int far pascal getCursor(int page);
void far pascal showPage(int page);
void far pascal setCursorShape(int lines);
int far getCursorShape(void);

/* ---- of other packages. symbols.tsv has names for these three that do not fit what they are */
#define linkOpen programLoaded
					/* A4: the link to TDREMOTE is open */
#define menusOpen	programRuns	/* ovr076 counts the open menus here */
#define boxShows	largeReserve
extern char linkOpen;
extern char menusOpen;
extern char boxShows;			/* the kind of the box that shows: BOX_, 0 for none */
#define BOX_PROMPT	1		/* inferred */
#define BOX_MESSAGE	2
extern char redraw;			/* 90ABh: 0 stops drawing */
extern char screenSwapping;		/* SWAP_ */
#define SWAP_NONE	0
#define SWAP_SMART	1
#define SWAP_ALWAYS	2
extern char displayMode;		/* DISPLAY_ */
#define DISPLAY_TWO	0		/* the debugger has a screen of its own */
#define DISPLAY_FLIP	1		/* both have pages of one adapter */
#define DISPLAY_SWAP	2		/* one screen, whose contents are copied */

void far pascal farMemmove(void far *to, void far *from, unsigned n);		/* seg023, as in A3.H */
void far pascal farFillWords(void far *to, int value, unsigned n);
void far pascal setState(char state);	/* seg009_036E: at the right of the menu line. STATE_ */
#define STATE_READY	0
#define STATE_WAIT	1
#define STATE_RECORDING	2
#define STATE_RUNNING	3
#define STATE_MENU	4
#define STATE_PROMPT	5
#define STATE_ERROR	6
#define STATE_MOVE_RESIZE 7
#define STATE_MOVE	8
#define STATE_HELP	9
#define STATE_STATUS	10
#define STATE_PLAYBACK	11
#define STATE_READY_TASKS 12		/* "READY...": ready, while tasks run in the background */
void far drawMenuLine(void);		/* seg009_0333 */
void far drawState(void);		/* seg009_0391 */
void far initMouse(void);		/* seg019_01E2 */
void far showPointer(void);		/* seg019_02F2 */
void far hidePointer(void);		/* seg019_0303 */
void far setMouseLimits(void);		/* seg019_034B: the pointer cannot leave the screen */
void far programMouse(void);		/* seg019_09C9: back to the state in which the program had the mouse */
void far keepProgramMouse(void);	/* seg019_0A1F */
void far drawKeyLine(void);		/* ovr103_09F0: the last line, which explains the function keys */
void far pascal resizeWatches(rectangle *screen);	/* ovr176_01AE: tiled windows for another number of lines */
void far fitAllWindows(void);		/* ovr106_0921: move and shorten the windows so that they are on the screen */

/* the message boxes: a text, and the number of its help */
typedef struct {
	char far *text;
	int help;
} message;
extern message far messages[];		/* seg348 */
#define NOT_ENOUGH_MEMORY	16
#define MODE_SWITCHED		20	/* "Video mode switched while flipping pages" */
void far showMessage(message far *m, ...);	/* ovr170_019A */
#endif
