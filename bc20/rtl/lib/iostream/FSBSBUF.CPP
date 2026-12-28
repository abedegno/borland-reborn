/* opts: -O -Z -Vs */
/* filebuf::setbuf: gives the filebuf a buffer. */
#include <fstream.h>
#include <_ios1.h>

/* Uses the length characters at buffer, or none at all if buffer is 0 or length not positive.
   Returns 0 if an open file has a buffer already. */
streambuf * cdecl filebuf::setbuf(char *buffer, int length)
{
    int putback;

    if (opened && base())
        return 0;
    if (buffer && length > 0)
        putback = putback_size(length);
    else {
        length = putback = 0;
        buffer = 0;
    }
    setb(buffer, buffer + length, 0);
    setp(buffer + putback, buffer + putback);
    setg(buffer, buffer + putback, buffer + putback);
    return this;
}
