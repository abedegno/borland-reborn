/* opts: -O -Z */
/* GOTOXY.C: gotoxy(), which moves the cursor */
#include <stdio.h>
#include <dos.h>
#include <conio.h>
#include <_video.h>

/* moves to a column and row of the window, counted from 1; does nothing outside it */
void gotoxy(int x, int y)
{
    unsigned char row, column;

    row = (unsigned char)y - 1;
    row += _video.windowy1;
    column = (unsigned char)x - 1;
    column += _video.windowx1;
    if (row >= _video.windowy1 && row <= _video.windowy2 &&
        column >= _video.windowx1 && column <= _video.windowx2) {
        _DL = column;
        _DH = row;
        _AH = 2;                /* int 10h: set the cursor */
        _BH = 0;
        _VideoInt();
    }
}
