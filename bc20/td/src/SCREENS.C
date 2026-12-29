/* target: seg010 */
/* tprof: seg027 */
/* opts: -mm -O -d -Y -Z */
/* SCREENS.C: the debugger's screen and the program's. Either they are pages of one adapter, or on two adapters, or
   the contents are copied */
#include <dos.h>
#include "SCREEN.H"
#include "PROGRAM.H"
#include "MESSAGES.H"
#include "VIDEO.H"
#include "MOUSE.H"
#include "MENUS.H"
#include "VECTORS.H"
#include "WATCHES.H"

#define IRQ0_1		3			/* the timer and the keyboard */
#define BIOS_EQUIPMENT	(*(unsigned char far *)MK_FP(0x40, 0x10))
#define EQ_DISPLAY	0x30
#define EQ_MONO		0x30
#define EQ_COLOUR80	0x20
#define SMALL_CURSOR	0x507			/* first and last line of the cursor in characters of 8 lines */
#define MONO_CURSOR	0xB0C
#define COLOUR_CURSOR	0x607

rectangle ownScreen = { 0, 0, COLUMNS - 1, ROWS - 1 };
rectangle largestScreen = { 0, 0, COLUMNS - 1, ROWS - 1 };
unsigned screenSegment = 0;

/* does the debugger's screen have more than 25 lines? */
int far isTall(void)
{
	return heightOf(&ownScreen) != ROWS;
}

/* draw on the page that V shows */
void far pascal usePage(register videoState *v)
{
	screenSegment = v->segment + ((unsigned)(v->page * v->pageSize) >> 4);
}

/* from one screen to the other by changing the page or the adapter. 1 when the mode had to be set */
static int near pascal flipTo(videoState *from, register videoState *to)
{
	int modeSet = 0;
	register place *cursor;

	cursor = &to->cursors[to->page];
	BIOS_EQUIPMENT = BIOS_EQUIPMENT & ~EQ_DISPLAY | (to->colours == 0 ? EQ_MONO : EQ_COLOUR80);
	waitForRetrace = !allowSnow && to->snow;
	from->shape = getCursorShape();
	readVideo(from);
	modeSet = switchVideo(from, to);
	usePage(to);
	showPage(to->page);
	setCursorShape(to->shape);
	setCursor(to->page, cursor->row, cursor->column);
	return modeSet;
}

/* can the program's memory AT be changed? */
int far pascal isWritable(register address *at)
{
	char was, now;

	writeByte(at, ~(was = readByte(at)));
	now = readByte(at);
	writeByte(at, was);
	return (char)~was == now;
}

/* the member colours of the debugger's screen, but 1 for a CGA in a computer that may have a screen of one colour */
int far ownColours(void)
{
	_CL = own.displayCode;
	if (own.adapter & VA_CGA && (_CL == PC_COMPAQ || _CL == 0x20))
		return 1;
	return own.colours;
}

static void near pascal keepCursor(register videoState *v)
{
	WHOLE(v->cursors[v->page]) = getCursor(v->page);
}

/* the screen without the menu line and the last line */
void far pascal windowsArea(register rectangle *r)
{
	*r = ownScreen;
	r->top++;
	r->bottom--;
}

/* fill the screen behind the windows, and draw the last line */
void far clearDesktop(void)
{
	fillBuffer(own.cells, &largestScreen, CELLOF(colourSets->text | colourSets->background, desktopCharacter));
	drawKeyLine();
}

/* the debugger's screen on. SAVE: the state of the program's is kept */
void far pascal takeScreen(register int save)
{
	register int modeSet = 0;

	if (save == 0 || screenSwapping) {
		if (displayMode != DISPLAY_FLIP || !sameAdapter())
			videoToOwn(save);
		else
			modeSet = flipTo(&program, &own);
	}
	showScreen();
	if (modeSet) {
		programShown = 0;
		showMessage(&messages[MODE_SWITCHED]);
	}
}

void far showOwnScreen(void)
{
	register place *cursor;

	cursor = &program.cursors[program.page];
	keepCursor(&program);
	redrawAll();
	setCursor(program.page, cursor->row, cursor->column);
	takeScreen(1);
}

void far showProgramScreen(void)
{
	keepCursor(&own);
	if (screenSwapping) {
		if (displayMode == DISPLAY_SWAP || displayMode == DISPLAY_TWO || !sameAdapter())
			videoToProgram();
		else
			flipTo(&own, &program);
	}
}

/* for the DOS shell and at the end: the state that the debugger found, with an empty screen */
void far showStartScreen(void)
{
	unsigned char state = planeState;
	char mode = displayMode;
	char swapping = screenSwapping;
	register int adapter = own.adapter;

	planeState = planeState & 0xF0;
	usePage(&started);
	displayMode = DISPLAY_SWAP;
	screenSwapping = SWAP_ALWAYS;
	if (started.adapter != own.adapter) {
		restoreVideo(&program);
		own.adapter = started.adapter;
	}
	program = started;
	showProgramScreen();
	clearOnShell();
	showPage(program.page);
	setCursor(program.page, 0, 0);
	setCursorShape(program.shape);
	planeState = state;
	displayMode = mode;
	screenSwapping = swapping;
	own.adapter = adapter;
}

void far saveProgramScreen(void)
{
	if (displayMode == DISPLAY_SWAP)
		fromScreen(program.cells, &ownScreen);
}

void far saveOwnScreen(void)
{
	fromScreen(own.cells, &ownScreen);
}

void far clearOwnScreen(void)
{
	if (own.cells) {
		showCursor();
		placeCursor(&origin);
		fillBuffer(own.cells, &largestScreen, GREY_BLANK);
		showScreen();
	}
}

/* out of sight, below the last line */
void far parkCursor(void)
{
	setCursor(own.page, ownScreen.bottom + 1, 0);
}

void far pascal moveCursor(register place *p)
{
	setCursor(own.page, p->row, p->column);
}

void far pascal readCursor(register place *p)
{
	int at;

	at = getCursor(own.page);
	WHOLE(*p) = at;
}

void far maskKeyboard(void)
{
	if (!keyboardMasked) {
		keyboardMasked = 1;
		outportb(PIC_MASK, inportb(PIC_MASK) | IRQ0_1);
	}
}

void far unmaskKeyboard(void)
{
	keyboardMasked = 0;
	outportb(PIC_MASK, inportb(PIC_MASK) & ~IRQ0_1);
}

/* CELLS into the buffer, not on the screen */
void far pascal drawPart(int far *cells, register rectangle *r)
{
	copyPart(own.cells, &ownScreen, cells, r);
}

/* the screen without the menu line and the last one, out of the buffer. Nothing calls it */
void far showWindowsArea(void)
{
	rectangle r;

	windowsArea(&r);
	toScreen(own.cells + COLUMNS, &r);
}

void far showScreen(void)
{
	toScreen(own.cells, &ownScreen);
}

/* for findWindow(), which goes on because of the 0 */
static int far unzoom(register window *w, void *context)
{
	w->flags &= ~WF_ZOOMED;
	return 0;
}

/* set the mode again and draw everything, after ownScreen has changed. SMALL: characters of 8 lines */
void far setLines(register int small)
{
	int menus = menusOpen;
	int page = own.page;

	if (!mouseHidden) {
		hidePointer();
		mouseHidden++;
	}
	menusOpen = 0;
	own.realMode |= NO_CLEAR;
	changeMode(&own, &own);
	own.page = page;
	showPage(own.page);
	readVideo(&own);
	if (small)
		own.cursorShape = own.shape = SMALL_CURSOR;
	else if (own.mode == MONO_MODE)
		own.cursorShape = own.shape = MONO_CURSOR;
	else
		own.cursorShape = own.shape = COLOUR_CURSOR;
	setCursorShape(own.cursorShape);
	ownScreen.bottom = own.lastRow;
	usePage(&own);
	findWindow(unzoom, 0);
	redraw = 1;
	drawMenuLine();
	showScreen();
	if (currentWindow)
		markLine(currentWindow, PM_SHOW);
	menusOpen = menus;
	drawState();
	setMouseLimits();
}

/* 25 lines */
void far setFewLines(void)
{
	resizing = 1;
	ownScreen.bottom = ROWS - 1;
	own.rows = heightOf(&ownScreen);
	setLines(0);
	resizeWatches(&ownScreen);
	fitAllWindows();
	resizing = 0;
}

int far canBeTall(void)
{
	return heightOf(&largestScreen) != ROWS;
}

/* 43 or 50 lines; 0 if the adapter cannot do it */
int far setManyLines(void)
{
	if (canBeTall()) {
		resizing = 1;
		ownScreen.bottom = largestScreen.bottom;
		own.rows = heightOf(&ownScreen);
		setLines(1);
		resizeWatches(&ownScreen);
		resizing = 0;
		return 1;
	}
	return 0;
}
