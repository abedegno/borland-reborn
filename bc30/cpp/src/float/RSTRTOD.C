/* segment: 17 at 11F4 */
/* in BCC: 2 at 3836 */
/* cc: TC201 */
/* opts: -mm -G -O- -Z -r- -p */
/* in 3.0: 64 at 14D6 */
/* cc in 3.0: TC201 */
/* opts in 3.0: -mm -p */
/* RSTRTOD.C: a decimal number to a long double */
#pragma inline

void far pascal RTL_INT64_TO_LDOUBLE(void far *integer, long double far *real);
void far pascal floatToExtended(float far *number, long double far *real);
void far pascal RTL_LDOUBLE_SCALE_POW10(int power, long double far *number);
void far pascal RTL_LDOUBLE_ADD(long double far *a, long double far *b);

/* Returns the number of characters read. The digits go to a number of 72 bits in value.integer.top:bx:cx:dx:di; digits after that only count
   for the power of ten. Borland C++ 2.0 had 64 bits. What is over 64 bits goes through a float of its own. */
int far pascal RTL_SCAN_LDOUBLE(char far *text, long double far *number)
{
    union {
        struct { unsigned char low[8]; float top; } integer;    /* top: the digits over 64 bits, then the same as a float */
        unsigned char bytes[12];
        long double number;
    } value;
    int step;                           /* for each digit: 0, and -1 after the point */
    int power;

    asm push    ds
    asm lds     si, text
    asm cld
    asm xor     di, di
    asm mov     dx, di
    asm mov     cx, di
    asm mov     bx, di
    asm mov     power, di
    asm mov     step, di
    asm mov     word ptr value+8, di
    asm mov     word ptr value+10, di
digit:
    asm lodsb
    asm cmp     al, '0'
    asm jb      not_digit
    asm cmp     al, '9'
    asm ja      not_digit
    asm sub     al, '0'
    asm cbw
    asm cmp     byte ptr value+8, 0
    asm jne     nearly_full
    asm or      bx, bx
    asm jnz     times_10
    asm or      cx, cx
    asm jnz     times_10
    asm or      dx, dx
    asm jnz     times_10
    asm xchg    di, ax
    asm mov     dx, 10
    asm mul     dx
add_digit:
    asm add     di, ax
    asm adc     dx, 0
    asm adc     cx, 0
    asm adc     bx, 0
    asm adc     byte ptr value+8, 0
    asm mov     ax, step
    asm add     power, ax
    asm jmp     digit
nearly_full:
    asm cmp     byte ptr value+8, 25
    asm jae     full
times_10:
    asm push    ax
    asm shl     di, 1
    asm rcl     dx, 1
    asm rcl     cx, 1
    asm rcl     bx, 1
    asm rcl     byte ptr value+8, 1
    asm push    word ptr value+8
    asm push    bx
    asm push    cx
    asm push    dx
    asm push    di
    asm shl     di, 1
    asm rcl     dx, 1
    asm rcl     cx, 1
    asm rcl     bx, 1
    asm rcl     byte ptr value+8, 1
    asm shl     di, 1
    asm rcl     dx, 1
    asm rcl     cx, 1
    asm rcl     bx, 1
    asm rcl     byte ptr value+8, 1
    asm pop     ax
    asm add     di, ax
    asm pop     ax
    asm adc     dx, ax
    asm pop     ax
    asm adc     cx, ax
    asm pop     ax
    asm adc     bx, ax
    asm pop     ax
    asm adc     byte ptr value+8, al
    asm pop     ax
    asm jmp     add_digit
not_digit:
    asm cmp     al, '.'
    asm jne     after_digits
    asm cmp     step, 0
    asm jne     after_digits
    asm dec     step
    asm jmp     digit
full:
    asm mov     ax, step
    asm inc     ax
    asm add     power, ax
    asm jmp     digit
after_digits:
    asm mov     word ptr value, di
    asm mov     word ptr value+2, dx
    asm mov     word ptr value+4, cx
    asm mov     word ptr value+6, bx
    asm mov     di, power
    asm cmp     al, 'E'
    asm je      exponent
    asm cmp     al, 'e'
    asm jne     convert
exponent:
    asm xor     bx, bx
    asm lodsb
    asm mov     cl, al
    asm cmp     al, '-'
    asm je      next_exponent_digit
    asm cmp     al, '+'
    asm je      next_exponent_digit
exponent_digit:
    asm cmp     al, '0'
    asm jb      end_exponent
    asm cmp     al, '9'
    asm ja      end_exponent
    asm cmp     bx, 1000
    asm jae     end_exponent
    asm sub     al, '0'
    asm cbw
    asm shl     bx, 1
    asm mov     dx, bx
    asm shl     bx, 1
    asm shl     bx, 1
    asm add     bx, dx
    asm add     bx, ax
next_exponent_digit:
    asm lodsb
    asm jmp     exponent_digit
end_exponent:
    asm cmp     cl, '-'
    asm jne     positive
    asm neg     bx
positive:
    asm add     di, bx
convert:
    asm pop     ds
    asm mov     ax, word ptr value+7    /* the top 8 digits and the one below them */
    asm and     ax, 0FF80h
    asm jz      converted
    asm xor     word ptr value+7, ax    /* they make a float */
    asm mov     bl, 0C7h
normalize:
    asm dec     bx
    asm shl     ax, 1
    asm jnc     normalize
    asm shr     bl, 1
    asm rcr     ax, 1
    asm mov     word ptr value+9, ax
    asm mov     byte ptr value+11, bl
converted:
    RTL_INT64_TO_LDOUBLE(&value, number);
    if (value.bytes[11]) {
        floatToExtended(&value.integer.top, &value.number);
        asm push    di
        asm push    word ptr number+2
        asm push    word ptr number
        asm call    far ptr RTL_LDOUBLE_SCALE_POW10
        asm push    di
        asm push    ss
        asm lea     ax, value
        asm push    ax
        asm call    far ptr RTL_LDOUBLE_SCALE_POW10
        RTL_LDOUBLE_ADD(number, &value.number);
    } else {
        asm push    di
        asm push    word ptr number+2
        asm push    word ptr number
        asm call    far ptr RTL_LDOUBLE_SCALE_POW10
    }
    asm xchg    ax, si
    asm dec     ax
    asm sub     ax, word ptr text
    return _AX;
}
