/* opts: -B -Tm2 -O -Z -k- */
/* CORELEFT.C: coreleft(), memory not yet given to the heap */
#include <alloc.h>
#include <_asm.h>
#include <_heap.h>
#if LDATA
unsigned long coreleft(void)
{
    return farcoreleft();
}
#else
/* the space between the heap's end and the stack, less a margin, in whole paragraphs */
unsigned coreleft(void)
{
    asm mov ax, sp
    asm sub ax, __brklvl
    asm sub ax, 220h
    asm jae enough
    asm xor ax, ax
enough:
    asm and al, 0F0h
    return _AX;
}
#endif
