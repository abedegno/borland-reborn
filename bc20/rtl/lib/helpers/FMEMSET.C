/* opts: -B -Tm2 -O -Z -ml */
/* FMEMSET.C: _fsetmem() and _fmemset() fill memory with a byte, by words at even addresses */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

void far _fsetmem(void far *dest, unsigned length, char value)
{
    asm les     di, dest;
    asm mov     cx, length;
    asm mov     al, value;
    asm mov     ah, al;
    asm cld;
    asm test    di, 1;
    asm jz      aligned;
    asm jcxz    done;
    asm stosb;
    asm dec     cx;
aligned:
    asm shr     cx, 1;
    asm rep     stosw;
    asm jnc     done;
    asm stosb;
done:
    ;
}

void far * far _fmemset(void far *s, int c, size_t n)
{
    _fsetmem(s, n, c);
    return s;
}
