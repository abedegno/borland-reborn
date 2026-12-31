/* opts: -O -Z */
/* FNSPLIT.C: fnsplit(), which takes a path apart */
#include <dir.h>
#include <string.h>

#if defined BC30 && !defined fnsplit    /* SPLITPTH takes the rest of this file, as _fnsplit() */
int fnsplit(const char *path, char *drive, char *dir, char *name, char *ext)
{
    return _fnsplit(path, drive, dir, name, ext);
}
#else
/* copies at most max characters and ends the string; does nothing if dest is NULL */
static void pascal near copypart(char *dest, char *source, int max)
{
    if (dest) {
        if (strlen(source) >= max) {
            strncpy(dest, source, max);
            dest[max] = '\0';
        }
        else strcpy(dest, source);
    }
}

/* p is at the last dot of the path: is it the directory . or .. and not an extension? */
static int pascal near isdotdir(char *p)
{
    if (p[-1] == '.') p--;
    switch (*--p) {
    case ':':
        if (p[-2]) break;
    case '/':
    case '\\':
    case '\0':
        return 1;
    }
    return 0;
}

/* splits the path into the parts that are not NULL; gives a bit for each part found and
   for wildcards */
int fnsplit(const char *path, char *drive, char *dir, char *name, char *ext)
{
    register char *p;
    register int i;             /* the length; then: the name is done or there is none */
    int found;
    char copy[MAXPATH + 2];     /* a zero in front, to stop at */

    found = 0;
    if (drive) *drive = '\0';
    if (dir) *dir = '\0';
    if (name) *name = '\0';
    if (ext) *ext = '\0';
    p = copy;
    while (*path == ' ') path++;
    if ((i = strlen(path)) > MAXPATH) i = MAXPATH;
    *p++ = '\0';
    strncpy(p, path, i);
    *(p += i) = '\0';
    i = 0;
    for (;;) {                  /* from the end to the front */
        switch (*--p) {
        case '.':
            if (!i && p[1] == '\0') i = isdotdir(p);
            if (!i && !(found & EXTENSION)) {
                found |= EXTENSION;
                copypart(ext, p, MAXEXT - 1);
                *p = '\0';
            }
            continue;
        case ':':
            if (p != &copy[2]) continue;
        case '\0':
            if (i) {
                if (*++p) found |= DIRECTORY;
                copypart(dir, p, MAXDIR - 1);
                *p-- = '\0';
                break;
            }
        case '/':
        case '\\':
            if (i) continue;
            i++;
            if (*++p) found |= FILENAME;
            copypart(name, p, MAXFILE - 1);
            *p-- = '\0';
            if (*p == '\0' || *p == ':' && p == &copy[2]) break;
            continue;
        case '?':
        case '*':
            if (!i) found |= WILDCARDS;
        default:
            continue;
        }
        break;
    }
    if (*p == ':') {
        if (copy[1]) found |= DRIVE;
        copypart(drive, &copy[1], MAXDRIVE - 1);
    }
    return found;
}
#endif
