/* opts: -B -Tm2 -O -Z -ml */
/* FMEMCCPY.C: _fmemccpy() copies n bytes at most, up to and with the first c. Returns the address
   after c in the copy, or 0 if c was not there. */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

void far * far _fmemccpy(void far *dest, const void far *src, int c, size_t n)
{
    asm les     di, src;
    asm mov     cx, n;
    asm jcxz    none;
    asm mov     bx, cx;
    asm mov     al, byte ptr c;
    asm cld;
    asm repne   scasb;
    asm push    ds;
    asm sub     bx, cx;                 /* bytes to copy */
    asm mov     cx, bx;
    asm les     di, dest;
    asm lds     si, src;
    asm shr     cx, 1;
    asm rep     movsw;
    asm jnc     even;
    asm movsb;
even:
    asm pop     ds;
    asm mov     dx, es;
    asm cmp     al, es:[di-1];
    asm mov     ax, di;
    asm je      done;
none:
    asm xor     ax, ax;
    asm cwd;
done:
    ;                               /* the result is in DX:AX */
}
