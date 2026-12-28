/* opts: -O -Z -Vs */
/* library: OLDSTRM */
/* OSTREAM.CPP: the old stream library's output stream: its constructors, flush, and the operators that
   write integers and strings. */
#include <stream.h>
#include <stdlib.h>

/* writes to a buffer the caller has */
ostream::ostream(streambuf *buf)
{
    stream = buf;
    mystream = 0;
    state = buf ? _good : _fail;
}

/* writes to an open DOS handle */
ostream::ostream(int handle)
{
    mystream = 0;
    state = _fail;
    stream = new filebuf(handle);
    if (stream && stream->file) {
        mystream = 1;
        state = _good;
    }
}

/* writes to len bytes of memory at p, or to memory of the stream's own when p is 0.
   bug: the buffer object made for p is never deleted, since mystream stays 0. */
ostream::ostream(int len, char *p)
{
    mystream = 0;
    state = _fail;
    if (p) {
        stream = new streambuf(p, len);
        state = _good;
    }
    else {
        stream = new streambuf;
        if (stream) {
            stream->allocate();
            mystream = 1;
            state = _good;
        }
    }
}

/* sends what is in the buffer to the file */
ostream& ostream::flush()
{
    if (state < _fail) {
        if (stream->file)
            fflush(stream->file);
        else
            stream->overflow();
    }
    return *this;
}

/* writes an int in decimal */
ostream& ostream::operator << (int value)
{
    if (state < _fail) {
        char text[8];
        char *p;
        itoa(value, text, 10);
        for (p = text; *p; )
            put(*p++);
    }
    return *this;
}

/* writes a long in decimal */
ostream& ostream::operator << (long value)
{
    if (state < _fail) {
        char text[12];
        char *p;
        ltoa(value, text, 10);
        for (p = text; *p; )
            put(*p++);
    }
    return *this;
}

/* writes an unsigned long in decimal */
ostream& ostream::operator << (unsigned long value)
{
    if (state < _fail) {
        char text[12];
        char *p;
        ultoa(value, text, 10);
        for (p = text; *p; )
            put(*p++);
    }
    return *this;
}

/* writes a string */
ostream& ostream::operator << (const char *s)
{
    if (state < _fail) {
        while (*s)
            put(*s++);
        stream->terminate();
    }
    return *this;
}
