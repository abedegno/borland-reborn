/* opts: -O -Z -Vs */
/* filebuf::close: flushes and closes the file. */
#include <io.h>
#include <fstream.h>

/* Returns 0 if there was no file, or if the last write or the close failed. */
filebuf * cdecl filebuf::close()
{
    if (xfd == EOF)
        opened = 0;
    if (!opened)
        return 0;

    int failed = 0;
    if (out_waiting())
        failed = overflow() == EOF;
    int result = ::close(xfd);
    xfd = EOF;
    opened = 0;
    return failed | result ? 0 : this;
}
