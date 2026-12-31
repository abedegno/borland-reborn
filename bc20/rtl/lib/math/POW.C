/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The power function. */
#include <math.h>
#include <_math.h>

static unsigned nan_pow[4] = { 0, 0, 0x0480, NEGATIVE_NAN_HIGH };          /* not a number: a root of a negative x */

/* __expl: exp with a long double argument, its errors reported as pow's */
double near pascal __expl(long double x)
{
    register int why;

    asm fld     tbyte ptr x
    asm mov     ax, 7FFFh
    asm and     ax, word ptr x+8
    asm cmp     ax, 4008h               /* 512 or more */
    asm jae     large
regular:
    SHORTCUT(FAST_EXP);
    return;
large:
    asm mov     ax, 0FFFFh
    asm ja      check
    asm mov     ax, word ptr x+6
check:
    asm test    byte ptr x+9, 80h
    asm jnz     negative
    asm cmp     ax, 0B172h              /* 709.78, the logarithm of the largest double */
    asm jb      regular
    why = OVERFLOW;
    goto error;
negative:
    asm cmp     ax, 0B172h
    asm jb      regular
    why = UNDERFLOW;
error:
    asm fstp    st(0)
    return _matherr(why, "pow", NULL, NULL, why == UNDERFLOW ? 0.0 : HUGE_VAL);
}

/* pow: x to the power y. A whole y below 4096 is done by multiplying when the result surely fits,
   all else by exp(y * log(x)). */
double pow(double x, double y)
{
    double result;                      /* SI holds the kind of error */
    unsigned status;
    char negate = 0;                    /* 1 when x is negative and y odd */

    asm fld     qword ptr x
    asm mov     bx, 7FF0h
    asm mov     ax, word ptr x+6
    asm and     ax, bx
    asm jz      x_zero
    asm cmp     ax, bx
    asm je      x_infinite
    asm fld     qword ptr y
    asm mov     ax, word ptr y+6
    asm and     ax, bx
    asm jz      y_zero
    asm cmp     ax, bx
    asm je      y_infinite
    asm jmp     regular

y_infinite:                             /* bug: the result is y itself, also when it should be 0 */
    asm fstp    qword ptr result
    asm jmp     short drop_x
x_infinite:
    asm fstp    qword ptr result
    asm mov     ax, word ptr y+6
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
    asm mov     ax, word ptr y+6
    asm or      ax, ax
    asm jg      zero
    asm mov     si, DOMAIN
    asm jz      zero_zero
    result = HUGE_VAL;
    asm jmp     short error
zero_zero:
    result = 1.0;
error:
    return _matherr(_SI, "pow", &x, &y, result);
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
#if !defined(_Windows) || defined(BC30) /* bug of 2.0: without it x stays on the 8087's stack (only read) */
    asm fstp    st(0)
#endif
    result = *(double *) nan_pow;
    asm mov     si, DOMAIN
    asm jmp     error
positive:
    SHORTCUT(FAST_LOG);
    asm fmul    qword ptr y
    asm sub     sp, 10
    asm mov     bx, sp
    asm fstp    tbyte ptr SS_ [bx]
    asm call    near ptr __expl
    asm cmp     byte ptr negate, 0
    asm jne     flip
    return;
flip:
    asm fchs
    return;

whole:
    asm mov     cl, 4
    asm ror     ax, cl
    asm sub     ax, 3FFh                /* y's power of two */
    asm cmp     ax, 63
    asm jb      fits_quad
    asm fstp    st(0)
    asm jmp     by_log
fits_quad:
    asm cmp     al, 12
    asm jb      try_multiply
odd_or_even:
    asm fistp   qword ptr result
    asm test    byte ptr x+7, 80h
    asm jz      by_log
    asm fchs
    asm test    byte ptr result, 1
    asm jz      by_log
    asm mov     byte ptr negate, 1
    asm jmp     by_log

try_multiply:                           /* only if x's exponent times y stays in a double's range */
    asm mov     bx, word ptr x+6
    asm shl     bx, 1
    asm sub     bx, 7FE0h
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
    asm mov     dx, word ptr y+4        /* DX: the bits after the first, from the top */
    asm mov     bl, byte ptr y+6
    asm and     bl, 0Fh
    asm and     dl, 0F0h
    asm or      dl, bl
    asm ror     dx, cl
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
    asm test    byte ptr y+7, 80h
    asm fstp    st(1)
    asm jz      end
    asm fld1
    asm fdivr
end: ;
}
