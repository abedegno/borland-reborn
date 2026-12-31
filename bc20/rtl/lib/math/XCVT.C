/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* A floating-point number to a string of digits. */
#include <math.h>
#include <_math.h>
#if defined(BC30) && defined(_Windows)
void near _fbstp(void);
#endif

/* __xcvt: puts digits of *value in str, without a decimal point, and returns the point's position;
   0x7FFF for infinity and 0x7FFE for what is not a number. *sign is 1 for a negative value. With
   digits above 0 that many significant digits, with 0 or less -digits after the decimal point; at
   most 18 are exact, zeros follow up to 40.
   bug: *value itself loses its sign (3.0 puts it back), and a long double its lowest 4 bits. */
int near pascal __xcvt(void *value, int digits, int *sign, char *str, int type)
{
#ifdef BC30
    int minus = 0x8000;                 /* the sign of *value */
#endif
    int ten = 10;
    unsigned status;
    unsigned char bcd[10];              /* a long double, later 18 digits, two in a byte */

    asm push    es
#if !LDATA
    asm mov     ax, ds
    asm mov     es, ax
#endif
    asm LES_    di, value
    asm mov     ax, 7FFFh
    asm mov     bx, type
    asm mov     cx, es:[bx+di]          /* the word with the sign */
#ifdef BC30
    asm and     minus, cx
#endif
    asm and     es:[bx+di], ax
    asm shr     bx, 1
    asm shr     bx, 1
    asm shl     bx, 1
    asm jmp     word ptr cs:load[bx]
    asm load    label word
    asm dw      offset load_float
    asm dw      offset load_double
    asm dw      offset load_long_double

    asm load_float:
    asm fld     dword ptr es:[di]
    asm jmp     short loaded
    asm load_double:
    asm fld     qword ptr es:[di]
    asm jmp     short loaded
    asm load_long_double:
    asm and     ax, es:[di+8]
    asm cmp     ax, 7FFFh
    asm je      special
    asm and     byte ptr es:[di], 0F0h
special:
    asm fld     tbyte ptr es:[di]
loaded:
    asm xor     bx, bx
    asm shl     cx, 1
    asm rcl     bx, 1
    asm LES_    di, sign
    asm mov     word ptr ES_ [di], bx
    asm fxam
    asm fstsw   status
    asm fwait
    asm mov     ax, status
    asm and     ah, 47h
    asm cmp     ah, 40h
    asm je      zero
    asm cmp     ah, 5
    asm je      infinite
    asm cmp     ah, 1
    asm je      not_a_number
    asm jmp     short regular
not_a_number:
    asm mov     dx, 7FFEh
    asm jmp     short drop
infinite:
    asm mov     dx, 7FFFh
    asm jmp     short drop

zero:                                   /* all zeros */
    asm mov     dx, 1
    asm mov     al, '0'
    asm mov     cx, digits
    asm or      cx, cx
    asm jg      count_known
    asm neg     cx
    asm inc     cx
count_known:
    asm cmp     cx, 40
    asm jbe     count_fits
    asm mov     cx, 40
count_fits:
    asm cld
    asm LES_    di, str
    asm rep     stosb
    asm xor     al, al
    asm stosb
drop:
    asm fstp    st(0)
    asm jmp     end

regular:                                /* DX = the decimal exponent, from the binary one */
    asm fld     st(0)
    asm fstp    tbyte ptr bcd
    asm fwait
    asm mov     ax, word ptr bcd+8
    asm sub     ax, 3FFFh
    asm mov     dx, 4D10h               /* 65536 times the logarithm of 2 */
    asm imul    dx
    asm xchg    ax, bx
    asm mov     ah, 4Dh
    asm mov     al, byte ptr bcd+7
    asm shl     al, 1
    asm mul     ah
    asm add     ax, bx
    asm adc     dx, 0
    asm neg     ax
    asm adc     dx, 0                   /* rounded up */
    asm mov     ax, digits
    asm or      ax, ax
    asm jg      significant
    asm neg     ax
    asm add     ax, dx
    asm jl      zero                    /* all its digits are further right */
significant:
    asm cmp     ax, 18                  /* a BCD number holds no more */
    asm jle     at_most_18
    asm mov     ax, 18
at_most_18:
    asm mov     bx, ax                  /* BX = the digits to make */
    asm sub     ax, dx
    asm mov     si, ax                  /* the power of ten that leaves them before the point */
    asm jz      scaled
    asm jge     power_positive
    asm neg     ax
power_positive:
    asm push    ax
    CALL_(pow10);
    asm pop     ax
    asm cmp     ax, 4932
    asm jle     power_fits
    asm fstp    st(0)
    asm fldz
power_fits:
    asm or      si, si
    asm jg      scale_up
    asm fdiv
    asm jmp     short scaled
scale_up:
    asm fmul
scaled:                                 /* one too many or too few? */
    asm push    bx
    CALL_(pow10);
    asm pop     ax
    asm fcomp
    asm fstsw   status
    asm fwait
    asm test    byte ptr status+1, 45h
    asm jz      not_too_large
    asm inc     dx
    asm inc     bx
    asm cmp     bx, 18
    asm ja      divide
    asm cmp     word ptr digits, 0
    asm jle     round
divide:
    asm fidiv   word ptr ten
    asm dec     bx
    asm jmp     short round
not_too_large:
    asm mov     ax, bx
    asm dec     ax
    asm push    ax
    CALL_(pow10);
    asm pop     ax
    asm fcomp
    asm fstsw   status
    asm fwait
    asm test    byte ptr status+1, 41h
    asm jnz     round
    asm dec     dx
    asm dec     bx
    asm cmp     word ptr digits, 0
    asm jle     round
    asm fimul   word ptr ten
    asm inc     bx
round:
#ifdef BC30
    asm or      bx, bx
    asm jl      no_digits
#endif
    asm frndint
#if defined(BC30) && defined(_Windows)
    asm mov     di, ss
    asm mov     es, di
    asm lea     di, bcd
    asm push    bx
    asm push    dx
    asm call    near ptr _fbstp        /* FBSTP.ASM */
    asm pop     dx
    asm pop     bx
#else
    asm fbstp   tbyte ptr bcd
#endif
    asm LES_    di, str                 /* the digits, from the last to the first */
    asm add     di, bx
    asm push    di
    asm xor     al, al
    asm std
    asm stosb
    asm lea     si, bcd
    asm mov     cx, 4                   /* CL shifts; CH collects whether any digit is not 0 */
    asm fwait
    asm or      bx, bx
    asm jnz     unpack
    asm mov     ch, SS_ [si]
    asm xor     ch, 1
#ifdef BC30
    asm jz      unpacked
no_digits:                              /* bug: without the string's end on the stack this takes the caller's ES */
    asm fldz
    asm pop     di
    asm jmp     zero
#else
    asm jmp     short unpacked
#endif
unpack:
    asm mov     al, SS_ [si]
    asm inc     si
    asm mov     ah, al
    asm shr     ah, cl
    asm and     al, 0Fh
    asm add     ax, 3030h
    asm stosb
    asm or      ch, al
    asm dec     bx
    asm jz      unpacked
    asm mov     al, ah
    asm stosb
    asm or      ch, al
    asm dec     bx
    asm jnz     unpack
unpacked:
    asm pop     bx                      /* the string's end */
    asm and     ch, 0Fh
    asm jnz     first_known
    asm inc     dx                      /* all zeros: rounding carried into a new digit, 1 */
    asm cmp     word ptr digits, 0
    asm jg      carried
    asm mov     byte ptr ES_ [bx], '0'
carried:
    asm inc     bx
    asm mov     byte ptr ES_ [di+1], '1'
first_known:
    asm mov     cx, digits
    asm or      cx, cx
    asm jg      length_known
    asm neg     cx
    asm add     cx, dx
length_known:
    asm cmp     cx, 40
    asm jbe     length_fits
    asm mov     cx, 40
length_fits:                            /* zeros up to the length asked for */
    asm mov     byte ptr ES_ [bx], 0
    asm mov     ax, bx
    asm sub     ax, word ptr str
    asm sub     cx, ax
    asm jbe     end
pad:
    asm mov     word ptr ES_ [bx], '0'
    asm inc     bx
    asm loop    pad
end:
    asm cld
#ifdef BC30
    asm LES_    di, value
    asm mov     bx, type
    asm mov     cx, minus
    asm or      es:[bx+di], cx
#endif
    asm pop     es
    asm mov     ax, dx
    return _AX;
}
