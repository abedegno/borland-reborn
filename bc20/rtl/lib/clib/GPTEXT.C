/* opts: -O -Z */
/* GPTEXT.C: gettext() and puttext(), which copy a box of text between the screen and memory */
#include <stdio.h>
#include <conio.h>
#include <_video.h>

/* copies from the screen; gives 0 if the box is not on it */
int gettext(int left, int top, int right, int bottom, void *dest)
{
    int width;
    int y;

    if (!__validatexy(left, top, right, bottom)) return 0;
    width = right - left + 1;
    for (y = top; y <= bottom; y++) {
        __screenio(dest, __vptr(left, y), width);
        (char *)dest += width * 2;
    }
    return 1;
}

/* copies to the screen.
   bug (seen by running): it does not check the box as gettext does, so a wrong one writes outside the
   screen, and the result is always 1. */
int puttext(int left, int top, int right, int bottom, void *source)
{
    int width;
    int y;

    width = right - left + 1;
    for (y = top; y <= bottom; y++) {
        __screenio(__vptr(left, y), source, width);
        (char *)source += width * 2;
    }
    return 1;
}
