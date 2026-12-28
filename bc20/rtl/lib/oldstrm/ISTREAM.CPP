/* opts: -O -Z -Vs */
/* library: OLDSTRM */
/* ISTREAM.CPP: the old stream library's input stream: its constructors, and the functions that read
   characters, strings and integers. */
#include <stream.h>
#include <stdlib.h>
#include <ctype.h>

/* the state after a read returned EOF: failed if the stream's file has an error, else at the end */
#define ATEND() \
    { \
        state = _eof; \
        if (stream->file && (stream->file->flags & _F_ERR)) \
            state = _fail; \
    }

/* reads from a buffer the caller has */
istream::istream(streambuf *buf, int skip, ostream *tie)
{
    stream = buf;
    tied_to = tie;
    skipping = skip;
    mystream = 0;
    state = buf ? _good : _fail;
}

/* reads the len bytes of memory at p */
istream::istream(int len, char *p, int skip)
{
    stream = new streambuf;
    if (stream) {
        stream->setbuf(p, len, len);
        state = _good;
        mystream = 1;
        skipping = skip;
        tied_to = 0;
    }
    else {
        state = _fail;
        mystream = 0;
    }
}

/* reads from an open DOS handle */
istream::istream(int handle, int skip, ostream *tie)
{
    mystream = 0;
    state = _fail;
    stream = new filebuf(handle);
    if (stream && stream->file) {
        mystream = 1;
        skipping = skip;
        state = _good;
        tied_to = tie;
    }
}

/* reads a character, after white space if the stream skips it */
istream& istream::operator >> (unsigned char& ch)
{
    if (state == _good) {
        int c;

        do
            c = stream->snextc();
        while (skipping && isspace(c));
        if (c == EOF)
            ATEND()
        else
            ch = c;
    }
    return *this;
}

/* passes over white space before a number or a string. Sets ch to the character after it, and ok to 1
   if a value may start there. A stream that does not skip fails when it finds white space. */
void istream::checkskip(int& ok, int& ch)
{
    int c;

    ok = 0;
    c = 0;
    if (state == _good) {
        do
            c = stream->snextc();
        while (skipping && isspace(c));
        if (c == EOF)
            ATEND()
    }
    if (state == _good) {
        if (skipping || !isspace(c))
            ok = 1;
        else {
            stream->sputbackc(c);
            state = _fail;
        }
    }
    ch = c;
}

/* reads a decimal number for the operators that read integers */
long istream::get_long(int isunsigned)
{
    long value = 0;
    int ok, c;

    checkskip(ok, c);
    if (ok) {
        stream->sputbackc(c);
        if (stream->file) {
            if (fscanf(stream->file, isunsigned ? "%lu" : "%ld", &value) != 1)
                state = _fail;
        }
        else {
            char *start = stream->gptr;
            if (isunsigned)
                value = strtoul(stream->gptr, &stream->gptr, 10);
            else
                value = strtol(stream->gptr, &stream->gptr, 10);
            if (stream->gptr == start)
                state = _fail;
        }
    }
    return value;
}

/* reads a word, up to the next white space */
istream& istream::operator >> (char *s)
{
    int ok, c;

    checkskip(ok, c);
    if (ok) {
        do {
            *s++ = c;
            c = stream->snextc();
        } while (c != EOF && !isspace(c));
        if (c == EOF)
            ATEND()
        else
            stream->sputbackc(c);
        *s = 0;
    }
    return *this;
}

/* passes over white space */
istream& istream::operator >> (whitespace&)
{
    if (state == _good) {
        int c;

        do
            c = stream->snextc();
        while (isspace(c));
        if (c == EOF)
            ATEND()
        else
            stream->sputbackc(c);
    }
    return *this;
}

/* reads a character, white space too */
istream& istream::get(char& ch)
{
    if (state == _good) {
        int c = stream->snextc();

        if (c == EOF)
            ATEND()
        else
            ch = c;
    }
    return *this;
}

/* reads up to max characters, or up to the character `end`, which is left in the stream.
   bug: the null that ends the string is written after them, one byte past a buffer of max bytes. */
istream& istream::get(char *s, int max, int end)
{
    if (state == _good) {
        int c;

        if (max > 0) {
            c = stream->snextc();
            while (max > 0 && c != EOF && c != end) {
                *s = c;
                max--;
                s++;
                c = stream->snextc();
            }
            if (c == EOF)
                ATEND()
            else
                stream->sputbackc(c);
        }
        *s = 0;
    }
    return *this;
}
