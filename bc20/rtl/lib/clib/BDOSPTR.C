/* opts: -B -Tm2 -O -Z */
/* bdosptr: makes the DOS call dosfun with a pointer argument in DS:DX and dosal in AL. */
#include <dos.h>
#include <_clib3.h>
int bdosptr(int dosfun, void *argument, unsigned dosal)
{
    PUSH_DS
    asm mov ah, byte ptr dosfun
    asm mov al, byte ptr dosal
    asm LDS_ dx, argument
    asm clc
    asm int 21h
    POP_DS
    asm jc failed
    return _AX;
failed:
    return __IOerror(_AX);
}
