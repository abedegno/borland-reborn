/* opts: -O -Z */
/* SCROLL.C: __scroll(), scrolling part of the text screen. */
#include <dos.h>
#include <conio.h>
#include "_clib2.h"

#define SCROLL_UP	6	/* the BIOS's function */

static void pascal near blankline(int *line, int left, int right)	/* fills line with blank cells for columns left to right */
{
	_CH = _video.attribute;
	_CL = ' ';
	for (; left <= right; left++)
		*line++ = _CX;
}

/* Scrolls a box, its corners from 0, by some lines: func is the BIOS's, 6 up or 7 down.
 * One line in text mode is moved with movetext(), anything else through the BIOS.
 * bug: the blank line for the row that comes free is made but never put on the screen, so that
 * row keeps its old text (Turbo C++ 1.01 writes it there with puttext()). */
void pascal near __scroll(unsigned char func, unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, unsigned char lines)
{
	int line[80];

	if (!_video.graphicsmode && directvideo && lines == 1) {
		left++;
		top++;
		right++;
		bottom++;
		if (func == SCROLL_UP) {
			movetext(left, top + 1, right, bottom, left, top);
			blankline(line, left, right);
		} else {
			movetext(left, top, right, bottom - 1, left, top + 1);
			blankline(line, left, right);
		}
	} else {
		_BH = _video.attribute;
		_AH = func;
		_AL = lines;
		_CH = top;
		_CL = left;
		_DH = bottom;
		_DL = right;
		_VideoInt();
	}
}
