/* opts: -O -Z -Vs */
/* library: OLDSTRM */
/* OSTRF.CPP: writes floating-point numbers to an old output stream. */
#include <stream.h>

/* writes a double as printf's %g does */
ostream& ostream::operator << (double value)
{
    if (state < _fail) {
        int n;
        char *p;
        char text[64];

        n = sprintf(text, "%g", value);
        for (p = text; n--; )
            put(*p++);
    }
    return *this;
}

/* writes a long double */
ostream& ostream::operator << (long double value)
{
    if (state < _fail) {
        int n;
        char *p;
        char text[64];

        n = sprintf(text, "%Lg", value);
        for (p = text; n--; )
            put(*p++);
    }
    return *this;
}
