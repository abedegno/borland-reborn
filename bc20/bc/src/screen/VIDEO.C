/* target: seg058 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 58 at 0000 */
/* VIDEO.C: changes between the user program's screen and the IDE's: the BIOS's variables, the mode, the number of lines, the palettes and
   the font; and sets up the IDE's screen. The debugger has the first half in a later form (td/src/screen/VIDEO.C) */
#include <dos.h>
#include "RTL.H"
#include "VIDEO.H"
#include "SCREEN.H"
#include "SCRCOLRS.H"
#include "IDEWIN.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "MOUSE.H"
#include "KEYS.H"
#include "MENUS.H"
#include "IDEMAIN.H"
#include "EDBUFFER.H"
#include "SAVEDWIN.H"

#define EGA_CURSOR_AS_IS 1		/* in the BIOS's egaInfo: it does not fit the cursor to the characters */
#define EGA_MEMORY	0x60		/* more than 64 KB */
#define CRT_UNDERLINE	0x14		/* register */
#define COLOUR_SELECT	0x20		/* in the CGA's palette register: the colours of mode 4 */
#define CGA_BORDER	0x1F		/* the rest of it: the background or the border */

/* fonts, for VB_FONT */
#define FONT_14_LINES	0x11
#define FONT_8_LINES	0x12
#define FONT_16_LINES	0x14
#define PRINT_ANY_LINES	0x20		/* for VB_ALTERNATE: print the screen with a routine for any number of lines */

#define FIRST_EGA_MODE	13
#define LAST_VGA_MODE	19
#define MODE_350_LINES	15		/* the first one */
#define GRAPHICS	2		/* in modeRegister */

#define CELLS(rows)	((rows) * SCREEN_COLUMNS * 2)
#define GREY_BLANK	0x720
#define DESKTOP_CHARACTER 0xB0
#define FONT_SIZE	0x2000
#define STACK_ROOM	0x400		/* exchangeScreens() leaves this much of the stack */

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
		char program[PALETTE], own[PALETTE];
	} vga;
} keptColours;

extern unsigned ROOM_IN_WORD(void);
#ifdef BC30
#define MALLOC	newFixedBlock		/* 2.0 links the compiler's; 3.0 has the same function again next to KEYQUEUE.ASM */
#endif
extern void far *MALLOC(unsigned size);
extern unsigned stackBottom;
extern int snowOption;

unsigned char egaPlanes;
unsigned swapBytes;			/* size of the IDE's screen, which changes places with hiddenCells */
videoState originalScreen, userScreen, ideScreen;

#ifdef BC30
char far *timings;
unsigned vectorSelector;			/* for 0000:0000 */
#else
char far * far *timings = (char far * far *)0x00000074L;
#endif
unsigned char far *biosData = (unsigned char far *)0x00400000L;
unsigned char far *biosEquipment = (unsigned char far *)0x00400010L;
unsigned char far *biosModeControl = (unsigned char far *)0x00400065L;
unsigned char far *biosEgaInfo = (unsigned char far *)0x00400087L;
saveTable far * far *biosSaveTable = (saveTable far * far *)0x004000A8L;

unsigned hiddenCells = 0;		/* handle: the screen that is not shown, the user program's or the IDE's */
unsigned savedPlane = 0;
keptColours far *kept = 0;
int coloursKept = 0;			/* VA_ of the adapters whose colours are kept */
int restorePalette = 0;
int keepsFont = 1;			/* 0: there is no need */
int userShown = 0;
int userScreenLost = 0;
videoState *shownState = &ideScreen;

#ifdef BC30
#define VECTORS_SIZE	0x400
#define TIMINGS_VECTOR	0x74		/* the place of interrupt 1Dh, which is the address of the tables */
#define TIMINGS_SIZE	1000

/* in protected mode the numbers above are no segments */
void far findBiosAddresses(void)
{
	char far * far *vector;
	unsigned segment;

	vector = (char far * far *)ADDRESS(vectorSelector = selectorOf(0, VECTORS_SIZE), TIMINGS_VECTOR);
	segment = selectorOf(FP_SEG(*vector), TIMINGS_SIZE);
	timings = ADDRESS(segment, FP_OFF(*vector));
	biosData = ADDRESS(biosSegment, 0);
	biosEquipment = ADDRESS(biosSegment, 0x10);
	biosModeControl = ADDRESS(biosSegment, 0x65);
	biosEgaInfo = ADDRESS(biosSegment, 0x87);
	biosSaveTable = ADDRESS(biosSegment, 0xA8);
}

#endif
/* shows the page of V, with its cursor */
void far restorePage(videoState *v)
{
	int page = v->page;

	if (!(v->adapter & VA_MDA)) {
		_AL = page;
		_AH = VB_SHOW_PAGE;
		VIDEO_CALL();
	}
	_DX = v->cursors[page];
	_BH = page;
	_AH = VB_SET_CURSOR;
	VIDEO_CALL();
	_CX = v->shape;
	_AH = VB_SET_SHAPE;
	VIDEO_CALL();
	shownState = v;
}

/* gives the BIOS its variables of the screen V back, and shows its page */
void far setBiosData(videoState *v)
{
	*(int far *)(biosData + BD_EQUIPMENT) = v->equipment;
	RTL_MEMMOVE(biosData + BD_MODE, &v->mode, 30);
	RTL_MEMMOVE(biosData + BD_LAST_ROW, &v->lastRow, 12);
	restorePage(v);
}

/* from the mode of FROM to that of TO, and its number of lines */
void far changeMode(videoState *from, videoState *to)
{
	setMode(from, to);
	_AL = to->realMode;
	if (_AL <= COLOUR_MODE || _AL == MONO_MODE) {
		_CL = to->rows;
		_DX = to->adapter;
		if ((unsigned char)(biosData[BD_LAST_ROW] + 1) != _CL && _DX & (VA_EGA | VA_VGA)) {
			if (_CL == USUAL_ROWS) {
				_AL = to->scanLines / USUAL_ROWS;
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
			VIDEO_CALL();
		}
		if ((to->adapter & (VA_EGA | VA_ATI)) == VA_EGA) {
			if (biosData[BD_LAST_ROW] == USUAL_ROWS - 1)
				*biosEgaInfo &= ~EGA_CURSOR_AS_IS;
			else {
				*biosEgaInfo |= EGA_CURSOR_AS_IS;
				outportb(to->port, CRT_UNDERLINE);
				outportb(_DX + 1, 7);
				_AH = VB_ALTERNATE;
				_BL = PRINT_ANY_LINES;
				VIDEO_CALL();
			}
		}
	}
}

/* from the present screen, whatever it is */
void far switchVideo(videoState *to)
{
	videoState now;

	getScreenState(&now);
	setBiosData(to);
	if ((now.realMode & MODE_BITS) != (to->realMode & MODE_BITS) || to->rows != now.rows || to->columns != now.columns) {
		to->realMode |= NO_CLEAR;
		changeMode(&now, to);
	}
	restorePage(to);
	getScreenState(to);
}

/* memory for the hidden screen, the colours and the font. Returns 0 when there is not enough */
int far takeScreenRoom(void)
{
	register int colours, font;

	swapBytes = font = colours = 0;
	if (!dualMonitor) {
		switch (ideScreen.adapter & VA_ANY) {
			case VA_MDA:
				swapBytes = CELLS(USUAL_ROWS);
				keepsFont = 0;
				break;
			case VA_CGA:
				swapBytes = CELLS(USUAL_ROWS);
				colours = sizeof(kept->cga);
				coloursKept |= VA_CGA;
				keepsFont = 0;
				break;
			case VA_EGA:
				swapBytes = CELLS(EGA_ROWS);
				if (restorePalette && ideScreen.colours) {
					colours = sizeof(kept->ega);
					coloursKept |= VA_EGA;
				}
				font = FONT_SIZE;
				break;
			case VA_VGA:
				swapBytes = CELLS(VGA_ROWS);
				if (ideScreen.colours) {
					colours = sizeof(kept->vga);
					coloursKept |= VA_VGA;
				}
				font = FONT_SIZE;
				break;
			case VA_MCGA:
				swapBytes = CELLS(USUAL_ROWS);
				if (ideScreen.colours) {
					colours = sizeof(kept->cga);
					coloursKept |= VA_MCGA;
				}
				font = FONT_SIZE;
				break;
		}
	}
	if (ROOM_IN_WORD() < swapBytes + font + colours) return 0;
	if (swapBytes) {
		hiddenCells = allocHandle(swapBytes);
		unlockHandle(hiddenCells);
	}
	if (colours) kept = MALLOC(colours);
	if (keepsFont && font) {
		savedPlane = allocHandle(font);
		unlockHandle(savedPlane);
	}
	return 1;
}

/* the colours of the program's screen. The two equal branches are joined by the compiler, here and below; || would give a shorter
   jump */
void far setUserColours(void)
{
	register int adapter;
	register unsigned colour;
	char far *p;

	adapter = coloursKept & userScreen.adapter;
	if (adapter & VA_CGA) {
		colour = kept->cga.program;
		_BX = 0x100 | (colour & COLOUR_SELECT) >> 5;
		_AH = VB_SET_COLOUR;
		VIDEO_CALL();
		_BX = colour & CGA_BORDER;
		_AH = VB_SET_COLOUR;
		VIDEO_CALL();
	} else if (adapter & VA_MCGA) {
		colour = kept->cga.program;
		_BX = 0x100 | (colour & COLOUR_SELECT) >> 5;
		_AH = VB_SET_COLOUR;
		VIDEO_CALL();
		_BX = colour & CGA_BORDER;
		_AH = VB_SET_COLOUR;
		VIDEO_CALL();
	}
	if (adapter & VA_EGA) {
		p = kept->ega.program;
		_DX = FP_OFF(p);
		_ES = FP_SEG(p);
		_AX = VB_SET_PALETTE;
		VIDEO_CALL();
	}
	if (adapter & VA_VGA) writePalette(kept->vga.program);
}

/* reads the colours of the program's screen, to set them again with setUserColours() */
void far keepUserColours(void)
{
	register int adapter;

	adapter = coloursKept & userScreen.adapter;
	if (adapter & VA_CGA)
		kept->cga.program = biosData[BD_PALETTE];
	else if (adapter & VA_MCGA)
		kept->cga.program = biosData[BD_PALETTE];
	if (adapter & VA_EGA) RTL_MEMMOVE(kept->ega.program, (*biosSaveTable)->palette, PALETTE);
	if (adapter & VA_VGA) readPalette(kept->vga.program);
}

/* the colours of the IDE's screen */
void far setOwnColours(void)
{
	register unsigned colour;
	char far *p;

	if (coloursKept & VA_CGA) {
		colour = kept->cga.own;
		_BX = 0x100 | (colour & COLOUR_SELECT) >> 5;
		_AH = VB_SET_COLOUR;
		VIDEO_CALL();
		_BX = colour & CGA_BORDER;
		_AH = VB_SET_COLOUR;
		VIDEO_CALL();
	} else if (coloursKept & VA_MCGA) {
		colour = kept->cga.own;
		_BX = 0x100 | (colour & COLOUR_SELECT) >> 5;
		_AH = VB_SET_COLOUR;
		VIDEO_CALL();
		_BX = colour & CGA_BORDER;
		_AH = VB_SET_COLOUR;
		VIDEO_CALL();
	}
	if (coloursKept & VA_EGA) {
		p = kept->ega.own;
		_DX = FP_OFF(p);
		_ES = FP_SEG(p);
		_AX = VB_SET_PALETTE;
		VIDEO_CALL();
	} else if (coloursKept & VA_VGA)
		writePalette(kept->vga.own);
}

/* gives the BIOS its own table back */
void far dropPalettes(void)
{
	if (coloursKept & VA_EGA) {
		*biosSaveTable = kept->ega.oldTable;
		coloursKept = 0;
	}
}

/* The registers of an EGA cannot be read. So the BIOS gets a table with the address of a palette, and has to set the mode again; if it does
   not write its palette there, the colours cannot be kept */
void far keepEgaPalette(void)
{
	register int n;
	char far *p;

	kept->ega.oldTable = *biosSaveTable;
	if ((*biosSaveTable)->palette == 0) {
		RTL_MEMMOVE(kept, *biosSaveTable, sizeof(saveTable));
		kept->ega.table.palette = kept->ega.palette;
		*biosSaveTable = (saveTable far *)kept;
	}
	for (n = 0, p = (*biosSaveTable)->palette; n < PALETTE; n++) *p++ = 0;
	getScreenState(&originalScreen);
	originalScreen.realMode |= NO_CLEAR;
	changeMode(&originalScreen, &originalScreen);
	restorePage(&originalScreen);
	getScreenState(&originalScreen);
	for (n = 0, p = (*biosSaveTable)->palette; n < PALETTE; n++)
		if (*p++) break;
	if (n == PALETTE) dropPalettes();
}

/* reads the colours that show now as those of the IDE's screen */
void far keepOwnColours(void)
{
	if (coloursKept & VA_CGA) kept->cga.own = biosData[BD_PALETTE];
	if (coloursKept & VA_MCGA) kept->cga.own = biosData[BD_PALETTE];
	if (coloursKept & VA_EGA) {
		keepEgaPalette();
		if (coloursKept & VA_EGA) RTL_MEMMOVE(kept->ega.own, (*biosSaveTable)->palette, PALETTE);
	}
	if (coloursKept & VA_VGA) readPalette(kept->vga.own);
}

/* the user program begins with an empty screen */
void far clearHiddenCells(void)
{
	register int n;
	int far *p;

	if (!dualMonitor) {
		for (n = 0, p = (int far *)handleAddress(hiddenCells); swapBytes / 2 > n; n++) *p++ = GREY_BLANK;
		keepOwnColours();
	}
}

/* the font of the text modes, when keepFont() has saved it */
void far restoreFont(void)
{
	if (egaPlanes & PS_FONT_SAVED) restorePlane();
}

/* a graphics mode of the program overwrites the font of the text modes */
void far keepFont(void)
{
	_CL = userScreen.mode;
	_CH = userScreen.egaInfo;
	_DX = userScreen.adapter;
	if (keepsFont && _CL >= FIRST_EGA_MODE && _CL <= LAST_VGA_MODE && _DX & VA_NEWER) {
		if (_DX & VA_EGA && (_CH & EGA_MEMORY) == 0 && _CL >= MODE_350_LINES) egaPlanes |= PS_ODD_EVEN | PS_64K;
		savePlane();
	}
}

/* clears the screen that shows, by the BIOS */
void far clearIdeScreen(void)
{
	videoState now;

	getScreenState(&now);
	_DH = now.rows;
	_DL = now.columns;
	_AX = VB_CLEAR;
	_BH = GREY_BLANK >> 8;
	_CX = 0;
	VIDEO_CALL();
}

/* the cells on the screen change places with the hidden ones, by way of the free part of the stack */
#ifdef BC30
void far exchangeScreens(void)
{
	char far *hidden;
	unsigned segment;

	if (!dualMonitor) {
		if (ideScreen.snow) screenOff(&ideScreen);
		hidden = handleAddress(hiddenCells);
		segment = ideScreen.segment;
		asm push si
		asm push di
		asm push es
		asm push ds
		asm mov	ax, segment
		asm mov	es, ax
		asm mov	cx, swapBytes
		asm shr	cx, 1
		asm xor	di, di
		asm lds	si, hidden
nextCell:
		asm mov	ax, es:[di]
		asm mov	bx, [si]
		asm mov	es:[di], bx
		asm mov	[si], ax
		asm add	si, 2
		asm add	di, 2
		asm dec	cx
		asm jnz	nextCell
		asm pop	ds
		asm pop	es
		asm pop	di
		asm pop	si
		if (ideScreen.snow) screenOn(&ideScreen);
	}
}
#else
void far exchangeScreens(void)
{
	register unsigned left, at;
	char far *hidden, far *from, far *to;
	char near *buffer;
	unsigned size, n;

	if (!dualMonitor) {
		_SP -= size = _SP - stackBottom - STACK_ROOM;
		buffer = (char near *)_SP;
		if (ideScreen.snow) screenOff(&ideScreen);
		left = swapBytes;
		at = 0;
		while (left) {
			from = ADDRESS(ideScreen.segment, at);
			to = ADDRESS(ideScreen.segment, at);
			hidden = handleAddress(hiddenCells) + at;
			_AX = left < size ? left : size;
			n = _AX;
			left -= _AX;
			at += _AX;
			RTL_MEMMOVE(buffer, from, n);
			RTL_MEMMOVE(to, hidden, n);
			RTL_MEMMOVE(hidden, buffer, n);
		}
		_SP += size;
		if (ideScreen.snow) screenOn(&ideScreen);
	}
}
#endif

/* from the user program's screen to the IDE's: keeps the program's mode, colours, font and cells, and brings the IDE's back */
void far showIdeScreen(void)
{
	int same;

	egaPlanes &= ~PS_ALL;
	same = sameAdapter();
	getScreenState(&userScreen);
	if (same || sameAdapter()) {
		keepUserColours();
		keepFont();
		switchVideo(&ideScreen);
		setOwnColours();
	} else
		setBiosData(&ideScreen);
	exchangeScreens();
	screenSize = ideScreen.rows;
	userShown = 0;
	windowsOpen = 1;
}

/* brings the mode of the start back, if the program has left another one, or a cursor that is outside of the screen */
void far repairUserScreen(void)
{
	if (userScreen.adapter == originalScreen.adapter) {
		if (userScreen.modeRegister & GRAPHICS || userScreen.realMode != originalScreen.realMode || userScreen.rows != originalScreen.rows
				|| userScreen.columns != originalScreen.columns || userScreen.page
				|| (unsigned char)(userScreen.cursors[0] >> 8) >= userScreen.rows
				|| (unsigned char)userScreen.cursors[0] >= userScreen.columns)
			changeMode(&userScreen, &originalScreen);
	} else {
		*biosEquipment = originalScreen.equipment;
		_AX = originalScreen.mode;
		VIDEO_CALL();
	}
	_CX = originalScreen.shape;
	_AH = VB_SET_SHAPE;
	VIDEO_CALL();
	userScreenLost = 0;
}

/* from the IDE's screen to the user program's, the other way round */
void far showUserScreen(void)
{
	if (shownState == &ideScreen) getScreenState(&ideScreen);
	exchangeScreens();
	if (sameAdapter()) {
		switchVideo(&userScreen);
		restoreFont();
		setUserColours();
	} else
		setBiosData(&userScreen);
	userShown = 1;
	windowsOpen = 0;
	if (userScreenLost) repairUserScreen();
}

/* closes everything, for another number of lines; startIdeScreen() brings the windows back */
void far endIdeScreen(void)
{
	register int i;

	beginSavedList();
	closeMenus(0);
	closeMenu(1);
	closingAll++;
	while (windowCount) endOneWindow(activeWindow);
	closingAll--;
	for (i = 0; i < BOXES; i++) dropOpenBox(i);	/* endAll() does this again */
	endAll();
}

/* ALWAYS: sets the mode in any case, even if it looks right */
void far startIdeScreen(int always)
{
	videoState now;

	ideScreen.rows = screenSize;
	ideScreen.realMode |= NO_CLEAR;
	if (always) {
		getScreenState(&now);
		setBiosData(&ideScreen);
		changeMode(&now, &ideScreen);
		restorePage(&ideScreen);
		getScreenState(&ideScreen);
	} else
		switchVideo(&ideScreen);
	drawDesktop();
	startMouse();
	reopenAllKept();
}

/* another number of lines for the IDE's screen: closes all windows and opens them again */
void far setRows(unsigned char rows)
{
	if (rows != ideScreen.rows) {
		endIdeScreen();
		screenSize = rows;
		startIdeScreen(0);
	}
}

/* 25 lines */
void far useLargeLetters(void)
{
	setRows(USUAL_ROWS);
}

/* 43 lines on an EGA, 50 on any other adapter */
void far useSmallLetters(void)
{
	int rows;

	if (ideScreen.adapter & VA_EGA) rows = EGA_ROWS;
	else rows = VGA_ROWS;
	setRows(rows);
}

/* closes all windows, sets the mode of the IDE's screen and opens them again. ALWAYS as for startIdeScreen() */
void far resetIdeScreen(int always)
{
	endIdeScreen();
	startIdeScreen(always);
}

/* not so with two monitors */
int far sameAdapter(void)
{
	return ideScreen.adapter == userScreen.adapter;
}

/* the bottom line of the screen, as a small window */
void far openStatusLine(void)
{
	waitForRetrace(snowOption);
	boxes[STATUS_LINE_BOX].place.top = boxes[STATUS_LINE_BOX].place.bottom = ideScreen.rows - 1;
	openSimpleWindow(STATUS_LINE_BOX);
}

/* an empty desktop with the menu bar and the status line. The places where windows open depend on the number of lines */
void far drawDesktop(void)
{
	int row;
	int cells[SCREEN_COLUMNS];

	screenSize = ideScreen.rows;
	beginScreen();
	fillWords(cells, statusColours[DESKTOP_COLOUR] << 8 | DESKTOP_CHARACTER, SCREEN_COLUMNS);
	for (row = 1; row <= ideScreen.rows; row++) writeCells(1, row, SCREEN_COLUMNS, row, cells, 0);
	RTL_MEMMOVE(&menuLine, screenSize == USUAL_ROWS ? farAddress(&menuLine25) : farAddress(&menuLineMore), sizeof(menuLine));
	row = ideScreen.rows - 9 - (ideScreen.rows >= EGA_ROWS) * 3;
	windowKinds[EDITOR_WINDOW].place.bottom = row;
	windowKinds[MESSAGE_WINDOW].place.top = row + 1;
	windowKinds[WATCH_WINDOW].place.top = row + 1;
	windowKinds[PROJECT_WINDOW].place.top = row + 1;
	windowKinds[MESSAGE_WINDOW].place.bottom = ideScreen.rows - 2;
	windowKinds[WATCH_WINDOW].place.bottom = ideScreen.rows - 2;
	windowKinds[PROJECT_WINDOW].place.bottom = ideScreen.rows - 2;
	useLineOfMenu(&menuLine);
	pushMenu(0);
	pushMenu(&mainMenu);
	drawOpenMenus();
	openStatusLine();
}
