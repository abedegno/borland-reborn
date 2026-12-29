/* opts: -mm */
/* ISATTY.C: isatty(), nonzero if the handle is a character device */
#include <io.h>
int isatty(int handle)
{
    asm mov ax, 4400h
    asm mov bx, handle
    asm int 21h
    asm mov ax, 0
    asm jc done
    asm shl dx, 1               /* bit 7 of DL: a device */
    asm rcl ax, 1
done:
    return _AX;
}
