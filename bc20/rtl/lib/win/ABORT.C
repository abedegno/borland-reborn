/* opts: -WE -O -Z */
/* library: CWIN */
/* ABORT.C: abort(), which raises SIGABRT */
#include <signal.h>
#include <stdlib.h>

void abort(void)
{
    raise(SIGABRT);
}
