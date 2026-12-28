/* opts: -O -Z -Vs */
/* library: OLDSTRM */
/* STREAMBF.CPP: the old stream library's basic buffer, a piece of memory with no file behind it. */
#include <stream.h>

/* frees the buffer if allocate made it */
streambuf::~streambuf()
{
    if (didalloc) {
        delete base;
        didalloc = 0;
    }
}

/* a full buffer has nowhere to go */
int streambuf::overflow(int)
{
    return EOF;
}

/* an empty buffer has nothing to fill it */
int streambuf::underflow()
{
    return EOF;
}

/* gets a buffer of 512 bytes, unless there is one already; returns EOF when there is no memory */
int streambuf::allocate()
{
    int result = 0;

    if (!didalloc) {
        char *p = new char[512];
        if (!p)
            result = EOF;
        else {
            pptr = p;
            gptr = p;
            base = p;
            eptr = p + 512;
            didalloc = 1;
        }
    }
    return result;
}

/* uses the caller's memory, of which the first `offset` bytes hold data to read */
streambuf *streambuf::setbuf(char *buf, int len, unsigned offset)
{
    if (didalloc) {
        delete base;
        didalloc = 0;
    }
    base = buf;
    gptr = buf;
    pptr = buf + (offset < len ? offset : len);
    eptr = buf + len;
    return this;
}

/* puts a character back in front of the next one to read */
void streambuf::sputbackc(char c)
{
    if (c != EOF && gptr > base)
        *--gptr = c;
}

/* reads a character. bug: it is cut to 7 bits, so accented letters are lost. */
int streambuf::snextc()
{
    if (gptr >= pptr)
        return underflow();
    return *gptr++ & 0x7F;
}

/* writes a character */
int streambuf::sputc(int c)
{
    if (pptr >= eptr)
        return overflow(c);
    return *pptr++ = c;
}

/* ends the text with a null, without counting it as written */
void streambuf::terminate()
{
    if (pptr < eptr)
        *pptr = 0;
}
