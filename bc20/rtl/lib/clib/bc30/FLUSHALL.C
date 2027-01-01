/* opts: -O1 */
/* FLUSHALL.C: flushall(), which flushes every open stream */
#include <stdio.h>
#include <_io.h>
#include <_rtldll.h>

/* gives the number of open streams */
int flushall(void)
{
    register FILE *fp;
    register int i;
    int flushed;
    _QRTLDataAccess

    flushed = 0;
    for (i = _QRTLInstanceData(_nfile), fp = _QRTLInstanceData(_streams); i--; fp++)
        if (fp->flags & _F_RDWR) {
            fflush(fp);
            flushed++;
        }
    return flushed;
}
