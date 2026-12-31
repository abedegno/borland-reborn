/* opts: -B -Tm2 -O1 -k- */
/* BIOS_EQU.C: _bios_equiplist(), _bios_memsize() and _bios_timeofday(), BIOS calls for the machine and its clock */
#include <bios.h>
#include <_asm.h>

unsigned _bios_equiplist(void)          /* what the machine has, as bits */
{
    asm int 11h
    return _AX;
}

unsigned _bios_memsize(void)            /* the memory below 1 MB, in KB */
{
    asm int 12h
    return _AX;
}

unsigned _bios_timeofday(unsigned cmd, long *ticks)  /* gets (cmd 0) or sets (1) the clock's ticks since midnight */
{
    asm mov ah, byte ptr cmd
    asm LES_ bx, ticks
    asm mov cx, ES_ [bx + 2]
    asm mov dx, ES_ [bx]
    asm int 1Ah
    asm cmp byte ptr cmd, 0
    asm jne done
    asm mov ES_ [bx], dx
    asm mov ES_ [bx + 2], cx
done:
    return _AX;
}
