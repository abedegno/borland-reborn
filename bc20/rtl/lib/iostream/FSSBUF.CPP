/* opts: -O -Z -Vs */
/* fstreambase::setbuf: gives the stream's filebuf a buffer. */
#include <fstream.h>

/* Uses the length characters at buffer; fails if the open file has a buffer already. */
void cdecl fstreambase::setbuf(char *buffer, int length)
{
    if (buf.setbuf(buffer, length))
        clear(ios::goodbit);
    else
        setstate(ios::failbit);
}
