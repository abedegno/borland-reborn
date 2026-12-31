/* opts: -O1 */
/* TEMPNAM.C: tempnam() */
#include <_io.h>
#include <string.h>
#include <stdlib.h>
#include <dos.h>
#include <errno.h>

/* a name that no file has, prefix and a number, in a block from malloc(): in the directory of the variable TMP, in dir
   or in the current one, whichever is the first that is there. NULL if there is none. */
char *tempnam(char *dir, char *prefix)
{
    char *dirs[4];
    int i;
    char *path;
    char *p;
    char *name;
    int error;
    unsigned attrib, number;

    dirs[0] = getenv("TMP");
    dirs[1] = dir;
    dirs[2] = "";
    dirs[3] = "";
    for (i = 0; i < 4; i++) {
        if ((path = dirs[i]) == NULL) continue;
        if ((name = malloc(strlen(path) + strlen(prefix) + 8)) == NULL) continue;
        p = _stpcpy(name, path);
        if (p != name && p[-1] != '/' && p[-1] != '\\' && p[-1] != ':') *p++ = '\\';
        for (number = 0; number != 0xFFFF; number++) {
            __mkname(p, prefix, number);
            if ((error = _dos_getfileattr(name, &attrib)) != 0) {
                if (error == ENOENT) return name;
                break;
            }
        }
        free(name);
    }
    return NULL;
}
