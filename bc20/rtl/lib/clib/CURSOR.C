/* opts: -O -Z */
/* CURSOR.C: _setcursortype(), the shape of the cursor */
#include <stdio.h>
#include <dos.h>
#include <conio.h>
#include <_video.h>
#define LINES43 43

/* sets no cursor, a solid block or the normal underline */
void _setcursortype(int type)
{
    int start, end;             /* scan lines of the cursor */
    struct text_info info;

    gettextinfo(&info);
    switch (type) {
    case _NOCURSOR:
        start = 0x20;           /* this bit hides the cursor */
        end = 0;
        break;
    case _SOLIDCURSOR:
        if (info.screenheight == LINES43) {
            start = 0;
            end = 8;
        }
        else {
            start = 0;
            end = info.currmode == MONO ? 12 : 7;
        }
        break;
    case _NORMALCURSOR:
        if (info.currmode == MONO) {
            start = 11;
            end = 12;
        }
        else {
            start = 6;
            end = info.screenheight == LINES43 ? 0 : 7;
        }
        break;
    }
    _CH = start;
    _CL = end;
    _AH = 1;                    /* int 10h: set the cursor's shape */
    _VideoInt();
}
