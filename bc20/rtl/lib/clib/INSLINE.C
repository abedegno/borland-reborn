/* opts: -O -Z -k- */
/* INSLINE.C: insline() and delline(), which insert and delete lines of the window */
/* match: -k- leaves out the stack frame of functions that do not need one */
#include <stdio.h>
#include <conio.h>
#include <_video.h>

/* puts an empty line at the cursor; the lines below move down */
void insline(void)
{
    __scroll(SCROLL_DOWN, _video.windowx1, _wherexy() >> 8, _video.windowx2, _video.windowy2, 1);
}

/* removes the cursor's line; the lines below move up */
void delline(void)
{
    __scroll(SCROLL_UP, _video.windowx1, _wherexy() >> 8, _video.windowx2, _video.windowy2, 1);
}
