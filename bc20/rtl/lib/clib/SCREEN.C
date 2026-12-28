/* opts: -O -Z */
/* SCREEN.C: __screenio() and __validatexy(), access to the text screen's cells. */
#include <dos.h>
#include <conio.h>
#include "_clib2.h"

static unsigned pascal near ptr2pos(void far *p)	/* the row (high byte) and column of the cell at p in the screen's memory */
{
	unsigned cell;
	unsigned char row, col;

	cell = FP_OFF(p) >> 1;
	row = cell / _video.screenwidth;
	col = cell - row * _video.screenwidth;
	_AH = row;
	_AL = col;
	return _AX;
}

static void pascal near movecursor(unsigned *pos, unsigned *cursor)	/* moves the cursor to *pos if it is not there yet, then steps *pos to the next cell */
{
	_DX = *pos;
	if (_DX != *cursor) {
		_BH = 0;
		_AH = 2;
		_VideoInt();
		*cursor = _DX;
	}
	_DL++;
	if (_DL >= _video.screenwidth) {
		_DH++;
		_DL = 0;
	}
	*pos = _DX;
}

static void pascal near biosio(unsigned far *dst, unsigned far *src, int n)	/* copies n cells through the BIOS, one at a time, where dst or src is in the screen's memory */
{
	unsigned dstpos, srcpos, cursor, save;
	int dstscreen, srcscreen;
	unsigned cell;

	cursor = save = _wherexy();
	if ((dstscreen = (FP_SEG(dst) == FP_SEG(_video.displayptr))) != 0)
		dstpos = ptr2pos(dst);
	if ((srcscreen = (FP_SEG(src) == FP_SEG(_video.displayptr))) != 0)
		srcpos = ptr2pos(src);
	while (n--) {
		if (srcscreen) {
			movecursor(&srcpos, &cursor);
			_BH = 0;
			_AH = 8;
			_VideoInt();
			cell = _AX;
		} else
			cell = *src++;
		if (dstscreen) {
			movecursor(&dstpos, &cursor);
			_AX = cell;
			_BL = _AH;
			_CX = 1;
			_BH = 0;
			_AH = 9;
			_VideoInt();
		} else
			*dst++ = cell;
	}
	_DX = save;
	_BH = 0;
	_AH = 2;
	_VideoInt();
}

void pascal near __screenio(void far *dst, void far *src, int n)	/* copies n cells to, from or on the screen, directly or through the BIOS */
{
	if (!_video.graphicsmode && directvideo)
		__vram(dst, src, n);
	else
		biosio(dst, src, n);
}

int pascal near __validatexy(int left, int top, int right, int bottom)	/* is the box on the screen, and not inside out? */
{
	_CX = _video.screenwidth;	/* match: in named variables, these two get other registers */
	_DX = _video.screenheight;
	if (left <= _CX && right <= _CX && left <= right
	 && top <= _DX && bottom <= _DX && top <= bottom)
		return 1;
	return 0;
}
