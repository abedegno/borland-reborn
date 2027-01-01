/* opts: -O -Z */
/* FLUSHALL.C: flushall(), which flushes every open stream */
#include <stdio.h>
#include <_rtldll.h>

/* gives the number of open streams */
int flushall(void)
{
    register FILE *fp;
    register int i;
    int flushed;

    flushed = 0;
    for (i = FOPEN_MAX, fp = _RTLInstanceData(_streams); i--; fp++)
        if (fp->flags & _F_RDWR) {
            fflush(fp);
            flushed++;
        }
    return flushed;
}
