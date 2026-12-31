/* opts: -O -Z */
/* SCROLL.C: __scroll(), scrolling part of the text screen */
#include <dos.h>
#include <conio.h>
#include <_video.h>

static void pascal near blankline(int *line, int left, int right)	/* fills line with blank cells for columns left to right */
{
#ifdef TC101
	_CX = *line;		/* the attribute of the first cell */
#else
	_CH = _video.attribute;
#endif
	_CL = ' ';
	for (; left <= right; left++)
		*line++ = _CX;
}

/* Scrolls a box, its corners from 0, by some lines: func is the BIOS's, 6 up or 7 down.
 * One line in text mode is moved with movetext(), anything else through the BIOS.
 * bug of 2.0 (seen by running): the blank line for the row that comes free is made but never put on the screen, so that
 * row keeps its old text (Turbo C++ 1.01 and Borland C++ 3.0 write it there with puttext(), in the colours that its first cell had). */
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
#if defined TC101 || defined BC30
			gettext(left, bottom, left, bottom, line);
#endif
			blankline(line, left, right);
#if defined TC101 || defined BC30
			puttext(left, bottom, right, bottom, line);
#endif
		} else {
			movetext(left, top, right, bottom - 1, left, top + 1);
#if defined TC101 || defined BC30
			gettext(left, top, left, top, line);
#endif
			blankline(line, left, right);
#if defined TC101 || defined BC30
			puttext(left, top, right, top, line);
#endif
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
