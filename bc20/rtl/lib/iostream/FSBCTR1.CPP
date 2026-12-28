/* opts: -O -Z -Vs */
/* filebuf's constructor without a file. */
#include <fstream.h>
#include <_ios1.h>

/* Makes a closed filebuf with a buffer (none if there is no memory). */
cdecl filebuf::filebuf()
{
    xfd = EOF;
    mode = 0;
    opened = 0;
    last_seek = 0;

    char *buffer = new char[BUFFER_SIZE];
    if (buffer) {
        setb(buffer, buffer + BUFFER_SIZE, 1);
        setp(buffer + PUTBACK, buffer + PUTBACK);
        setg(buffer, buffer + PUTBACK, buffer + PUTBACK);
    }
}
