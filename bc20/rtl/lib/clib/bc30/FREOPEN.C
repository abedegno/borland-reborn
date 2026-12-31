/* opts: -O1 */
/* FREOPEN.C: freopen(), which closes a stream and opens another file in its place */
#include <stdio.h>
#include <_io.h>

FILE *freopen(const char *path, const char *type, FILE *fp)
{
    if (fp->token != (short)fp) return NULL;
    fclose(fp);
    return __openfp(fp, path, type, 0);
}
