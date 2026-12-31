/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The remainder of a division of long doubles. */
#include <math.h>
#include <_math.h>

/* fmodl: x less y times the whole part of x / y; 0 when y is 0 */
long double fmodl(long double x, long double y)
{
    asm fld     tbyte ptr y
    asm mov     ax, word ptr y+8
    asm shl     ax, 1
    asm jz      by_zero
    asm cmp     ax, 0FFFEh
    asm jae     infinite
    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm shl     ax, 1
    asm jz      zero
    asm cmp     ax, 0FFFEh
    asm jae     zero
again:                                  /* fprem takes off at most 63 bits at a time */
    asm fprem
    asm push    bx
    asm mov     bx, sp
    asm fstsw   SS_ [bx]
    asm fwait
    asm pop     ax
    asm sahf
    asm jp      again
    asm fstp    st(1)
done:
    return;
infinite:                               /* x itself */
    asm fstp    st(0)
    asm fld     tbyte ptr x
    asm jmp     done
zero:
    asm fstp    st(0)
by_zero:
    asm fstp    st(0)
    asm fldz
    asm jmp     done
}
