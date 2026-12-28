/* opts: -B -Tm2 -O -Z -ml */
/* FSTRNICM.C: _fstrnicmp() compares at most n characters without regard to upper and lower case */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

int far _fstrnicmp(const char far *s1, const char far *s2, size_t n)
{
    asm push    ds;
    asm cld;
    asm lds     si, s1;
    asm les     di, s2;
    asm mov     cx, n;
    asm xor     ax, ax;
    asm mov     bx, ax;
    asm mov     dx, 'az';               /* DH = 'a', DL = 'z' */
next:
    asm jcxz    done;
    asm lodsb;
    asm mov     bl, es:[di];
    asm or      al, al;
    asm jz      done;
    asm scasb;
    asm loope   next;
    asm cmp     al, dh;
    asm jb      firstUpper;
    asm cmp     al, dl;
    asm ja      firstUpper;
    asm sub     al, 'a'-'A';
firstUpper:
    asm cmp     bl, dh;
    asm jb      secondUpper;
    asm cmp     bl, dl;
    asm ja      secondUpper;
    asm sub     bl, 'a'-'A';
secondUpper:
    asm cmp     al, bl;
    asm je      next;
done:
    asm sub     ax, bx;                 /* the result is in AX */
    asm pop     ds;
}
