/* opts: -B -Tm2 -O -Z */
/* CHMODA.C: _chmod() gets (func 0) or sets (func 1) a file's DOS attributes; returns them, or -1 */
#define __IN_CHMOD      /* io.h: declare _chmod without its arguments */
#include <io.h>
#include <_asm.h>
#include <_io.h>
int _chmod(path, func, attrib)
const char *path;
int func;
int attrib;
{
    PUSH_DS
    asm mov cx, attrib
    asm mov ah, 43h
    asm mov al, byte ptr func
    asm LDS_ dx, path
    asm int 21h
    POP_DS
    asm jc failed
    asm xchg ax, cx
    return _AX;
failed:
    return __IOerror(_AX);
}
