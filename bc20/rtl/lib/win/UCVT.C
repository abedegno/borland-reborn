/* opts: -WE -B -Tm2 -O -Z */
/* library: CWIN */
/* UCVT.C: a floating-point number to a string of digits, faster than MATH?.LIB's XCVT.C: the 8087 brings the number
   between 1 and 10^9, and the processor makes the digits, eight at a time. */
#include <math.h>
#include <_math.h>

double near pascal __necpow10(int p);

#define MAX_DIGITS 18

float hundredMillion = 1.0e8;
float scaledHundredMillion = 5.421010862427522e-12;     /* 1.0e8 / 2^64 */
char twoDigits[100] =                      /* of every even number below 100; an odd one gets its last bit after */
    "0002040608" "1012141618" "2022242628" "3032343638" "4042444648"
    "5052545658" "6062646668" "7072747678" "8082848688" "9092949698";

/* __xcvt: puts digits of *value in str, without a decimal point, and returns the point's position; 999 for infinity
   and what is not a number. *sign is 1 for a negative value. With digits above 0 that many significant digits, with 0
   or less -digits after the decimal point; at most 18. type 2: *value is a float, 6: a double, 8: a long double.
   bug: the exponent is looked for where a double has it, whatever the type is, so a long double comes out wrong.
   bug: *value itself loses its sign. */
int near pascal __xcvt(void *value, int digits, int *sign, char *str, int type)
{
    int lowest;                         /* the last digit's place may be */
    int left;                           /* digits still to make */
    int place = 0;                      /* of the next digit, 1 for the one before the point */
    char later = 0;                     /* match: for the block that is jumped over */
    int pair;
    char *first;                        /* in str */
    char *next;
    unsigned scaled[5];                 /* the number, a long double; then its fraction */

    if (digits <= 0) {                  /* one digit more than asked, to round by */
        lowest = -digits + 1;
        left = MAX_DIGITS;
    } else {
        left = digits + 1;
        lowest = MAX_DIGITS;
    }
#if LDATA
    asm les     bx, str
    asm mov     word ptr first, bx
    asm mov     word ptr next, bx
    asm mov     word ptr first+2, es
    asm mov     word ptr next+2, es
#else
    asm push    ds
    asm pop     es
    asm mov     bx, str
    asm mov     first, bx
    asm mov     next, bx
#endif
    asm neg     word ptr lowest

    asm LES_    bx, value               /* the lowest word one up, for numbers just below a decimal one */
    asm mov     dx, ES_ [bx]
    asm mov     cx, dx
    asm jcxz    nudged
    asm inc     cx
    asm jz      nudged
    asm mov     ES_ [bx], cx
nudged:
    asm push    cx
    asm push    dx
    asm LES_    di, value
    asm mov     ax, 7FFFh
    asm mov     bx, type
    asm mov     cx, ES_ [bx+di]         /* the word with the sign */
    asm and     ES_ [bx+di], ax
    asm shr     bx, 1
    asm shr     bx, 1
    asm shl     bx, 1
    asm jmp     word ptr cs:load[bx]
    asm load    label word
    asm dw      offset load_float
    asm dw      offset load_double
    asm dw      offset load_long_double

    asm load_float:
    asm fld     dword ptr ES_ [di]
    asm jmp     short loaded
    asm load_double:
    asm fld     qword ptr ES_ [di]
    asm jmp     short loaded
    asm load_long_double:
    asm and     ax, ES_ [di+8]
    asm cmp     ax, 7FFFh
    asm je      special
    asm and     byte ptr ES_ [di], 0F0h
special:
    asm fld     tbyte ptr ES_ [di]
loaded:
    asm xor     bx, bx
    asm shl     cx, 1
    asm rcl     bx, 1
    asm LES_    di, sign
    asm mov     ES_ [di], bx
    asm pop     dx                      /* DX = the lowest word as it was */
    asm pop     cx
    asm LES_    bx, value
    asm mov     ax, ES_ [bx+6]
    asm and     ax, 7FFFh
    asm jz      number_zero
    asm cmp     ax, 7FF0h
    asm jb      regular
    asm fstp    st(0)                   /* infinity, or not a number */
    asm mov     ES_ [bx], dx
    asm mov     ax, 999
    asm jmp     end

number_zero:
    asm mov     ES_ [bx], dx
drop:
    asm fstp    st(0)
zero:                                   /* all zeros */
    asm mov     dx, 1
    asm mov     al, '0'
    asm mov     cx, dx
    asm sub     cx, lowest
    asm cmp     cx, left
    asm jle     count_fits
    asm mov     cx, left
count_fits:
    asm dec     cx
    asm cld
    asm LES_    di, str
    asm rep     stosb
    asm mov     al, 0
    asm stosb
    asm xchg    ax, dx
    asm jmp     end

regular:
    asm sub     ax, 3FF0h               /* AX = 16 times the binary exponent, and some bits */
    asm cmp     ax, 1B0h
    asm fwait
    asm mov     ES_ [bx], dx
    asm jge     scale
    asm cmp     ax, -160
    asm jl      scale
    asm fstp    tbyte ptr scaled        /* from 2^-10 to 2^27 no power of ten is needed */
    asm or      ax, ax
    asm jl      fraction
    asm add     word ptr place, 8
    asm jmp     integer
scale:
    asm mov     dx, 1233                /* 4096 times the logarithm of 2 */
    asm imul    dx
    asm neg     ax
    asm adc     dx, 0                   /* DX = the decimal exponent, rounded up */
    asm add     place, dx
    asm mov     ax, place
    asm cmp     ax, lowest
    asm jl      too_small
    asm mov     ax, 8
    asm sub     ax, dx
    asm mov     si, ax
    asm jge     power_positive
    asm neg     ax
power_positive:
    asm push    ax
    asm call    near ptr __necpow10
    asm or      si, si
    asm jg      scale_up
    asm fdiv
    asm jmp     short scaled_right
scale_up:
    asm fmul
scaled_right:
    asm fstp    tbyte ptr scaled
    asm jmp     integer
too_small:
    asm jmp     drop
fraction:
    asm fwait
next_eight:
    asm jmp     short times_ten_8

    /* match: nothing comes here. It multiplies the fraction by 10^6 without the 8087. */
    asm mov     byte ptr later, 1
    asm mov     cx, 15625               /* 10^6 / 2^6 */
    asm mov     ax, scaled
    asm mul     cx
    asm xchg    ax, bx
    asm mov     si, dx
    asm mov     ax, scaled+2
    asm mul     cx
    asm add     si, ax
    asm adc     dx, 0
    asm mov     di, dx
    asm mov     ax, scaled+4
    asm mul     cx
    asm add     di, ax
    asm adc     dx, 0
    asm xchg    ax, dx
    asm xchg    ax, cx
    asm mul     word ptr scaled+6
    asm add     ax, cx
    asm adc     dx, 0
    asm mov     cl, byte ptr scaled+8
    asm add     cl, 8
    asm jmp     short shift

times_ten_8:
    asm cmp     byte ptr scaled+7, 0
    asm jns     not_normal
    asm fld     tbyte ptr scaled
    asm fmul    dword ptr hundredMillion
    asm fstp    tbyte ptr scaled
    asm jmp     short integer
not_normal:                             /* the last fraction can begin with 0 bits */
    asm fild    qword ptr scaled
    asm fmul    dword ptr scaledHundredMillion
    asm fstp    tbyte ptr scaled
    asm fwait
    asm cmp     word ptr scaled+8, 3FFFh
    asm jae     integer
    asm sub     ax, ax                  /* below 1: eight zeros */
    asm cwd
    asm jmp     short make_digits

integer:                                /* DX:AX = the whole part, from the mantissa DX:AX:DI:SI, with BX below */
    asm sub     bx, bx
    asm fwait
    asm mov     si, scaled
    asm mov     di, scaled+2
    asm mov     ax, scaled+4
    asm mov     dx, scaled+6
    asm mov     cl, byte ptr scaled+8
    asm add     cl, 0F2h                /* the bits to shift, and 16 more or less */
shift:
    asm mov     ch, cl
    asm and     cl, 0Fh
    asm jnz     shift_bits
    asm or      ch, ch
    asm mov     cx, 0
    asm jmp     short shifted
shift_bits:
    asm push    bp
    asm mov     bp, bx
    asm shl     bp, cl
    asm rol     bx, cl
    asm xor     bx, bp
    asm push    bp
    asm mov     bp, si
    asm shl     bp, cl
    asm rol     si, cl
    asm xor     si, bp
    asm or      bx, bp
    asm mov     bp, di
    asm shl     bp, cl
    asm rol     di, cl
    asm xor     di, bp
    asm or      si, bp
    asm mov     bp, ax
    asm shl     bp, cl
    asm rol     ax, cl
    asm xor     ax, bp
    asm or      di, bp
    asm mov     bp, dx
    asm shl     bp, cl
    asm rol     dx, cl
    asm xor     dx, bp
    asm or      ax, bp
    asm or      ch, ch
    asm pop     cx
    asm pop     bp
shifted:                                /* the rest is the next fraction */
    asm push    di
    asm lea     di, scaled
    asm push    ss
    asm pop     es
    asm cld
    asm xchg    ax, cx
    asm jle     one_word
    asm stosw
one_word:
    asm xchg    ax, bx
    asm stosw
    asm xchg    ax, si
    asm stosw
    asm pop     ax
    asm stosw
    asm xchg    ax, cx
    asm jg      two_words
    asm stosw
    asm xchg    ax, dx
    asm sub     dx, dx
two_words:
    asm mov     word ptr scaled+8, 3FFEh

make_digits:
    asm mov     bx, place
    asm LES_    di, next
    asm mov     si, word ptr first
    asm mov     cx, 10000
    asm or      dx, dx
    asm jnz     large
    asm cmp     ax, cx
    asm jae     large
    asm xchg    ax, dx                  /* below 10000 */
    asm jmp     short halves
large:
    asm div     cx
halves:                                 /* AX = the first four digits, DX = the last */
    asm mov     ch, 100
    asm cmp     byte ptr later, 0
    asm jne     six
    asm cmp     ax, 100
    asm jb      first_two
    asm div     ch
    asm xchg    ax, dx
    asm cmp     dl, ch
    asm jb      eight
    asm sub     dl, ch                  /* the number was over 10^8: a ninth digit */
    asm mov     pair, ax
    asm mov     al, '1'
    asm inc     bx
    asm call    put_second
    asm mov     ax, pair
    asm jmp     short eight
six:
    asm xchg    ax, dx
    asm div     ch
    asm xchg    ax, dx
    asm jmp     short last_six
first_two:
    asm xchg    al, ah
    asm xchg    ax, dx
eight:
    asm div     ch
    asm xchg    ax, dx
    asm mov     ch, ah
    asm call    put_pair
    asm mov     al, ch
last_six:
    asm call    put_pair
    asm xchg    ax, dx
    asm mov     ch, ah
    asm call    put_pair
    asm mov     al, ch
    asm call    put_pair
    asm mov     place, bx
    asm mov     word ptr next, di
    asm jmp     next_eight

    /* AL's two digits, without zeros in front of the number. When there are enough, it does not return. */
    asm put_pair:
    asm xchg    ax, bx
    asm mov     cl, 1
    asm and     cl, bl
    asm xor     bl, cl
    asm mov     bh, 0
    asm mov     bx, word ptr twoDigits[bx]
    asm or      bh, cl
    asm xchg    ax, bx
    asm cmp     al, '0'
    asm jne     put_first
    asm cmp     di, si
    asm je      first_done
put_first:
    asm stosb
    asm dec     byte ptr left
    asm jz      enough
first_done:
    asm dec     bx
    asm cmp     bx, lowest
    asm jle     low_enough
    asm mov     al, ah
    asm cmp     al, '0'
    asm jne     second
    asm cmp     di, si
    asm je      second_done
second:
    asm put_second:                     /* match: BCC knows labels only for jumps, not for the call */
    asm stosb
    asm dec     byte ptr left
    asm jz      enough
second_done:
    asm dec     bx
    asm cmp     bx, lowest
    asm jle     low_enough
    asm retn
low_enough:
    asm inc     bx
enough:
    asm mov     place, bx
    asm pop     ax                      /* the return address */

    asm mov     ax, di                  /* round by the last digit, and take it off */
    asm sub     ax, si
    asm mov     dx, ax
    asm jg      some
none:
    asm jmp     zero
some:
    asm dec     ax
    asm jnz     round
    asm dec     di
    asm cmp     byte ptr ES_ [di], '5'
    asm jle     none
    asm mov     byte ptr ES_ [di+1], 0
    asm jmp     short one
round:
    asm dec     di
    asm cmp     byte ptr ES_ [di], '5'
    asm mov     byte ptr ES_ [di], 0
    asm jl      rounded
    asm jg      up
    asm test    byte ptr ES_ [di-1], 1  /* 5: to the even digit. bug: whatever comes after the 5 */
    asm jz      rounded
up:
    asm dec     di
    asm inc     byte ptr ES_ [di]
    asm cmp     byte ptr ES_ [di], '9'  /* bug: an 8 that becomes 9 is carried on too: 1.86 gives 2.0 */
    asm jl      rounded
    asm mov     byte ptr ES_ [di], '0'
    asm cmp     di, si
    asm jne     up
    asm add     di, dx                  /* all nines: 1 and zeros */
    asm mov     byte ptr ES_ [di-1], '0'
    asm mov     byte ptr ES_ [di], 0
one:
    asm mov     byte ptr ES_ [si], '1'
    asm inc     word ptr place
rounded:
    asm xchg    ax, dx
    asm dec     ax
    asm add     ax, place
end:
    return _AX;
}
