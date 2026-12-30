/* opts: -O -Z */
/* OLDDEL: operator delete with a size, as older compilers called it. */
#include <stdlib.h>
#ifndef TC101
#include <new.h>
#endif

/* gives the memory back; the size is not needed */
void operator delete(void *block, unsigned)
{
    free(block);
}
