/* opts: -O -Z */
/* FFMALLOC: farmalloc for callers that call far in every model */
#include <alloc.h>

/* allocates from the far heap */
void far * far _ffarmalloc(unsigned long size)
{
    return farmalloc(size);
}
