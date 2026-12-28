/* opts: -O -Z -k- */
/* match: -k- leaves out the stack frame of functions that do not need one */
/* CLRSCR: clear the text window */
#include <stdio.h>
#include <dos.h>
#include <conio.h>
#include <_clib1.h>

/* clears the window and puts the cursor in its top left corner */
void clrscr(void)
{
    __scroll(6, _video.windowx1, _video.windowy1, _video.windowx2, _video.windowy2, 0);
    _DL = _video.windowx1;
    _DH = _video.windowy1;
    _AH = 2;                    /* int 10h: set the cursor */
    _BH = 0;
    _VideoInt();
}
