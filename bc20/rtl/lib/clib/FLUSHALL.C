/* opts: -O -Z */
/* FLUSHALL: flush every open stream */
#include <stdio.h>

/* gives the number of open streams */
int flushall(void)
{
    register FILE *fp;
    register int i;
    int flushed;

    flushed = 0;
    for (i = FOPEN_MAX, fp = _streams; i--; fp++)
        if (fp->flags & _F_RDWR) {
            fflush(fp);
            flushed++;
        }
    return flushed;
}
