/* opts: -B -Tm2 -O -Z */
/* OPEN.C: open() opens a file, creating or emptying it if access says so */
#define __IN_OPEN       /* io.h: declare open without its arguments */
#include <io.h>
#include <fcntl.h>
#include <dos.h>
#include <sys\stat.h>
#include <_asm.h>
#include <_io.h>
#include <_rtldll.h>

extern unsigned _notUmask;		/* the permissions umask() leaves on: the complement of its mask */

#define SHARING 0x00F0          /* the bits of access for O_DENYALL and so on */
/* creates a file with DOS attributes: a handle, or -1 */
static int pascal near createFile(const char *path, int attrib)
{
    PUSH_DS
    asm mov cx, attrib
    asm mov ah, 3Ch
    asm LDS_ dx, path
    asm int 21h
    POP_DS
    asm jc failed
    return _AX;
failed:
    return __IOerror(_AX);
}
/* empties an open file: writing no bytes ends it at the position, which is 0 */
static void pascal near truncate(int handle)
{
    asm mov bx, handle
    asm sub cx, cx
    asm sub dx, dx
    asm mov ah, 40h
    asm int 21h
}
int open(path, access, mode)
const char *path;
register int access;
unsigned mode;
{
    register int fd;
    int readOnly;               /* the file is new and to be made read-only */
    int device;
    if ((access & (O_TEXT | O_BINARY)) == 0)
        access |= _RTLInstanceData(_fmode) & (O_TEXT | O_BINARY);
    if (access & O_CREAT) {
        if (((mode &= _RTLInstanceData(_notUmask)) & (S_IREAD | S_IWRITE)) == 0)
            __IOerror(DOS_EINVFNC);     /* bug (seen by running): sets errno but goes on */
        if ((readOnly = _chmod(path, 0)) == -1) {       /* no such file */
            readOnly = (mode & S_IWRITE) ? 0 : 1;
            if ((access & SHARING) == 0)
                goto create;
            /* creat knows no sharing: create the file, close it and open it below */
            if ((fd = createFile(path, 0)) < 0)
                return fd;
            goto reopen;
        }
        if ((access & O_EXCL) == 0)
            goto exists;
        return __IOerror(DOS_EEXIST);
reopen:                         /* match: the pieces are in this order in the library */
        _close(fd);
        goto openIt;
create:
        if ((fd = createFile(path, readOnly)) < 0)
            return fd;
        goto done;
    }
exists:
    readOnly = 0;
openIt:
    if ((fd = _open(path, access)) >= 0) {
        if ((device = ioctl(fd, 0)) & 0x80) {
            access |= O_DEVICE;
            if (access & O_BINARY)
                ioctl(fd, 1, (void *)(unsigned)((device & 0xFF) | 0x20));         /* raw mode */
        } else if (access & O_TRUNC)
            truncate(fd);
        if (readOnly && (access & SHARING))
            _chmod(path, 1, FA_RDONLY);
    }
done:
    if (fd >= 0)
        _RTLInstanceData(_openfd)[fd] = (access & ~_O_RUNFLAGS) | ((access & (O_CREAT | O_TRUNC)) ? O_CHANGED : 0);
    return fd;
}
