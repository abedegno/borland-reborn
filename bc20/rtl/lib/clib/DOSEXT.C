/* opts: -B -Tm2 -O -Z */
/* DOSEXT.C: dosexterr() stores DOS's extended error information; returns the error number */
#include <dos.h>
#include <_asm.h>
int dosexterr(struct DOSERROR *eblkp)
{
    _SI;                        /* match: the DOS call may change it, so have it saved */
    asm push ds
    asm push bp
    asm mov bx, 0
    asm mov ah, 59h
    asm int 21h
    asm pop bp
#if !LDATA
    asm pop ds
#endif
    asm LDS_ di, eblkp
    asm mov [di], ax
    asm mov [di + 2], bh        /* de_class */
    asm mov [di + 3], bl        /* de_action */
    asm mov [di + 4], ch        /* de_locus */
#if LDATA
    asm pop ds
#endif
    return _AX;
}
