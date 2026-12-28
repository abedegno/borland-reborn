/* opts: -O -Z */
/* GEXIT: how the graphics library leaves the program */
#include <process.h>

/* exit, called far in every model */
void far _graphexit(int status)
{
    exit(status);
}
