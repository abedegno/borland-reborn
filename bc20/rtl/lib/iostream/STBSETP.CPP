/* opts: -O -Z -Vs */
/* streambuf::setp. */
#include <iostream.h>

/* set the put area; a bad end makes it empty */
void _Cdecl streambuf::setp(char *start, char *end)
{
    pbase_ = pptr_ = start;
    epptr_ = start && end && end >= start ? end : start;
}
