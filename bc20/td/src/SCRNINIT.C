/* target: ovr116 */
/* tprof: ovr139 */
/* opts: -mm -O -d -Z -Y -B -Tm5 */
/* SCRNINIT.C: decides at the start how the debugger and the program share the screen, and gets the memory for it */
#include <dos.h>
#include "VIDEO.H"
#include "VECTORS.H"
#include "CONFIG.H"
#include "TOOLS.H"
#include "TEXTS.H"

#define CELL_BYTES(lines)	((lines) * COLUMNS * 2)
#define PLANE_BYTES	0x2000		/* what savePlane() saves */
#define ALL_LINES	25		/* what every adapter has */
#define EGA_LINES	43
#define VGA_LINES	50
#define EQ_MONO		0x10		/* 20h is 80 columns in colour, 30h is the MDA */
#define MONITOR_MEMORY	0x2C		/* gives memory of its own in DX:CX */

unsigned screenBytes;

char hasOther;			/* two adapters. Never used */
char pagesFlip;			/* the adapter has pages */

/* what chooseMode() does next */
#define ANY_MODE	0xFF
int nextMode;
int secondTried;

char pagesOff = 1;				/* SCRNINIT.C clears it, and nothing uses it */
char unknown38A9[7] = { 0x2C, 0x28, 0x2D, 0x29, 0, 0, 0 };	/* nothing was found that uses it */
unsigned char modes[] = { 0x29, 0x03, 0x02, 0x07, 0x02 };	/* the video modes that the configuration can choose, by chosenMode; 0 means to find it out */

static void near readScreen(void)
{
	readVideo(&ourScreen);
	movmem(&ourScreen, &firstVideo, sizeof(videoState));
	movmem(&ourScreen, &screenOfProgram, sizeof(videoState));
}

/* memory for the characters of both screens, for the colours and for the characters' shapes */
static void near takeMemory(void)
{
	register unsigned colourBytes, planeBytes;

	screenBytes = planeBytes = colourBytes = 0;
	switch (ourScreen.adapter & (VA_MDA | VA_CGA | VA_NEWER)) {
	default:
		screenBytes = CELL_BYTES(ALL_LINES);
		keepsFont = 0;
		break;
	case VA_CGA:
		colourBytes = sizeof(kept->cga);
		screenBytes = CELL_BYTES(ALL_LINES);
		keepsFont = 0;
		coloursKept |= VA_CGA;
		break;
	case VA_EGA:
		if (fewLines != 0)
			screenBytes = CELL_BYTES(ALL_LINES);
		else
			screenBytes = CELL_BYTES(EGA_LINES);
		if (savePalette != 0 && ourScreen.colours != 0 && (*biosSaveTable)->palette == 0) {
			colourBytes = sizeof(kept->ega);
			coloursKept |= VA_EGA;
		}
		(void)0;		/* match: a statement without code was here, or the jumps above would go straight to `plane' */
		goto plane;
	case VA_VGA:
		if (fewLines != 0)
			screenBytes = CELL_BYTES(ALL_LINES);
		else
			screenBytes = CELL_BYTES(VGA_LINES);
		if (savePalette != 0 && ourScreen.colours != 0) {
			colourBytes = sizeof(kept->vga);
			coloursKept |= VA_VGA;
		}
		planeBytes = PLANE_BYTES;
		break;
	case VA_MCGA:
		screenBytes = CELL_BYTES(ALL_LINES);
		colourBytes = sizeof(kept->cga);
plane:
		planeBytes = PLANE_BYTES;
		break;
	}
	if (!fewLines)
		switch (ourScreen.otherAdapter & (VA_MDA | VA_CGA | VA_NEWER)) {
		case VA_EGA:
			screenBytes = CELL_BYTES(EGA_LINES);
			break;
		case VA_VGA:
			screenBytes = CELL_BYTES(VGA_LINES);
			break;
		}
	if ((firstVideo.cells = ourScreen.cells = farmalloc((unsigned long)screenBytes)) == 0)
		goto noMemory;
	farMemset(ourScreen.cells, 0, screenBytes);
	if (colourBytes)
		if (monitorRuns != 0) {
			_BX = MONITOR_MEMORY;
			geninterrupt(MONITOR);
			FP_SEG(kept) = _DX;
			FP_OFF(kept) = _CX;
		} else
			kept = farmalloc((unsigned long)colourBytes);
	if (colourBytes && kept == 0)
		goto noMemory;
	if ((screenOfProgram.cells = farmalloc((unsigned long)screenBytes)) == 0)
		goto noMemory;
	if (keepsFont != 0 && planeBytes != 0)
		if ((savedPlane = farmalloc((unsigned long)planeBytes)) == 0)
			goto noMemory;
	farMemset(screenOfProgram.cells, 0, screenBytes);
	return;
noMemory:
	placeCursor(&firstVideo.cursors[firstVideo.page]);
	fatal(noMemoryText);
}

/* the colours at the start are the debugger's, too */
static void near takeColours(void)
{
	if (coloursKept & VA_CGA)
		kept->cga.own = biosData[BD_PALETTE];
	if (coloursKept & VA_MCGA)
		kept->cga.own = biosData[BD_PALETTE];
	if (coloursKept & VA_EGA) {
		keepEgaPalette();
		if (coloursKept & VA_EGA)
			farMemmove(kept->ega.own, (*biosSaveTable)->palette, PALETTE);
	}
	if (coloursKept & VA_VGA)
		readColours(kept->vga.own);
}

static void near prepare(void)
{
	readScreen();
	takeMemory();
	takeColours();
}

/* gives the monitor */
int far initScreen(void)
{
	prepare();
	placeCursor(&screenOfProgram.cursors[screenOfProgram.page]);
	return ourScreen.display;
}

void far freeScreens(void)
{
	if (firstVideo.cells != 0)
		farfree(firstVideo.cells);
	if (kept != 0 && !monitorRuns)
		farfree(kept);
}

/* gives back what the way in which the screen is shared does not need */
static void near freeUnused(void)
{
	if ((!saveGraphics || displayMode != DISPLAY_SWAP) && savedPlane != 0) {
		farfree(savedPlane);
		keepsFont = 0;
		savedPlane = 0;
	}
	if (displayMode != DISPLAY_SWAP && screenOfProgram.cells != 0) {
		farfree(screenOfProgram.cells);
		screenOfProgram.cells = 0;
	}
}

/* sets a mode of the other adapter, which becomes the one in use */
static void near pascal useOther(int mode)
{
	*(int far *)(biosData + BD_EQUIPMENT) ^= EQ_MONO;
	_BX = (char)mode;
	if (ourScreen.adapter & VA_VIDEO7)
		_AX = 0x6F05;
	else
		_AX = _BX;
	int10();
}

static void near tryOther(void)
{
	if (displayMode == DISPLAY_TWO)
		if (ourScreen.otherAdapter != 0) {
			if (secondTried == 0) {
				nextMode = ourScreen.realMode == MONO_MODE ? 3 : MONO_MODE;
				secondTried = 1;
			}
		} else
			displayMode = DISPLAY_SWAP;
}

/* decides on a mode for the debugger. 0 when it has changed the adapter: then it must be called again */
static int near chooseMode(void)
{
	readVideo(&ourScreen);
	ourScreen.realMode = ourScreen.mode;
	_CL = ourScreen.displayCode;
	if (chosenMode == 0 && ourScreen.adapter & VA_CGA && (_CL == PC_COMPAQ || _CL == 0x20)) {
		ourScreen.colours = 1;
		ourScreen.realMode = 2;
	}
	_CL = ourScreen.display;				/* not used */
	_CH = ourScreen.colours;
	_DL = ourScreen.realMode;
	_DH = ourScreen.modeRegister;
	switch (_DL) {
	case 2:
	case 3:
	case MONO_MODE:
		break;
	default:
		_DL = 3;
		_DH = 0x29;
		if (_CH == 0)
			_DL = MONO_MODE;
		else if (_CH == 1) {
			_DL = 2;
			_DH = 0x2D;
		}
	}
	ourScreen.realMode = _DL;
	ourScreen.modeRegister = _DH;
	ourScreen.palette = ourScreen.pageStart = ourScreen.page = 0;
	ourScreen.columns = COLUMNS;
	tryOther();
	if (nextMode != ANY_MODE)
		if (nextMode == MONO_MODE) {
			if (ourScreen.otherDisplay & VD_MONO) {
				useOther(nextMode);
				return 0;
			}
		} else if (!(ourScreen.display & VD_MONO)) {
			ourScreen.realMode = nextMode;
			_AL = 2;
			if (nextMode == 2)
				_AL = 1;
			ourScreen.colours = _AL;
		} else if (ourScreen.otherDisplay != 0 && !(ourScreen.otherDisplay & VD_MONO)) {
			useOther(nextMode);
			return 0;
		}
	return 1;
}

void far useOtherPage(void)
{
	if (!(ourScreen.adapter & VA_VIDEO7))
		readVideo(&ourScreen);
	if (screenOfProgram.page > 1)
		ourScreen.page = 0;
	else
		ourScreen.page = screenOfProgram.page + 2;
}

static void near pascal setCursorLines(register videoState *v)
{
	register int shape = 0x607;

	if (v->rows != ALL_LINES)
		shape = 0x507;
	else if (v->mode == MONO_MODE)
		shape = 0xB0C;
	v->cursorShape = v->shape = shape;
}

void far beginOwnScreen(void)
{
	register colourSet *other;

	if (ourScreen.colours != 0)
		pagesFlip = 1;
	if (chosenMode != 0)
		ourScreen.realMode = modes[chosenMode];
	nextMode = ANY_MODE;
	secondTried = 0;
	while (!chooseMode())
		;
	if (ourScreen.otherAdapter != 0)
		hasOther = 1;
	if (displayMode == DISPLAY_FLIP)
		if (pagesFlip != 0)
			useOtherPage();
		else
			displayMode = DISPLAY_SWAP;
	if (displayMode != DISPLAY_SWAP)
		pagesOff = 0;
	freeUnused();
	if (displayMode == DISPLAY_TWO) {
		other = colourSets;
		colourSets = secondColours;
		secondColours = other;
		fewLines = 1;
	}
#ifdef INSTALLER
	largestScreen.bottom = ALL_LINES - 1;
	ownScreen.bottom = ALL_LINES - 1;
#else
	largestScreen.bottom = ALL_LINES - 1;
	if (!fewLines && ourScreen.scanLines != 200)
		if (ourScreen.adapter & VA_EGA)
			largestScreen.bottom = EGA_LINES - 1;
		else if (ourScreen.adapter & VA_VGA)
			largestScreen.bottom = VGA_LINES - 1;
	if (manyLines != 0 && !fewLines && canBeTall())
		ownScreen.bottom = largestScreen.bottom;
	else {
		ownScreen.bottom = ALL_LINES - 1;
		manyLines = 0;
	}
#endif
	ourScreen.rows = heightOf(&ownScreen);
	setCursorLines(&ourScreen);
	usePage(&ourScreen);
	if (displayMode == DISPLAY_TWO) {
		if (ourScreen.rows != ALL_LINES)
			setManyLines();
		videoToProgram();
	}
	if (screenSwapping == SWAP_NONE) {
		clearDesktop();
		takeScreen(0);
	}
}
