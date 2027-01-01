/* opts: -B -Tm2 -O -Z */
/* ATOL.C: atol() and atoi() convert a decimal string to a number */
#include <stdlib.h>
#include <ctype.h>
#include <_asm.h>
#include <_rtldll.h>
#undef atoi
/* Skips white space, takes a sign and then digits up to the first other character.
   BP counts the sign, so the arguments are out of reach once the string is in SI. */
long _FARFUNC atol(const char *s)
{
#if LDATA
    asm push es
#endif
    asm push bp
    asm LES_ si, s
#ifdef __HUGE__
    asm mov ax, seg _ctype      /* the huge model has a data segment for each module */
    asm mov ds, ax
#endif
    asm cld
    asm sub ax, ax
    asm cwd
    asm mov cx, 10
    asm mov bh, 0
    asm mov di, offset _ctype + 1
skip:
    asm mov bl, ES_ [si]
    asm inc si
    asm test byte ptr [bx + di], _IS_SP
    asm jnz skip
    asm mov bp, 0               /* 1 once a minus has been seen */
    asm cmp bl, '+'
    asm je next
    asm cmp bl, '-'
    asm jne digit
    asm inc bp
next:                           /* while the number fits in AX */
    asm mov bl, ES_ [si]
    asm inc si
digit:
    asm cmp bl, '9'
    asm ja end
    asm sub bl, '0'
    asm jb end
    asm mul cx
    asm add ax, bx
    asm adc dl, dh
    asm jz next
    asm jmp nextLong
digitLong:                      /* DX:AX = DX:AX * 10 + digit */
    asm mov di, dx
    asm mov cx, 10
    asm mul cx
    asm xchg ax, di
    asm xchg dx, cx
    asm mul dx
    asm xchg ax, dx
    asm xchg ax, di
    asm add ax, bx
    asm adc dx, cx
nextLong:
    asm mov bl, ES_ [si]
    asm inc si
    asm cmp bl, '9'
    asm ja end
    asm sub bl, '0'
    asm jae digitLong
end:
    asm dec bp
    asm jl positive
    asm neg dx
    asm neg ax
    asm sbb dx, 0
positive:
    asm pop bp
#if LDATA
    asm pop es
#endif
    return;                     /* the result is in DX:AX */
}
/* the low word of atol */
int _FARFUNC atoi(const char *s)
{
    return (int)atol(s);
}
