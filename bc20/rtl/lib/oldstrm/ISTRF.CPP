/* opts: -O -Z -Vs */
/* library: OLDSTRM */
/* ISTRF.CPP: reads floating-point numbers from an old input stream. A stream with a file reads them
   with fscanf, one in memory with strtod, which moves the buffer's read pointer. */
#include <stream.h>
#include <stdlib.h>
#include <ctype.h>

/* reads a float */
istream& istream::operator >> (float& value)
{
    int ok, c;

    checkskip(ok, c);
    if (ok) {
        stream->sputbackc(c);
        if (stream->file) {
            if (fscanf(stream->file, "%f", &value) != 1)
                state = _fail;
        }
        else {
            char *start = stream->gptr;
            double d = strtod(stream->gptr, &stream->gptr);
            if (stream->gptr == start)
                state = _fail;
            else {
                value = d;
                if (stream->gptr > stream->eptr)
                    stream->gptr = stream->eptr;
            }
        }
    }
    return *this;
}

/* reads a double */
istream& istream::operator >> (double& value)
{
    int ok, c;

    checkskip(ok, c);
    if (ok) {
        stream->sputbackc(c);
        if (stream->file) {
            if (fscanf(stream->file, "%lf", &value) != 1)
                state = _fail;
        }
        else {
            char *start = stream->gptr;
            double d = strtod(stream->gptr, &stream->gptr);
            if (stream->gptr == start)
                state = _fail;
            else {
                value = d;
                if (stream->gptr > stream->eptr)
                    stream->gptr = stream->eptr;
            }
        }
    }
    return *this;
}

/* reads a long double. From memory it is read with sscanf, and then the text is passed over by hand
   to find where the number ends. */
istream& istream::operator >> (long double& value)
{
    int ok, c;

    checkskip(ok, c);
    if (ok) {
        stream->sputbackc(c);
        if (stream->file) {
            if (fscanf(stream->file, "%Lf", &value) != 1)
                state = _fail;
        }
        else {
            char *p = stream->gptr;
            if (sscanf(p, "%Lf", &value) != 1)
                state = _fail;
            else {
                if (*p == '+' || *p == '-')
                    p++;
                while (isdigit(*p))
                    p++;
                if (*p == '.') {
                    p++;
                    while (isdigit(*p))
                        p++;
                }
                if (*p == 'e' || *p == 'E') {
                    p++;
                    if (*p == '+' || *p == '-')
                        p++;
                    while (isdigit(*p))
                        p++;
                }
                stream->gptr = stream->eptr < p ? stream->eptr : p;
            }
        }
    }
    return *this;
}
