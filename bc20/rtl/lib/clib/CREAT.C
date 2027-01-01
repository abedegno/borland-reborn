/* opts: -B -Tm2 -O -Z */
/* CREAT.C: creat() makes a new file, or empties an old one, and opens it for reading and writing */
#include <io.h>
#include <dos.h>
#include <sys\stat.h>
#include <_asm.h>
#include <_io.h>
#include <fcntl.h>
#include <_process.h>
#include <_rtldll.h>

extern unsigned _notUmask;		/* the permissions umask() leaves on: the complement of its mask */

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
int creat(const char *path, register int amode)
{
    register int fd;
    _QRTLDataAccess
    amode &= _QRTLInstanceData(_notUmask);
    fd = createFile(path, (amode & S_IWRITE) ? 0 : FA_RDONLY);
    if (fd >= 0) {
        _exitopen = _xclose;
        _QRTLInstanceData(_openfd)[fd] = _QRTLInstanceData(_fmode) | ((ioctl(fd, 0) & 0x80) ? O_DEVICE : 0) | (O_CHANGED | O_RDWR)
#ifdef BC30
            | ((amode & S_IWRITE) ? 0x100 : 0)
#endif
            ;
    }
    return fd;
}
