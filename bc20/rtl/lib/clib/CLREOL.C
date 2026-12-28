/* opts: -O -Z */
/* CLREOL.C: clreol(), which clears the rest of a line */
#include <stdio.h>
#include <conio.h>
#include <_video.h>

/* clears from the cursor to the right side of the window */
void clreol(void)
{
    int row;

    row = (unsigned char)(_wherexy() >> 8);
    __scroll(SCROLL_UP, _wherexy(), row, _video.windowx2, row, 0);
}
