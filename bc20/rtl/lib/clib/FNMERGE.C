/* opts: -O -Z */
/* FNMERGE.C: fnmerge(), which puts a path together */
#include <dir.h>
#include <string.h>

/* joins drive, directory, name and extension, adding the : and the last \ if they are
   missing. A part may be NULL. */
void fnmerge(char *path, const char *drive, const char *dir, const char *name, const char *ext)
{
    if (drive && *drive) {
        *path++ = *drive++;
        *path++ = ':';
    }
    if (dir && *dir) {
        path = stpcpy(path, dir);
        if (path[-1] != '\\' && path[-1] != '/') *path++ = '\\';
    }
    if (name) path = stpcpy(path, name);
    if (ext) path = stpcpy(path, ext);
    *path = '\0';
}
