/* opts: -O1 */
/* FNMERGE.C: fnmerge(), the older name of _makepath() */
#include <stdlib.h>
#include <dir.h>

void fnmerge(char *path, const char *drive, const char *dir, const char *name, const char *ext)
{
    _makepath(path, drive, dir, name, ext);
}
