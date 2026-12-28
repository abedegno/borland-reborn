/* opts: -B -Tm2 -O -Z */
/* BDOS.C: bdos() makes the DOS call dosfun with dosdx in DX and dosal in AL */
#include <dos.h>
int bdos(int dosfun, unsigned dosdx, unsigned dosal)
{
    asm mov ah, byte ptr dosfun
    asm mov al, byte ptr dosal
    asm mov dx, dosdx
    asm int 21h
    return _AX;
}
