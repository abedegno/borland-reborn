/* opts: -O -Z */
/* NEW: operator new, and the function it calls when memory runs out. */
#include <stdlib.h>

/* match: without new.h: after its extern declaration, the huge model would load _new_handler's
   segment again at each use */
typedef void (*pvf)();

pvf _new_handler;                       /* 0: operator new returns 0 */

/* sets the function to call, and returns the old one */
pvf set_new_handler(pvf handler)
{
    pvf old = _new_handler;
    _new_handler = handler;
    return old;
}

/* allocates memory, and lets the handler make room until it works. Every size gets an address of
   its own, 0 too. */
void *operator new(unsigned size)
{
    void *block;
    size = size ? size : 1;
    while ((block = malloc(size)) == 0 && _new_handler != 0)
        _new_handler();
    return block;
}
