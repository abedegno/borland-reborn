/* opts: -B -Tm2 -O -Z */
/* CREATA.C: _creat(), creattemp() and creatnew() create a file with DOS attributes */
#include <io.h>
#include <_asm.h>
#include <_io.h>
#include <fcntl.h>
#include <_rtldll.h>
/* makes the DOS call func and notes the flags of the handle it gives */
static int pascal near createFile(const char *path, int attrib, char func, int flags)
{
    register int handle;
    PUSH_DS
    asm mov ah, func
    asm mov cx, attrib
    asm LDS_ dx, path
    asm int 21h
    POP_DS
    asm jc failed
    handle = _AX;
    _RTLInstanceData(_openfd)[handle] = flags;
    return handle;
failed:
    return __IOerror(_AX);
}
/* a binary file, emptied if it exists */
int _creat(const char *path, int attribute)
{
    return createFile(path, attribute, 0x3C, O_BINARY | O_RDWR);
}
/* a file with a name of DOS's choice, which it adds to path */
int creattemp(char *path, int amode)
{
    return createFile(path, amode, 0x5A, _RTLInstanceData(_fmode) | O_RDWR);
}
/* a file that must not exist yet */
int creatnew(const char *path, int mode)
{
    return createFile(path, mode, 0x5B, _RTLInstanceData(_fmode) | O_RDWR);
}
