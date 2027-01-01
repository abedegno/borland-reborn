/* opts: -B -Tm2 -O -Z */
/* EOF.C: eof(), 1 if an open file is at its end, 0 if not, -1 on an error */
#include <io.h>
#include <fcntl.h>
#include <_io.h>
#include <_rtldll.h>
int eof(int handle)
{
    long length;
#ifdef BC30
    if ((unsigned)handle >= _nfile) return __IOerror(DOS_EBADF);
#endif
    if (_RTLInstanceData(_openfd)[handle] & _O_EOF)       /* a text file whose Ctrl-Z has been read */
        return 1;
    asm mov ax, 4400h
    asm mov bx, handle
    asm int 21h
    asm jc failed
    asm test dl, 80h            /* a device has no end */
    asm jnz more
    asm mov ax, 4201h           /* note the position */
    asm xor cx, cx
    asm mov dx, cx
    asm int 21h
    asm jc failed
    asm push dx
    asm push ax
    asm mov ax, 4202h           /* go to the end */
    asm xor cx, cx
    asm mov dx, cx
    asm int 21h
    asm mov word ptr length, ax
    asm mov word ptr length + 2, dx
    asm pop dx
    asm pop cx
    asm jc failed
    asm mov ax, 4200h           /* and back */
    asm int 21h
    asm jc failed
    asm cmp dx, word ptr length + 2
    asm jb more
    asm ja atEnd
    asm cmp ax, word ptr length
    asm jb more
atEnd:
    return 1;
more:
    return 0;
failed:
    return __IOerror(_AX);
}
