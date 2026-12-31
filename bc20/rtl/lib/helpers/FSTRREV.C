/* opts: -B -Tm2 -O -Z -ml */
/* FSTRREV.C: _fstrrev() turns a string round in place */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>
#include <_asm.h>

char far * far _fstrrev(char far *s)
{
    asm cld;
    FAR_SAVE_DS
    asm lds     si, s;
    asm mov     dx, si;
    asm mov     di, si;
    asm push    ds;
    asm pop     es;
    asm xor     al, al;
    asm mov     cx, -1;
    asm repne   scasb;
    asm cmp     cx, -2;
    asm je      done;                   /* an empty string */
    asm dec     di;
    asm dec     di;
    asm xchg    si, di;                 /* DI = first character, SI = last */
    asm jmp     short check;
swap:
    asm mov     al, [di];
    asm xchg    al, [si];
    asm stosb;
    asm dec     si;
check:
    asm cmp     di, si;
    asm jb      swap;
done:
    asm xchg    ax, dx;                 /* the result is in DX:AX */
    asm mov     dx, ds;
    FAR_RESTORE_DS
}
