/* opts: -O -Z -Vs */
/* strstreambuf::seekoff. */
#include <strstrea.h>

/* move the get position, the put position or both (mode); the new position, or -1 */
streampos _Cdecl strstreambuf::seekoff(streamoff off, seek_dir dir, int mode)
{
    long pos = EOF;

    if (dir == ios::end) {
        if ((ssbflags & unlimited) || off > 0) pos = EOF;
        else pos = blen() + off;
    }
    else if (dir == ios::beg) pos = off;

    if (mode & ios::in) {
        if (dir == ios::cur) {
            if (gptr()) pos = (gptr() - base()) + off;
            else if (pptr()) pos = (pptr() - base()) + off;
            else pos = off;
        }
        if (pos < 0 || pos > blen()) pos = EOF;
        else {
            char *p = base() + (int)pos;
            char *back = eback() && eback() < p ? eback() : p;
            char *end = egptr() && egptr() > p ? egptr() : p;
            setg(back, p, end);
        }
    }
    if (mode & ios::out) {
        if (dir == ios::cur) {
            if (pptr()) pos = (pptr() - base()) + off;
            else if (gptr()) pos = (gptr() - base()) + off;
            else pos = off;
        }
        if (pos < 0 || pos > blen()) pos = EOF;
        else {
            /* bug: setp() moves the start of the put area too, so out_waiting(), and with it
               ostrstream::pcount(), counts from the new position */
            char *p = base() + (int)pos;
            char *end = epptr() && epptr() > p ? epptr() : ebuf();
            setp(p, end);
        }
    }
    return pos;
}
