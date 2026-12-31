/* What the math library's modules share and Borland's headers do not declare. */
#ifndef ___MATH_H
#define ___MATH_H

#include <dos.h>                /* __emit__ */
#include <stddef.h>             /* NULL */

#include <_asm.h>               /* LDATA, LES_, ES_, SS_ */

/* a function that is far in the far code models, called from assembler that is in its segment:
   pushes CS and calls near */
#if !defined(__MEDIUM__) && !defined(__LARGE__) && !defined(__HUGE__)
#define CALL_(f) { asm call near ptr f; }
#elif defined(BC30)
#define CALL_(f) { asm call far ptr f; }
#else
#define CALL_(f) { asm push cs; asm call near ptr f; }
#endif

#ifdef _Windows

/* What the emulator does by itself for DOS: E87TRANS.ASM's functions, which work on the 8087's stack. */
void near _f87_Sine(void);
void near _f87_Cosine(void);
void near _f87_Tangent(void);
void near _f87_ArcTan(void);
void near _f87_Log(void);
void near _f87_Log10(void);
void near _f87_Exp(void);

#define SHORTCUT(f) asm call near ptr f
#define FAST_SIN    _f87_Sine
#define FAST_COS    _f87_Cosine
#define FAST_TAN    _f87_Tangent
#define FAST_ATAN   _f87_ArcTan
#define FAST_LOG    _f87_Log
#define FAST_LOG10  _f87_Log10
#define FAST_EXP    _f87_Exp

#else

/* The emulator's shortcuts: INT 3Eh and a function number, for work that takes several 8087
   instructions. The fourth byte is padding. */
#ifdef BC30     /* it takes a negative number for a word */
#define SHORTCUT(n) __emit__(0xCD, 0x3E, n, 0x90)
#else
#define SHORTCUT(n) __emit__((char) 0xCD, (char) 0x3E, (char) (n), (char) 0x90)
#endif
#define FAST_SIN    0xEC
#define FAST_COS    0xEE
#define FAST_TAN    0xF0
#define FAST_ATAN   0xF2
#define FAST_LOG    0xF4
#define FAST_LOG10  0xF8
#define FAST_EXP    0xFA

#endif

#ifdef BC30

/* rounds the top of the 8087's stack to a whole number; CH has the rounding control */
void near pascal __round(void);
#define ROUND_DOWN  4
#define ROUND_UP    8
#define ROUND_TO_0  0Ch

/* what math.h of 2.0 still told: the report of an error in a function of doubles, _matherr() */
/* e to the power of the top of the 8087's stack, in its place, for the long double functions */
void near pascal __expld(void);

#ifdef __MATH_H
double _matherr(_mexcep why, char *name, double *arg1, double *arg2, double retval);
long double __matherrl(_mexcep why, char *name, long double *arg1, long double *arg2, long double retval);
#endif

extern char *_mathwhy[];        /* the names of the errors */

/* 10 to the power p */
long double near pascal __pow10(int p);


#endif

/* takes two numbers off the 8087's stack */
#ifdef BC30
#define POP_BOTH asm fstp st(0); asm fstp st(0);
#else
#define POP_BOTH asm fcompp;
#endif

/* the last word of a double that is not a number: 3.0's have the bit that makes them quiet */
#ifdef BC30
#define NAN_HIGH            0x7FF8
#define NEGATIVE_NAN_HIGH   0xFFF8
#else
#define NAN_HIGH            0x7FF0
#define NEGATIVE_NAN_HIGH   0xFFF0
#endif

/* the formats __xcvt and __realcvt convert, given as the offset of the word with the sign */
#define F_4BYTE   2             /* float */
#define F_8BYTE   6             /* double */
#define F_10BYTE  8             /* long double */

/* the emulator's variables, in the stack segment (EMUVARS.ASM) */
extern char _emu[0x110];
#define EMU_CONTROL  2          /* the control word it works with */
#define EMU_8087     6          /* the kind of coprocessor: 0 none, 1 8087, 2 80287, 3 80387 */
#define EMU_STATUS   0x22       /* the exceptions it has seen */

extern int _8087;               /* the kind of coprocessor, as in EMU_8087 */

#ifndef BC30
/* store a long double as a double (is_double 1) or a float (0); what does not fit becomes
   infinity or 0 and sets errno */
double near pascal __ldtrunc(int is_double, long double x, double infinity);
#endif

/* e to the power x, for pow */
double near pascal __expl(long double x);

/* number to digits: the position of the decimal point */
int near pascal __xcvt(void *value, int digits, int *sign, char *str, int type);

/* number to text in printf's format; the C library's, which jumps to the one in REALCVT.C */
void near pascal __realcvt(void *value, int digits, char *str, char format, char keep_zeros, int type);

/* text to number, from any source of characters; the C library's, which jumps to SCANTOD.C */
long double near _scantod(int near (*get)(void *), void near (*unget)(int, void *),
                           void *source, int width, int *count, int *status);

#ifdef BC30     /* match: declared here */
/* store a long double as a double (is_double 1) or a float (0); what does not fit becomes
   infinity or 0 and sets errno */
double near pascal __ldtrunc(int is_double, long double x, double infinity);
#endif

#endif
