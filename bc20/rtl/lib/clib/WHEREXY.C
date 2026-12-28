/* opts: -O -Z -k- */
/* WHEREXY.C: wherex() and wherey(), and _wherexy(). */
#include <dos.h>
#include "_clib2.h"
#include <conio.h>

unsigned near _wherexy(void)	/* the cursor's row (high byte) and column on the screen, from 0 */
{
	_AH = 3;
	_BH = 0;
	_VideoInt();
	return _DX;
}

int wherex(void)	/* the cursor's column in the window, from 1 */
{
	return (unsigned char)_wherexy() - _video.windowx1 + 1;
}

int wherey(void)	/* the cursor's row in the window, from 1 */
{
	return (unsigned char)(_wherexy() >> 8) - _video.windowy1 + 1;
}
