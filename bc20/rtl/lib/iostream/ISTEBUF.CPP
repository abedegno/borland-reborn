/* opts: -O -Z -Vs */
/* istream::operator>> into a streambuf. */
#include <iostream.h>

/* Copies the rest of the stream to the buffer. The state gets eofbit at the end of the input,
   failbit if nothing was copied or the buffer took no more, badbit if there was no input. */
istream& cdecl istream::operator>> (streambuf *to)
{
    if (ipfx0()) {
        int trouble = 1;            /* 1: nothing copied yet, 2: the buffer took no more */
        int c;

        while ((c = bp->sgetc()) != EOF) {
            if (to->sputc(c) == EOF) {
                trouble = 2;
                break;
            }
            trouble = 0;
            bp->stossc();
        }

        int bits = trouble == 0 ? 0 : ios::failbit;
        if (c == EOF) {
            bits |= ios::eofbit;
            if (trouble == 1)
                bits |= ios::badbit;
        }
        if (bits)
            setstate(bits);
    }
    return *this;
}
