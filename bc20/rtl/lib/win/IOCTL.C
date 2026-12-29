/* opts: -WE -B -Tm2 -O -Z */
/* library: CWIN */
/* IOCTL.C: ioctl(), DOS call 44h, control of a device. Returns DX for func 0 (device information)
   and AX for the others. */
#define __IN_IOCTL      /* io.h: declare ioctl without its arguments */
#include <io.h>
#include <errno.h>
#include <_asm.h>
#include <_io.h>
#include <_winrtl.h>

int ioctl(handle, func, argdx, argcx)
int handle;
int func;
void *argdx;
int argcx;
{
#if LDATA
    int has_pointer;           /* argdx goes to DOS in DS:DX */

    switch (func) {
    case 0: case 6: case 7: case 8: case 9: case 10: case 14: case 15:
        has_pointer = 0;
        break;
    default:                            /* bug: also 1 and 11, where DX is a number (only read) */
        has_pointer = 1;
        break;
    }
    if (has_pointer) {
        asm mov ax, word ptr argdx + 2
        asm cmp _protected, 0
        asm jz readable
        asm .286p
        asm verr ax
        asm jz readable
        asm mov ax, EINVAL
        asm jmp failed
readable:
        asm push ds
        asm mov ds, ax
        asm mov dx, word ptr argdx
    }
#else
    asm mov dx, argdx
#endif
    asm mov ah, 44h
    asm mov al, byte ptr func
    asm mov bx, handle
    asm mov cx, argcx
    asm int 21h
#if LDATA
    if (has_pointer)                    /* bug: the test clears the carry flag, so no error is ever seen */
        asm pop ds
#endif
    asm jc failed
    if (func == 0)
        return _DX;
    return _AX;
failed:
    return __IOerror(_AX);
}
