/* target: seg025 */
/* tprof: seg049 */
/* td286: seg021 */
/* opts: -mm -O -d -Y -Z */
/* CURSOR.C: the BIOS's cursor and pages */
#include <dos.h>
#include "SCREEN.H"

#define VIDEO	0x10

void far pascal setCursor(int page, int row, int column)
{
	_DI = 0;
	_DH = row;
	_DL = column;
	_BH = page;
	_AH = 2;
	geninterrupt(VIDEO);
}

int far pascal getCursor(int page)
{
	_DI = 0;
	_AH = 3;
	_BH = page;
	geninterrupt(VIDEO);
	return _DX;
}

void far pascal showPage(int page)
{
	_DI = 0;
	_AH = 5;
	_AL = page;
	geninterrupt(VIDEO);
}

void far pascal setCursorShape(int lines)
{
	_DI = 0;
	_AH = 1;
	_CX = lines;
	geninterrupt(VIDEO);
}

int far getCursorShape(void)
{
	_DI = 0;
	_AH = 3;
	geninterrupt(VIDEO);
	return _CX;
}
