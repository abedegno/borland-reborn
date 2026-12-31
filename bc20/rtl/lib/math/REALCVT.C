/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* A floating-point number to text, for printf. */
#include <_math.h>

/* trim: for the g and G formats, takes the zeros and then the point off the end of the number. ES:BX
   is its end, ES:CX its start, DL the format; BX is the new end. */
static void near trim(void)
{
    asm mov     al, 5Fh
    asm and     al, dl
    asm cmp     al, 'G'
    asm jne     point
next:
    asm cmp     byte ptr ES_ [bx-1], '0'
    asm jne     point
    asm dec     bx
    asm cmp     bx, cx
    asm ja      next
    asm jmp     short end
point:
    asm cmp     byte ptr ES_ [bx-1], '.'
    asm jne     end
    asm dec     bx
end: ;
}

/* realcvt: *value to text in str, in printf's format e, f or g (or capitals) with that many digits;
   keep_zeros is printf's # flag */
static void near pascal realcvt(void *value, int digits, char *str, char format, char keep_zeros, int type)
{
    int  sign;
    int  made;                          /* the digits asked of __xcvt */
    char text[44];

    asm push    es
#if !LDATA
    asm push    ds
    asm pop     es
#endif
    asm mov     ax, digits
    asm cmp     ax, 40
    asm jbe     digits_fit
    asm mov     ax, 40
    asm mov     digits, ax
digits_fit:
    asm mov     made, ax
    asm mov     dl, format
    asm and     dl, 0DFh                /* to a capital */
    asm cmp     dl, 'F'
    asm jne     not_f
    asm neg     ax                      /* counted from the decimal point */
    asm jle     check_e
    asm sub     ax, ax
    asm mov     digits, ax
    asm jmp     short check_e
not_f:
    asm or      ax, ax
    asm jg      check_e
    asm mov     ax, 1
    asm jmp     short convert
check_e:
    asm cmp     dl, 'E'
    asm jne     convert
    asm inc     ax                      /* and the one before the point */
    asm inc     word ptr digits
convert:
#if LDATA
    asm push    word ptr value+2
#endif
    asm push    word ptr value
    asm push    ax
#if LDATA
    asm push    ss
#endif
    asm lea     bx, sign
    asm push    bx
#if LDATA
    asm push    ss
#endif
    asm lea     si, text
    asm push    si
    asm mov     ax, type
    asm push    ax
    asm call    near ptr __xcvt
    asm xchg    ax, bx                  /* BX = the position of the point */
    asm LES_    di, str
    asm cld
    asm cmp     bx, 7FFFh
    asm je      infinite
    asm cmp     bx, 7FFEh
    asm je      not_a_number
    asm jmp     short number
infinite:
    asm mov     ax, 'I+'
    asm cmp     word ptr sign, 0
    asm jz      store_inf
    asm inc     ax
    asm inc     ax                      /* a minus */
store_inf:
    asm stosw
    asm mov     ax, 'FN'
    asm stosw
    asm jmp     end
not_a_number:
    asm mov     ax, 'N+'
    asm cmp     word ptr sign, 0
    asm jz      store_nan
    asm inc     ax
    asm inc     ax
store_nan:
    asm stosw
    asm mov     al, 'A'
    asm stosw                           /* AH still holds the N */
    asm jmp     end

number:
    asm cmp     byte ptr sign, 0
    asm jz      no_sign
    asm mov     al, '-'
    asm stosb
no_sign:
    asm mov     dl, format
    asm and     dl, 5Fh
    asm cmp     dl, 'F'
    asm je      fixed
    asm cmp     dl, 'E'
    asm je      exponential
    asm cmp     bx, -3                  /* g: an exponent when below 0.0001 */
    asm jl      exponential
    asm mov     ax, digits              /* or when the digits don't reach the point */
    asm or      ax, ax
    asm jnz     digits_known
    asm inc     ax
digits_known:
    asm cmp     bx, ax
    asm jg      exponential
fixed:
    asm cmp     bx, 40
    asm jg      exponential
    asm or      bx, bx
    asm jg      whole_part
    asm mov     ax, '.0'
    asm stosw
    asm mov     cx, 1                   /* CX = the points written, 1 or 0 */
    asm jz      copy
    asm mov     al, '0'
leading:
    asm stosb
    asm inc     bx
    asm jnz     leading
whole_part:
    asm mov     cx, 0
copy:
    asm lods    byte ptr SS_ [si]
    asm or      al, al
    asm jz      copied
    asm stosb
    asm dec     bx
    asm jnz     copy
    asm mov     al, '.'
    asm stosb
    asm inc     cx
    asm jmp     copy
copied:                                 /* zeros for the digits __xcvt did not make */
    asm mov     ax, digits
    asm add     cx, made
    asm cmp     ax, cx
    asm jbe     padded
    asm sub     ax, cx
    asm mov     cx, ax
    asm add     bx, ax
    asm mov     al, '0'
    asm rep     stosb
    asm dec     bx
    asm jz      fixed_done
padded:
    asm dec     bx
    asm jz      fixed_done
    asm cmp     byte ptr keep_zeros, 0
    asm jne     fixed_done
    asm mov     dl, format
    asm mov     cx, word ptr str
    asm xchg    bx, di
    asm call    near ptr trim
    asm xchg    di, bx
fixed_done:
    asm cmp     di, word ptr str
    asm jne     not_empty
    asm mov     al, '0'
    asm stosb
not_empty:
    asm jmp     end

exponential:
    asm lods    word ptr SS_ [si]
    asm stosb
    asm mov     al, '.'
    asm or      ah, ah
#ifdef BC30
    asm jnz     more_digits
    asm cmp     byte ptr keep_zeros, 0
    asm je      exponent                /* one digit, no point */
    asm stosb
    asm jmp     short exponent
more_digits:
#else
    asm jz      exponent                /* one digit, no point; bug: not with # either */
#endif
    asm stosb
    asm mov     al, ah
fraction:
    asm stosb
    asm lods    byte ptr SS_ [si]
    asm or      al, al
    asm jnz     fraction
    asm cmp     byte ptr keep_zeros, 0
    asm jne     exponent
    asm mov     dl, format
    asm mov     cx, word ptr str
    asm xchg    bx, di
    asm call    near ptr trim
    asm xchg    di, bx
exponent:
    asm mov     al, 20h                 /* an e in the case of the format */
    asm and     al, format
    asm or      al, 'E'
    asm stosb
    asm mov     ax, '-+'
    asm dec     bx
    asm jge     exponent_sign
    asm xchg    al, ah
    asm neg     bx
exponent_sign:
    asm stosb
    asm xchg    ax, bx
    asm mov     cx, 3030h
    asm cmp     ax, 99
    asm jbe     two_digits
    asm cmp     ax, 999
    asm jbe     three_digits
    asm cwd
    asm mov     bx, 1000
    asm div     bx
    asm add     al, cl
    asm stosb
    asm xchg    ax, dx
three_digits:
    asm mov     bl, 100
    asm div     bl
    asm add     al, cl
    asm stosb
    asm xchg    al, ah
    asm cbw
two_digits:
    asm mov     bl, 10
    asm div     bl
    asm add     ax, cx
    asm stosw
end:
    asm xor     al, al
    asm stosb
    asm pop     es
}

/* link: holds what is not code: the pointer to realcvt, in a segment of its own, that the C library's
   __realcvt jumps through (its module CVTFAK has one to an error message instead, for programs
   without floating point), and __turboCvt, a name to refer to this module by */
static void near link(void)
{
    asm public  __turboCvt
    asm __turboCvt equ 0
    asm _TEXT   ends
    asm _CVTSEG segment word public 'DATA'
    asm dw      offset _TEXT:realcvt
    asm _CVTSEG ends
    asm _TEXT   segment
}
