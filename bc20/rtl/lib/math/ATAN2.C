/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The arc tangent of a quotient. */
#include <math.h>
#include <_math.h>

static unsigned half_pi[5]  = { 0xC235, 0x2168, 0xDAA2, 0xC90F, 0x3FFF };       /* a long double */
static unsigned nan_atan[4] = { 0, 0, 0x0440, 0x7FF0 };         /* not a number: 0 / 0 */

/* atan2: the angle of the point (x, y), -pi to pi */
double atan2(double y, double x)
{
    asm fld     qword ptr x
    asm mov     ax, word ptr x+6
    asm and     al, 0F0h                /* the exponents */
    asm mov     bx, word ptr y+6
    asm and     bl, 0F0h
    asm shl     bx, 1
    asm fld     qword ptr y
    asm jz      y_zero
    asm shl     ax, 1
    asm jz      vertical
    asm cmp     ax, 0FFE0h
    asm jae     x_infinite
    asm cmp     bx, 0FFE0h
    asm jae     vertical
    asm fdivr
    SHORTCUT(FAST_ATAN);
quadrant:
    asm test    byte ptr x+7, 80h
    asm jz      done
    asm fldpi
    asm test    byte ptr y+7, 80h
    asm jz      upper
    asm fsub
    asm jmp     short done
upper:
    asm fadd
done:
    return;
y_zero:
    asm rcl     cx, 1                   /* y's sign */
    asm shl     ax, 1
    asm jz      bad
    asm jc      x_negative
    asm fstp    st(1)                   /* y itself */
    asm jmp     done
x_negative:
    asm fcompp
    asm fldpi
    asm shr     cx, 1
    asm jnc     done
    asm fchs
    asm jmp     done
vertical:
    asm fcompp
    asm fld     tbyte ptr half_pi
    asm test    byte ptr y+7, 80h
    asm jz      up
    asm fchs
up:
    asm jmp     done
x_infinite:
    asm cmp     bx, 0FFE0h
    asm jae     bad
    asm fcompp
    asm fldz
    asm jmp     quadrant
bad:
    asm fcompp
    /* bug: the arguments the wrong way round: matherr gets x as arg1 and y as arg2 */
    return _matherr(DOMAIN, "atan2", &x, &y, *(double *) nan_atan);
}
