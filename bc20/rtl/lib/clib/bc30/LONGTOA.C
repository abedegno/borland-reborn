/* opts: -B -Tm2 -O1 */
/* LONGTOA.C: __longtoa(), as in LTOA.C, and __utoa() */
#include "LTOA.C"

/* writes value in base 10 to str; returns str */
char *pascal near __utoa(unsigned value, char *str)
{
    return __longtoa(value, str, 10, 0, 'a');
}
