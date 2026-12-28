/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The remainder of a division. */
#include <math.h>
#include <_math.h>

/* fmod: x less y times the whole part of x / y; 0 when y is 0 */
double fmod(double x, double y)
{
    asm fld     qword ptr y
    asm mov     ax, word ptr y+6
    asm shl     ax, 1
    asm jz      by_zero
    asm cmp     ax, 0FFE0h
    asm jae     infinite
    asm fld     qword ptr x
    asm mov     ax, word ptr x+6
    asm shl     ax, 1
    asm jz      zero
    asm cmp     ax, 0FFE0h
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
    asm fld     qword ptr x
    asm jmp     done
zero:
    asm fstp    st(0)
by_zero:
    asm fstp    st(0)
    asm fldz
    asm jmp     done
}
