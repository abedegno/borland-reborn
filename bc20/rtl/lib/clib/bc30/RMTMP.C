/* opts: -O1 */
/* RMTMP.C: rmtmp() */
#include <_io.h>
#include <stdio.h>

/* closes the files from tmpfile(), which deletes them; gives how many */
int rmtmp(void)
{
    register FILE *fp;
    register unsigned i;
    int count;

    for (i = 5, fp = &_streams[5], count = 0; i < _nfile; fp++, i++)
        if (fp->istemp && fclose(fp) == 0) count++;
    return count;
}
