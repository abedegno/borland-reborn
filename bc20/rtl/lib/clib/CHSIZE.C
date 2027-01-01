/* opts: -B -Tm2 -O -Z */
/* CHSIZE.C: chsize() makes an open file size bytes long, cutting it or adding zero bytes; the file
   position stays where it was. */
#include <io.h>
#include <fcntl.h>
#include <_asm.h>
#include <_io.h>
#include <_rtldll.h>
#define CHUNK 128
int chsize(int handle, long size)
{
    long position;
    char zeros[CHUNK];
    asm mov ax, 4201h           /* where are we? */
    asm mov bx, handle
    asm sub cx, cx
    asm mov dx, cx
    asm int 21h
    asm jc failed
    asm mov word ptr position, ax
    asm mov word ptr position + 2, dx
    asm mov ax, 4202h           /* how long is the file? */
    asm sub cx, cx
    asm mov dx, cx
    asm int 21h
    asm jc failed
    asm cmp dx, word ptr size + 2
    asm ja cut
    asm jb extend
    asm cmp ax, word ptr size
    asm jae cut
extend:
    asm sub word ptr size, ax   /* size = bytes to add */
    asm sbb word ptr size + 2, dx
    asm mov cx, dx
    asm xchg ax, dx
    asm mov ax, 4200h
    asm int 21h
    asm jc failed
    asm push ss
    asm pop es
    asm lea di, zeros
    asm xor ax, ax
    asm mov cx, CHUNK / 2
    asm cld
    asm rep stosw
more:
    asm mov cx, CHUNK
    asm cmp word ptr size + 2, 0
    asm jne full
    asm cmp cx, word ptr size
    asm jbe full
    asm mov cx, word ptr size
full:
    asm sub word ptr size, cx
    asm sbb word ptr size + 2, 0
    asm lea dx, zeros
#if LDATA
    asm push ds
    asm push ss
    asm pop ds
#endif
    asm push cx
    asm mov ah, 40h
    asm int 21h
    asm pop cx
#if LDATA
    asm pop ds
#endif
    asm jc failed
    asm cmp ax, cx              /* bug: when the disk is full DOS reports no error, and */
    asm jne failed              /* AX, passed on as one, is the number of bytes written */
    asm mov ax, word ptr size
    asm or ax, word ptr size + 2
    asm jnz more
    asm jmp short restore
failed:                         /* bug: the file position is not put back */
    return __IOerror(_AX);
cut:
    asm mov ax, 4200h
    asm mov bx, handle
    asm mov dx, word ptr size
    asm mov cx, word ptr size + 2
    asm int 21h
    asm jc failed
    asm mov ah, 40h             /* writing no bytes ends the file here */
    asm sub cx, cx
    asm int 21h
    asm jc failed
restore:
    asm mov dx, word ptr position
    asm mov cx, word ptr position + 2
    asm xchg ax, si
    asm mov ax, 4200h
    asm int 21h
    asm jc failed
    _RTLInstanceData(_openfd)[handle] |= O_CHANGED;
    return 0;
}
