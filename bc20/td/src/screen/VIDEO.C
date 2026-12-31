/* target: seg029 */
/* tprof: seg046 */
/* tdw: seg034_0DBE */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -B -Tm2 */
/* td286: seg112 */
/* td286 bc30: seg119 */
/* td286 opts: -Tm5 -TjNOSMART */
/* opts: -mm -O -d -Y -Z -Tm2 */
/* tprof bc30: seg053 */
/* tprof bc30 opts: -mm -O -d -Y -Z -B -Tm2 */
/* td bc30: seg029 */
/* td bc30 opts: -mm -O -d -Y -Z -B -Tm2 */
/* tdw bc30: seg043_0E1A */
/* installer: -mm -O -d -Z -B -Tm2 */
/* VIDEO.C: saves and restores the state of the video adapter: the BIOS's variables, the mode, the number of lines, the
   palettes and the font. -Z shows in keepEgaPalette(): without it AX is loaded again; -Tm2 as in BLIT.C. The installers
   have no inline assembler here, but the order of their relocations is the one that TASM makes: therefore -B */
#include <dos.h>
#include "VIDEO.H"
#include "REMOTE.H"
#include "SHELL.H"
#ifdef TD286
#include "PROTECT.H"
#define itsSaveTable	(*(saveTable far * far *)SELECTED(biosSaveTable))	/* an address of real mode, too: egaSaveTable is the one for us */
#else
#define itsSaveTable	(*biosSaveTable)
#endif
#ifdef BC30
#undef outportb
#ifdef TDW
#include "WINSELF.H"
#endif
#endif
#ifdef TDW
#undef outportb				/* the library's function, not the instruction */

/* with the debugger on an adapter of its own, Windows keeps the other one: nothing here is to touch either */
#define SKIP_FOR_TWO	if (displayMode == DISPLAY_TWO) return;
#else
#define SKIP_FOR_TWO
#endif
#if defined(TDW) && defined(BC30)
#define SKIP_IF_NOT_OURS if (adapterIsNotOurs()) return;
#else
#define SKIP_IF_NOT_OURS SKIP_FOR_TWO
#endif

/* variables that the headers declare */
unsigned char egaPlanes;
int coloursKept;
#ifdef TDW
unsigned planeSegment;
#endif
videoState ourScreen, screenOfProgram;
#ifndef BC30
videoState firstVideo;
#endif

/* 6845 registers */
#define CRT_START_HIGH	0xC
#define CRT_START_LOW	0xD
#define CRT_UNDERLINE	0x14

#define EGA_CURSOR_AS_IS 1		/* in the BIOS's egaInfo: it does not fit the cursor to the characters */
#define EGA_MEMORY	0x60		/* more than 64 KB */

#define COLOUR_SELECT	0x20		/* in the CGA's palette register: the colours of mode 4 */
#define BORDER_COLOUR	0x1F		/* the rest of it: the background or the border */

/* fonts, for VB_FONT */
#define FONT_14_LINES	0x11
#define FONT_8_LINES	0x12
#define FONT_16_LINES	0x14

#define PRINT_ANY_LINES	0x20		/* for VB_ALTERNATE: print the screen with a routine for any number of lines */

#define HERCULES_GRAPHICS 0x8A		/* for its mode register: graphics, the second page, the screen on */
#define FIRST_EGA_MODE	13
#define MODE_350_LINES	15		/* the first one */

char far * far *timings = (char far * far *)0x00000074L;	/* interrupt 1Dh: the BIOS's tables of the 6845's registers */

/* the BIOS's data */
unsigned char far *biosData = (unsigned char far *)0x00000400L;
unsigned char far *biosEquipment = (unsigned char far *)0x00000410L;	/* nothing looks at it */
unsigned char far *biosModeControl = (unsigned char far *)0x00000465L;
unsigned char far *biosEgaInfo = (unsigned char far *)0x00000487L;
saveTable far * far *biosSaveTable = (saveTable far * far *)0x000004A8L;
void far *unusedInVideo = 0;			/* nothing looks at it */

char far *savedPlane = 0;
keptColours far *kept = 0;
int keepsFont = 1;
#ifdef BC30
videoState firstVideo = { 0 };
#endif
#ifdef TDW
char windowsPalette[PALETTE] = {		/* what the EGA's registers have when a program of Windows shows; the last is the border */
	0, 4, 2, 6, 0x31, 0x15, 0x23, 7, 0x38, 0x24, 0x12, 0x36, 9, 0x2D, 0x1B, 0x3F, 0
};
#endif

videoState *videoNow;		/* nothing sets it, so it is always 0 */

#if defined(INSTALLER)
#define OUT_AL		outportb(_DX, _AL);
#elif !defined(TDW)
#define OUT_AL		asm	out	dx, al
#endif

#if defined(TDW) && defined(BC30)
/* Windows keeps the adapter, or TDVIDEO.DLL looks after it */
int far adapterIsNotOurs(void)
{
	return displayMode == DISPLAY_TWO || hasVideoDll();
}
#endif

/* shows the page of V, with its cursor */
static void near pascal restorePage(videoState *v)
{
	int page, start;

	page = v->page;
	start = v->pageStart >> 1;
	SKIP_IF_NOT_OURS
	if (!(v->adapter & VA_MDA)) {
		_AL = page;
		_AH = VB_SHOW_PAGE;
		int10();
	}
	_DX = v->port;
#ifdef TDW
	outportb(_DX, CRT_START_HIGH);
	_DX++;
	outportb(_DX, start >> 8);
	_DX--;
	outportb(_DX, CRT_START_LOW);
	_DX++;
	outportb(_DX, start);
#else
	_AL = CRT_START_HIGH;
	OUT_AL
	_DX++;
	_AX = start >> 8;
	OUT_AL
	_DX--;
	_AL = CRT_START_LOW;
	OUT_AL
	_DX++;
	_AL = start;
	OUT_AL
#endif
	_DX = WHOLE(v->cursors[page = v->page]);
	_BH = page;
	_AH = VB_SET_CURSOR;
	int10();
	_CX = v->shape;
	_AH = VB_SET_SHAPE;
	int10();
}

void far pascal setBiosData(videoState *v)
{
	SKIP_IF_NOT_OURS
	*(int far *)(biosData + BD_EQUIPMENT) = v->equipment;
	farMemmove(biosData + BD_MODE, &v->mode, 30);
	farMemmove(biosData + BD_LAST_ROW, &v->lastRow, 12);
	restorePage(v);
}

#ifdef TDW
/* a Hercules shows the graphics of Windows when the program has it, whatever the BIOS says */
static void far pascal herculesIsGraphics(videoState *v)
{
	if (v->adapter & VA_HERCULES && v == &screenOfProgram) {
		v->realMode = MODE_HERCULES;
		v->modeRegister = HERCULES_GRAPHICS;
	}
}
#endif

void far pascal readVideo(videoState *v)
{
	identifyVideo(v);
#ifdef TDW
	herculesIsGraphics(v);
#endif
}

/* from the mode of FROM to that of TO, and its number of lines */
void far pascal changeMode(videoState *from, videoState *to)
{
	SKIP_IF_NOT_OURS
	setBiosData(to);
	setMode(from, to);
	_AL = to->realMode;
	if (_AL <= COLOUR_MODE || _AL == MONO_MODE) {
		_CL = to->rows;
		_DX = to->adapter;
		if ((unsigned char)(biosData[BD_LAST_ROW] + 1) != _CL && _DX & (VA_EGA | VA_VGA)) {
			if (_CL == ROWS) {
				_AL = to->scanLines / ROWS;
				if (_AL == 8)
					_AL = FONT_8_LINES;
				else if (_AL == 14)
					_AL = FONT_14_LINES;
				else if (_AL == 16)
					_AL = FONT_16_LINES;
			} else
				_AL = FONT_8_LINES;
			_AH = VB_FONT;
			_BL = 0;
			int10();
		}
		if ((to->adapter & (VA_EGA | VA_ATI)) == VA_EGA) {
			if (biosData[BD_LAST_ROW] == ROWS - 1)
				*biosEgaInfo &= ~EGA_CURSOR_AS_IS;
			else {
				*biosEgaInfo |= EGA_CURSOR_AS_IS;
				_DX = to->port;
#ifdef TDW
				outportb(_DX, CRT_UNDERLINE);
				_DX++;
				outportb(_DX, 7);
#else
				_AL = CRT_UNDERLINE;
				OUT_AL
				_DX++;
				_AL = 7;
				OUT_AL
#endif
				_AH = VB_ALTERNATE;
				_BL = PRINT_ANY_LINES;
				int10();
			}
		}
	}
}

/* from one screen to the other. FROM is 0 when it is not known. Gives 1 when the modes differ */
int far pascal switchVideo(register videoState *from, register videoState *to)	/* match: register */
{
	int changed;
	videoState now;

	if (from)
		now = *from;
	else
		readVideo(&now);
	setBiosData(to);
	if ((changed = to->realMode != now.realMode) != 0 || to->rows != now.rows || to->columns != now.columns) {
		to->realMode |= NO_CLEAR;
		changeMode(&now, to);
	}
	restorePage(to);
	identifyVideo(to);
#ifdef TDW
	herculesIsGraphics(to);
#endif
	return changed;
}

#ifdef TDW
/* Windows has the EGA's colours, and the debugger knows them: windowsPalette[]. So there is no table for the BIOS */
void far dropPalettes(void)
{
}

void far keepEgaPalette(void)
{
}
#else
/* gives the BIOS its own table back */
void far dropPalettes(void)
{
	if (coloursKept & VA_EGA) {
		itsSaveTable = kept->ega.oldTable;
		coloursKept = 0;
	}
}

/* The registers of an EGA cannot be read. So the BIOS gets a table with the address of a palette, and has to set the
   mode again; if it does not write its palette there, the colours cannot be kept */
void far keepEgaPalette(void)
{
	int n;
	char far *p;

	kept->ega.oldTable = itsSaveTable;
	if (egaSaveTable->palette == 0) {
		farMemmove(kept, egaSaveTable, sizeof(saveTable));
		kept->ega.table.palette = kept->ega.palette;
#ifdef TD286
		itsSaveTable = MK_FP(real->segment, FP_OFF(real->area));
#else
		itsSaveTable = (saveTable far *)kept;
#endif
	}
	for (n = 0, p = egaSaveTable->palette; n < PALETTE; n++)
		*p++ = 0;
	readVideo(&screenOfProgram);
	screenOfProgram.realMode |= NO_CLEAR;
	changeMode(&screenOfProgram, &screenOfProgram);
	restorePage(&screenOfProgram);
	readVideo(&screenOfProgram);
	for (n = 0, p = egaSaveTable->palette; n < PALETTE; n++)
		if (*p++)
			break;
	if (n == PALETTE)
		dropPalettes();
	else
		farMemmove(kept->ega.program, egaSaveTable->palette, PALETTE);
}

#endif

/* a graphics mode of the program overwrites the font of the text modes */
static void near keepFont(void)
{
	_CL = screenOfProgram.mode;
	_CH = screenOfProgram.egaInfo;
	_DX = screenOfProgram.adapter;
	if (keepsFont && _CL >= FIRST_EGA_MODE && _DX & VA_NEWER) {
		if (_DX & VA_EGA && (_CH & EGA_MEMORY) == 0 && _CL >= MODE_350_LINES)
			egaPlanes |= PS_ODD_EVEN | PS_64K;
		savePlane();
	}
}

/* the colours of the program's screen.
   match: here and in the two functions like it, || for the adapters would give a shorter jump. The two equal branches are joined
   by the compiler */
static void near keepColours(void)
{
	int adapter;

	adapter = coloursKept & screenOfProgram.adapter;
	if (adapter & VA_CGA)
		kept->cga.program = biosData[BD_PALETTE];
	else if (adapter & VA_MCGA)
		kept->cga.program = biosData[BD_PALETTE];
	if (adapter & VA_EGA)
#ifdef TDW
		;
#else
		farMemmove(kept->ega.program, egaSaveTable->palette, PALETTE);
#endif
	if (adapter & VA_VGA)
		readColours(kept->vga.program);
}

/* back to V on the other adapter: only the BIOS's data, the page and the cursor */
void far pascal restoreVideo(videoState *v)
{
	SKIP_IF_NOT_OURS
	setBiosData(v);
	restorePage(v);
	usePage(v);
}

/* the colours of the debugger's screen.
   bug (read, not run): _DL does not live through the first call, for the compiler works out BX in DX. The second call gets the colour of
   the border not from the palette register but from what is left there, 0 or 1 */
static void near setOwnColours(void)
{
	char far *p;

	SKIP_IF_NOT_OURS
	if (coloursKept & VA_CGA) {
		_DL = kept->cga.own;
		_BX = 0x100 | (_DL & COLOUR_SELECT) >> 5;
		_AH = VB_SET_COLOUR;
		int10();
		_BX = _DL & BORDER_COLOUR;
		_AH = VB_SET_COLOUR;
		int10();
	} else if (coloursKept & VA_MCGA) {
		_DL = kept->cga.own;
		_BX = 0x100 | (_DL & COLOUR_SELECT) >> 5;
		_AH = VB_SET_COLOUR;
		int10();
		_BX = _DL & BORDER_COLOUR;
		_AH = VB_SET_COLOUR;
		int10();
	}
	if (coloursKept & VA_EGA) {
		p = kept->ega.own;
		_DX = FP_OFF(p);
		_ES = FP_SEG(p);
		_AX = VB_SET_PALETTE;
		int10();
	} else if (coloursKept & VA_VGA)
		writeColours(kept->vga.own);
}

/* from the program's screen to the debugger's. SAVE: the state of the program's is kept */
void far pascal videoToOwn(int save)
{
	int same;

	SKIP_FOR_TWO
#if defined(TDW) && defined(BC30)
	if (hasVideoDll()) {
		videoDebuggerScreen();
		return;
	}
#endif
	egaPlanes &= ~PS_ALL;
	same = sameAdapter();
	if (save)
		readVideo(&screenOfProgram);
	waitRetrace = !allowSnow && ourScreen.snow;
	if (same || sameAdapter()) {
		keepColours();
		keepFont();
		switchVideo(save ? &screenOfProgram : 0, &ourScreen);
		usePage(&ourScreen);
		saveProgramScreen();
		toScreen(ourScreen.cells, &ownScreen);
		setOwnColours();
	} else
		restoreVideo(&ourScreen);
}

/* the same for the program */
static void near setProgramColours(void)
{
	int adapter;
	char far *p;

	adapter = coloursKept & screenOfProgram.adapter;
	SKIP_FOR_TWO
	if (adapter & VA_CGA) {
		_DL = kept->cga.program;		/* bug (read, not run): as in setOwnColours() */
		_BX = 0x100 | (_DL & COLOUR_SELECT) >> 5;
		_AH = VB_SET_COLOUR;
		int10();
		_BX = _DL & BORDER_COLOUR;
		_AH = VB_SET_COLOUR;
		int10();
	} else if (adapter & VA_MCGA) {
		_DL = kept->cga.program;
		_BX = 0x100 | (_DL & COLOUR_SELECT) >> 5;
		_AH = VB_SET_COLOUR;
		int10();
		_BX = _DL & BORDER_COLOUR;
		_AH = VB_SET_COLOUR;
		int10();
	}
	if (adapter & VA_EGA) {
#ifdef TDW
		p = windowsPalette;
#else
		p = kept->ega.program;
#endif
		_DX = FP_OFF(p);
		_ES = FP_SEG(p);
		_AX = VB_SET_PALETTE;
		int10();
	}
	if (adapter & VA_VGA)
		writeColours(kept->vga.program);
}

/* from the debugger's screen to the program's */
void far videoToProgram(void)
{
	int isOwn;

#ifdef TDW
	if (displayMode == DISPLAY_TWO) {
		(void)0;		/* match: a statement without code was here, or the comparison would jump to the end itself */
		return;
	}
#ifdef BC30
	if (hasVideoDll()) {
		videoWindowsScreen();
		return;
	}
#endif
#endif
	if ((isOwn = videoNow == &ourScreen) != 0)
		readVideo(&ourScreen);
	waitRetrace = !allowSnow && screenOfProgram.snow;
	if (sameAdapter()) {
		toScreen(screenOfProgram.cells, &ownScreen);
		switchVideo(isOwn ? &ourScreen : 0, &screenOfProgram);
		if (egaPlanes & PS_FONT_SAVED)
			restorePlane();
		setProgramColours();
	} else
		restoreVideo(&screenOfProgram);
}

/* an empty screen in the present mode. For the shell it is enough to clear the page */
void far clearOnShell(void)
{
	videoState now;

	SKIP_FOR_TWO
	setOwnColours();
	readVideo(&now);
	if (runningShell && now.page) {
		_DH = now.rows;
		_DL = now.columns;
		_AX = VB_CLEAR;
		_BH = GREY_BLANK >> 8;
		_CX = 0;
		int10();
	} else
		changeMode(&now, &now);
}

int far sameAdapter(void)
{
	return ourScreen.adapter == screenOfProgram.adapter;
}

#ifndef TDW
/* a new program gets an empty screen in the mode that there was at the start.
   bug (read, not run): the mode of the program is compared with itself, so this never happens */
void far resetProgramScreen(void)
{
	int far *cells;

#if defined(INSTALLER) || defined(BC30) && !defined(TD286)
	/* match: the original jumps over a jump here, which only a switch leaves */
	switch (linkOpen) {
	case 0:
	if ((displayMode == DISPLAY_SWAP || displayMode == DISPLAY_FLIP) && screenSwapping
	    && screenOfProgram.realMode != screenOfProgram.realMode) {
#else
	if (!linkOpen && (displayMode == DISPLAY_SWAP || displayMode == DISPLAY_FLIP) && screenSwapping
	    && screenOfProgram.realMode != screenOfProgram.realMode) {
#endif
		cells = screenOfProgram.cells;
		programShown = 1;
		screenOfProgram = firstVideo;
		screenOfProgram.cells = cells;
		fillBuffer(screenOfProgram.cells, &largestScreen, GREY_BLANK);
		showProgramScreen();
		moveCursor(&origin);
		saveProgramScreen();
		showOwnScreen();
		programShown = 0;
	}
#if defined(INSTALLER) || defined(BC30) && !defined(TD286)
	}
#endif
}
#endif
