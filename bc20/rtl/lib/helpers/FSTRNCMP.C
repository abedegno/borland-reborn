/* opts: -B -Tm2 -O -Z -ml */
/* FSTRNCMP.C: _fstrncmp() compares at most n characters of two strings */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

int far _fstrncmp(const char far *s1, const char far *s2, size_t n)
{
    asm mov     dx, ds;
    asm cld;
    asm les     di, s2;
    asm mov     si, di;
    asm mov     ax, n;
    asm mov     cx, ax;
    asm jcxz    done;                   /* n = 0: the result is AX = 0 */
    asm mov     bx, ax;
    asm xor     al, al;
    asm repne   scasb;
    asm sub     bx, cx;                 /* length of s2 with its 0, or n */
    asm mov     cx, bx;
    asm mov     di, si;
    asm lds     si, s1;
    asm repe    cmpsb;
    asm mov     al, [si-1];
    asm mov     bl, es:[di-1];
    asm xor     ah, ah;
    asm mov     bh, ah;
    asm sub     ax, bx;                 /* the result is in AX */
done:
    asm mov     ds, dx;
}
