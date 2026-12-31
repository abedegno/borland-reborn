/* opts: -O1 */
/* FDOPEN.C: fdopen(), which makes a stream of an open handle */
#include <_io.h>

FILE *fdopen(int handle, char *type)
{
    register FILE *fp;

    if (handle < 0 || (fp = __getfp()) == NULL) return NULL;
    fp->fd = handle;
    return __openfp(fp, NULL, type, 0);
}
