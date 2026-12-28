/* opts: -O -Z -Vs */
/* fstreambase::open: opens a named file. */
#include <fstream.h>

/* Opens the file. Appending implies writing, and a file opened only for writing is
   emptied. The state is failbit if the stream has a file already, badbit if it can't be opened. */
void cdecl fstreambase::open(const char *name, int mode, int protection)
{
    if (mode & ios::app)
        mode |= ios::out;
    else if ((mode & (ios::in | ios::out | ios::ate | ios::app)) == ios::out)
        mode |= ios::trunc;
    if (buf.is_open())
        clear(ios::failbit);
    else if (buf.open(name, mode, protection))
        clear(ios::goodbit);
    else
        clear(ios::badbit);
}
