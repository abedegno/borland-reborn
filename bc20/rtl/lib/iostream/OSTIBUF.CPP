/* opts: -O -Z -Vs */
/* Inserting the contents of a streambuf. */
#include <iostream.h>

/* copy characters from sb until it has no more, or until this stream takes no more */
ostream& _Cdecl ostream::operator<< (streambuf *sb)
{
    int c;

    if (opfx())
        while ((c = sb->sbumpc()) != EOF)
            if (bp->sputc(c) == EOF) {
                setstate(badbit);
                break;
            }
    osfx();
    return *this;
}
