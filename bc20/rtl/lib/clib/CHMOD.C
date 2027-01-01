/* opts: -O -Z */
/* rtldll30: -P -WDE -O1 */
/* CHMOD.C: chmod(), which makes a file read-only or writable */
#include <io.h>
#include <dos.h>
#include <sys\stat.h>

/* only S_IWRITE in the mode counts: DOS files can always be read */
int chmod(const char *path, int mode)
{
    int attrib;

    attrib = _chmod(path, 0);
    if (attrib == -1) return attrib;
    attrib &= ~FA_RDONLY;
    if ((mode & S_IWRITE) == 0) attrib |= FA_RDONLY;
    attrib = _chmod(path, 1, attrib);
    if (attrib == -1) return attrib;
    return 0;
}
