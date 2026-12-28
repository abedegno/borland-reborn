/* opts: -O -Z */
/* CLREOL: clear the rest of a line */
#include <stdio.h>
#include <conio.h>
#include <_clib1.h>

/* clears from the cursor to the right side of the window */
void clreol(void)
{
    int row;

    row = (unsigned char)(_wherexy() >> 8);
    __scroll(6, _wherexy(), row, _video.windowx2, row, 0);
}
