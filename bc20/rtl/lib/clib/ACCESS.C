/* opts: -O -Z */
#include <io.h>
#include <dos.h>
#include <errno.h>
int access(const char *path, int amode)
{
    register int attrib;
    attrib = _chmod(path, 0);
    if (attrib == -1) return attrib;
    if ((amode & 2) == 0 || (attrib & FA_RDONLY) == 0) return 0;
    errno = EACCES;
    return -1;
}
