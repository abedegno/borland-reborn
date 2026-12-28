/* opts: -O -Z -Vs */
/* istream::operator>> into a double. */
#include <iostream.h>
#include <math.h>
#include <errno.h>

/* Reads a long double and converts it.
   bug: for a number out of range it changes its own copy, so the caller's is not set at all;
   only errno tells. (ISTEFLT does it right.) It takes a number of more than 308 digits, as
   the conversion of an exponent stops at HUGE_VAL. */
istream& cdecl istream::operator>> (double& number)
{
    long double value;

    *this >> value;
    if (!fail()) {
        if (value < -HUGE_VAL) {
            errno = ERANGE;
            value = -HUGE_VAL;
        }
        else if (value > HUGE_VAL) {
            errno = ERANGE;
            value = HUGE_VAL;
        }
        else
            number = value;
    }
    return *this;
}
