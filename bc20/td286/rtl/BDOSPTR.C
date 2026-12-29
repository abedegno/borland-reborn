/* opts: -mm */
/* BDOSPTR.C: bdosptr() makes the DOS call dosfun with a pointer argument in DS:DX and dosal in AL */
#include <dos.h>
#include <_io.h>
int bdosptr(int dosfun, void *argument, unsigned dosal)
{
    _SI; _DI;                   /* match: saves the two, which the library's compiler did for geninterrupt() alone */
    asm mov ah, byte ptr dosfun
    asm mov al, byte ptr dosal
    asm mov dx, argument
    asm clc
    geninterrupt(0x21);
    asm jc failed
    return _AX;
failed:
    return __IOerror(_AX);
}
