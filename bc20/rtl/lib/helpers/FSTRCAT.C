/* opts: -B -Tm2 -O -Z -ml */
/* FSTRCAT.C: _fstrcat() appends src to dest */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>
#include <_asm.h>

char far * far _fstrcat(char far *dest, const char far *src)
{
    asm cld;
    FAR_SAVE_DS
    asm les     di, dest;
    asm mov     dx, di;
    asm xor     al, al;
    asm mov     cx, -1;
    asm repne   scasb;
    asm push    es;
    asm lea     si, [di-1];             /* where dest ends */
    asm les     di, src;
    asm mov     cx, -1;
    asm repne   scasb;
    asm not     cx;                     /* length of src with its 0 */
    asm sub     di, cx;
    asm push    es;
    asm pop     ds;
    asm pop     es;
    asm xchg    si, di;
    asm test    si, 1;
    asm jz      aligned;
    asm movsb;
    asm dec     cx;
aligned:
    asm shr     cx, 1;
    asm rep     movsw;
    asm jnc     done;
    asm movsb;
done:
    asm xchg    ax, dx;                 /* the result is in DX:AX */
    asm mov     dx, es;
    FAR_RESTORE_DS
}
