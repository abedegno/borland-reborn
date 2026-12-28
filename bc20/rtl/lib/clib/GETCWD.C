/* opts: -O -Z */
/* GETCWD.C: getcwd(), the current directory */
#include <dir.h>
#include <errno.h>
#include <stdlib.h>
#include <string.h>

/* stores the drive and directory in buf, or in a block from malloc when buf is NULL.
   Gives NULL if there is no room. */
char *getcwd(char *buf, int len)
{
    char path[2 + 1 + MAXDIR - 1];

    path[0] = getdisk() + 'A';
    path[1] = ':';
    path[2] = '\\';
    if (getcurdir(0, path + 3) == -1) return NULL;
    if (strlen(path) >= len) {
        errno = ERANGE;
        return NULL;
    }
    if (buf == NULL && (buf = malloc(len)) == NULL) {
        errno = ENOMEM;
        return NULL;
    }
    strcpy(buf, path);
    return buf;
}
