/* opts: -O1 */
/* SOPEN.C: sopen() */
#define __IN_SOPEN             /* the header's prototype has ... for the mode */
#include <io.h>
#include <fcntl.h>

/* open() with the bits for sharing in shflag */
int sopen(const char *path, int access, int shflag, unsigned mode)
{
    if (access & O_CREAT)
        return open(path, access | shflag, mode);
    return open(path, access | shflag);
}
