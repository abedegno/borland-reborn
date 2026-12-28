/* opts: -O -Z */
/* CALLOC.C: calloc(), which allocates cleared memory */
#include <stdlib.h>
#include <mem.h>

/* allocates an array of n elements and sets it to zeros; NULL when it needs 64K or more */
void *calloc(size_t n, size_t size)
{
    unsigned long total;
    char *block;

    total = (unsigned long)n * size;
    block = total > 0xFFFF ? NULL : malloc((size_t)total);
    if (block != NULL) setmem(block, (size_t)total, 0);
    return block;
}
