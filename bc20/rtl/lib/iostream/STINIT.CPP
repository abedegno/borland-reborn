/* opts: -O -Z -Vs */
/* ios::init. */
#include <iostream.h>

/* start on a buffer, with every setting at its default */
void _Cdecl ios::init(streambuf *sb)
{
    nwords = 0;
    state = ospecial = 0;
    ispecial = skipping;
    x_flags = skipws;
    x_precision = x_width = 0;
    x_fill = ' ';
    x_tie = 0;
    bp = sb;
}
