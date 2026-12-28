/* opts: -O -Z */
/* GGETMEM.C: _graphgetmem(), how the graphics library gets memory */
#include <alloc.h>
#include <graphics.h>

/* a program may put its own function in place of this one */
void far * far _graphgetmem(unsigned size)
{
    return malloc(size);
}
