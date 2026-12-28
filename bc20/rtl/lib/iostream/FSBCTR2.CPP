/* opts: -O -Z -Vs */
/* filebuf's constructor on a file that is already open. */
#include <fstream.h>
#include <_ios1.h>

/* Makes a filebuf on the handle, with a buffer (none if there is no memory). */
cdecl filebuf::filebuf(int handle)
{
    xfd = handle;
    opened = 1;
    mode = 0;
    last_seek = 0;

    char *buffer = new char[BUFFER_SIZE];
    if (buffer) {
        setb(buffer, buffer + BUFFER_SIZE, 1);
        setp(buffer + PUTBACK, buffer + PUTBACK);
        setg(buffer, buffer + PUTBACK, buffer + PUTBACK);
    }
}
