/* opts: -B -Tm2 -O -Z */
/* LDIVT.C: ldiv(), quotient and remainder of two longs */
#include <stdlib.h>
#include <_rtldll.h>
/* Divides the absolute values bit by bit: DX:AX is the dividend and becomes the quotient,
   DI:SI is the remainder, BP:BX the divisor, and the arguments are out of reach meanwhile.
   bug: if just one of the two is negative the remainder is negated as well as the quotient,
   and if both are, neither is. The remainder should have the sign of numer:
   ldiv(7, -2) gives -1 for it instead of 1, and ldiv(-7, -2) gives 1 instead of -1. */
ldiv_t _FARFUNC ldiv(long numer, long denom)
{
    ldiv_t result;
    asm push bp
    asm xor cx, cx              /* CL = 1 if the signs differ */
    asm mov ax, word ptr numer
    asm mov dx, word ptr numer + 2
    asm mov bx, word ptr denom
    asm mov bp, word ptr denom + 2
    asm xor si, si
    asm or dx, dx
    asm jns numerPositive
    asm neg dx
    asm neg ax
    asm sbb dx, si
    asm inc cl
numerPositive:
    asm or bp, bp
    asm jns denomPositive
    asm neg bp
    asm neg bx
    asm sbb bp, si
    asm xor cl, 1
denomPositive:
    asm push cx
    asm mov di, bp
    asm or di, dx
    asm jnz large
    asm div bx                  /* both fit in a word */
    asm xchg si, dx
    asm jmp short signs
large:
    asm mov cx, 32
    asm mov di, si
bit:
    asm shl ax, 1
    asm rcl dx, 1
    asm rcl si, 1
    asm rcl di, 1
    asm cmp di, bp
    asm jb less
    asm ja subtract
    asm cmp si, bx
    asm jb less
subtract:
    asm sub si, bx
    asm sbb di, bp
    asm inc ax
less:
    asm loop bit
signs:
    asm pop cx
    asm jcxz done
    asm neg di
    asm neg si
    asm sbb di, 0
    asm neg dx
    asm neg ax
    asm sbb dx, 0
done:
    asm pop bp
    asm mov word ptr result, ax         /* quot */
    asm mov word ptr result + 2, dx
    asm mov word ptr result + 4, si     /* rem */
    asm mov word ptr result + 6, di
    return result;
}
