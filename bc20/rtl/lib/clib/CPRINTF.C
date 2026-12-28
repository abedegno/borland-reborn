/* opts: -O -Z */
/* CPRINTF: formatted output to the console, and the function that writes to the window */
#include <stdio.h>
#include <dos.h>
#include <conio.h>
#include <_clib1.h>

/* writes n characters in the text window and moves the cursor; gives the last character */
int pascal near __cputn(const void *s, unsigned n, void *stream)
{
    int x, y;
    unsigned char c;
    int cell;

    c = 0;
    x = (unsigned char)_wherexy();
    y = (unsigned char)(_wherexy() >> 8);
    while (n--) {
        switch (c = *((const char *)s)++) {
        case 7:
            _AH = 0x0E;                     /* the BIOS rings the bell */
            _AL = 7;
            _VideoInt();
            break;
        case 8:
            if (_video.windowx1 < x) x--;
            break;
        case 13:
            x = _video.windowx1;
            break;
        case 10:
            y++;
            break;
        default:
            if (!_video.graphicsmode && directvideo) {
                _AH = _video.attribute;     /* match: the cell is made in AX */
                _AL = c;
                cell = _AX;
                __vram(__vptr(x + 1, y + 1), &cell, 1);
            }
            else {
                _DL = x;
                _DH = y;
                _AH = 2;                    /* set the cursor */
                _BH = 0;
                _VideoInt();
                _BL = _video.attribute;
                _AL = c;
                _AH = 9;                    /* write a character and its attribute */
                _BH = 0;
                _CX = 1;
                _VideoInt();
            }
            x++;
            break;
        }
        if (_video.windowx2 < x) {          /* past the right side: next line */
            x = _video.windowx1;
            y += _wscroll;
        }
        if (_video.windowy2 < y) {          /* past the bottom: scroll */
            __scroll(6, _video.windowx1, _video.windowy1, _video.windowx2, _video.windowy2, 1);
            y--;
        }
    }
    _DL = x;
    _DH = y;
    _AH = 2;
    _BH = 0;
    _VideoInt();
    return c;
}

/* printf to the console */
int cprintf(const char *format, ...)
{
    return __vprinter(__cputn, NULL, format, (void _ss *)(&format + 1));
}
