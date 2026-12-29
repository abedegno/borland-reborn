/* target: seg029 */
/* opts: -mm -O -d -Y -Z -Tm2 */
/* VIDEO.C: saves and restores the state of the video adapter: the BIOS's variables, the mode, the number of lines, the
   palettes and the font. -Z shows in keepEgaPalette(): without it AX is loaded again; -Tm2 as in BLIT.C */
#include <dos.h>
#include "TD.H"
#include "B1.H"
#include "A3.H"

void far pascal identifyVideo(videoState far *v);	/* seg030_0023 */

/* offsets in the BIOS's data, from 0040:0000 */
#define BD_EQUIPMENT	0x10
#define BD_MODE		0x49		/* and what follows: 30 bytes */
#define BD_PALETTE	0x66
#define BD_LAST_ROW	0x84		/* and what follows: 12 bytes */

/* 6845 registers */
#define CRT_START_HIGH	0xC
#define CRT_START_LOW	0xD
#define CRT_UNDERLINE	0x14

#define EGA_CURSOR_AS_IS 1		/* in the BIOS's egaInfo: it does not fit the cursor to the characters */
#define EGA_MEMORY	0x60		/* more than 64 KB */

#define PALETTE		17		/* bytes: the 16 registers and the colour of the border */
#define COLOUR_SELECT	0x20		/* in the CGA's palette register: the colours of mode 4 */

/* the table that 0040:00A8 points to. When it has the address of a palette, the BIOS writes there what it sets */
typedef struct {
	void far *parameters;
	char far *palette;
	void far *others[6];
} saveTable;

/* where the colours of both screens are kept; which member is used depends on the adapter */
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

extern int coloursKept;			/* 94D6h: VA_ of the adapters whose colours are kept */
extern keptColours far *kept;		/* 38A2h */
extern saveTable far * far *biosSaveTable;	/* 3896h: 0040:00A8 */
extern int keepsFont;			/* 38A6h */
extern videoState *lastVideo;		/* 9560h: nothing sets it */
extern char inShell;			/* 89AAh: ovr102 runs the DOS shell */
extern unsigned char allowSnow;		/* 2D28h */

/* shows the page of V, with its cursor */
static void near pascal restorePage(register videoState *v)
{
	int page, start;

	page = v->page;
	start = v->pageStart >> 1;
	if (!(v->adapter & VA_MDA)) {
		_AL = page;
		_AH = 5;
		int10();
	}
	_DX = v->port;
	_AL = CRT_START_HIGH;
	asm	out	dx, al
	_DX++;
	_AX = start >> 8;
	asm	out	dx, al
	_DX--;
	_AL = CRT_START_LOW;
	asm	out	dx, al
	_DX++;
	_AL = start;
	asm	out	dx, al
	_DX = WHOLE(v->cursors[page = v->page]);
	_BH = page;
	_AH = 2;
	int10();
	_CX = v->shape;
	_AH = 1;
	int10();
}

void far pascal setBiosData(register videoState *v)
{
	*(int far *)(biosData + BD_EQUIPMENT) = v->equipment;
	farMemmove(biosData + BD_MODE, &v->mode, 30);
	farMemmove(biosData + BD_LAST_ROW, &v->lastRow, 12);
	restorePage(v);
}

void far pascal readVideo(register videoState *v)
{
	identifyVideo(v);
}

/* from the mode of FROM to that of TO, and its number of lines */
void far pascal changeMode(register videoState *from, register videoState *to)
{
	setBiosData(to);
	setMode(from, to);
	_AL = to->realMode;
	if (_AL <= 3 || _AL == MONO_MODE) {
		_CL = to->rows;
		_DX = to->adapter;
		if ((unsigned char)(biosData[BD_LAST_ROW] + 1) != _CL && _DX & (VA_EGA | VA_VGA)) {
			if (_CL == ROWS) {
				_AL = to->scanLines / ROWS;
				if (_AL == 8)
					_AL = 0x12;	/* load the font of 8 lines */
				else if (_AL == 14)
					_AL = 0x11;	/* ... of 14 lines */
				else if (_AL == 16)
					_AL = 0x14;	/* ... of 16 lines */
			} else
				_AL = 0x12;
			_AH = 0x11;
			_BL = 0;
			int10();
		}
		if ((to->adapter & (VA_EGA | VA_SPECIAL)) == VA_EGA) {
			if (biosData[BD_LAST_ROW] == ROWS - 1)
				*biosEgaInfo = *biosEgaInfo & ~EGA_CURSOR_AS_IS;
			else {
				*biosEgaInfo = *biosEgaInfo | EGA_CURSOR_AS_IS;
				_DX = to->port;
				_AL = CRT_UNDERLINE;
				asm	out	dx, al
				_DX++;
				_AL = 7;
				asm	out	dx, al
				_AH = 0x12;		/* print the screen with a routine for any number of lines */
				_BL = 0x20;
				int10();
			}
		}
	}
}

/* from one screen to the other. FROM is 0 when it is not known. 1 if the mode is another */
int far pascal switchVideo(register videoState *from, register videoState *to)
{
	int changed;
	videoState now;

	if (from)
		now = *from;
	else
		readVideo(&now);
	setBiosData(to);
	changed = to->realMode != now.realMode;
	if (changed || to->rows != now.rows || to->columns != now.columns) {
		to->realMode |= NO_CLEAR;
		changeMode(&now, to);
	}
	restorePage(to);
	identifyVideo(to);
	return changed;
}

/* give the BIOS its own table back */
void far dropPalettes(void)
{
	if (coloursKept & VA_EGA) {
		*biosSaveTable = kept->ega.oldTable;
		coloursKept = 0;
	}
}

/* The registers of an EGA cannot be read. So the BIOS gets a table with the address of a palette, and has to set the
   mode again; if it does not write its palette there, the colours cannot be kept */
void far keepEgaPalette(void)
{
	register int n;
	char far *p;

	kept->ega.oldTable = *biosSaveTable;
	if ((*biosSaveTable)->palette == 0) {
		farMemmove(kept, *biosSaveTable, sizeof(saveTable));
		kept->ega.table.palette = kept->ega.palette;
		*biosSaveTable = (saveTable far *)kept;
	}
	for (n = 0, p = (*biosSaveTable)->palette; n < PALETTE; n++)
		*p++ = 0;
	readVideo(&program);
	program.realMode |= NO_CLEAR;
	changeMode(&program, &program);
	restorePage(&program);
	readVideo(&program);
	for (n = 0, p = (*biosSaveTable)->palette; n < PALETTE; n++)
		if (*p++)
			break;
	if (n == PALETTE)
		dropPalettes();
	else
		farMemmove(kept->ega.program, (*biosSaveTable)->palette, PALETTE);
}

/* a graphics mode of the program overwrites the font of the text modes */
static void near keepFont(void)
{
	_CL = program.mode;
	_CH = program.egaInfo;
	_DX = program.adapter;
	if (keepsFont && _CL >= 13 && _DX & VA_NEWER) {
		if (_DX & VA_EGA && (_CH & EGA_MEMORY) == 0 && _CL >= 15)
			planeState = planeState | PS_ODD_EVEN | 1;
		savePlane();
	}
}

/* match: here and in the two like it, || for the adapters would give a shorter jump. The two equal branches are joined
   by the compiler */
static void near keepColours(void)
{
	register int adapter;

	adapter = coloursKept & program.adapter;
	if (adapter & VA_CGA)
		kept->cga.program = biosData[BD_PALETTE];
	else if (adapter & VA_MCGA)
		kept->cga.program = biosData[BD_PALETTE];
	if (adapter & VA_EGA)
		farMemmove(kept->ega.program, (*biosSaveTable)->palette, PALETTE);
	if (adapter & VA_VGA)
		readColours(kept->vga.program);
}

/* only the BIOS's data, the page and the cursor */
void far pascal restoreVideo(register videoState *v)
{
	setBiosData(v);
	restorePage(v);
	usePage(v);
}

/* bug: _DL does not live through the first call, for the compiler works out BX in DX. The second call gets the colour of
   the border not from the palette register but from what is left there, 0 or 1 */
static void near setOwnColours(void)
{
	char far *p;

	if (coloursKept & VA_CGA) {
		_DL = kept->cga.own;
		_BX = 0x100 | (_DL & COLOUR_SELECT) >> 5;
		_AH = 0xB;
		int10();
		_BX = _DL & 0x1F;
		_AH = 0xB;
		int10();
	} else if (coloursKept & VA_MCGA) {
		_DL = kept->cga.own;
		_BX = 0x100 | (_DL & COLOUR_SELECT) >> 5;
		_AH = 0xB;
		int10();
		_BX = _DL & 0x1F;
		_AH = 0xB;
		int10();
	}
	if (coloursKept & VA_EGA) {
		p = kept->ega.own;
		_DX = FP_OFF(p);
		_ES = FP_SEG(p);
		_AX = 0x1002;
		int10();
	} else if (coloursKept & VA_VGA)
		writeColours(kept->vga.own);
}

/* from the program's screen to the debugger's. SAVE: the state of the program's is kept */
void far pascal videoToOwn(register int save)
{
	int same;

	planeState = planeState & 0xF8;
	same = sameAdapter();
	if (save)
		readVideo(&program);
	waitForRetrace = !allowSnow && own.snow;
	if (same || sameAdapter()) {
		keepColours();
		keepFont();
		switchVideo(save ? &program : 0, &own);
		usePage(&own);
		saveProgramScreen();
		toScreen(own.cells, &ownScreen);
		setOwnColours();
	} else
		restoreVideo(&own);
}

static void near setProgramColours(void)
{
	register int adapter;
	char far *p;

	adapter = coloursKept & program.adapter;
	if (adapter & VA_CGA) {
		_DL = kept->cga.program;		/* bug: as in setOwnColours() */
		_BX = 0x100 | (_DL & COLOUR_SELECT) >> 5;
		_AH = 0xB;
		int10();
		_BX = _DL & 0x1F;
		_AH = 0xB;
		int10();
	} else if (adapter & VA_MCGA) {
		_DL = kept->cga.program;
		_BX = 0x100 | (_DL & COLOUR_SELECT) >> 5;
		_AH = 0xB;
		int10();
		_BX = _DL & 0x1F;
		_AH = 0xB;
		int10();
	}
	if (adapter & VA_EGA) {
		p = kept->ega.program;
		_DX = FP_OFF(p);
		_ES = FP_SEG(p);
		_AX = 0x1002;
		int10();
	}
	if (adapter & VA_VGA)
		writeColours(kept->vga.program);
}

void far videoToProgram(void)
{
	register int isOwn;

	isOwn = lastVideo == &own;
	if (isOwn)
		readVideo(&own);
	waitForRetrace = !allowSnow && program.snow;
	if (sameAdapter()) {
		toScreen(program.cells, &ownScreen);
		switchVideo(isOwn ? &own : 0, &program);
		if (planeState & PS_FONT_SAVED)
			restorePlane();
		setProgramColours();
	} else
		restoreVideo(&program);
}

/* an empty screen in the present mode. For the shell it is enough to clear the page */
void far clearOnShell(void)
{
	videoState now;

	setOwnColours();
	readVideo(&now);
	if (inShell && now.page) {
		_DH = now.rows;
		_DL = now.columns;
		_AX = 0x600;
		_BH = 7;
		_CX = 0;
		int10();
	} else
		changeMode(&now, &now);
}

int far sameAdapter(void)
{
	return own.adapter == program.adapter;
}

/* a new program gets an empty screen in the mode that there was at the start.
   bug: the mode of the program is compared with itself, so this never happens */
void far resetProgramScreen(void)
{
	int far *cells;

	if (!linkOpen && (displayMode == DISPLAY_SWAP || displayMode == DISPLAY_FLIP) && screenSwapping
	    && program.realMode != program.realMode) {
		cells = program.cells;
		programShown = 1;
		program = started;
		program.cells = cells;
		fillBuffer(program.cells, &largestScreen, GREY_BLANK);
		showProgramScreen();
		moveCursor(&origin);
		saveProgramScreen();
		showOwnScreen();
		programShown = 0;
	}
}
