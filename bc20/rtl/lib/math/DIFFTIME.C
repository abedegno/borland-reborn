/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* The time between two times. */
#include <time.h>

/* difftime: the seconds from time1 to time2 */
double difftime(time_t time2, time_t time1)
{
    return (double) time2 - (double) time1;
}
