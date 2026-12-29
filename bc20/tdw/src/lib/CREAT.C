/* opts: -B -Tm2 -O -Z */
/* CREAT.C: creat() makes a new file, or empties an old one, and opens it for reading and writing.
   The library of Turbo C++ 1.01 has this code; here the compiler of Borland C++ 2.0 made it anew. The released source
   (../../../rtl/lib/clib/CREAT.C) says `amode &= _notUmask` */
#include <io.h>
#include <fcntl.h>
#include <dos.h>
#include <sys\stat.h>
#include <_asm.h>
#include <_io.h>
#include <_process.h>
/* the DOS call: a handle, or -1 */
static int pascal near createFile(const char *path, int attrib)
{
    PUSH_DS
    asm LDS_ dx, path
    asm mov ah, 3Ch
    asm mov cx, attrib
    asm int 21h
    POP_DS
    asm jc failed
    return _AX;
failed:
    return __IOerror(_AX);
}
int creat(const char *path, int amode)
{
    register int fd;
    amode = amode & _notUmask;
    fd = createFile(path, (amode & S_IWRITE) ? 0 : FA_RDONLY);
    if (fd >= 0) {
        _exitopen = _xclose;
        _openfd[fd] = _fmode | ((ioctl(fd, 0) & 0x80) ? O_DEVICE : 0) | (O_CHANGED | O_RDWR);
    }
    return fd;
}
