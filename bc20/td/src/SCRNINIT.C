/* target: ovr116 */
/* opts: -mm -O -d -Z -Y */
/* SCRNINIT.C: decides at the start how the debugger and the program share the screen, and gets the memory for it */
#include <dos.h>
#include "TD.H"
#include "B1.H"
#include "A3.H"

#define CELL_BYTES(lines)	((lines) * COLUMNS * 2)
#define PLANE_BYTES	0x2000		/* what savePlane() saves */
#define ALL_LINES	25		/* what every adapter has */
#define EGA_LINES	43
#define VGA_LINES	50
#define PALETTE		17		/* bytes: the 16 registers and the colour of the border */
#define BD_EQUIPMENT	0x10		/* offsets in the BIOS's data */
#define BD_PALETTE	0x66
#define EQ_MONO		0x10		/* 20h is 80 columns in colour, 30h is the MDA */
#define MONITOR_MEMORY	0x2C		/* gives memory of its own in DX:CX */

/* the colours of the two screens; VIDEO.C has the same */
typedef struct {
	void far *parameters;
	char far *palette;
	void far *others[6];
} saveTable;
typedef union {
	struct {
		unsigned char program, own;	/* the palette register */
	} cga;
	struct {
		saveTable table;		/* a copy of the BIOS's, with palette in it */
		char palette[256];
		char program[PALETTE], own[PALETTE];
		saveTable far *oldTable;
	} ega;
	struct {
		char program[COLOUR_BYTES], own[COLOUR_BYTES];
	} vga;
} keptColours;
extern int coloursKept;			/* VA_ of the adapters whose colours are kept */
extern keptColours far *kept;
extern saveTable far * far *biosSaveTable;

extern int keepsFont;			/* starts as 1 */
extern unsigned screenBytes;

/* options of the command line and of the configuration */
extern unsigned char saveGraphics;	/* -vg */
extern unsigned char fewLines;		/* -vn: no 43 or 50 lines */
extern char savePalette;		/* -vp */
extern unsigned char chosenMode;	/* which of modes[]; 0 to find it out */
extern unsigned char manyLines;		/* begin with 43 or 50 lines */

extern unsigned char modes[];
extern char *secondColours;		/* for a second screen */
extern char *colours;
extern char pagesOff;			/* cleared here and never used */
extern char hasOther;			/* two adapters. Never used */
extern char canFlip;			/* the adapter has pages */

/* what chooseMode() does next */
#define ANY_MODE	0xFF
#define MONO_MODE	7
extern int nextMode;
extern int triedOther;

void far fatal(char *format, ...);
void far *farmalloc(unsigned long n);
void farfree(void far *block);

static void near readScreen(void)
{
	readVideo(&own);
	movmem(&own, &started, sizeof(videoState));
	movmem(&own, &program, sizeof(videoState));
}

/* memory for the characters of both screens, for the colours and for the characters' shapes */
static void near takeMemory(void)
{
	register unsigned colourBytes, planeBytes;

	screenBytes = planeBytes = colourBytes = 0;
	switch (own.adapter & (VA_MDA | VA_CGA | VA_NEWER)) {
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
		if (savePalette != 0 && own.colours != 0 && (*biosSaveTable)->palette == 0) {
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
		if (savePalette != 0 && own.colours != 0) {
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
		switch (own.otherAdapter & (VA_MDA | VA_CGA | VA_NEWER)) {
		case VA_EGA:
			screenBytes = CELL_BYTES(EGA_LINES);
			break;
		case VA_VGA:
			screenBytes = CELL_BYTES(VGA_LINES);
			break;
		}
	if ((started.cells = own.cells = farmalloc((unsigned long)screenBytes)) == 0)
		goto noMemory;
	farMemset(own.cells, 0, screenBytes);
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
	if ((program.cells = farmalloc((unsigned long)screenBytes)) == 0)
		goto noMemory;
	if (keepsFont != 0 && planeBytes != 0)
		if ((savedPlane = farmalloc((unsigned long)planeBytes)) == 0)
			goto noMemory;
	farMemset(program.cells, 0, screenBytes);
	return;
noMemory:
	placeCursor(&started.cursors[started.page]);
	fatal("Not enough memory");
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
	placeCursor(&program.cursors[program.page]);
	return own.display;
}

void far freeScreens(void)
{
	if (started.cells != 0)
		farfree(started.cells);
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
	if (displayMode != DISPLAY_SWAP && program.cells != 0) {
		farfree(program.cells);
		program.cells = 0;
	}
}

/* sets a mode of the other adapter, which becomes the one in use */
static void near pascal useOther(int mode)
{
	*(int far *)(biosData + BD_EQUIPMENT) ^= EQ_MONO;
	_BX = (char)mode;
	if (own.adapter & VA_VIDEO7)
		_AX = 0x6F05;
	else
		_AX = _BX;
	int10();
}

static void near tryOther(void)
{
	if (displayMode == DISPLAY_TWO)
		if (own.otherAdapter != 0) {
			if (triedOther == 0) {
				nextMode = own.realMode == MONO_MODE ? 3 : MONO_MODE;
				triedOther = 1;
			}
		} else
			displayMode = DISPLAY_SWAP;
}

/* decides on a mode for the debugger. 0 when it has changed the adapter: then it must be called again */
static int near chooseMode(void)
{
	readVideo(&own);
	own.realMode = own.mode;
	_CL = own.displayCode;
	if (chosenMode == 0 && own.adapter & VA_CGA && (_CL == PC_COMPAQ || _CL == 0x20)) {
		own.colours = 1;
		own.realMode = 2;
	}
	_CL = own.display;				/* not used */
	_CH = own.colours;
	_DL = own.realMode;
	_DH = own.modeRegister;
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
	own.realMode = _DL;
	own.modeRegister = _DH;
	own.palette = own.pageStart = own.page = 0;
	own.columns = COLUMNS;
	tryOther();
	if (nextMode != ANY_MODE)
		if (nextMode == MONO_MODE) {
			if (own.otherDisplay & VD_MONO) {
				useOther(nextMode);
				return 0;
			}
		} else if (!(own.display & VD_MONO)) {
			own.realMode = nextMode;
			_AL = 2;
			if (nextMode == 2)
				_AL = 1;
			own.colours = _AL;
		} else if (own.otherDisplay != 0 && !(own.otherDisplay & VD_MONO)) {
			useOther(nextMode);
			return 0;
		}
	return 1;
}

void far useOtherPage(void)
{
	if (!(own.adapter & VA_VIDEO7))
		readVideo(&own);
	if (program.page > 1)
		own.page = 0;
	else
		own.page = program.page + 2;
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

void far startOwnScreen(void)
{
	register char *other;

	if (own.colours != 0)
		canFlip = 1;
	if (chosenMode != 0)
		own.realMode = modes[chosenMode];
	nextMode = ANY_MODE;
	triedOther = 0;
	while (!chooseMode())
		;
	if (own.otherAdapter != 0)
		hasOther = 1;
	if (displayMode == DISPLAY_FLIP)
		if (canFlip != 0)
			useOtherPage();
		else
			displayMode = DISPLAY_SWAP;
	if (displayMode != DISPLAY_SWAP)
		pagesOff = 0;
	freeUnused();
	if (displayMode == DISPLAY_TWO) {
		other = colours;
		colours = secondColours;
		secondColours = other;
		fewLines = 1;
	}
	largestScreen.bottom = ALL_LINES - 1;
	if (!fewLines && own.scanLines != 200)
		if (own.adapter & VA_EGA)
			largestScreen.bottom = EGA_LINES - 1;
		else if (own.adapter & VA_VGA)
			largestScreen.bottom = VGA_LINES - 1;
	if (manyLines != 0 && !fewLines && canBeTall())
		ownScreen.bottom = largestScreen.bottom;
	else {
		ownScreen.bottom = ALL_LINES - 1;
		manyLines = 0;
	}
	own.rows = heightOf(&ownScreen);
	setCursorLines(&own);
	usePage(&own);
	if (displayMode == DISPLAY_TWO) {
		if (own.rows != ALL_LINES)
			setManyLines();
		videoToProgram();
	}
	if (screenSwapping == SWAP_NONE) {
		clearDesktop();
		takeScreen(0);
	}
}
