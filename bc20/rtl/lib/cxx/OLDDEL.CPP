/* opts: -O -Z */
/* OLDDEL: operator delete with a size, as older compilers called it. */
#include <stdlib.h>
#include <new.h>

/* gives the memory back; the size is not needed */
void operator delete(void *block, unsigned)
{
    free(block);
}
