/* opts: -O1 */
/* MAKEPATH.C: _makepath(), which puts a path together */
#include <stdlib.h>
#include <string.h>

/* joins drive, directory, name and extension, adding the :, the last \ and the dot if they are
   missing. A part may be NULL. */
void _makepath(char *path, const char *drive, const char *dir, const char *name, const char *ext)
{
    if (drive && *drive) {
        *path++ = *drive++;
        *path++ = ':';
    }
    if (dir && *dir) {
        path = _stpcpy(path, dir);
        if (path[-1] != '\\' && path[-1] != '/') *path++ = '\\';
    }
    if (name) path = _stpcpy(path, name);
    if (ext && *ext) {
        if (*ext != '.') *path++ = '.';
        path = _stpcpy(path, ext);
    }
    *path = '\0';
}
