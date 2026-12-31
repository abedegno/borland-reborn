/* opts: -WE -O -Z */
/* library: CWIN */
/* SETENVRN.C: makes environ before the program starts, with a copy of the environment that SETENV.C found */
#include <dos.h>
#ifndef BC30
#include <mem.h>
#endif
#include <stdlib.h>
#include <string.h>
#include <_winrtl.h>

#define GMEM_DDESHARE 0x2000            /* of windows.h */
#define SPARE 4                         /* pointers left free, for putenv */

char **environ = NULL;

static void _setenviron(void)
{
    char *var;
    int i;
#ifdef BC30
    unsigned flags;

    flags = _WinAllocFlag;              /* the block may outlive the program that starts the DLL */
    _WinAllocFlag |= GMEM_DDESHARE;
#endif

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
#ifdef BC30
    _WinAllocFlag = flags;
#endif
}
#pragma startup _setenviron 9
