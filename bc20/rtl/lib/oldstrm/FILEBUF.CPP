/* opts: -O -Z -Vs */
/* library: OLDSTRM */
/* FILEBUF.CPP: the old stream library's buffer that is connected to a stdio file. */
#include <stream.h>
#include <io.h>
#include <fcntl.h>

static FILE *attach(int fd);

/* ties the buffer to a stdio file that is already open */
filebuf::filebuf(FILE *f)
{
    if (f) {
        file = f;
        isopen = 1;
        fd = f->fd;
    }
    else {
        isopen = 0;
        fd = 0;
    }
}

/* makes a stdio file for a DOS handle, in a mode that suits the way the handle was opened.
   bug: a handle open for reading and writing gets the mode "w", so it cannot be read. */
static FILE *attach(int fd)
{
    char *mode;

    switch (_openfd[fd] & (O_RDONLY | O_WRONLY | O_RDWR)) {
    case O_RDONLY:
        mode = "r";
        break;
    case O_WRONLY:
    case O_RDWR:
        if (_openfd[fd] & O_APPEND)
            mode = "a";
        else
            mode = "w";
        break;
    default:
        mode = 0;
    }
    return mode ? fdopen(fd, mode) : 0;
}

/* ties the buffer to an open DOS handle */
filebuf::filebuf(int handle)
{
    isopen = 0;
    fd = 0;
    file = attach(handle);
    if (file) {
        isopen = 1;
        fd = handle;
    }
}

/* the same, with the caller's memory as the buffer */
filebuf::filebuf(int handle, char *buf, int len)
{
    isopen = 0;
    fd = 0;
    file = attach(handle);
    if (file) {
        isopen = 1;
        fd = handle;
        setvbuf(file, buf, _IOFBF, len);
    }
}

/* opens a file by name; returns the buffer, or 0 if it cannot be opened.
   bug: isopen stays 0, but nothing reads it. */
filebuf *filebuf::open(char *name, int how)
{
    char *mode = 0;

    switch (how) {
    case input:
        mode = "r";
        break;
    case output:
        mode = "w";
        break;
    case append:
        mode = "a";
        break;
    }
    if (mode) {
        file = fopen(name, mode);
        if (file) {
            fd = file->fd;
            return this;
        }
    }
    return 0;
}

/* closes the file; returns what fclose or close returned */
int filebuf::close()
{
    int result;

    if (file) {
        result = fclose(file);
        file = 0;
    }
    else
        result = ::close(fd);
    isopen = 0;
    return result;
}
