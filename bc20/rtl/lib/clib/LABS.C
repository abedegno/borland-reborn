/* opts: -O -Z */
/* LABS.C: labs(), absolute value of a long */
#include <stdlib.h>
#undef labs
long labs(long x)
{
    return x < 0 ? -x : x;
}
