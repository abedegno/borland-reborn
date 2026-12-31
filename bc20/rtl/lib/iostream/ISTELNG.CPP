/* opts: -O -Z -Vs */
/* istream::operator>> into a long. */
#include <iostream.h>
#include <ctype.h>

/* The three below read a number that starts with the character c, which is still in the
   stream, up to the first character that isn't a digit. None notices an overflow. Without a
   digit the state gets failbit; at the end of the file eofbit with failbit (decimal) or
   badbit (the others, and in Turbo C++ 1.01 decimal too). */

#ifdef TC101
#define NO_DECIMAL  ios::badbit
#else
#define NO_DECIMAL  ios::failbit
#endif

#ifdef BC30
typedef unsigned long NUMBER;
#else
typedef long NUMBER;
#endif

/* Reads a decimal number. */
static long read_decimal(istream& stream, int c)
{
    NUMBER value = 0;

    if (!isdigit(c)) {
        if (c == EOF)
            stream.clear(stream.rdstate() | ios::eofbit | NO_DECIMAL);
        else
            stream.clear(stream.rdstate() | ios::failbit);
    }
    else
        do {
            value = value * 10 + c - '0';
            c = stream.rdbuf()->snextc();
        } while (isdigit(c));
    return value;
}

/* Reads an octal number. */
static long read_octal(istream& stream, int c)
{
    NUMBER value = 0;

    if (c < '0' || c > '7') {
        if (c == EOF)
            stream.clear(stream.rdstate() | ios::eofbit | ios::badbit);
        else
            stream.clear(stream.rdstate() | ios::failbit);
    }
    else
        do {
            value = (value << 3) + c - '0';
            c = stream.rdbuf()->snextc();
        } while (c >= '0' && c <= '7');
    return value;
}

/* Reads a hexadecimal number. */
static long read_hex(istream& stream, int c)
{
    NUMBER value = 0;

    if (!isxdigit(c)) {
        if (c == EOF)
            stream.clear(stream.rdstate() | ios::eofbit | ios::badbit);
        else
            stream.clear(stream.rdstate() | ios::failbit);
    }
    else
        do {
            if (isupper(c))
                c -= 'A' - 10;
            else if (islower(c))
                c -= 'a' - 10;
            else
                c -= '0';
            value = (value << 4) + c;
            c = stream.rdbuf()->snextc();
        } while (isxdigit(c));
    return value;
}

/* Reads a number with an optional sign in the base the stream's flags give; if they give
   none, a number that starts with 0 is octal, and one with 0x hexadecimal.
   bug (seen by running): without a digit the state gets failbit, but the caller's number is set to 0 all the same. */
istream& cdecl istream::operator>> (long& number)
{
    if (ipfx0()) {
        long value = 0;
        int c = bp->sgetc();
        int negative = c == '-';

        if (c == '+' || negative)
            c = bp->snextc();
        if (flags() & ios::hex)
            value = read_hex(*this, c);
        else if (flags() & ios::oct)
            value = read_octal(*this, c);
        else if ((flags() & ios::dec) || c != '0')
            value = read_decimal(*this, c);
        else {
            c = bp->snextc();
            if (c == 'x' || c == 'X') {
                c = bp->snextc();
                value = read_hex(*this, c);
            }
            else if (c >= '0' && c <= '7')
                value = read_octal(*this, c);
            else
                value = 0;
        }
        number = negative ? -value : value;
    }
    return *this;
}
