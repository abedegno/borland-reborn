/* opts: -B -Tm2 -O -Z -ml */
/* FSTRNCPY.C: _fstrncpy() copies at most n characters, and fills up with 0 to n */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>
#include <_asm.h>

char far * far _fstrncpy(char far *dest, const char far *src, size_t n)
{
    asm cld;
    asm les     di, src;
    asm mov     si, di;
    asm xor     al, al;
    asm mov     bx, n;
    asm mov     cx, bx;
    asm repne   scasb;
    asm sub     bx, cx;                 /* BX = characters to copy, CX = the rest */
    FAR_SAVE_DS
    asm mov     di, es;
    asm mov     ds, di;
    asm les     di, dest;
    asm xchg    cx, bx;
    asm rep     movsb;
    asm mov     cx, bx;
    asm rep     stosb;
    FAR_RESTORE_DS
    return dest;
}
