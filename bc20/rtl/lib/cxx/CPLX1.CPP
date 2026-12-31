/* opts: -B -Tm2 -O -Z */
/* CPLX1: complex numbers: the multiplications and the two magnitudes, mostly in assembler. */
#include <complex.h>

/* asm code for near and far data */
#if defined(__COMPACT__) || defined(__LARGE__) || defined(__HUGE__)
#define LES_    les
#define ES_     es:
#else
#define LES_    mov
#define ES_
#endif

/* the square root of re * re + im * im */
double cdecl abs(complex& z)
{
    long double result;
    asm LES_    bx, z;
    asm fld     qword ptr ES_[bx];
    asm fmul    st, st(0);
    asm fld     qword ptr ES_[bx+8];
    asm fmul    st, st(0);
    asm faddp   st(1), st;
    asm fsqrt;
    asm fstp    tbyte ptr result;
    return result;
}

/* re * re + im * im */
double cdecl norm(complex& z)
{
    long double result;
    asm LES_    bx, z;
    asm fld     qword ptr ES_[bx];
    asm fmul    st, st(0);
    asm fld     qword ptr ES_[bx+8];
    asm fmul    st, st(0);
    asm faddp   st(1), st;
    asm fstp    tbyte ptr result;
    return result;
}

/* the product replaces this number. All four factors are loaded first, so z may be *this. */
complex& cdecl complex::operator*=(complex& z)
{
    asm LES_    bx, z;
    asm fld     qword ptr ES_[bx+8];
    asm fld     st(0);
    asm fld     qword ptr ES_[bx];
    asm fld     st(0);                  /* z.re, z.re, z.im, z.im */
    asm LES_    bx, this;
    asm fmul    qword ptr ES_[bx+8];
    asm fxch    st(1);
    asm fmul    qword ptr ES_[bx];
    asm fxch    st(2);
    asm fmul    qword ptr ES_[bx];
    asm fxch    st(3);
    asm fmul    qword ptr ES_[bx+8];    /* im * im, im * re, re * re, re * im */
    asm fsubp   st(2), st;
    asm faddp   st(2), st;
    asm fstp    qword ptr ES_[bx];
    asm fstp    qword ptr ES_[bx+8];
    return *this;
}

/* the product */
complex cdecl operator*(complex& z1, complex& z2)
{
#ifdef BC30
    double re = z1.re * z2.re - z1.im * z2.im;
    double im = z1.im * z2.re + z1.re * z2.im;
    return complex(re, im);
#else
    return complex(z1.re * z2.re - z1.im * z2.im, z1.im * z2.re + z1.re * z2.im);
#endif
}
