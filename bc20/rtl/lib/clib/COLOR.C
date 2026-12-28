/* opts: -O -Z -k- */
/* match: -k- leaves out the stack frame of functions that do not need one */
/* COLOR: the colours of new text */
#include <stdio.h>
#include <conio.h>
#include <_clib1.h>

/* sets the foreground colour and the blink bit */
void textcolor(int color)
{
    _video.attribute = (_video.attribute & 0x70) | (color & 0x8F);
}

/* sets the background colour */
void textbackground(int color)
{
    _video.attribute = (_video.attribute & 0x8F) | ((color << 4) & 0x7F);
}

/* sets the whole attribute */
void textattr(int attribute)
{
    _video.attribute = attribute;
}

/* turns the intensity bit on */
void highvideo(void)
{
    _video.attribute |= 8;
}

/* turns the intensity bit off */
void lowvideo(void)
{
    _video.attribute &= ~8;
}

/* goes back to the colours the program started with */
void normvideo(void)
{
    _video.attribute = _video.normattr;
}
