/* opts: -B -Tm2 -O -Z -ml */
/* FMEMCHR.C: _fmemchr() finds c in the first n bytes at s; 0 if it is not there */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

void far * far _fmemchr(const void far *s, int c, size_t n)
{
    asm les     di, s;
    asm mov     cx, n;
    asm jcxz    none;
    asm mov     al, byte ptr c;
    asm cld;
    asm repne   scasb;
    asm je      found;
none:
    asm xor     di, di;
    asm mov     es, di;
    asm mov     di, 1;
found:
    asm dec     di;
    asm mov     ax, di;                 /* the result is in DX:AX */
    asm mov     dx, es;
}
