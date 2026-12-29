/* opts: -WE -O -Z */
/* library: CWIN */
/* SETENVRN.C: makes environ before the program starts, with a copy of the environment that SETENV.C found */
#include <dos.h>
#include <mem.h>
#include <stdlib.h>
#include <string.h>
#include <_winrtl.h>

#define SPARE 4                         /* pointers left free, for putenv */

char **environ = NULL;

static void makeEnviron(void)
{
    char *var;
    int i;

    if ((var = malloc(_envLng)) == NULL)
        abort();
    movedata(_envseg, 0, FP_SEG((void far *) var), (unsigned) var, _envLng);
    if ((environ = calloc(_envSize / sizeof(char *) + SPARE, sizeof(char *))) == NULL)
        abort();
    for (i = 0; _envSize / sizeof(char *) > i; ) {
        environ[i++] = var;
        var += strlen(var) + 1;
    }
    _envSize = _envSize + SPARE * sizeof(char *);
}
#pragma startup makeEnviron 9
