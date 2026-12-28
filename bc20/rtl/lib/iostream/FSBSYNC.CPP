/* opts: -O -Z -Vs */
/* filebuf::sync: makes the file agree with the buffer. */
#include <fstream.h>
#include <io.h>

/* Writes what waits to be written, or moves the file back over what was read ahead and not
   used. Returns EOF if that fails.
   bug: in a text file the characters left in the buffer are fewer than the bytes they came
   from (CR LF is one character), so the file is not moved back far enough. */
int cdecl filebuf::sync()
{
    if (out_waiting()) {
        if (overflow() == EOF)
            return EOF;
    }
    else if (in_avail()) {
        last_seek = lseek(xfd, -in_avail(), SEEK_CUR);
        setg(eback(), gptr(), gptr());
        setp(gptr(), gptr());
        if (last_seek == -1L)
            return EOF;
    }
    return 0;
}
