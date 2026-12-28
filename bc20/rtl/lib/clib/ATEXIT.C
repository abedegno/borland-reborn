/* opts: -O -Z */
/* ATEXIT: the table of functions to call at exit */
#include <stdlib.h>
#define MAXEXIT 32

int _atexitcnt = 0;
atexit_t _atexittbl[MAXEXIT];

/* adds a function to the table; gives 1 when it is full */
int atexit(atexit_t func)
{
    if (_atexitcnt == MAXEXIT) return 1;
    _atexittbl[_atexitcnt++] = func;
    return 0;
}
