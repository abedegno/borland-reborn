/* opts: -B -Tm2 -O -Z */
/* BRK.C: brk() and sbrk() move the end of the heap. In the small data models the near heap lies
   between __brklvl and the stack; the large data models have __brk and __sbrk in another module. */
#include <alloc.h>
#include <errno.h>
#include <_asm.h>
#include <_heap.h>
#if !LDATA
#define MARGIN 512              /* bytes kept free below the stack pointer */
/* sets the end of the heap; -1 if that is too near the stack */
int near __brk(void *addr)
{
    asm mov ax, addr
    asm mov dx, sp
    asm sub dx, MARGIN
    asm cmp ax, dx
    asm jae failed
    asm mov __brklvl, ax
    return 0;
failed:
    errno = ENOMEM;
    return -1;
}
/* adds incr to the end of the heap; returns the old end, or -1 */
void *near __sbrk(long incr)
{
    asm mov ax, word ptr incr
    asm mov dx, word ptr incr + 2
    asm add ax, __brklvl
    asm adc dx, 0
    asm mov cx, ax
    asm or dx, dx
    asm jnz failed
    asm add cx, MARGIN
    asm jc failed
    asm cmp cx, sp
    asm jae failed
    asm xchg ax, __brklvl
    return (void *)_AX;
failed:
    errno = ENOMEM;
    return (void *)-1;
}
#else
#define __brk _brk
#define __sbrk _sbrk
#endif
/* sets the end of the heap */
int brk(void *addr)
{
    return __brk(addr);
}
/* moves the end of the heap by incr bytes */
void *sbrk(int incr)
{
    return __sbrk((long)incr);
}
