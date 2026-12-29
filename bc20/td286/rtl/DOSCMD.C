/* opts: -mm */
/* DOSCMD.C: __DOScmd(), the command line for a child process */
#include <stdlib.h>
#include <string.h>
#include <_process.h>
#define MAXCMD 127              /* longest command tail DOS takes */

/* joins argv[1], argv[2] ... with a space before each, a length byte in front and a carriage return at the end. Gives a block
   from malloc, or 0.
   bug (read, not run): when the arguments are too long for DOS the first loop stops counting, but the second still copies them
   all, past the end of the block */
char *pascal __DOScmd(char **argv)
{
    register char **arg;
    register unsigned total;
    unsigned n;
    char *s;

    total = 1;
    if ((arg = argv) != 0 && *arg++ != 0)
        while (*arg && **arg) {
            n = strlen(*arg++) + 1;
            if (total + n > MAXCMD) break;
            total += n;
        }
    total++;
    if ((s = malloc(total)) != 0) {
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
    else
        return 0;
}
