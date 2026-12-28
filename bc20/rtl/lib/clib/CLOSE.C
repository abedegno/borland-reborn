/* opts: -B -O -Z */
/* CLOSE.C: close(), which closes a file handle */
#include <io.h>
#include <stdio.h>
#include <_io.h>

/* marks the handle's flags as unused and closes it */
int close(int handle)
{
    if (handle < 0 || handle >= HANDLE_MAX) return __IOerror(DOS_EBADF);
    _openfd[handle] = -1;
    return _close(handle);
}
