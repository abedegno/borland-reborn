/* target: seg025 */
/* tprof: seg049 */
/* td286: seg021 */
/* opts: -mm -O -d -Y -Z -r- */
/* CURSOR.C: the cursor and the pages of the screen, by the video BIOS */
#include <dos.h>
#include "VIDEO.H"

void far pascal setCursor(int page, int row, int column)
{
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
