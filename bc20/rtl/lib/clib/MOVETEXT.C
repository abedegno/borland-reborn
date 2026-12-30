/* opts: -O -Z */
/* MOVETEXT.C: movetext() */
#include <conio.h>
#include <_video.h>

/* copies a box of text to another place on the screen: 1, or 0 if either box is off the screen */
#ifdef TC101
int movetext(int left, int top, int right, int bottom, int destleft, int desttop)
#else
int movetext(int left, register int top, int right, int bottom, int destleft, int desttop)
#endif
{
	int first, last, step;
#ifdef TC101
	register int y;
#else
	int y;
#endif

	if (!__validatexy(left, top, right, bottom)
	 || !__validatexy(destleft, desttop, destleft + (right - left), desttop + (bottom - top)))
		return 0;
	first = top;
	last = bottom;
	step = 1;
	if (top < desttop) {	/* moving down: from the last line, as the boxes may overlap */
		first = bottom;
		last = top;
		step = -1;
	}
	for (y = first; y != last + step; y += step)
		__screenio(__vptr(destleft, desttop + (y - top)), __vptr(left, y), right - left + 1);
	return 1;
}
