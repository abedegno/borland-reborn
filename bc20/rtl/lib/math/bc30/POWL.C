/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The power function of long doubles. */
#include <math.h>
#include <_math.h>

static unsigned nan_pow[5] = { 0, 0, 0, 0xC024, 0xFFFF };       /* not a number: a root of a negative x */

/* exp_for_pow: expl with its errors reported as powl's */
static long double near pascal exp_for_pow(long double x)
{
    register int why;

    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm and     ah, 7Fh
    asm cmp     ax, 400Ch               /* 8192 or more */
    asm jb      regular
    asm mov     ax, 0FFFFh
    asm ja      check
    asm mov     ax, word ptr x+6
check:
    asm test    byte ptr x+9, 80h
    asm jnz     negative
    asm cmp     ax, 0B172h              /* 11356.5, the logarithm of the largest long double */
    asm jb      regular
    why = OVERFLOW;
    goto error;
negative:
    asm cmp     ax, 0B16Ch              /* -11355.1, that of the smallest */
    asm jb      regular
    why = UNDERFLOW;
error:
    asm fstp    st(0)
    return __matherrl(why, "powl", NULL, NULL, why == UNDERFLOW ? 0.0 : _LHUGE_VAL);
regular:
    __expld();
}
/* powl: x to the power y. A whole y below 4096 is done by multiplying when the result surely fits,
   all else by exp(y * log(x)). */
long double powl(long double x, long double y)
{
    long double result;                     /* SI holds the kind of error */
    unsigned status;
    char negate = 0;                    /* 1 when x is negative and y odd */

    asm fld     tbyte ptr x
    asm mov     bx, 7FFFh
    asm mov     ax, word ptr x+8
    asm and     ax, bx
    asm jz      x_zero
    asm cmp     ax, bx
    asm je      x_infinite
    asm fld     tbyte ptr y
    asm mov     ax, word ptr y+8
    asm and     ax, bx
    asm jnz     y_not_zero
    asm jmp     short y_zero
y_not_zero:
    asm cmp     ax, bx
    asm je      y_infinite
    asm jmp     regular

y_infinite:                             /* bug: the result is y itself, also when it should be 0 */
    asm fstp    tbyte ptr result
    asm jmp     short drop_x
x_infinite:
    asm fstp    tbyte ptr result
    asm mov     ax, word ptr y+8
    asm or      ax, ax
    asm jge     over
    asm mov     si, UNDERFLOW
    result = 0.0;
    asm jmp     short error
y_zero:
    asm fstp    st(0)
    asm fstp    st(0)
    asm fld1
    return;
drop_x:
    asm fstp    st(0)
over:
    asm mov     si, OVERFLOW
    asm jmp     short error
x_zero:
    asm fstp    st(0)
    asm mov     ax, word ptr y+8
    asm or      ax, ax
    asm jg      zero
    asm mov     si, DOMAIN
    asm jz      zero_zero
    result = _LHUGE_VAL;
    asm jmp     short error
zero_zero:
    result = 1.0;
error:
    return __matherrl(_SI, "powl", &x, &y, result);
zero:
    asm fldz
    return;

regular:
    asm fclex
    asm frndint
    asm fstsw   status
    asm fwait
    asm test    byte ptr status, 20h    /* was it rounded? */
    asm jz      whole
    asm fstp    st(0)
by_log:
    asm ftst
    asm fstsw   status
    asm fwait
    asm mov     ax, status
    asm sahf
    asm jae     positive
    asm fstp    st(0)
    result = *(long double *) nan_pow;
    asm mov     si, DOMAIN
    asm jmp     error
positive:
    SHORTCUT(FAST_LOG);
    asm fld     tbyte ptr y
    asm fmul
    asm sub     sp, 10
    asm mov     bx, sp
    asm fstp    tbyte ptr SS_ [bx]
    asm call    near ptr exp_for_pow
    asm cmp     byte ptr negate, 0
    asm jne     flip
    return;
flip:
    asm fchs
    return;

whole:
    asm sub     ax, 3FFFh               /* y's power of two */
    asm cmp     ax, 63
    asm jb      fits_quad
    asm fstp    st(0)
    asm jmp     by_log
fits_quad:
    asm cmp     al, 12
    asm jb      try_multiply
odd_or_even:
    asm fistp   qword ptr result
    asm test    byte ptr x+9, 80h
    asm jz      by_log
    asm fchs
    asm test    byte ptr result, 1
    asm jz      by_log
    asm mov     byte ptr negate, 1
    asm jmp     by_log

try_multiply:                           /* only if x's exponent times y stays in range */
    asm mov     bx, word ptr x+8
    asm shl     bx, 1
    asm sub     bx, 7FFEh
    asm mov     dx, bx
    asm xchg    ax, cx
    asm inc     cx
    asm shl     bx, cl
    asm sar     bx, cl
    asm dec     cx
    asm xchg    ax, cx
    asm cmp     bx, dx
    asm jne     odd_or_even
    asm fld     st(1)
    asm mov     dx, word ptr y+6        /* DX: the bits after the first, from the top */
    asm shl     dx, 1
next_bit:
    asm dec     al
    asm jl      multiplied
    asm fmul    st, st(0)
    asm shl     dx, 1
    asm jnc     next_bit
    asm fmul    st, st(2)
    asm jmp     next_bit
multiplied:
    asm fstp    st(1)
    asm test    byte ptr y+9, 80h
    asm fstp    st(1)
    asm jz      end
    asm fld1
    asm fdivr
end: ;
}
