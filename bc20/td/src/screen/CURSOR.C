/* target: seg025 */
/* tprof: seg049 */
/* td286: seg021 */
/* td286 bc30: seg022 */
/* tdw: seg004_1742 */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -r- -B */
/* opts: -mm -O -d -Y -Z -r- */
/* tprof bc30: seg056 */
/* tdw bc30: seg005_18E6 */
/* tprofw bc30: seg004_164A */
/* td bc30: seg025 */
/* CURSOR.C: the cursor and the pages of the screen, by the video BIOS */
#include <dos.h>
#include "VIDEO.H"
#ifdef TDW
#include "SCREEN.H"
#include "CONFIG.H"
#undef outportb

/* In Windows the BIOS knows only the program's screen. When the debugger has the monochrome one, it sets that one's cursor itself */
#define CRTC		0x3B4		/* the monochrome adapter's: the number of a register, and at the next port its value */
#define CURSOR_HIGH	0xE
#define CURSOR_LOW	0xF
#endif

void far pascal setCursor(int page, int row, int column)
{
#ifdef TDW
	unsigned at;

	if (displayMode == DISPLAY_TWO) {
		at = row * COLUMNS + column;
		outportb(CRTC, CURSOR_LOW);
		outportb(CRTC + 1, at);
		outportb(CRTC, CURSOR_HIGH);
		outportb(CRTC + 1, at >> 8);
		return;
	}
#endif
	_DI = 0;
	_DH = row;
	_DL = column;
	_BH = page;
	_AH = VB_SET_CURSOR;
	geninterrupt(VIDEO);
}

/* the row in the high byte and the column in the low one, as in a place */
int far pascal getCursor(int page)
{
#ifdef TDW
	if (displayMode == DISPLAY_TWO)
		return 0;
#endif
	_DI = 0;
	_AH = VB_GET_CURSOR;
	_BH = page;
	geninterrupt(VIDEO);
	return _DX;
}

void far pascal showPage(int page)
{
	_DI = 0;
	_AH = VB_SHOW_PAGE;
	_AL = page;
	geninterrupt(VIDEO);
}

void far pascal setCursorShape(int lines)
{
	_DI = 0;
	_AH = VB_SET_SHAPE;
	_CX = lines;
	geninterrupt(VIDEO);
}

int far getCursorShape(void)
{
	_DI = 0;
	_AH = VB_GET_CURSOR;
	geninterrupt(VIDEO);
	return _CX;
}
