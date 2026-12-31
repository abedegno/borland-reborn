/* opts: -B -Tm2 -O1 */
/* DOSWRITE.C: _dos_write() */
#include <dos.h>
#include <_asm.h>
#include <_io.h>

/* writes len bytes to handle from buf by DOS and stores how many it did in *done; 0, or DOS's error */
unsigned _dos_write(int handle, void far *buf, unsigned len, unsigned *done)
{
    asm push ds
    asm mov ah, 40h
    asm mov bx, handle
    asm mov cx, len
    asm lds dx, buf
    asm int 21h
    asm pop ds
    asm jc failed
    asm LES_ bx, done
    asm mov ES_ [bx], ax
    return 0;
failed:
    return __DOSerror(_AX);
}
