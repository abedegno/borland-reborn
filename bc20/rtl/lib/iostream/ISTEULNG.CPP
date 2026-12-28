/* opts: -O -Z -Vs */
/* istream::operator>> into an unsigned long. */
#include <iostream.h>

/* Reads a long and converts it; the number is left alone if that fails. */
istream& cdecl istream::operator>> (unsigned long& number)
{
    long value;

    *this >> value;
    if (!fail())
        number = value;
    return *this;
}
