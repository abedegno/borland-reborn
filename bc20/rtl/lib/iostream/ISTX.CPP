/* opts: -O -Z -Vs */
/* istream's obsolete constructors, for streams 1.2. */
#include <iostream.h>
#include <fstream.h>
#include <strstrea.h>

/* Makes a stream that reads the string at text.
   bug: the size is ignored; the string must end with a 0. */
cdecl istream::istream(int /* size */, char *text, int skip_space)
{
    init(new strstreambuf(text, 0));
    skip(skip_space);
}

/* Makes a stream that reads the open file; tied is the ostream to flush before reading. */
cdecl istream::istream(int handle, int skip_space, ostream *tied)
{
    init(new filebuf(handle));
    skip(skip_space);
    tie(tied);
}
