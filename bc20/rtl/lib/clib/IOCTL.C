/* opts: -B -Tm2 -O -Z */
/* IOCTL.C: ioctl(), DOS call 44h, control of a device. Returns DX for func 0 (device information)
   and AX for the others. */
#define __IN_IOCTL      /* io.h: declare ioctl without its arguments */
#include <io.h>
#include <_asm.h>
#include <_io.h>
int ioctl(handle, func, argdx, argcx)
int handle;
int func;
void *argdx;
int argcx;
{
    PUSH_DS
#ifdef BC30
    asm LDS_ dx, argdx
#endif
    asm mov ah, 44h
    asm mov al, byte ptr func
    asm mov bx, handle
    asm mov cx, argcx
#ifndef BC30
    asm LDS_ dx, argdx
#endif
    asm int 21h
    POP_DS
    asm jc failed
    if (func == 0)
        return _DX;
    return _AX;
failed:
    return __IOerror(_AX);
}
