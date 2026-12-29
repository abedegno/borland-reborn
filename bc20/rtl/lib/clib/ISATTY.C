/* opts: -B -Tm2 -O -Z */
/* ISATTY.C: isatty(), nonzero if the handle is a character device.
   bug (seen by running): an error is not noticed; for a bad handle the result is a bit of what DX held before. */
#include <io.h>
int isatty(int handle)
{
    asm mov ax, 4400h
    asm mov bx, handle
    asm int 21h
    asm xchg ax, dx
    asm and ax, 80h
    return _AX;
}
