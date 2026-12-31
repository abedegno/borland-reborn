/* opts: -B -Tm2 -O1 */
/* DOSFIND.C: _dos_findfirst() and _dos_findnext() */
#include <dos.h>
#include <_asm.h>
#include <_io.h>

/* finds the first file for path, which may have wildcards, and stores what DOS says of it in *found; 0, or DOS's
   error */
unsigned _dos_findfirst(const char *path, unsigned attrib, struct find_t *found)
{
    asm push ds
    asm mov ah, 2Fh             /* keep the address of the program's transfer area */
    asm int 21h
    asm push es
    asm push bx
    asm mov ah, 1Ah
    asm LDS_ dx, found
    asm int 21h
    asm mov ah, 4Eh
    asm mov cx, attrib
    asm LDS_ dx, path
    asm int 21h
    asm pushf
    asm pop cx
    asm xchg ax, bx             /* BX = the error */
    asm mov ah, 1Ah             /* the program's own transfer area again */
    asm pop dx
    asm pop ds
    asm int 21h
    asm push cx
    asm popf
    asm pop ds
    asm jc failed
    return 0;
failed:
    return __DOSerror(_BX);
}

/* finds the next one */
unsigned _dos_findnext(struct find_t *found)
{
    asm push ds
    asm mov ah, 2Fh
    asm int 21h
    asm push es
    asm push bx
    asm mov ah, 1Ah
    asm LDS_ dx, found
    asm int 21h
    asm mov ah, 4Fh
    asm int 21h
    asm pushf
    asm pop cx
    asm xchg ax, bx             /* BX = the error */
    asm mov ah, 1Ah             /* the program's own transfer area again */
    asm pop dx
    asm pop ds
    asm int 21h
    asm push cx
    asm popf
    asm pop ds
    asm jc failed
    return 0;
failed:
    return __DOSerror(_BX);
}
