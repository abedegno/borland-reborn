/* opts: -O -Z */
/* TEXTMODE.C: textmode(). */
#include <conio.h>
#include "_clib2.h"

void textmode(int mode)	/* sets the video mode; LASTMODE: the current one again */
{
	if (mode == LASTMODE)
		mode = _video.currmode;
	_crtinit(mode);
	_video.attribute = _video.normattr;
}
