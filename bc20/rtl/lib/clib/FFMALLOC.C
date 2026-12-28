/* opts: -O -Z */
/* FFMALLOC.C: _ffarmalloc(), farmalloc for callers that call far in every model */
#include <alloc.h>
#include <_heap.h>

/* allocates from the far heap */
void far * far _ffarmalloc(unsigned long size)
{
    return farmalloc(size);
}
