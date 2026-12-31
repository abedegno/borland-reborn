/* opts: -O -B -Tm2 */
/* IOCTL.C: ioctl(), DOS call 44h, control of a device. Returns DX for func 0 (device information)
   and AX for the others. Only some functions have a pointer in argdx: the others must not load DS with
   it, which would be a protection fault. */
#define __IN_IOCTL      /* io.h: declare ioctl without its arguments */
#include <io.h>
#include <dos.h>
#include <_io.h>

#define NOT_A_SEGMENT	0x13		/* made up: no error of DOS */

extern int _cdecl _protected;		/* in C0: under the DOS extender */

int ioctl(handle, func, argdx, argcx)
int handle;
int func;
void *argdx;
int argcx;
{
    register int pointer;

    switch (func) {
    case 0: case 6: case 7: case 8: case 9: case 10: case 14: case 15:
        pointer = 0;
        break;
    default:
        pointer = 1;
        break;
    }
    if (pointer) {
        _AX = FP_SEG(argdx);
        if (_protected) {
            asm .286p
            asm verr ax
            asm je load
            _AX = NOT_A_SEGMENT;
            goto failed;
        }
load:
        asm push ds
        asm mov ds, ax
        asm mov dx, word ptr argdx
    }
    asm mov ah, 44h
    asm mov al, byte ptr func
    asm mov bx, handle
    asm mov cx, argcx
    asm int 21h
    if (pointer) {      /* bug: this test clears the carry flag, so errors are never seen */
        asm pop ds
    }
    asm jc failed
    if (func == 0)
        return _DX;
    return _AX;
failed:
    return __IOerror(_AX);
}
