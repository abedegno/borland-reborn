/* opts: -O -Z */
/* VIDINFO.C: gettextinfo(). */
#include <conio.h>
#include "_clib2.h"

void gettextinfo(struct text_info *r)	/* fills r with the text window, attributes, mode, screen size and cursor */
{
	*r = *(struct text_info *)&_video;	/* _video starts with the same fields; the last two are set below */
	r->winleft = r->winleft + 1;
	r->wintop = r->wintop + 1;
	r->winright = r->winright + 1;
	r->winbottom = r->winbottom + 1;
	r->curx = wherex();
	r->cury = wherey();
}
