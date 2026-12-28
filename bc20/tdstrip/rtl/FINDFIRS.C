/* opts: -B -Tm2 -O -Z */
/* FINDFIRS.C: findfirst() and findnext() search a directory. The caller's disk transfer address is
   saved, pointed at the ffblk for the DOS call, and put back. */
#include <dir.h>
#include <_asm.h>
#include <_io.h>
/* finds the first file that fits path and attrib */
int findfirst(const char *path, struct ffblk *ffblk, int attrib)
{
    asm push ds
    asm mov ah, 2Fh
    asm int 21h
    asm push es
    asm push bx
    asm mov ah, 1Ah
    asm LDS_ dx, ffblk
    asm int 21h
    asm mov ah, 4Eh
    asm mov cx, attrib
    asm LDS_ dx, path
    asm int 21h
    asm pushf                   /* CX = flags of the search. bug: its error is in AX, but the
                                   call below needs AH: errno is EINVAL for any error */
    asm pop cx
    asm mov ah, 1Ah
    asm pop dx
    asm pop ds
    asm int 21h
    asm push cx
    asm popf
    asm pop ds
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
/* finds the next one, from what the last search left in ffblk */
int findnext(struct ffblk *ffblk)
{
    asm push ds
    asm mov ah, 2Fh
    asm int 21h
    asm push es
    asm push bx
    asm mov ah, 1Ah
    asm LDS_ dx, ffblk
    asm int 21h
    asm mov ah, 4Fh
    asm int 21h
    asm pushf
    asm pop cx
    asm mov ah, 1Ah
    asm pop dx
    asm pop ds
    asm int 21h
    asm push cx
    asm popf
    asm pop ds
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
