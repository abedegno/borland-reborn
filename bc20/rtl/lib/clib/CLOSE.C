/* opts: -B -O -Z */
/* CLOSE: close a file handle */
#include <io.h>
#include <stdio.h>
#include <_clib1.h>
#define EBADH 6         /* DOS error: invalid handle */

/* marks the handle's flags as unused and closes it */
int close(int handle)
{
    if (handle < 0 || handle >= HANDLE_MAX) return __IOerror(EBADH);
    _openfd[handle] = -1;
    return _close(handle);
}
