/* opts: -O -Z -Vs */
/* istream::operator>> into a float. */
#include <iostream.h>

extern float cdecl _huge_flt;       /* the largest float */
#include <errno.h>

/* Reads a long double and converts it; a number out of range becomes the largest float,
   with errno ERANGE. */
istream& cdecl istream::operator>> (float& number)
{
    long double value;

    *this >> value;
    if (!fail()) {
        if (value < -_huge_flt) {
            errno = ERANGE;
            number = -_huge_flt;
        }
        else if (value > _huge_flt) {
            errno = ERANGE;
            number = _huge_flt;
        }
        else
            number = value;
    }
    return *this;
}
