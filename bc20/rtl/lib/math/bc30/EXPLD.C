/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The exponential function on the 8087's stack, for the long double functions. */
#include <math.h>
#include <_math.h>

/* the logarithm of 2, half of it, and what the first is too small by, with its sign changed */
static unsigned ln_2[5]      = { 0x0000, 0xD1D0, 0x17F7, 0xB172, 0x3FFE };
static unsigned half_ln_2[5] = { 0x0000, 0xD1D0, 0x17F7, 0xB172, 0x3FFD };
static unsigned ln_2_rest[5] = { 0xFC0D, 0x4C67, 0x361C, 0x8654, 0xBFCE };

/* __expld: e to the power of the top of the stack, in its place. That is 2 to a whole power times e to the
   power of a rest between plus and minus half the logarithm of 2. */
void near pascal __expld(void)
{
    unsigned status;

    asm fld     tbyte ptr ln_2
    asm fld     st(1)
    asm fprem
    asm fld     tbyte ptr half_ln_2
    asm fcomp
    asm fstsw   status
    asm fwait
    asm mov     ah, byte ptr status+1
    asm sahf
    asm jae     not_above
    asm fsub    st, st(1)
    asm jmp     short reduced
not_above:
    asm fld     tbyte ptr half_ln_2
    asm fchs
    asm fcomp
    asm fstsw   status
    asm fwait
    asm mov     ah, byte ptr status+1
    asm sahf
    asm jbe     reduced
    asm fadd    st, st(1)
reduced:
    asm fxch    st(2)
    asm fsub    st, st(2)
    asm fdivr                           /* the whole power */
    asm frndint
    asm fxch
    asm fld     tbyte ptr ln_2_rest     /* the rest, now to more bits */
    asm fmul    st, st(2)
    asm fsub
    asm fldl2e
    asm fmul
    asm ftst
    asm fstsw   status
    asm fwait
    asm mov     ah, byte ptr status+1
    asm sahf
    asm jb      negative                /* f2xm1 takes nothing below 0 */
    asm f2xm1
    asm fld1
    asm fadd
    asm jmp     short scale
negative:
    asm fchs
    asm f2xm1
    asm fld1
    asm fadd    st(1), st
    asm fdivr
scale:
    asm fscale
    asm fstp    st(1)
}
