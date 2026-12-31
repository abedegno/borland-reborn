/* opts: -O */
/* FLUSHALL.C: flushall(), which flushes every open stream */
#include <stdio.h>
#include <_io.h>
#include <_nfile.h>

/* gives the number of open streams */
int flushall(void)
{
    register FILE *fp;
    register int i;
    int flushed;

    flushed = 0;
    for (i = _nfile, fp = _streams; i--; fp++)
        if (fp->flags & _F_RDWR) {
            fflush(fp);
            flushed++;
        }
    return flushed;
}
