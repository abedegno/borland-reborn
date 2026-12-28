/* opts: -O -Z -Vs */
/* fstreambase's constructor that opens a named file. */
#include <fstream.h>

/* Makes the stream, then opens the file; the stream's state says whether that worked. */
cdecl fstreambase::fstreambase(const char *name, int mode, int protection)
{
    init(&buf);
    open(name, mode, protection);
}
