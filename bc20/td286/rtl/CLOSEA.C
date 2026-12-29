/* opts: -mm */
/* CLOSEA.C: _close() closes a DOS file handle */
#include <io.h>
#include <_io.h>
int _close(register int handle)
{
    asm mov ah, 3Eh
    asm mov bx, handle
    asm int 21h
    asm jc failed
    asm shl bx, 1
    asm mov word ptr _openfd[bx], 0FFFFh
   /* the mark of a free handle */
    return 0;
failed:
    return __IOerror(_AX);
}
