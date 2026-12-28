/* opts: -O -Z -Vs */
/* streambuf::setg. */
#include <iostream.h>

/* set the get area: putback section, next character, end; bad pointers make it empty */
void _Cdecl streambuf::setg(char *back, char *next, char *end)
{
    eback_ = next && back ? back : next;
    gptr_ = next;
    egptr_ = next && end && end >= next ? end : next;
}
