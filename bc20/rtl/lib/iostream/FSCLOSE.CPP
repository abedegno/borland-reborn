/* opts: -O -Z -Vs */
/* fstreambase::close: closes the stream's file. */
#include <fstream.h>

/* Closes the file; the stream's state says whether that worked. */
void cdecl fstreambase::close()
{
    if (buf.close())
        clear(0);
    else
        setstate(ios::failbit);
}
