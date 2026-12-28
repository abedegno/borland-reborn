/* opts: -O -Z */
/* BCD2: decimal numbers and streams. */
#include <bcd.h>

/* writes a number as a long double */
ostream& pascal operator<<(ostream& s, bcd& b)
{
    return s << real(b);
}

/* reads a number as a long double, and keeps all its decimals */
istream& pascal operator>>(istream& s, bcd& b)
{
    long double x;
    s >> x;
    b = bcd(x);
    return s;
}
