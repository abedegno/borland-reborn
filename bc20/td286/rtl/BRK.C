/* opts: -mm */
/* BRK.C: brk() and sbrk() move the end of the near heap, which lies between __brklvl and the stack */
#include <alloc.h>
#include <errno.h>
extern unsigned __brklvl;
#define MARGIN 256              /* bytes kept free below the stack pointer */

/* sets the end of the heap; -1 if that is too near the stack */
int __brk(void *addr)
{
    asm mov ax, addr
    asm mov dx, sp
    asm sub dx, MARGIN
    asm cmp ax, dx
    asm jae failed
    asm mov __brklvl, ax
    asm jmp short done
failed:
    errno = ENOMEM;
    asm mov ax, -1
done:;
}
/* adds incr to the end of the heap; returns the old end, or -1.
   bug (read, not run): the high word of incr is not used, and an overflow of the sum not noticed */
void *__sbrk(long incr)
{
    asm mov ax, word ptr incr
    asm mov dx, word ptr incr + 2
    asm add ax, __brklvl
    asm mov cx, ax
    asm add cx, MARGIN
    asm cmp cx, sp
    asm jae failed
    asm xchg ax, __brklvl
    asm jmp short done
failed:
    errno = ENOMEM;
    asm mov ax, -1
done:;
}
int brk(void *addr)
{
    __brk(addr);
}
void *sbrk(int incr)
{
    __sbrk((long)incr);
}
