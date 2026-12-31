/* opts: -B -O -Z -rd -zR* -zTDATA */
/* opts30: -B -Tm2 -O -Z -zR* -zTDATA */
/* library: MATH */
/* Text to a floating-point number, for scanf and strtod. */
#ifdef BC30     /* match: the order of the declarations */
#include <_math.h>
#endif
#include <ctype.h>
#include <math.h>
#include <_math.h>

static unsigned plus_infinity[2]  = { 0, 0x7F80 };              /* floats */
static unsigned minus_infinity[2] = { 0, 0xFF80 };
static unsigned plus_nan[2]       = { 0, 0x7FC0 };
static unsigned minus_nan[2]      = { 0, 0xFFC0 };

#ifdef BC30
#define TOO_LARGE 1.0e309               /* the compiler makes this infinity */
#else
#define TOO_LARGE ((float) 1.0e39)      /* and this too */
#endif
#define NO_POINT 8000h                  /* the point's place while there is none */
#define NEXT     asm inc word ptr read; (*get)(source)

/* scantod: reads a number of at most width characters from source: get gives the next one (-1 at the
   end), unget puts one back. Adds the characters read to *count. *status becomes 1 for a number, 2 for
   one out of range, 0 for none and -1 for the end of the source. +INF, -INF, +NAN and -NAN are numbers
   too, but only with a sign.
   DI counts the digits (-2 before the first, -1 after leading zeros), SI is the point's place. */
static long double near scantod(int near (*get)(void *), void near (*unget)(int, void *),
                          void *source, int width, int *count, int *status)
{
    int  point, digits;
    char negative = 0;
    char first    = 1;
    char signs    = 0;
    char exp_negative = 0;
    char exp_large    = 0;              /* 1 when the exponent is out of range, -1 below it */
    int  read   = 0;
    int  result = 1;
    long double value = 0.0;            /* a quad integer in its first 8 bytes for most of the time */

    asm mov     si, NO_POINT
    asm mov     di, -2
skip_space:
    NEXT;
    asm or      ax, ax
    asm jge     not_end
    asm jmp     at_end
not_end:
    asm cbw
    asm xchg    ax, bx
    asm test    bl, 80h
    asm jnz     not_space
#ifdef __HUGE__
    asm mov     ax, seg _ctype
    asm mov     es, ax
    asm test    byte ptr es:_ctype[bx+1], _IS_SP
#else
    asm test    byte ptr _ctype[bx+1], _IS_SP
#endif
    asm jnz     skip_space
not_space:
    asm xchg    ax, bx
    asm dec     word ptr width
    asm jl      out_of_width
    asm cmp     al, '+'
    asm je      sign
    asm cmp     al, '-'
    asm jne     check
    asm inc     byte ptr negative
sign:
    asm inc     byte ptr signs
next:
    asm dec     word ptr width
    asm jl      out_of_width
    NEXT;
    asm cmp     byte ptr first, 1
    asm jne     check
    asm cmp     byte ptr signs, 0
    asm je      check
    asm cmp     al, 'I'
    asm je      go_inf
    asm cmp     al, 'N'
    asm je      go_nan
    asm jmp     short check
go_inf:
    asm jmp     read_inf
go_nan:
    asm jmp     read_nan
check:
    asm mov     byte ptr first, 0
    asm cmp     al, '.'
    asm je      decimal_point
    asm cmp     al, '9'
    asm ja      not_digit
    asm cmp     al, '0'
    asm jb      not_digit
    asm sub     al, '0'
    asm cbw
    asm inc     di
    asm jg      more_digits
    asm mov     byte ptr value, al      /* the first digit */
    asm mov     di, 1
    asm or      al, al
    asm jnz     next
    asm neg     di                      /* a leading 0 does not count */
    asm cmp     si, NO_POINT
    asm je      next
    asm dec     si                      /* but moves the point */
    asm jmp     next
out_of_width:
    asm mov     al, 'e'
go_mantissa:
    asm jmp     mantissa_read
at_end:
    asm mov     word ptr result, -1
    asm jmp     short put_back
not_digit:
    asm jmp     mantissa_read
decimal_point:
    asm cmp     si, NO_POINT
    asm jne     go_mantissa             /* the second */
    asm sub     si, si
    asm or      di, di
    asm jle     next
    asm mov     si, di
    asm jmp     next
more_digits:                            /* value = value * 10 + digit */
    asm cmp     di, 5
    asm ja      long_value
    asm xchg    ax, bx
    asm mov     ax, 10
    asm mul     word ptr value
    asm add     ax, bx
    asm adc     dl, dh                  /* DH is 0 */
    asm mov     word ptr value, ax
    asm mov     word ptr value+2, dx
    asm jmp     next
long_value:
    asm cmp     di, 18
    asm ja      ignored
    asm xchg    ax, bx
    asm mov     ax, 10
    asm mul     word ptr value+6
    asm mov     word ptr value+6, ax
    asm mov     ax, 10
    asm mul     word ptr value+4
    asm mov     word ptr value+4, ax
    asm push    dx
    asm mov     ax, 10
    asm mul     word ptr value+2
    asm mov     word ptr value+2, ax
    asm push    dx
    asm mov     ax, 10
    asm mul     word ptr value
    asm add     ax, bx
    asm mov     word ptr value, ax
    asm adc     word ptr value+2, dx
    asm pop     dx
    asm adc     word ptr value+4, dx
    asm pop     dx
    asm adc     word ptr value+6, dx
ignored:
    asm jmp     next

no_number:
    asm mov     word ptr result, 0
put_back:
    asm cmp     word ptr width, 0
    asm jl      nothing
    (*unget)(_AX, source);
    asm dec     word ptr read
nothing:
    asm fldz
    asm jmp     put_sign

mantissa_read:
    asm cmp     di, -2
    asm je      no_number
    asm cmp     si, NO_POINT
    asm jne     point_known
    asm mov     si, di
point_known:
    asm mov     digits, di
    asm mov     point, si
    asm sub     di, di                  /* now the exponent */
    asm cmp     al, 'E'
    asm je      exponent
    asm cmp     al, 'e'
    asm jne     unread
exponent:
    asm dec     word ptr width
    asm jl      exponent_read
    NEXT;
    asm cmp     al, '+'
    asm je      next_exponent
    asm cmp     al, '-'
    asm jne     check_exponent
    asm inc     byte ptr exp_negative
next_exponent:
    asm dec     word ptr width
    asm jl      exponent_read
    NEXT;
check_exponent:
    asm cmp     al, '9'
    asm ja      unread
    asm sub     al, '0'
    asm jb      below_0
    asm cbw
    asm xchg    ax, di
    asm mov     dx, 10
    asm mul     dx
    asm add     di, ax
    asm cmp     di, 4932
    asm jle     next_exponent
    asm xor     di, di
    asm mov     byte ptr exp_large, 1
    asm jmp     next_exponent
below_0:
    asm add     al, '0'
unread:
    (*unget)(_AX, source);
    asm dec     word ptr read
exponent_read:
    asm test    byte ptr exp_negative, 0FFh
    asm jz      exponent_known
    asm neg     di
    asm neg     byte ptr exp_large
exponent_known:
    asm mov     bx, digits
    asm or      bx, bx
    asm jge     not_zero
    asm fldz                            /* only zeros */
    asm jmp     put_sign
not_zero:
    asm mov     cx, point
    asm mov     ax, cx
    asm add     ax, di
    asm cmp     byte ptr exp_large, 1
    asm je      too_large
    asm cmp     byte ptr exp_large, -1
    asm jne     scale
    asm fldz
    asm jmp     short out_of_range
too_large:
    asm mov     ax, 0FFFFh              /* the largest long double */
    asm mov     word ptr value, ax
    asm mov     word ptr value+2, ax
    asm mov     word ptr value+4, ax
    asm mov     word ptr value+6, ax
    asm mov     word ptr value+8, 7FFEh
    asm fld     tbyte ptr value
out_of_range:
    asm mov     word ptr result, 2
    asm jmp     short put_sign
scale:
    asm mov     ax, bx
    asm cmp     bx, 18
    asm jbe     all_used
    asm mov     bx, 18
all_used:
    asm add     ax, cx
    asm sub     cx, bx
    asm add     di, cx                  /* the power of ten for the digits as a whole number */
    asm fild    qword ptr value
    asm mov     ax, di
    asm or      ax, ax
    asm jz      put_sign
    asm jge     positive
    asm neg     ax
positive:
    asm push    ax
    CALL_(pow10);
    asm pop     ax
    asm or      di, di
    asm jge     multiply
    asm fdiv
    asm jmp     short put_sign
multiply:
    asm fmul
put_sign:
    asm cmp     byte ptr negative, 0
    asm je      report
    asm fchs
report:
    asm LES_    di, count
    asm mov     bx, read
    asm add     word ptr ES_ [di], bx
    asm LES_    di, status
    asm mov     bx, result
    asm mov     word ptr ES_ [di], bx
    asm jmp     end

read_inf:
    NEXT;
    asm dec     word ptr width
    asm jl      bad_word
    asm cmp     al, 'N'
    asm jne     bad_word
    NEXT;
    asm dec     word ptr width
    asm jl      bad_word
    asm cmp     al, 'F'
    asm jne     bad_word
    asm cmp     byte ptr negative, 0
    asm je      inf_positive
    asm fld     dword ptr minus_infinity
    asm jmp     report
inf_positive:
    asm fld     dword ptr plus_infinity
    asm jmp     report
read_nan:
    NEXT;
    asm dec     word ptr width
    asm jl      bad_word
    asm cmp     al, 'A'
    asm jne     bad_word
    NEXT;
    asm dec     word ptr width
    asm jl      bad_word
    asm cmp     al, 'N'
    asm jne     bad_word
    asm cmp     byte ptr negative, 0
    asm je      nan_positive
    asm fld     dword ptr minus_nan
    asm jmp     report
nan_positive:
    asm fld     dword ptr plus_nan
    asm jmp     report
bad_word:
    asm mov     word ptr result, 0
    asm jmp     no_number
end: ;
}

/* scanpop: drops the number scantod left, for scanf's %*f */
static void near scanpop(void)
{
    asm fstp    st(0)
}

/* scanrslt: stores the number scantod left: scanf's flags say whether as a double, a long double or
   a float */
static void near scanrslt(register void *result, unsigned flags)
{
    long double value;

    asm fstp    tbyte ptr value
    if (flags & 4) *(double *) result = __ldtrunc(1, value, HUGE_VAL);
    else if (flags & 8) *(long double *) result = value;
    else *(float *) result = __ldtrunc(0, value, TOO_LARGE);
}

/* link: holds what is not code: the pointers to these functions, in a segment of their own, that the C
   library's _scantod, _scanrslt and _scanpop jump through (its module CVTFAK has some to an error
   message instead), and __turboFloat: the compiler makes modules that take the address of a
   floating-point variable refer to it, and so links this one in */
static void link(void)
{
#ifdef BC30
    asm public  __floatconvert          /* 3.0's compiler refers to this one */
    asm __floatconvert equ 8087h
#endif
    asm public  __turboFloat
    asm __turboFloat equ 8087h
    asm _TEXT   ends
    asm _SCNSEG segment word public 'DATA'
    asm dw      offset _TEXT:scantod
    asm dw      offset _TEXT:scanrslt
    asm dw      offset _TEXT:scanpop
    asm _SCNSEG ends
    asm _TEXT   segment
}
