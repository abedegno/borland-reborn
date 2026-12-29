/* opts: -WE -B -Tm2 -O -Z */
/* library: CWIN */
/* NECP.C: powers of ten for UCVT.C */
#include <math.h>
#include <_math.h>

/* __necpow10: 10 to the power p on the 8087's stack, from tables in the code segment. Below -511 it is 0, above
   511 infinity. */
double near pascal __necpow10(int p)
{
    asm mov     ax, p
    if ((int) _AX >= -511) goto not_tiny;
    asm fldz
    asm jmp     end

    asm e0      dd 1.0e0
    asm         dd 1.0e1
    asm         dd 1.0e2
    asm         dd 1.0e3
    asm         dd 1.0e4
    asm         dd 1.0e5
    asm         dd 1.0e6
    asm         dd 1.0e7
    asm         dd 1.0e8
    asm         dd 1.0e9
    asm         dd 1.0e10
    asm e11     dq 1.0e11
    asm         dq 1.0e12
    asm         dq 1.0e13
    asm         dq 1.0e14
    asm         dq 1.0e15
    asm e16     dq 1.0e16
    /* TASM's own conversion is not exact enough for these */
    asm e32     dt 40699DC5ADA82B70B59Eh    /* 1e32 */
    asm e64     dt 40D3C2781F49FFCFA6D5h    /* 1e64 */
    asm e128    dt 41A893BA47C980E98CDFh    /* 1e128 */
    asm e256    dt 4351AA7EEBFB9DF9DE8Ch    /* 1e256 */
    asm inf     dd 7F800000h

not_tiny:
    asm cmp     ax, 511
    asm jle     not_huge
    asm fld     dword ptr cs:inf
    asm jmp     end
not_huge:
    asm or      ax, ax
    asm jge     positive
    asm neg     ax
positive:
    asm mov     si, 15                  /* the low four bits: from the floats, */
    asm and     si, ax
    asm shl     si, 1
    asm shl     si, 1
    asm sub     si, 11 * 4
    asm jge     from_doubles
    asm fld     dword ptr cs:e11[si]    /* which lie before e11, */
    asm jmp     short rest
from_doubles:
    asm shl     si, 1
    asm fld     qword ptr cs:e11[si]    /* or from the doubles */
rest:                                   /* the others, one by one */
    asm shr     ax, 1
    asm shr     ax, 1
    asm shr     ax, 1
    asm shr     ax, 1
    asm jz      sign
    asm shr     ax, 1
    asm jnc     no_16
    asm fmul    qword ptr cs:e16
no_16:
    asm shr     ax, 1
    asm jnc     no_32
    asm fld     tbyte ptr cs:e32
    asm fmul
no_32:
    asm shr     ax, 1
    asm jnc     no_64
    asm fld     tbyte ptr cs:e64
    asm fmul
no_64:
    asm shr     ax, 1
    asm jnc     no_128
    asm fld     tbyte ptr cs:e128
    asm fmul
no_128:
    asm shr     ax, 1
    asm jnc     sign
    asm fld     tbyte ptr cs:e256
    asm fmul
sign:
    asm test    byte ptr p+1, 80h
    asm jz      end
    asm fld1
    asm fdivr
end: ;
}
