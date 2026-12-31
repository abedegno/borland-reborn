/* opts: -B -Tm2 -O -Z -ml */
/* FSTRCHR.C: _fstrchr() finds the first c in s, its final 0 included; 0 if it is not there */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>
#include <_asm.h>

char far * far _fstrchr(const char far *s, int c)
{
    asm cld;
    FAR_SAVE_DS
    asm lds     si, s;
    asm mov     bl, byte ptr c;
    asm test    si, 1;
    asm jz      nextWord;
    asm lodsb;
    asm cmp     al, bl;
    asm je      foundLow;
    asm and     al, al;
    asm jz      none;
nextWord:
    asm lodsw;
    asm cmp     al, bl;
    asm je      found;
    asm and     al, al;
    asm jz      none;
    asm cmp     ah, bl;
    asm je      foundLow;
    asm and     ah, ah;
    asm jnz     nextWord;
none:
    FAR_RESTORE_DS
    return 0;
foundLow:
    asm inc     si;
found:
    asm lea     ax, [si-2];             /* the result is in DX:AX */
    asm mov     dx, ds;
    FAR_RESTORE_DS
}
