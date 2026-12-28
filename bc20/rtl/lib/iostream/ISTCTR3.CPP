/* opts: -O -Z -Vs */
/* istream's constructor on a streambuf, the streams 1.2 form. */
#include <iostream.h>

/* Makes the stream on the given buffer; skip_space says whether to skip white space,
   and tied is the ostream to flush before reading. */
cdecl istream::istream(streambuf *buffer, int skip_space, ostream *tied)
{
    init(buffer);
    gcount_ = 0;
    skip(skip_space);
    tie(tied);
}
