/* opts: -O -Z -Vs */
/* filebuf::underflow: reads the next characters from the file. */
#include <fstream.h>
#include <io.h>
#include <_ios1.h>

/* Fills the buffer if it is empty, and returns the next character without taking it, or EOF
   at the end of the file, on an error, or if the file isn't open for reading. A filebuf without
   a buffer reads one character into lahead.
   bug: without a buffer, the end of the file still leaves one character to take in lahead, so
   the call after the one that returned EOF returns an old character. */
int cdecl filebuf::underflow()
{
    int c, count;

    if (!opened || (mode & (ios::in | ios::out)) == ios::out)
        return EOF;
    if (in_avail())
        return (unsigned char) *gptr();

    if (!unbuffered() && base()) {
        count = out_waiting();
        if (count && write(xfd, pbase(), count) != count)
            return EOF;

        int putback = putback_size(blen());
        char *buffer = base();
        count = read(xfd, buffer + putback, blen() - putback);
        if (count == EOF)
            return EOF;
        setg(buffer, buffer + putback, buffer + putback + count);
        setp(buffer + putback, buffer + putback);
        if (count)
            c = (unsigned char) *gptr();
    }
    else {
        count = read(xfd, lahead, 1);
        if (count == EOF) {
            c = EOF;
            setg(0, 0, 0);
        }
        else {
            c = (unsigned char) lahead[0];
            setg(lahead, lahead, lahead + 1);
        }
    }
    if (!count)
        c = EOF;
    return c;
}
