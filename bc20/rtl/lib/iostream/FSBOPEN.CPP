/* opts: -O -Z -Vs */
/* filebuf::open: opens a named file. */
#include <io.h>
#include <fstream.h>
#include <fcntl.h>
#include <_ios1.h>

/* Opens the file as the ios mode bits say, and empties the buffer. Returns 0 if a file is open
   already, the mode asks for neither reading nor writing, or the file can't be opened.
   bug: if the seek fails it returns 0 with the file still open. */
filebuf * cdecl filebuf::open(const char *name, int how, int protection)
{
    int access;

    if (opened || !how)
        return 0;

    if (how & ios::out) {
        if (how & ios::in)
            access = O_RDWR;
        else
            access = O_WRONLY;
        if (!(how & ios::nocreate)) {
            access |= O_CREAT;
            if (how & ios::noreplace)
                access |= O_EXCL;
        }
        if (how & ios::trunc)
            access |= O_TRUNC;
    }
    else if (how & ios::in)
        access = O_RDONLY;
    else
        return 0;

    if (how & ios::binary)
        access |= O_BINARY;
    else
        access |= O_TEXT;
    if (how & ios::app)
        access |= O_APPEND;

    int handle = ::open(name, access, protection);
    if (handle == EOF)
        return 0;
    xfd = handle;
    opened = 1;
    mode = how;
    last_seek = lseek(handle, 0L, how & ios::ate ? SEEK_END : SEEK_SET);
    if (last_seek == -1L)
        return 0;

    char *buffer = base();
    int putback = buffer ? putback_size(blen()) : 0;
    setp(buffer + putback, buffer + putback);
    setg(buffer, buffer + putback, buffer + putback);
    return this;
}
