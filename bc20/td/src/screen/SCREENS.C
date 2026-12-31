/* target: seg010 */
/* tprof: seg027 */
/* tdw: seg023_0D1C */
/* td286: seg082 */
/* td286 bc30: seg086 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg032 */
/* tdw bc30: seg028_0DD0 */
/* tprofw bc30: seg024_0000 */
/* td bc30: seg010 */
/* SCREENS.C: the debugger's screen and the program's. They are on two adapters, or they are pages of one adapter, or there is one
   screen and the contents are copied (DISPLAY_). showOwnScreen() and showProgramScreen() change between them. The debugger draws
   in a buffer, ourScreen.cells, and showScreen() brings it to the screen. The characters of frames and lines are here, too */
#include <dos.h>
#include "SCREEN.H"
#include "PROGRAM.H"
#include "MESSAGES.H"
#include "VIDEO.H"
#include "MOUSE.H"
#include "MENUS.H"
#include "COMMANDS.H"
#include "VECTORS.H"
#include "WATCHES.H"
#include "WINDOWS.H"
#ifdef TDW
#include "WINAPI.H"
#include "WINDEBUG.H"
#include "WINSELF.H"

/* the library's functions, not the instructions */
#undef inportb
#undef outportb

#define MONO_SEGMENT	0xB000
#endif

#if defined(BC30) && defined(INSTALLER)
#undef inportb
#undef outportb
#endif

/* variables that the headers declare */
static char irqOff;			/* the interrupts of the timer and the keyboard are masked, see maskKeyboard() */
char resizing, waitRetrace;

#define TIMER_AND_KEYBOARD 3			/* their bits in the mask of the interrupt controller */
#ifdef TD286
#include "PROTECT.H"
#define BIOS_SEGMENT	selectorFor(BIOS_DATA)
#else
#define BIOS_SEGMENT	0x40
#endif
#define BIOS_EQUIPMENT	(*(unsigned char far *)MK_FP(BIOS_SEGMENT, BD_EQUIPMENT))

rectangle ownScreen = { 0, 0, COLUMNS - 1, ROWS - 1 };
rectangle largestScreen = { 0, 0, COLUMNS - 1, ROWS - 1 };
unsigned screenSegment = 0;
#if defined(BC30) && defined(TD286)
unsigned screenParagraph = 0;		/* the same for real mode; nothing reads it */
#endif

/* ---- the characters of frames and lines, and how lines are joined where they meet */
unsigned char lineArrow = 0x10;		/* marks the line where the program stands */
unsigned char verticalLine = 0xB3;
unsigned char horizontalLine = 0xC4;
unsigned char topLeftCorner = 0xDA, bottomLeftCorner = 0xC0, topRightCorner = 0xBF, bottomRightCorner = 0xD9;
unsigned char doubleTopLeft = 0xC9;
unsigned char unusedCharacter = 4;	/* nothing looks at it */
char arrowCharacter = 0xF9;		/* marks a text that was cut */

/* the frames, from WB_BLANK on: each has its cells in the order of a boxCells */
unsigned char borders[][8] = {
	{ ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ' },
	{ 0xDA, 0xC4, 0xBF, 0xB3, 0xD9, 0xC4, 0xC0, 0xB3 },
	{ 0xC9, 0xCD, 0xBB, 0xBA, 0xBC, 0xCD, 0xC8, 0xBA }
};

/* from FIRST_LINE (B3h) on: a double line for a single one, and the other way round; 0 where there is none */
unsigned char otherLines[40] = {
	0xBA, 0xB6, 0, 0xB4, 0, 0, 0, 0xB3,
	0xBF, 0xD9, 0, 0, 0xBB, 0xC8, 0xCF, 0xD1,
	0xC7, 0xCD, 0, 0, 0xC3, 0xC0, 0xDA, 0,
	0, 0, 0xC4, 0, 0xC1, 0, 0xC2, 0,
	0, 0, 0, 0, 0, 0, 0xBC, 0xC9
};

/* the single line that goes the ways of the number: GOES_UP and so on, added */
unsigned char lineOfWays[16] = {
	0, 0, 0, 0, 0, 0, 0, 0xC3,
	0, 0, 0, 0xC1, 0, 0xB4, 0xC2, 0xC5
};

/* from FIRST_LINE on: the ways of a line; 0 for a double one and for a corner */
unsigned char lineWays[19] = {
	GOES_UP | GOES_DOWN, GOES_UP | GOES_DOWN | GOES_LEFT, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, GOES_UP | GOES_RIGHT | GOES_LEFT, GOES_RIGHT | GOES_DOWN | GOES_LEFT,
	GOES_UP | GOES_RIGHT | GOES_DOWN, GOES_RIGHT | GOES_LEFT, GOES_UP | GOES_RIGHT | GOES_DOWN | GOES_LEFT
};

/* does the debugger's screen have more than 25 lines? */
int far isTall(void)
{
	return heightOf(&ownScreen) != ROWS;
}

/* from now on the page that V shows is drawn on */
void far pascal usePage(videoState *v)
{
#if defined(TDW)
#ifdef BC30
	if (hasVideoDll()) {
		if ((screenSegment = videoTextSelector(displayMode == DISPLAY_TWO)) != 0)
			return;
		screenSegment = videoTextSelector(0);
	} else
#endif
	if (displayMode == DISPLAY_TWO)
		screenSegment = lowSelector(MONO_SEGMENT);
	else
		screenSegment = lowSelector(v->segment);
#elif defined(BC30) && defined(TD286)
	screenParagraph = v->segment + ((unsigned)(v->page * v->pageSize) >> 4);
	screenSegment = selectorFor(screenParagraph);
#elif defined(TD286)
	screenSegment = selectorFor(v->segment + ((unsigned)(v->page * v->pageSize) >> 4));
#else
	screenSegment = v->segment + ((unsigned)(v->page * v->pageSize) >> 4);
#endif
}

/* from one screen to the other by changing the page or the adapter. 1 when the mode had to be set */
static int near pascal flipTo(videoState *from, videoState *to)
{
	int modeSet = 0;
	place *cursor;

	cursor = &to->cursors[to->page];
#if defined(BC30) && defined(TDW)
	if (hasVideoDll()) {
		if (to == &ourScreen)
			videoDebuggerScreen();
		else
			videoWindowsScreen();
		return 1;
	}
#endif
	BIOS_EQUIPMENT = BIOS_EQUIPMENT & ~EQ_DISPLAY | (to->colours == 0 ? EQ_MONO : EQ_COLOUR80);
	waitRetrace = !allowSnow && to->snow;
	from->shape = getCursorShape();
	readVideo(from);
	modeSet = switchVideo(from, to);
	usePage(to);
	showPage(to->page);
	setCursorShape(to->shape);
	setCursor(to->page, cursor->row, cursor->column);
	return modeSet;
}

#ifndef INSTALLER
/* Can the program's memory AT be changed? It tries */
int far pascal isWritable(address *at)
{
	char was, now;

	writeByte(at, ~(was = readByte(at)));
	now = readByte(at);
	writeByte(at, was);
	return (char)~was == now;
}
#endif

/* the member colours of the debugger's screen, but 1 for the CGA of a Compaq, which may have a monitor of one colour */
int far ownColours(void)
{
#if defined(BC30) && defined(TDW)
	if (hasVideoDll())
		return videoIsColour() ? 2 : 1;
#endif
	_CL = ourScreen.computer;
	if (ourScreen.adapter & VA_CGA && (_CL == PC_COMPAQ || _CL == 0x20))	/* IDADAPT.ASM never gives 20h */
		return 1;
	return ourScreen.colours;
}

/* the BIOS moves the cursor of a page, and does not tell V */
static void near pascal keepCursor(videoState *v)
{
	WHOLE(v->cursors[v->page]) = getCursor(v->page);
}

/* the screen without the menu line and the last line */
void far pascal windowsArea(rectangle *r)
{
	*r = ownScreen;
	r->top++;
	r->bottom--;
}

/* fills the screen behind the windows, and draws the last line */
void far clearDesktop(void)
{
	fillBuffer(ourScreen.cells, &largestScreen, CELLOF(colourSets->text | colourSets->background, desktopCharacter));
	drawTopLine();
}

/* the debugger's screen on. SAVE: the state of the program's is kept */
void far pascal takeScreen(int save)
{
	int modeSet = 0;

	if (save == 0 || screenSwapping) {
		if (displayMode != DISPLAY_FLIP || !sameAdapter())
			videoToOwn(save);
		else
			modeSet = flipTo(&screenOfProgram, &ourScreen);
	}
	showScreen();
	if (modeSet) {
		programShown = 0;
		showMessage(&messages[MODE_SWITCHED]);
	}
}

/* the debugger's screen, drawn anew where that is needed */
void far showOwnScreen(void)
{
	place *cursor;

	cursor = &screenOfProgram.cursors[screenOfProgram.page];
	keepCursor(&screenOfProgram);
	redrawAll();
	setCursor(screenOfProgram.page, cursor->row, cursor->column);
#if defined(BC30) && defined(TDW)
	hideWindowsPointer();
	if (hasVideoDll()) {
		flipTo(&screenOfProgram, &ourScreen);
		showScreen();
	} else
#endif
	takeScreen(1);
}

void far showProgramScreen(void)
{
	keepCursor(&ourScreen);
	if (screenSwapping) {
		if (displayMode == DISPLAY_SWAP || displayMode == DISPLAY_TWO || !sameAdapter())
			videoToProgram();
		else
			flipTo(&ourScreen, &screenOfProgram);
#if defined(BC30) && defined(TDW)
		giveWindowsPointer();
#endif
	}
}

/* for the DOS shell and at the end: the state that the debugger found, with an empty screen */
void far showStartScreen(void)
{
	unsigned char state = egaPlanes;
	char mode = displayMode;
	char swapping = screenSwapping;
	int adapter = ourScreen.adapter;

#ifdef TDW
	if (displayMode == DISPLAY_TWO)
		return;
#endif
	egaPlanes &= 0xF0;
	usePage(&firstVideo);
	displayMode = DISPLAY_SWAP;
	screenSwapping = SWAP_ALWAYS;
	if (firstVideo.adapter != ourScreen.adapter) {
		restoreVideo(&screenOfProgram);
		ourScreen.adapter = firstVideo.adapter;
	}
	screenOfProgram = firstVideo;
	showProgramScreen();
	clearOnShell();
	showPage(screenOfProgram.page);
	setCursor(screenOfProgram.page, 0, 0);
	setCursorShape(screenOfProgram.shape);
	egaPlanes = state;
	displayMode = mode;
	screenSwapping = swapping;
	ourScreen.adapter = adapter;
}

void far saveProgramScreen(void)
{
	if (displayMode == DISPLAY_SWAP)
		fromScreen(screenOfProgram.cells, &ownScreen);
}

void far saveOwnScreen(void)
{
	fromScreen(ourScreen.cells, &ownScreen);
}

void far clearOwnScreen(void)
{
	if (ourScreen.cells) {
		showCursor();
		placeCursor(&origin);
		fillBuffer(ourScreen.cells, &largestScreen, GREY_BLANK);
		showScreen();
	}
}

/* out of sight, below the last line */
void far parkCursor(void)
{
	setCursor(ourScreen.page, ownScreen.bottom + 1, 0);
}

void far pascal moveCursor(place *p)
{
	setCursor(ourScreen.page, p->row, p->column);
}

void far pascal readCursor(place *p)
{
	int at;

	at = getCursor(ourScreen.page);
	*p = *(place *)&at;
}

void far maskKeyboard(void)
{
	if (!irqOff) {
		irqOff = 1;
		outportb(PIC_MASK, inportb(PIC_MASK) | TIMER_AND_KEYBOARD);
	}
}

void far unmaskKeyboard(void)
{
	irqOff = 0;
	outportb(PIC_MASK, inportb(PIC_MASK) & ~TIMER_AND_KEYBOARD);
}

/* puts CELLS into the buffer, not on the screen */
void far pascal drawPart(int far *cells, rectangle *r)
{
	copyPart(ourScreen.cells, &ownScreen, cells, r);
}

/* the screen without the menu line and the last one, out of the buffer. Only the installers call it */
void far showWindowsArea(void)
{
	rectangle r;

	windowsArea(&r);
	toScreen(ourScreen.cells + COLUMNS, &r);
}

void far showScreen(void)
{
	toScreen(ourScreen.cells, &ownScreen);
}

/* for findWindow(), which goes on because of the 0 */
static int far unzoom(window *w, void *context)
{
	w->flags &= ~WF_ZOOMED;
	return 0;
}

/* sets the mode again and draws everything, after ownScreen has changed. SMALL: with characters of 8 lines */
void far setLines(int small)
{
	int menus = menusOpen;
	int page = ourScreen.page;

	if (!mouseHidden) {
		hidePointer();
		mouseHidden++;
	}
	menusOpen = 0;
#if defined(BC30) && defined(TDW)
	if (hasVideoDll()) {
		videoSetSize(small);
		if (small)
			ownScreen.bottom = videoBigSize() - 1;
	} else {
#endif
	ourScreen.realMode |= NO_CLEAR;
	changeMode(&ourScreen, &ourScreen);
	showPage(ourScreen.page = page);
	readVideo(&ourScreen);
	if (small)
		ourScreen.cursorShape = ourScreen.shape = SMALL_CURSOR;
	else if (ourScreen.mode == MONO_MODE)
		ourScreen.cursorShape = ourScreen.shape = MONO_CURSOR;
	else
		ourScreen.cursorShape = ourScreen.shape = COLOUR_CURSOR;
	setCursorShape(ourScreen.cursorShape);
	ownScreen.bottom = ourScreen.lastRow;
#if defined(BC30) && defined(TDW)
	}
#endif
	usePage(&ourScreen);
	findWindow(unzoom, 0);
	redraw = 1;
	drawHintLine();
	showScreen();
	if (frontWindow)
		markLine(frontWindow, PM_SHOW);
	menusOpen = menus;
	drawState();
	setMouseLimits();
}

/* the debugger's screen gets 25 lines */
void far setFewLines(void)
{
	resizing = 1;
	ownScreen.bottom = ROWS - 1;
	ourScreen.rows = heightOf(&ownScreen);
	setLines(0);
	resizeWatches(&ownScreen);
	fitAllWindows();
	resizing = 0;
}

int far canBeTall(void)
{
	return heightOf(&largestScreen) != ROWS;
}

/* the debugger's screen gets 43 or 50 lines; 0 if the adapter cannot do it */
int far setManyLines(void)
{
	if (canBeTall()) {
		resizing = 1;
		ownScreen.bottom = largestScreen.bottom;
		ourScreen.rows = heightOf(&ownScreen);
		setLines(1);
		resizeWatches(&ownScreen);
		resizing = 0;
		return 1;
	}
	return 0;
}
