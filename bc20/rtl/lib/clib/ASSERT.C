/* opts: -O -Z */
/* ASSERT.C: __assertfail(), what the assert macro calls */
#include <stdio.h>
#include <stdlib.h>
#include <assert.h>

/* prints the failed condition and where it is, then aborts */
void __assertfail(char *msg, char *cond, char *file, int line)
{
    fprintf(stderr, msg, cond, file, line);
    abort();
}
