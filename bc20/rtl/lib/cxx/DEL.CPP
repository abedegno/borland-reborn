/* opts: -O -Z */
/* DEL: operator delete. */
#include <stdlib.h>
#include <new.h>

/* gives the memory back */
void operator delete(void *block)
{
    free(block);
}
