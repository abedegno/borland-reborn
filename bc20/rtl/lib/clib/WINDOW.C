/* opts: -O -Z */
/* WINDOW.C: window(). */
#include <dos.h>
#include <conio.h>
#include "_clib2.h"

void window(int left, int top, int right, int bottom)	/* sets the text window, corners from 1, and puts the cursor in its first cell; does nothing if it is not on the screen */
{
	left--;
	right--;
	top--;
	bottom--;
	if (left >= 0 && _video.screenwidth > right
	 && top >= 0 && _video.screenheight > bottom
	 && right - left >= 0 && bottom - top >= 0) {
		_video.windowx1 = left;
		_video.windowx2 = right;
		_video.windowy1 = top;
		_video.windowy2 = bottom;
		_DL = left;
		_DH = top;
		_AH = 2;
		_BH = 0;
		_VideoInt();
	}
}
