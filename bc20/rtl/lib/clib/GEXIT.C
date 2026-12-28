/* opts: -O -Z */
/* GEXIT.C: _graphexit(), how the graphics library leaves the program */
#include <process.h>

/* exit, called far in every model */
void far _graphexit(int status)
{
    exit(status);
}
