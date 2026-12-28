/* opts: -O -Z -Vs */
/* filebuf::attach: puts the filebuf on a file that is already open. */
#include <fstream.h>
#include <_ios1.h>

/* Attaches to the handle, with a new buffer if there is none; returns 0 if a file is open. */
filebuf * cdecl filebuf::attach(int handle)
{
    if (opened)
        return 0;
    xfd = handle;
    opened = 1;
    mode = 0;

    char *buffer = base();
    if (!buffer) {
        buffer = new char[BUFFER_SIZE];
        if (buffer)
            setb(buffer, buffer + BUFFER_SIZE, 1);
    }
    int putback = buffer ? putback_size(blen()) : 0;
    setp(buffer + putback, buffer + putback);
    setg(buffer, buffer + putback, buffer + putback);
    return this;
}
