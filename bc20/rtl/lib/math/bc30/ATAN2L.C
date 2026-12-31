/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The arc tangent of a quotient of long doubles. */
#include <math.h>
#include <_math.h>

static unsigned half_pi[5]  = { 0xC235, 0x2168, 0xDAA2, 0xC90F, 0x3FFF };       /* a long double */
static unsigned nan_atan[5] = { 0, 0, 0, 0xC022, 0x7FFF };         /* not a number: 0 / 0 */

/* atan2l: the angle of the point (x, y), -pi to pi */
long double atan2l(long double y, long double x)
{
    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm mov     bx, word ptr y+8
    asm shl     bx, 1
    asm fld     tbyte ptr y
    asm jz      y_zero
    asm shl     ax, 1
    asm jz      vertical
    asm cmp     ax, 0FFFEh
    asm jae     x_infinite
    asm cmp     bx, 0FFFEh
    asm jae     vertical
    asm fdivr
    SHORTCUT(FAST_ATAN);
quadrant:
    asm test    byte ptr x+9, 80h
    asm jz      done
    asm fldpi
    asm test    byte ptr y+9, 80h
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
    POP_BOTH
    asm fldpi
    asm shr     cx, 1
    asm jnc     done
    asm fchs
    asm jmp     done
vertical:
    POP_BOTH
    asm fld     tbyte ptr half_pi
    asm test    byte ptr y+9, 80h
    asm jz      up
    asm fchs
up:
    asm jmp     done
x_infinite:
    asm cmp     bx, 0FFFEh
    asm jae     bad
    POP_BOTH
    asm fldz
    asm jmp     quadrant
bad:
    POP_BOTH
    /* bug: the arguments the wrong way round: matherr gets x as arg1 and y as arg2 */
    return __matherrl(DOMAIN, "atan2l", &x, &y, *(long double *) nan_atan);
}
