/* opts: -mm */
/* DOSENV.C: __DOSenv(), the environment block for a child process */
#include <string.h>
#include <stdlib.h>
#include <_process.h>
#define MAXENV 0x2000           /* 8K */

/* builds the block at a paragraph boundary: the strings, an empty string, and the
   program's name as DOS 3 keeps it. *block gets the address to free later. Gives 0
   when there is no memory or the environment is too large. */
char * pascal __DOSenv(char **environment, char *program, void **block)
{
    register char **env;
    char *s;
    register unsigned size;

    size = 1;
    if ((env = environment) != 0)
        for (size = 0; *env && **env; )
            size += strlen(*env++) + 1;
    size++;
    if (program) size += strlen(program) + 3;
    if (size >= MAXENV)
        return 0;
    if ((s = malloc(size + 15)) != 0) {
        *block = s;
        s += 15;
        *(unsigned *)&s &= 0xFFF0;
        if ((env = environment) != 0)
            while (*env && **env) {
                s = stpcpy(s, *env++);
                *s++ = '\0';
            }
        *s++ = '\0';
        if (program) {
            *((int *)s)++ = 1;      /* one string follows */
            s = stpcpy(s, program);
            *s++ = '\0';
        }
        return s - size;
    }
    else
        return 0;
}
