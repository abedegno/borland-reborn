/* opts: -mm */
/* FINDFIRS.C: findfirst() and findnext() search a directory. They leave DOS's disk transfer address at the ffblk */
#include <dir.h>
#include <_io.h>
/* finds the first file that fits path and attrib */
int findfirst(const char *path, struct ffblk *ffblk, int attrib)
{
    asm mov ah, 1Ah
    asm mov dx, ffblk
    asm int 21h
    asm mov ah, 4Eh
    asm mov cx, attrib
    asm mov dx, path
    asm int 21h
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
/* finds the next one, from what the last search left in ffblk */
int findnext(struct ffblk *ffblk)
{
    asm mov ah, 1Ah
    asm mov dx, ffblk
    asm int 21h
    asm mov ah, 4Fh
    asm int 21h
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
