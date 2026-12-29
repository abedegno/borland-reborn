/* opts: -mm */
/* ATEXIT.C: atexit() and the table of functions to call at exit */
#include <stdlib.h>
#define __IN_ATEXIT             /* _process.h: leave the table out, which is defined here */
#include <_process.h>

static int unused = 0;			/* match: two bytes between EXIT's data and _atexitcnt; whose they are is not known */
int _atexitcnt = 0;
atexit_t _atexittbl[MAXEXIT];

/* adds a function to the table; gives 1 when it is full */
int atexit(atexit_t func)
{
    if (_atexitcnt == MAXEXIT) return 1;
    _atexittbl[_atexitcnt++] = func;
    return 0;
}
