/* opts: -O1 */
/* NEWF: operator new for blocks on the far heap, for classes with far pointers. */
#include <alloc.h>
#include <new.h>

void far *operator new(unsigned long size)
{
    void far *block;

    size = size ? size : 1;
    while ((block = farmalloc(size)) == 0 && _new_handler != 0)
        _new_handler();
    return block;
}
