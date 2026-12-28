/* opts: -B -Tm2 -O -Z -ml */
/* FMEMCMP.C: _fmemcmp() compares n bytes; below 0, 0, or above 0 as s1 is less, equal, or greater */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

int far _fmemcmp(const void far *s1, const void far *s2, size_t n)
{
    asm push    ds;
    asm mov     ax, n;
    asm mov     cx, ax;
    asm jcxz    done;                   /* 0 - 0 */
    asm lds     si, s1;
    asm les     di, s2;
    asm cld;
    asm repe    cmpsb;
    asm mov     al, [si-1];
    asm xor     ah, ah;
    asm mov     cl, es:[di-1];
    asm xor     ch, ch;
done:
    asm pop     ds;
    return _AX - _CX;
}
