/* opts: -B -Tm2 -O -Z */
/* GETFTIME.C: getftime(), the time and date of an open file */
#include <io.h>
#include <_asm.h>
#include <_io.h>
int getftime(int handle, struct ftime *ftimep)
{
    asm mov ax, 5700h
    asm mov bx, handle
    asm int 21h
    asm jc failed
    asm LES_ di, ftimep
    asm mov ES_ [di], cx
    asm mov ES_ [di + 2], dx
    return 0;
failed:
    return __IOerror(_AX);
}
