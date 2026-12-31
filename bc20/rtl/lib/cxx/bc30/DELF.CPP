/* opts: -O1 */
/* DELF: operator delete for far pointers. With near data a block can be from either heap. */
#include <alloc.h>
#include <dos.h>

#if defined(__TINY__) || defined(__SMALL__) || defined(__MEDIUM__)
void operator delete(void far *block)
{
    if (FP_SEG(block) == _DS)
        free((void near *)block);
    else
        farfree(block);
}
#endif
