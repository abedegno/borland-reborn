/* opts: -B -Tm2 -O -Z -ml */
/* FSTRCPY.C: _fstrcpy() copies a string */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>
#include <_asm.h>

char far * far _fstrcpy(char far *dest, const char far *src)
{
    asm cld;
    asm les     di, src;
    asm mov     si, di;
    asm xor     al, al;
    asm mov     cx, -1;
    asm repne   scasb;
    asm not     cx;
    FAR_SAVE_DS
    asm mov     ax, es;
    asm mov     ds, ax;
    asm les     di, dest;
    asm rep     movsb;
    FAR_RESTORE_DS
    return dest;
}
