/* opts: -B -Tm2 -O -Z */
/* LTOA.C: itoa(), ltoa() and ultoa() write a number in any base from 2 to 36 */
#include <stdlib.h>
#include <_asm.h>
#include <_io.h>
/* Writes value to str. A negative one gets a minus if isSigned; the digits after 9 begin
   with the letter hexStart. A bad radix gives an empty string. Returns str. */
char *pascal near __longtoa(long value, char *str, int radix, char isSigned, char hexStart)
{
    char digits[34];            /* last digit first */
    asm push es
    asm LES_ di, str
#if !LDATA
    asm push ds
    asm pop es
#endif
    asm mov bx, radix
    asm cmp bx, 36
    asm ja end
    asm cmp bl, 2
    asm jb end
    asm mov ax, word ptr value
    asm mov cx, word ptr value + 2
    asm or cx, cx
    asm jge positive
    asm cmp byte ptr isSigned, 0
    asm jz positive
    asm mov byte ptr ES_ [di], '-'
    asm inc di
    asm neg cx
    asm neg ax
    asm sbb cx, 0
positive:
    asm lea si, digits
    asm jcxz word_
long_:                          /* divide CX:AX */
    asm xchg ax, cx
    asm sub dx, dx
    asm div bx
    asm xchg ax, cx
    asm div bx
    asm mov SS_ [si], dl
    asm inc si
    asm jcxz test_
    asm jmp short long_
word_:                          /* divide AX */
    asm sub dx, dx
    asm div bx
    asm mov SS_ [si], dl
    asm inc si
test_:
    asm or ax, ax
    asm jnz word_
    asm lea cx, digits          /* CX = number of digits */
    asm neg cx
    asm add cx, si
    asm cld
copy:
    asm dec si
    asm mov al, SS_ [si]
    asm sub al, 10
    asm jae letter
    asm add al, '0' + 10
    asm jmp short store
letter:
    asm add al, hexStart
store:
    asm stosb
    asm loop copy
end:
    asm mov al, 0
    asm stosb
    asm pop es
    return str;
}
#ifndef BC30                    /* 3.0 has these in LTOA1 */
/* only base 10 shows a sign; in the others the value is taken as unsigned */
char *itoa(int value, char *string, int radix)
{
    return __longtoa(radix == 10 ? (long)value : (unsigned)value, string, radix, 1, 'a');
}
char *ultoa(unsigned long value, char *string, int radix)
{
    return __longtoa(value, string, radix, 0, 'a');
}
char *ltoa(long value, char *string, int radix)
{
    return __longtoa(value, string, radix, radix == 10, 'a');
}
#endif
