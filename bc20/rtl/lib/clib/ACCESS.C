/* opts: -O -Z */
/* ACCESS.C: access(), whether a file may be used */
#include <io.h>
#include <dos.h>
#include <errno.h>

/* gives 0 if the file exists and, when amode asks to write, is not read-only; else -1 */
int access(const char *path, int amode)
{
    register int attrib;
    attrib = _chmod(path, 0);
    if (attrib == -1) return attrib;
    if ((amode & 2) == 0 || (attrib & FA_RDONLY) == 0) return 0;
    errno = EACCES;
    return -1;
}
