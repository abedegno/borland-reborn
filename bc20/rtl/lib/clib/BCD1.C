/* opts: -B -O -Z */
/* BCD1.C: the binary side of the bcd class: a bcd number is a 64-bit integer times a power of
   ten */
#include <dos.h>
#include <_rtldll.h>

struct bcd {
    long mantissa[2];
    int expo;                   /* the power + BIAS, or one of the special values */
};
#define BIAS     0x93
#define ISZERO   0              /* special exponents */
#define ISINF    1
#define ISNAN    2
#define LARGEST  0xFF           /* largest exponent */
#define MAXPOWER 4999           /* past this the result is out of range anyway */
#define LOG2     0x4D10         /* log10(2) * 65536 */
#define MAXDECIMALS 144
#define MINDECIMALS (-108)

static long smallpowers[8] = { 1, 10, 100, 1000, 10000, 100000L, 1000000L, 10000000L };
static long double largepowers[10] = {      /* 10 to the 8, 16, 32 ... */
    1E8L, 1E16L, 1E32L, 1E64L, 1E128L, 1E256L, 1E512L, 1E1024L, 1E2048L, 1E4096L
};
static unsigned long infinity = 0x7F800000L;        /* as a float */
static unsigned long notanumber = 0x7FC00000L;

/* match: 3.0's huge model saves AX around the calls of scale(), which loads DS with it there */
#if defined(BC30) && defined(__HUGE__)
#define KEEP_AX asm push ax;
#define GET_AX asm pop ax;
#else
#define KEEP_AX
#define GET_AX
#endif

/* multiplies the top of the coprocessor's stack by 10 to the power n */
static void pascal near scale(int n)
{
    asm mov     si, n
    asm or      si, si
    asm mov     dx, si
    asm jz      done
    asm jns     positive
    asm neg     si
positive:
    asm cmp     si, MAXPOWER
    asm jbe     inrange
    asm mov     si, MAXPOWER
inrange:                                    /* the low three bits: from the small table */
    asm mov     bx, 7
    asm and     bx, si
    asm shl     bx, 1
    asm shl     bx, 1
    asm add     bx, offset smallpowers
    asm fild    dword ptr [bx]
    asm mov     cl, 3
    asm shr     si, cl
    asm mov     di, offset largepowers
nextbit:                                    /* the others: one entry for each bit */
    asm or      si, si
    asm jz      done
    asm shr     si, 1
    asm jnc     skip
    asm fld     tbyte ptr [di]
    asm fmulp   st(1), st
skip:
    asm add     di, 10
    asm jmp     nextbit
done:
    asm or      dx, dx
    asm jz      leave
    asm jns     multiply
    asm fdivp   st(1), st
    asm jmp     leave
multiply:
    asm fmulp   st(1), st
leave: ;
}

/* bcd to long double */
long double pascal _FARFUNC __bcd_tobinary(const struct bcd far *p)
{
    asm les     bx, p
    asm fild    qword ptr es:[bx]
    asm mov     ax, es:[bx+8]
    asm cmp     al, ISNAN
    asm jbe     special
    asm sub     ax, BIAS
    asm push    ax
    KEEP_AX
    asm call    near ptr scale              /* divided by 10 to the decimals */
    GET_AX
    asm jmp     done
special:
    asm je      nan
    asm or      al, al
    asm jz      done
    asm fmul    dword ptr infinity          /* the mantissa, 1 or -1, gives the sign */
    asm jmp     done
nan:
    asm fstp    st(0)
    asm fld     dword ptr notanumber
done: ;
}

/* long double to bcd, rounded to so many decimals or to what 64 bits can hold.
   bug: NaN becomes infinity. The test looks for a zero in the top word of the mantissa,
   but its highest bit is set in both. */
void pascal _FARFUNC __bcd_todecimal(long double x, int decimals, struct bcd far *p)
{
    asm mov     ax, word ptr x[8]           /* sign and exponent */
    asm mov     dx, word ptr x[6]           /* top of the mantissa */
    asm mov     cx, 7FFFh
    asm les     si, p
    asm and     ax, cx
    asm jz      zero
    asm cmp     ax, cx
    asm je      special
    asm sub     ax, 403Bh                   /* how many decimals fit in the mantissa */
    asm neg     ax
    asm mov     dx, LOG2
    asm imul    dx
    asm xchg    dx, ax
    asm mov     dx, decimals
    asm cmp     ax, dx
    asm jl      smaller
    asm xchg    dx, ax
smaller:
    asm cmp     ax, MAXDECIMALS
    asm jg      zero
    asm cmp     ax, MINDECIMALS
    asm jl      inf
    asm fld     tbyte ptr x
    asm push    ax
    KEEP_AX
    asm call    near ptr scale              /* leaves AX alone */
    GET_AX
    asm neg     ax
    asm add     ax, BIAS
    asm jmp     store
special:
    asm or      dx, dx
    asm jz      nan
inf:
    asm fld1
    asm mov     al, ISINF
    asm test    byte ptr x[9], 80h
    asm jz      store
    asm fchs
    asm jmp     store
nan:
    asm fldz
    asm mov     al, ISNAN
    asm jmp     store
zero:
    asm fldz
    asm mov     al, ISZERO
store:
    asm fistp   qword ptr es:[si]
    asm mov     ah, 0
    asm mov     es:[si+8], ax
    asm fwait
}

/* the logarithm of a bcd number. Changes its exponent for a moment. */
long double pascal _FARFUNC __bcd_log10(struct bcd far *p)
{
    asm les     bx, p
    asm fild    qword ptr es:[bx]
    __emit__(0xCD, 0x3E, 0xF8, 0x90);       /* the emulator's log10 function */
    asm sub     word ptr es:[bx+8], BIAS
    asm fiadd   word ptr es:[bx+8]
    asm add     word ptr es:[bx+8], BIAS
    asm fwait
}

/* stores 1 with the exponent n; infinity or zero when it is out of range */
void pascal _FARFUNC __bcd_pow10(int n, struct bcd far *p)
{
    p->mantissa[0] = 1;
    p->mantissa[1] = 0;
    asm mov     ax, n
    asm add     ax, BIAS
    asm cmp     ax, LARGEST
    asm jg      inf
    asm cmp     ax, ISNAN + 1
    asm jl      zero
    p->expo = _AX;
    return;
zero:
    p->mantissa[0] = 0;
    p->expo = ISZERO;
    return;
inf:
    p->expo = ISINF;
}
