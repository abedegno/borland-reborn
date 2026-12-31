/* opts: -O */
/* DOSCMD.C: __DOScmd(), the command line for a child process */
#include <string.h>
#include <stdlib.h>
#include <_process.h>
#include <_nfile.h>
#define MAXCMD 127              /* longest command tail DOS takes */

/* joins argv[1], argv[2] ... with a space before each, a length byte in front and a
   carriage return at the end, and a 0 after it. Gives a block from
   malloc, or NULL, also when the arguments are too long for DOS (2.0 copied them past the end of the block). */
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
            if (total + n > MAXCMD) return NULL;
            total += n;
        }
    total++;
    if ((s = malloc(total + 1)) != NULL) {      /* with a 0 after the return */
        if ((*s++ = (char)(total - 2)) != 0) {
            arg = argv + 1;
            while (*arg && **arg) {
                *s++ = ' ';
                s = _stpcpy(s, *arg++);
            }
        }
        *s++ = '\r';
        *s = 0;
        return s - total;
    }
    return NULL;
}
