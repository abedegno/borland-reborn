/* opts: -O -Z -Vs */
/* istream::operator>> into an int. */
#include <iostream.h>

/* Reads a long and converts it; the number is left alone if that fails.
   bug (seen by running): a number out of range loses its high bits without a sign of trouble. */
istream& cdecl istream::operator>> (int& number)
{
    long value;

    *this >> value;
    if (!fail())
        number = value;
    return *this;
}
