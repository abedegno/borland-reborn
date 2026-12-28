/* opts: -B -Tm2 -O -Z */
/* GETCURDI.C: getcurdir(), the current directory of a drive (0 = the current one), without the
   first \ */
#include <dir.h>
#include <_asm.h>
#include <_io.h>
int getcurdir(int drive, char *directory)
{
    PUSH_DS
    asm mov ah, 47h
    asm mov dl, byte ptr drive
    asm LDS_ si, directory
    asm int 21h
    POP_DS
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
