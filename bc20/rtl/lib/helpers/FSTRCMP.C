/* opts: -B -Tm2 -O -Z -ml */
/* FSTRCMP.C: _fstrcmp() compares two strings; below 0, 0, or above 0 as s1 is less, equal, or
   greater */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

int far _fstrcmp(const char far *s1, const char far *s2)
{
    asm mov     dx, ds;
    asm cld;
    asm xor     ax, ax;
    asm mov     bx, ax;
    asm les     di, s2;
    asm mov     si, di;
    asm xor     al, al;
    asm mov     cx, -1;
    asm repne   scasb;
    asm not     cx;                     /* length of s2 with its 0 */
    asm mov     di, si;
    asm lds     si, s1;
    asm repe    cmpsb;
    asm mov     al, [si-1];
    asm mov     bl, es:[di-1];
    asm sub     ax, bx;                 /* the result is in AX */
    asm mov     ds, dx;
}
