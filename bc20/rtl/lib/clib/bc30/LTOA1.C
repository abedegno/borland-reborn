/* opts: -O1 */
/* LTOA1.C: itoa(), ltoa() and ultoa() write a number in any base from 2 to 36 */
#include <stdlib.h>
#include <_io.h>

/* only base 10 shows a sign; in the others the value is taken as unsigned */
char *itoa(int value, char *string, int radix)
{
    return __longtoa(radix == 10 ? (long)value : (unsigned)value, string, radix, 1, 'a');
}

char *ultoa(unsigned long value, char *string, int radix)
{
    return __longtoa(value, string, radix, 0, 'a');
}

char *ltoa(long value, char *string, int radix)
{
    return __longtoa(value, string, radix, radix == 10, 'a');
}
