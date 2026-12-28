/* opts: -B -Tm2 -O -Z -ml */
/* FSTRLEN.C: _fstrlen(), the length of a string; 0 for a null pointer */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

size_t far _fstrlen(const char far *s)
{
    asm les     di, s;
    asm xor     ax, ax;
    asm cmp     ax, word ptr s+2;
    asm jne     notNull;
    asm cmp     ax, di;
    asm je      done;
notNull:
    asm cld;
    asm mov     cx, -1;
    asm repne   scasb;
    asm xchg    ax, cx;
    asm not     ax;
    asm dec     ax;
done:
    ;                               /* the result is in AX */
}
