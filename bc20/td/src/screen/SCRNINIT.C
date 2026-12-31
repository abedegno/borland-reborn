/* target: ovr116 */
/* tprof: ovr139 */
/* tdw: seg034_13E2 */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -B -Tm2 */
/* td286: seg113 */
/* td286 bc30: seg120 */
/* td286 opts: -B -Tm5 -TjNOSMART */
/* opts: -mm -O -d -Z -Y -B -Tm5 */
/* opts30: -mm -O -Z -d -B -Tm2 */
/* tprof bc30: ovr146 */
/* tdw bc30: seg043_148E */
/* tprofw bc30: seg037_0148 */
/* td bc30: ovr121 */
/* SCRNINIT.C: decides at the start how the debugger and the program share the screen, and gets the memory for it */
#include <dos.h>
#include "VIDEO.H"
#include "VECTORS.H"
#include "CONFIG.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef TD286
#include "PROTECT.H"
#endif
#include "MEMORY.H"
#ifdef TDW
#include "WINAPI.H"
#include "WINDEBUG.H"
#ifdef BC30
#include "WINSELF.H"
#endif

/* P, an address of real mode in the first megabyte, with Windows' selector */
#define BIOS_ADDRESS(p)	MK_FP(lowSelector(FP_SEG(p)), FP_OFF(p))
/* the same where the segment may be one that Windows has no selector for */
#define REACH(p)	(selectorIfAny(FP_SEG(p)) ? BIOS_ADDRESS(p) : (p))
#define SAVE_TABLE	(*(saveTable far * far *)BIOS_ADDRESS(biosSaveTable))
#endif

#define CELL_BYTES(lines)	((lines) * COLUMNS * 2)
#define PLANE_BYTES	0x2000		/* what savePlane() saves */
#define EGA_LINES	43
#define SCAN_LINES_CGA	200		/* an EGA with the monitor of a CGA has no more */
#define VGA_LINES	50
#define EQ_OTHER	(EQ_MONO ^ EQ_COLOUR80)	/* changes one into the other */
#define MONITOR_MEMORY	0x2C		/* gives memory of its own in DX:CX */


static char hasOther;			/* there are two adapters. Nothing looks at it */
static char pagesFlip;			/* the adapter has pages */
#if defined(TD286) || defined(TDW)
unsigned planeSegment;			/* the selector of the adapter's graphics memory */
#endif
static unsigned screenBytes;
static int adapterMode;				/* a mode, or ANY_MODE */
static int otherAdapterUsed;			/* the second adapter was asked for already */

/* what chooseMode() does next */
#define ANY_MODE	0xFF

char pagesOff = 1;			/* cleared below; nothing looks at it */
/* for the modes 0 to 3 and 7, what belongs into the mode register of a CGA or an MDA. Nothing uses the table */
unsigned char modeRegisters[8] = { 0x2C, 0x28, 0x2D, 0x29, 0, 0, 0, 0x29 };
#ifdef TDW
/* the colours of the debugger's screen: the usual ones of the BIOS. The adapter's own are Windows' at this time */
char usualPalette[PALETTE] = {
	0, 1, 2, 3, 4, 5, 0x14, 7, 0x38, 0x39, 0x3A, 0x3B, 0x3C, 0x3D, 0x3E, 0x3F, 0
};
char usualColours[COLOUR_BYTES] = {		/* red, green and blue */
	0, 0, 0, 0, 0, 42, 0, 42, 0, 0, 42, 42, 42, 0, 0, 42, 0, 42, 42, 42, 0, 42, 42, 42,
	0, 0, 21, 0, 0, 63, 0, 42, 21, 0, 42, 63, 42, 0, 21, 42, 0, 63, 42, 42, 21, 42, 42, 63,
	0, 21, 0, 0, 21, 42, 0, 63, 0, 0, 63, 42, 42, 21, 0, 42, 21, 42, 42, 63, 0, 42, 63, 42,
	0, 21, 21, 0, 21, 63, 0, 63, 21, 0, 63, 63, 42, 21, 21, 42, 21, 63, 42, 63, 21, 42, 63, 63,
	21, 0, 0, 21, 0, 42, 21, 42, 0, 21, 42, 42, 63, 0, 0, 63, 0, 42, 63, 42, 0, 63, 42, 42,
	21, 0, 21, 21, 0, 63, 21, 42, 21, 21, 42, 63, 63, 0, 21, 63, 0, 63, 63, 42, 21, 63, 42, 63,
	21, 21, 0, 21, 21, 42, 21, 63, 0, 21, 63, 42, 63, 21, 0, 63, 21, 42, 63, 63, 0, 63, 63, 42,
	21, 21, 21, 21, 21, 63, 21, 63, 21, 21, 63, 63, 63, 21, 21, 63, 21, 63, 63, 63, 21, 63, 63, 63,
	63, 31, 31, 63, 39, 31, 63, 47, 31, 63, 55, 31, 63, 63, 31, 55, 63, 31, 47, 63, 31, 39, 63, 31,
	31, 63, 31, 31, 63, 39, 31, 63, 47, 31, 63, 55, 31, 63, 63, 31, 55, 63, 31, 47, 63, 31, 39, 63,
	45, 45, 63, 49, 45, 63, 54, 45, 63, 58, 45, 63, 63, 45, 63, 63, 45, 58, 63, 45, 54, 63, 45, 49,
	63, 45, 45, 63, 49, 45, 63, 54, 45, 63, 58, 45, 63, 63, 45, 58, 63, 45, 54, 63, 45, 49, 63, 45,
	45, 63, 45, 45, 63, 49, 45, 63, 54, 45, 63, 58, 45, 63, 63, 45, 58, 63, 45, 54, 63, 45, 49, 63,
	0, 0, 28, 7, 0, 28, 14, 0, 28, 21, 0, 28, 28, 0, 28, 28, 0, 21, 28, 0, 14, 28, 0, 7,
	28, 0, 0, 28, 7, 0, 28, 14, 0, 28, 21, 0, 28, 28, 0, 21, 28, 0, 14, 28, 0, 7, 28, 0,
	0, 28, 0, 0, 28, 7, 0, 28, 14, 0, 28, 21, 0, 28, 28, 0, 21, 28, 0, 14, 28, 0, 7, 28,
	14, 14, 28, 17, 14, 28, 21, 14, 28, 24, 14, 28, 28, 14, 28, 28, 14, 24, 28, 14, 21, 28, 14, 17,
	28, 14, 14, 28, 17, 14, 28, 21, 14, 28, 24, 14, 28, 28, 14, 24, 28, 14, 21, 28, 14, 17, 28, 14,
	14, 28, 14, 14, 28, 17, 14, 28, 21, 14, 28, 24, 14, 28, 28, 14, 24, 28, 14, 21, 28, 14, 17, 28,
	20, 20, 28, 22, 20, 28, 24, 20, 28, 26, 20, 28, 28, 20, 28, 28, 20, 26, 28, 20, 24, 28, 20, 22,
	28, 20, 20, 28, 22, 20, 28, 24, 20, 28, 26, 20, 28, 28, 20, 26, 28, 20, 24, 28, 20, 22, 28, 20,
	20, 28, 20, 20, 28, 22, 20, 28, 24, 20, 28, 26, 20, 28, 28, 20, 26, 28, 20, 24, 28, 20, 22, 28,
	0, 0, 16, 4, 0, 16, 8, 0, 16, 12, 0, 16, 16, 0, 16, 16, 0, 12, 16, 0, 8, 16, 0, 4,
	16, 0, 0, 16, 4, 0, 16, 8, 0, 16, 12, 0, 16, 16, 0, 12, 16, 0, 8, 16, 0, 4, 16, 0,
	0, 16, 0, 0, 16, 4, 0, 16, 8, 0, 16, 12, 0, 16, 16, 0, 12, 16, 0, 8, 16, 0, 4, 16,
	8, 8, 16, 10, 8, 16, 12, 8, 16, 14, 8, 16, 16, 8, 16, 16, 8, 14, 16, 8, 12, 16, 8, 10,
	16, 8, 8, 16, 10, 8, 16, 12, 8, 16, 14, 8, 16, 16, 8, 14, 16, 8, 12, 16, 8, 10, 16, 8,
	8, 16, 8, 8, 16, 10, 8, 16, 12, 8, 16, 14, 8, 16, 16, 8, 14, 16, 8, 12, 16, 8, 10, 16,
	11, 11, 16, 12, 11, 16, 13, 11, 16, 15, 11, 16, 16, 11, 16, 16, 11, 15, 16, 11, 13, 16, 11, 12,
	16, 11, 11, 16, 12, 11, 16, 13, 11, 16, 15, 11, 16, 16, 11, 15, 16, 11, 13, 16, 11, 12, 16, 11,
	11, 16, 11, 11, 16, 12, 11, 16, 13, 11, 16, 15, 11, 16, 16, 11, 15, 16, 11, 13, 16, 11, 12, 16,
	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
	/* the registers of the palette, the last one first, and the border */
	0x3F, 0x3E, 0x3D, 0x3C, 0x3B, 0x3A, 0x39, 0x38, 0x07, 0x14, 0x05, 0x04, 0x03, 0x02, 0x01, 0x00, 0x00
};
#endif
/* the video modes that the configuration can choose, by chosenMode less 1: with 0 the debugger finds one out */
unsigned char modes[] = { COLOUR_MODE, GREY_MODE, MONO_MODE, GREY_MODE };

/* all three states begin as what the adapter shows now */
static void near readScreen(void)
{
	readVideo(&ourScreen);
	movmem(&ourScreen, &firstVideo, sizeof(videoState));
	movmem(&ourScreen, &screenOfProgram, sizeof(videoState));
}

/* memory for the characters of both screens, for the colours and for the characters' shapes */
static void near takeMemory(void)
{
	unsigned colourBytes, planeBytes;

	screenBytes = planeBytes = colourBytes = 0;
	switch (ourScreen.adapter & (VA_MDA | VA_CGA | VA_NEWER)) {
	default:
		screenBytes = CELL_BYTES(ROWS);
		keepsFont = 0;
		break;
	case VA_CGA:
		colourBytes = sizeof(kept->cga);
		screenBytes = CELL_BYTES(ROWS);
		keepsFont = 0;
		coloursKept |= VA_CGA;
		break;
	case VA_EGA:
		if (fewLines != 0)
			screenBytes = CELL_BYTES(ROWS);
		else
			screenBytes = CELL_BYTES(EGA_LINES);
#ifdef TD286
		mustSavePalette = 0;		/* TD286.EXE does not keep an EGA's palette: there -vp is for a VGA's colours only */
#endif
#ifdef TDW
		if (forWindows != 0 && ourScreen.colours != 0 && ((saveTable far *)REACH(SAVE_TABLE))->palette == 0) {
#else
		if (mustSavePalette != 0 && ourScreen.colours != 0 && egaSaveTable->palette == 0) {
#endif
			colourBytes = sizeof(kept->ega);
			coloursKept |= VA_EGA;
		}
		planeBytes = PLANE_BYTES;
		break;
	case VA_VGA:
		if (fewLines != 0)
			screenBytes = CELL_BYTES(ROWS);
		else
			screenBytes = CELL_BYTES(VGA_LINES);
#ifdef TDW
		if (forWindows != 0 && ourScreen.colours != 0) {
#else
		if (mustSavePalette != 0 && ourScreen.colours != 0) {
#endif
			colourBytes = sizeof(kept->vga);
			coloursKept |= VA_VGA;
		}
		planeBytes = PLANE_BYTES;
		break;
	case VA_MCGA:
		screenBytes = CELL_BYTES(ROWS);
		colourBytes = sizeof(kept->cga);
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
#ifdef BC30
		default:		/* match: it leaves a jump */
			break;
#endif
		}
	if ((firstVideo.cells = ourScreen.cells = farmalloc((unsigned long)screenBytes)) == 0)
		goto noMemory;
	farMemset(ourScreen.cells, 0, screenBytes);
	if (colourBytes)
#ifdef TD286
		kept = (keptColours far *)realArea();		/* the BIOS must be able to reach it */
#else
		if (monitorRuns != 0) {
			_BX = MONITOR_MEMORY;
			geninterrupt(MONITOR);
			FP_SEG(kept) = _DX;
			FP_OFF(kept) = _CX;
		} else
			kept = farmalloc((unsigned long)colourBytes);
#endif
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
#ifdef TDW
	if (coloursKept & VA_EGA)
		farMemmove(kept->ega.own, usualPalette, PALETTE);
	if (coloursKept & VA_VGA)
		farMemmove(kept->vga.own, usualColours, COLOUR_BYTES);
#else
	if (coloursKept & VA_EGA) {
		keepEgaPalette();
		if (coloursKept & VA_EGA)
			farMemmove(kept->ega.own, egaSaveTable->palette, PALETTE);
	}
	if (coloursKept & VA_VGA)
		readColours(kept->vga.own);
#endif
}

static void near prepare(void)
{
	readScreen();
	takeMemory();
#ifdef TDW
	if (displayMode != DISPLAY_TWO)
#endif
		takeColours();
}

/* gives the monitor */
int far initScreen(void)
{
#ifdef TD286
	biosData = MK_FP(selectorFor(FP_SEG(biosData)), FP_OFF(biosData));
	biosEgaInfo = MK_FP(selectorFor(FP_SEG(biosEgaInfo)), FP_OFF(biosEgaInfo));
	planeSegment = selectorFor(SCREEN_MEMORY);
#endif
#ifdef TDW
#ifdef BC30
	/* TDVIDEO.DLL looks after the adapter: only the debugger's own characters are kept here */
	if (hasVideoDll()) {
		int lines;

		lines = videoBigSize();
		if (lines)
			largestScreen.bottom = lines - 1;
		ourScreen.cells = farmalloc((unsigned long)((largestScreen.bottom + 1) * COLUMNS * sizeof(int)));
		return 0;
	}
#endif
	biosData = BIOS_ADDRESS(biosData);
	biosEgaInfo = BIOS_ADDRESS(biosEgaInfo);
	biosModeControl = BIOS_ADDRESS(biosModeControl);
	biosEquipment = BIOS_ADDRESS(biosEquipment);
	planeSegment = lowSelector(SCREEN_MEMORY);
#endif
	prepare();
	placeCursor(&screenOfProgram.cursors[screenOfProgram.page]);
	return ourScreen.monitor;
}

void far freeScreens(void)
{
	if (firstVideo.cells != 0)
		freeFarBlock(firstVideo.cells);
#ifndef TD286
	if (kept != 0 && !monitorRuns)
		freeFarBlock(kept);
#endif
}

/* frees what the way in which the screen is shared does not need */
static void near freeUnused(void)
{
	if ((!saveGraphics || displayMode != DISPLAY_SWAP) && savedPlane != 0) {
		freeFarBlock(savedPlane);
		keepsFont = 0;
		savedPlane = 0;
	}
	if (displayMode != DISPLAY_SWAP && screenOfProgram.cells != 0) {
		freeFarBlock(screenOfProgram.cells);
		screenOfProgram.cells = 0;
	}
}

/* sets MODE on the other adapter, which becomes the one in use */
static void near pascal useOther(int mode)
{
#ifdef TDW
	if (displayMode == DISPLAY_TWO)
		return;
#endif
	*(int far *)(biosData + BD_EQUIPMENT) ^= EQ_OTHER;
	_BX = (char)mode;
	if (ourScreen.adapter & VA_VIDEO7)
		_AX = VIDEO7_SET_MODE;
	else
		_AX = _BX;
	int10();
}

/* with DISPLAY_TWO the debugger is to have the other adapter */
static void near tryOther(void)
{
#if defined(TDW) && defined(BC30)
	if (!hasVideoDll() && displayMode == DISPLAY_TWO)
#else
	if (displayMode == DISPLAY_TWO)
#endif
		if (ourScreen.otherAdapter != 0) {
			if (otherAdapterUsed == 0) {
				adapterMode = ourScreen.realMode == MONO_MODE ? COLOUR_MODE : MONO_MODE;
				otherAdapterUsed = 1;
			}
		} else
			displayMode = DISPLAY_SWAP;
}

/* decides on a mode for the debugger. 0 when it has changed the adapter: then it must be called again */
static int near chooseMode(void)
{
	readVideo(&ourScreen);
	ourScreen.realMode = ourScreen.mode;
	_CL = ourScreen.computer;
	if (chosenMode == 0 && ourScreen.adapter & VA_CGA && (_CL == PC_COMPAQ || _CL == 0x20)) {	/* as in ownColours() */
		ourScreen.colours = 1;
#ifndef TDW
		ourScreen.realMode = GREY_MODE;
#endif
	}
#ifdef TDW
	if (ourScreen.adapter & VA_HERCULES)
		ourScreen.realMode = MODE_HERCULES;
#endif
	_CL = ourScreen.monitor;				/* not used */
	_CH = ourScreen.colours;
	_DL = ourScreen.realMode;
	_DH = ourScreen.modeRegister;
	switch (_DL) {
	case GREY_MODE:
	case COLOUR_MODE:
	case MONO_MODE:
		break;
	default:
		_DL = COLOUR_MODE;
		_DH = 0x29;			/* the values of modeRegisters[] */
		if (_CH == 0)
			_DL = MONO_MODE;
		else if (_CH == 1) {
			_DL = GREY_MODE;
			_DH = 0x2D;
		}
#ifdef BC30
		break;			/* match: it leaves a jump */
#endif
	}
	ourScreen.realMode = _DL;
	ourScreen.modeRegister = _DH;
	ourScreen.palette = ourScreen.pageStart = ourScreen.page = 0;
	ourScreen.columns = COLUMNS;
	tryOther();
	if (adapterMode != ANY_MODE)
		if (adapterMode == MONO_MODE) {
			if (ourScreen.otherMonitor & VD_MONO) {
				useOther(adapterMode);
				return 0;
			}
		} else if (!(ourScreen.monitor & VD_MONO)) {
			ourScreen.realMode = adapterMode;
			_AL = 2;
			if (adapterMode == GREY_MODE)
				_AL = 1;
			ourScreen.colours = _AL;
		} else if (ourScreen.otherMonitor != 0 && !(ourScreen.otherMonitor & VD_MONO)) {
			useOther(adapterMode);
			return 0;
		}
	return 1;
}

/* the debugger's page is one that the program does not show */
void far useOtherPage(void)
{
	if (!(ourScreen.adapter & VA_VIDEO7))
		readVideo(&ourScreen);
	if (screenOfProgram.page > 1)
		ourScreen.page = 0;
	else
		ourScreen.page = screenOfProgram.page + 2;
}

static void near pascal setCursorLines(videoState *v)
{
	int shape = COLOUR_CURSOR;

	if (v->rows != ROWS)
		shape = SMALL_CURSOR;
	else if (v->mode == MONO_MODE)
		shape = MONO_CURSOR;
	v->cursorShape = v->shape = shape;
}

/* puts displayMode, the configuration and the adapter together: which mode, page and number of lines the debugger's screen gets */
void far beginOwnScreen(void)
{
#if !defined(TDW) || !defined(BC30)
	colourSet *other;
#endif

	if (ourScreen.colours != 0)
		pagesFlip = 1;
	if (chosenMode != 0)
		ourScreen.realMode = modes[chosenMode - 1];
	adapterMode = ANY_MODE;
	otherAdapterUsed = 0;
#ifdef TDW
	if (displayMode == DISPLAY_TWO) {
		tryOther();
		if (displayMode != DISPLAY_TWO)
			while (!chooseMode())
				;
	} else
#endif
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
#if defined(TDW) && defined(BC30)
		colourSet *other;
#endif

		other = colourSets;
		colourSets = secondColours;
		secondColours = other;
		fewLines = 1;
	}
#ifdef INSTALLER
	largestScreen.bottom = ROWS - 1;
	ownScreen.bottom = ROWS - 1;
#else
	largestScreen.bottom = ROWS - 1;
#if defined(TDW) && defined(BC30)
	if (!fewLines)
		if (hasVideoDll()) {
			int lines;

			lines = videoBigSize();
			if (lines)
				largestScreen.bottom = lines - 1;
		} else if (ourScreen.scanLines != SCAN_LINES_CGA)
			if (ourScreen.adapter & VA_EGA)
				largestScreen.bottom = EGA_LINES - 1;
			else if (ourScreen.adapter & VA_VGA)
				largestScreen.bottom = VGA_LINES - 1;
#else
	if (!fewLines && ourScreen.scanLines != SCAN_LINES_CGA)
		if (ourScreen.adapter & VA_EGA)
			largestScreen.bottom = EGA_LINES - 1;
		else if (ourScreen.adapter & VA_VGA)
			largestScreen.bottom = VGA_LINES - 1;
#endif
	if (manyLines != 0 && !fewLines && canBeTall())
		ownScreen.bottom = largestScreen.bottom;
	else {
		ownScreen.bottom = ROWS - 1;
		manyLines = 0;
	}
#endif
	ourScreen.rows = heightOf(&ownScreen);
	setCursorLines(&ourScreen);
	usePage(&ourScreen);
	if (displayMode == DISPLAY_TWO) {
		if (ourScreen.rows != ROWS)
			setManyLines();
		videoToProgram();
	}
	if (screenSwapping == SWAP_NONE) {
		clearDesktop();
		takeScreen(0);
	}
}

#ifdef TDW
/* sets the debugger's mode and page again; what is on the screen stays */
void far restoreOwnMode(void)
{
	int page;

#ifdef BC30
	if (displayMode != DISPLAY_TWO && !hasVideoDll()) {
#else
	if (displayMode != DISPLAY_TWO) {
#endif
		page = ourScreen.page;
		ourScreen.realMode |= NO_CLEAR;
		changeMode(&ourScreen, &ourScreen);
		ourScreen.page = page;
		showPage(ourScreen.page);
		readVideo(&ourScreen);
	}
}
#endif
