/* opts: -O -Z -Vs */
/* istream::operator>> into a short. */
#include <iostream.h>

/* Reads a long and converts it; the number is left alone if that fails.
   bug: a number out of range loses its high bits without a sign of trouble. */
istream& cdecl istream::operator>> (short& number)
{
    long value;

    *this >> value;
    if (!fail())
        number = value;
    return *this;
}
