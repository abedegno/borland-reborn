/* opts: -O -Z */
/* GFREEMEM.C: _graphfreemem(), how the graphics library frees memory */
#include <alloc.h>
#include <graphics.h>

/* a program may put its own function in place of this one, so it also gets the size */
void far _graphfreemem(void far *ptr, unsigned size)
{
    free((void *)ptr);
}
