/* opts: -O -Z -k- */
/* CLRSCR.C: clrscr(), which clears the text window */
/* match: -k- leaves out the stack frame of functions that do not need one */
#include <stdio.h>
#include <dos.h>
#include <conio.h>
#include <_video.h>

/* clears the window and puts the cursor in its top left corner */
void clrscr(void)
{
    __scroll(SCROLL_UP, _video.windowx1, _video.windowy1, _video.windowx2, _video.windowy2, 0);
    _DL = _video.windowx1;
    _DH = _video.windowy1;
    _AH = 2;                    /* int 10h: set the cursor */
    _BH = 0;
    _VideoInt();
}
