/* opts: -B -Tm2 -O -Z -ml */
/* FMEMCPY.C: _fmemcpy() copies n bytes, by words */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

void far * far _fmemcpy(void far *dest, const void far *src, size_t n)
{
    asm mov     dx, ds;
    asm les     di, dest;
    asm lds     si, src;
    asm mov     cx, n;
    asm shr     cx, 1;
    asm cld;
    asm rep     movsw;
    asm jnc     even;
    asm movsb;
even:
    asm mov     ds, dx;
    return dest;
}
