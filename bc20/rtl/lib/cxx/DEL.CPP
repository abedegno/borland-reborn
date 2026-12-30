/* opts: -O -Z */
/* DEL: operator delete. */
#include <stdlib.h>
#ifndef TC101
#include <new.h>
#endif

/* gives the memory back */
void operator delete(void *block)
{
    free(block);
}
