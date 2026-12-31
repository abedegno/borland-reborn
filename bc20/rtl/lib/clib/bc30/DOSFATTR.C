/* opts: -B -Tm2 -O1 */
/* DOSFATTR.C: _dos_getfileattr() and _dos_setfileattr() */
#include <dos.h>
#include <_asm.h>
#include <_io.h>

/* stores the attributes of a file or directory in *attrib; 0, or DOS's error */
unsigned _dos_getfileattr(const char *path, unsigned *attrib)
{
    PUSH_DS
    asm mov ah, 43h
    asm xor al, al
    asm LDS_ dx, path
    asm int 21h
    POP_DS
    asm jc failed
    asm LES_ bx, attrib
    asm mov ES_ [bx], cx
    return 0;
failed:
    return __DOSerror(_AX);
}

unsigned _dos_setfileattr(const char *path, unsigned attrib)
{
    PUSH_DS
    asm mov ah, 43h
    asm mov al, 1
    asm LDS_ dx, path
    asm mov cx, attrib
    asm int 21h
    POP_DS
    asm jc failed
    return 0;
failed:
    return __DOSerror(_AX);
}
