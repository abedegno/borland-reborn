/* opts: -B -Tm2 -O -Z -ml */
/* FSTRUPR.C: _fstrupr() changes a string to upper case in place */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>
#include <_asm.h>

char far * far _fstrupr(char far *s)
{
    asm cld;
    FAR_SAVE_DS
    asm lds     si, s;
    asm mov     dx, si;
    asm jmp     short fetch;
next:
    asm sub     al, 'a';
    asm cmp     al, 'Z'-'A';
    asm ja      fetch;
    asm add     al, 'A';
    asm mov     [si-1], al;
fetch:
    asm lodsb;
    asm and     al, al;
    asm jnz     next;
    asm xchg    ax, dx;                 /* the result is in DX:AX */
    asm mov     dx, ds;
    FAR_RESTORE_DS
}
