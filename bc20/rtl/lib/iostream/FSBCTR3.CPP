/* opts: -O -Z -Vs */
/* filebuf's constructor on an open file, with the caller's buffer. */
#include <fstream.h>

/* Makes a filebuf on the handle that uses the length characters at buffer. */
cdecl filebuf::filebuf(int handle, char *buffer, int length)
{
    xfd = handle;
    opened = 1;
    mode = 0;
    last_seek = 0;
    setbuf(buffer, length);
}
