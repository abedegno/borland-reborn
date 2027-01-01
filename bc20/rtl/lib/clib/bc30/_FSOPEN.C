/* opts: -O1 */
/* _FSOPEN.C: _fsopen() */
#include <_io.h>
#include <_rtldll.h>

/* fopen() with the bits for sharing in shflag */
FILE *_FARFUNC _fsopen(const char *path, const char *type, int shflag)
{
    register FILE *fp;

    if ((fp = __getfp()) == NULL) return NULL;
    return __openfp(fp, path, type, shflag);
}
