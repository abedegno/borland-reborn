/* opts: -O -Z -Vs */
/* filebuf::overflow: writes the buffer to the file. */
#include <io.h>
#include <fstream.h>
#include <_ios1.h>

/* Writes what waits in the buffer, then puts c in the empty buffer unless it is EOF. Without
   a buffer it writes c itself. Returns 1, or EOF if the file isn't open for writing or a write fails. */
int cdecl filebuf::overflow(int c)
{
    if (!opened || (mode & (ios::in | ios::out)) == ios::in)
        return EOF;

    if (unbuffered() || !base()) {
        if (c != EOF) {
            char ch = c;
            if (write(xfd, &ch, 1) != 1)
                return EOF;
        }
    }
    else {
        int waiting = out_waiting();
        if (waiting)
            if (write(xfd, pbase(), waiting) != waiting)
                return EOF;

        int putback = putback_size(blen());
        char *buffer = base();
        setp(buffer + putback, buffer + blen());
        setg(buffer, buffer + putback, buffer + putback);
        if (c != EOF) {
            sputc(c);
            gbump(1);
        }
    }
    return 1;
}
