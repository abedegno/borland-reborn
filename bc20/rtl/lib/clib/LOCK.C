/* opts: -B -Tm2 -O -Z */
/* LOCK.C: lock() and unlock() close part of an open file to other programs, and free it again */
#include <io.h>
#include <_io.h>
/* locks length bytes from offset on */
int lock(int handle, long offset, long length)
{
    asm mov ax, 5C00h
    asm mov bx, handle
    asm mov cx, word ptr offset + 2
    asm mov dx, word ptr offset
    asm mov si, word ptr length + 2
    asm mov di, word ptr length
    asm int 21h
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
/* unlocks what lock has locked, with the same arguments */
int unlock(int handle, long offset, long length)
{
    asm mov ax, 5C01h
    asm mov bx, handle
    asm mov cx, word ptr offset + 2
    asm mov dx, word ptr offset
    asm mov si, word ptr length + 2
    asm mov di, word ptr length
    asm int 21h
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
