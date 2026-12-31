/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The arc cosine and the arc sine of a long double. */
#include <math.h>
#include <_math.h>

static unsigned nan_inverse[5] = { 0, 0, 0, 0xC022, 0x7FFF };       /* not a number: argument above 1 */

/* inverse: the arc cosine (cosine is 0xFF) or the arc sine (0) of *x, from the arc tangent.
   DH holds x's sign in bit 7, DL which of the two is wanted. */
static long double near inverse(char *name, unsigned cosine, long double *x)
{
    unsigned status;
    int      power;

    asm mov     dx, cosine
    asm mov     si, word ptr x
    asm mov     cx, SS_ [si+8]
    asm and     byte ptr SS_ [si+9], 7Fh        /* the argument itself loses its sign */
    asm fld     tbyte ptr SS_ [si]
    asm shl     cx, 1
    asm rcr     dh, 1
    asm jcxz    zero
    asm cmp     cx, 7FFEh
    asm jae     one_or_more
    asm fld1
    asm fld     st(1)
    asm fmul    st, st(0)
    asm fsub
    asm fsqrt                           /* the other side of the triangle */
    asm fcom
    asm fstsw   status
    asm mov     ah, 41h
    asm fwait
    asm and     ah, byte ptr status+1
    asm jz      divide                  /* fpatan wants the smaller one first */
    asm add     ah, ah
    asm js      equal
    asm fxch
    asm not     dl
divide:
    asm fpatan
    asm or      dl, dl
    asm jz      sign
    asm mov     word ptr power, -1      /* pi/2 less the angle */
    asm fild    word ptr power
    asm fldpi
    asm fscale
    asm fstp    st(1)
    asm fsubr
sign:
    asm or      dh, dh
    asm jns     done
    asm fchs
    asm cmp     byte ptr cosine, 0FFh
    asm jne     done
    asm fldpi
    asm fadd
done:
    return;
one_or_more:
    asm ja      bad
    asm mov     ax, SS_ [si+6]
    asm xor     ah, 80h                 /* its first bit is always there */
    asm or      ax, SS_ [si+4]
    asm or      ax, SS_ [si+2]
    asm or      ax, SS_ [si]
    asm jnz     bad
    asm jmp     short one
zero:
    asm mov     dh, 0
    asm fstp    st(0)
    asm cmp     byte ptr cosine, 0FFh
    asm je      half_pi
answer_0:
    asm fldz
    asm jmp     sign
one:
    asm fstp    st(0)
    asm cmp     byte ptr cosine, 0FFh
    asm je      answer_0
half_pi:
    asm mov     word ptr power, -1
    asm fild    word ptr power
    asm fldpi
    asm fscale
    asm fstp    st(1)
    asm jmp     sign
equal:                                  /* both sides are the same: pi/4 */
    POP_BOTH
    asm mov     word ptr power, -2
    asm fild    word ptr power
    asm fldpi
    asm fscale
    asm fstp    st(1)
    asm jmp     sign
bad:
    asm or      SS_ [si+9], dh          /* the sign back for the report */
    asm fstp    st(0)
    return __matherrl(DOMAIN, name, x, NULL, *(long double *) nan_inverse);
}

/* acosl: the angle whose cosine is x, 0 to pi */
long double acosl(long double x)
{
    return inverse("acosl", 0xFF, &x);
}

/* asinl: the angle whose sine is x, -pi/2 to pi/2 */
long double asinl(long double x)
{
    return inverse("asinl", 0, &x);
}
