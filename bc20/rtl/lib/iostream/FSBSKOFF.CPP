/* opts: -O -Z -Vs */
/* filebuf::seekoff: moves the file's position. */
#include <io.h>
#include <fstream.h>
#include <_ios1.h>

/* Writes what waits in the buffer, moves the file, and empties the buffer. Returns the new
   position, or EOF if the write or the seek fails. */
streampos cdecl filebuf::seekoff(streamoff distance, seek_dir origin, int)
{
    long offset = distance;
    int count = out_waiting();

    if (count) {
        if (write(xfd, pbase(), count) != count)
            return EOF;
    }
    else if (origin == ios::cur && (count = in_avail()) != 0) {
        /* the file is ahead of the reader by what is left in the buffer, and in a text file
           by one more byte (the CR) for each line end
           bug (seen by running): Turbo C++ 1.01 forgets the CRs, and goes too far */
        offset -= count;
#ifndef TC101
        if (!(mode & ios::binary)) {
            char *p = gptr();
            while (egptr() != p)
                if (*p++ == '\n')
                    --offset;
        }
#endif
    }

    int whence = origin == ios::beg ? SEEK_SET : origin == ios::cur ? SEEK_CUR : SEEK_END;
    last_seek = lseek(xfd, offset, whence);
    if (!unbuffered() && base()) {
        int putback = putback_size(blen());
        char *buffer = base();
        setp(buffer + putback, buffer + putback);
        setg(buffer, buffer + putback, buffer + putback);
    }
    return last_seek == -1L ? EOF : last_seek;
}
