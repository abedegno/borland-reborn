/* opts: -O -Z */
#include <stdlib.h>
#undef labs
long labs(long x)
{
    return x < 0 ? -x : x;
}
