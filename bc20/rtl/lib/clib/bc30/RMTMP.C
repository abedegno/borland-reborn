/* opts: -O1 */
/* RMTMP.C: rmtmp() */
#include <_io.h>
#include <stdio.h>
#ifdef _RTLDLL
#include <_rtldll.h>
#endif

/* closes the files from tmpfile(), which deletes them; gives how many */
int rmtmp(void)
{
    register FILE *fp;
    register unsigned i;
    int count;
#ifdef _RTLDLL
    struct _RTLData far *rtl = __GetRTLInstanceData();
#define _streams (rtl->streams)
#define _nfile (rtl->nfile)
#endif

    for (i = 5, fp = &_streams[5], count = 0; i < _nfile; fp++, i++)
        if (fp->istemp && fclose(fp) == 0) count++;
    return count;
}
