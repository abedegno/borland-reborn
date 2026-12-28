/* opts: -B -Tm2 -O -Z -ml */
/* FSTRSTR.C: _fstrstr() finds s2 in s1; 0 if it is not there */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

char far * far _fstrstr(const char far *s1, const char far *s2)
{
    _AX = *s2;
    if (_AX == 0) return (char far *)s1;
    asm push    ds;
    asm cld;
    asm les     di, s1;
    asm push    es;
    asm mov     bx, di;
    asm xor     ax, ax;
    asm mov     cx, -1;
    asm repne   scasb;
    asm not     cx;
    asm xchg    cx, dx;                 /* DX = length of s1 with its 0 */
    asm les     di, s2;
    asm push    es;
    asm mov     bp, di;                 /* no parameters from here on */
    asm xor     ax, ax;
    asm mov     cx, -1;
    asm repne   scasb;
    asm inc     cx;
    asm not     cx;                     /* CX = length of s2 */
    asm pop     ds;
    asm pop     es;
next:
    asm mov     si, bp;                 /* find s2's first character */
    asm lodsb;
    asm xchg    di, bx;
    asm xchg    cx, dx;
    asm repne   scasb;
    asm mov     bx, di;
    asm jne     none;
    asm cmp     cx, dx;
    asm jnb     compare;                /* is there room for the rest of it, and the 0? */
none:
    asm xor     bx, bx;
    asm mov     es, bx;
    asm mov     bx, 1;
    asm jmp     short done;
compare:
    asm xchg    cx, dx;
    asm jcxz    done;
    asm mov     ax, cx;
    asm dec     cx;
    asm repe    cmpsb;
    asm mov     cx, ax;
    asm jne     next;
done:
    asm pop     ds;
    asm mov     ax, bx;                 /* the result is in DX:AX */
    asm dec     ax;
    asm mov     dx, es;
}
