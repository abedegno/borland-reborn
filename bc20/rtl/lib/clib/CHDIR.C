/* opts: -B -Tm2 -O -Z -k- */
/* CHDIR.C: chdir(), getdisk() and setdisk(), the current directory and drive */
#include <dir.h>
#include <_asm.h>
#include <_io.h>
/* makes path the current directory */
int chdir(const char *path)
{
    PUSH_DS
    asm mov ah, 3Bh
    asm LDS_ dx, path
    asm int 21h
    POP_DS
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
#ifndef BC30                    /* 3.0 has them in GETDISK */
/* the current drive, 0 = A */
int getdisk(void)
{
    asm mov ah, 19h
    asm int 21h
    asm cbw
    return _AX;
}
/* makes drive (0 = A) current; returns the number of drives */
int setdisk(int drive)
{
    asm mov ah, 0Eh
    asm mov dl, byte ptr drive
    asm int 21h
    asm cbw
    return _AX;
}
#endif
