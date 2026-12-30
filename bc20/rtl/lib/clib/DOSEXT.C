/* opts: -B -Tm2 -O -Z */
/* DOSEXT.C: dosexterr() stores DOS's extended error information; returns the error number */
#include <dos.h>
#include <_asm.h>
int dosexterr(struct DOSERROR *eblkp)
{
    _SI;                        /* match: the DOS call may change it, so have it saved */
#if !defined(TC101) || !defined(__HUGE__)      /* huge saves DS itself */
    asm push ds
#endif
#ifndef TC101
    asm push bp
    asm mov bx, 0
#endif
    asm mov ah, 59h
    asm int 21h
#ifndef TC101
    asm pop bp
#if !LDATA
    asm pop ds
#endif
#endif
    asm LDS_ di, eblkp
    asm mov [di], ax
    asm mov [di + 2], bh        /* de_class */
#ifdef TC101
    asm mov [di + 4], bl        /* bug: de_action is at 3 */
    asm mov [di + 5], ch        /* bug: de_locus is at 4 */
#ifndef __HUGE__
    asm pop ds                  /* bug: too late for the small models if DOS changed DS */
#endif
#else
    asm mov [di + 3], bl        /* de_action */
    asm mov [di + 4], ch        /* de_locus */
#if LDATA
    asm pop ds
#endif
#endif
    return _AX;
}
