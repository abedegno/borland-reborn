/* opts: -B -Tm2 -O -Z */
/* MKDIR.C: mkdir() makes a directory */
#include <dir.h>
#include <_asm.h>
#include <_io.h>
int mkdir(const char *path)
{
    PUSH_DS
    asm mov ah, 39h
    asm LDS_ dx, path
    asm int 21h
    POP_DS
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
