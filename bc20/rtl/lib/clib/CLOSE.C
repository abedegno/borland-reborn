/* opts: -B -O -Z */
/* opts30: -O1 */
/* rtldll30: -P -WDE -O1 */
/* CLOSE.C: close(), which closes a file handle */
#include <io.h>
#include <stdio.h>
#include <_io.h>
#include <_rtldll.h>

/* marks the handle's flags as unused and closes it */
int close(int handle)
{
#ifdef BC30
    if ((unsigned)handle >= _nfile) return __IOerror(DOS_EBADF);
    _RTLInstanceData(_openfd)[handle] = 0;
#else
    if (handle < 0 || handle >= HANDLE_MAX) return __IOerror(DOS_EBADF);
    _RTLInstanceData(_openfd)[handle] = -1;
#endif
    return _close(handle);
}
