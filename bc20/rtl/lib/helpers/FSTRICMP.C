/* opts: -B -Tm2 -O -Z -ml */
/* FSTRICMP.C: _fstricmp() compares two strings without regard to upper and lower case */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

int far _fstricmp(const char far *s1, const char far *s2)
{
    asm mov     dx, ds;
    asm cld;
    asm lds     si, s1;
    asm les     di, s2;
    asm xor     ax, ax;
    asm mov     bx, ax;
    asm mov     cx, 'az';               /* CH = 'a', CL = 'z' */
next:
    asm lodsb;
    asm mov     bl, es:[di];
    asm or      al, al;
    asm jz      done;
    asm scasb;
    asm je      next;
    asm cmp     al, ch;
    asm jb      firstUpper;
    asm cmp     al, cl;
    asm ja      firstUpper;
    asm sub     al, 'a'-'A';
firstUpper:
    asm cmp     bl, ch;
    asm jb      secondUpper;
    asm cmp     bl, cl;
    asm ja      secondUpper;
    asm sub     bl, 'a'-'A';
secondUpper:
    asm cmp     al, bl;
    asm je      next;
done:
    asm sub     ax, bx;                 /* the result is in AX */
    asm mov     ds, dx;
}
