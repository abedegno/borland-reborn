/* opts: -O -Z */
/* DOSCMD.C: __DOScmd(), the command line for a child process */
#include <stdlib.h>
#include <string.h>
#include <_process.h>
#define MAXCMD 127              /* longest command tail DOS takes */

#ifdef BC30
#define stpcpy	_stpcpy		/* the library's own name for it */
#endif

/* joins argv[1], argv[2] ... with a space before each, a length byte in front and a
   carriage return at the end. Gives a block from malloc, or NULL.
   bug of 2.0 (seen by running): when the arguments are too long for DOS the first loop stops counting, but the
   second still copies them all, past the end of the block. */
char * pascal near __DOScmd(char **argv)
{
    register char **arg;
    unsigned total;
    char *s;
    register unsigned n;

    total = 1;
    if ((arg = argv) != NULL && *arg++ != NULL)
        while (*arg && **arg) {
            n = strlen(*arg++) + 1;
#ifdef BC30
            if (total + n > MAXCMD) return NULL;
#else
            if (total + n > MAXCMD) break;
#endif
            total += n;
        }
    total++;
    if ((s = malloc(total)) != NULL) {
        if ((*s++ = (char)(total - 2)) != 0) {
            arg = argv + 1;
            while (*arg && **arg) {
                *s++ = ' ';
                s = stpcpy(s, *arg++);
            }
        }
        *s++ = '\r';
        return s - total;
    }
    return NULL;
}
