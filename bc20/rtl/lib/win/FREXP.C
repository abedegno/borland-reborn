/* opts: -WE -B -Tm2 -O -Z */
/* library: CWIN */
/* A number's mantissa and exponent. */
#include <math.h>
#include <_math.h>

/* frexp: the mantissa of x, 0.5 to 1; *exponent is the power of two that goes with it. The exponent is read
   from the number itself. */
double frexp(double x, int *exponent)
{
    int temp;

    asm xor     cx, cx                  /* what a number below was multiplied by, as in x's top word */
again:
    asm mov     ax, word ptr x+6
    asm mov     dx, ax
    asm and     ax, 7FF0h
    asm jz      no_exponent
    asm sub     dx, ax
    asm sub     ax, 3FE0h
    asm or      dx, 3FE0h
    asm mov     word ptr x+6, dx
    asm fld     qword ptr x
    asm sub     ax, cx
    asm mov     cl, 4
    asm sar     ax, cl
store:
    *exponent = _AX;
    asm jmp     short end
no_exponent:                            /* zero, or too small to have one */
    asm fld     qword ptr x
    asm ftst
    asm fstsw   temp
    asm fwait
    asm mov     ax, temp
    asm sahf
    asm xchg    ax, cx                  /* AX = 0 */
    asm jz      store
    asm mov     word ptr temp, 100      /* times 2^100 */
    asm fild    word ptr temp
    asm fxch
    asm fscale
    asm fstp    qword ptr x
    asm mov     cx, 100 * 16
    asm fstp    st(0)
    asm jmp     again
end: ;
}
