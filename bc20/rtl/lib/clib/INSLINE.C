/* opts: -O -Z -k- */
/* match: -k- leaves out the stack frame of functions that do not need one */
/* INSLINE: insert and delete lines of the window */
#include <stdio.h>
#include <conio.h>
#include <_clib1.h>

/* puts an empty line at the cursor; the lines below move down */
void insline(void)
{
    __scroll(7, _video.windowx1, _wherexy() >> 8, _video.windowx2, _video.windowy2, 1);
}

/* removes the cursor's line; the lines below move up */
void delline(void)
{
    __scroll(6, _video.windowx1, _wherexy() >> 8, _video.windowx2, _video.windowy2, 1);
}
