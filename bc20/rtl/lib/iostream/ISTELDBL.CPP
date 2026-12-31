/* opts: -O -Z -Vs */
/* istream::operator>> into a long double. */
#include <iostream.h>
#include <ctype.h>
#include <errno.h>
#include <math.h>

#define DECIMAL_LIMIT   493200L     /* the exponent is kept within this */

/* Reads a number with an optional sign, fraction and exponent. The state gets failbit if there
   is none, and eofbit too if the input ended there. A number out of range becomes 0 or
   HUGE_VAL, with errno ERANGE.
   bug: an exponent above 308 counts as too large, so a long double beyond the range of a
   double can't be read.
   bug: an exponent from -2157 to -307 gives HUGE_VAL instead of a small number: 2466 is added
   to it although it was not below what a double can do, and then it is above 308. */
istream& cdecl istream::operator>> (long double& number)
{
    if (ipfx0()) {
#ifdef BC30
        int c;                      /* match: declared first */
#define INT_C c
#else
#define INT_C int c
#endif
        int negative, negative_exponent;
        long exponent;
        int valid = 0;              /* there is a digit where one must be */
        INT_C = bp->sgetc();

        negative = c == '-';
        if (c == '+' || negative)
            c = bp->snextc();
        else if (c == EOF)
            setstate(ios::badbit);

        number = 0;
        if (isdigit(c)) {
            valid = 1;
            do {
                c -= '0';
                number = number * 10.0 + c;
                c = bp->snextc();
            } while (isdigit(c));
        }
        exponent = 0;
        if (c == '.') {
            c = bp->snextc();
            if (isdigit(c)) {
                valid = 1;
                do {
                    c -= '0';
                    number = number * 10.0 + c;
                    --exponent;
                    c = bp->snextc();
                } while (isdigit(c));
            }
        }

        if (valid && (c == 'e' || c == 'E')) {
            c = bp->snextc();
            valid = isdigit(c) || c == '+' || c == '-';
            long written = 0;
            if (!valid)
                number = 0;
            else {
                negative_exponent = c == '-';
                if (c == '+' || negative_exponent)
                    c = bp->snextc();
                valid = isdigit(c);
                if (!valid)
                    number = 0;
                else
                    do {
                        if (written < DECIMAL_LIMIT / 10) {
                            c -= '0';
                            written = written * 10 + c;
                        }
                        c = bp->snextc();
                    } while (isdigit(c));
            }
            /* without a digit negative_exponent may not be set, but written is 0 then */
            if (negative_exponent) {
                if (written - DECIMAL_LIMIT < exponent)
                    exponent -= written;
                else
                    exponent = -DECIMAL_LIMIT;
            }
            else {
                if (DECIMAL_LIMIT - written > exponent)
                    exponent += written;
                else
                    exponent = DECIMAL_LIMIT;
            }
        }

        if (exponent <= -307) {
            /* match: the constant is written without an L; the compiler converts it a
               little less exactly then, and the library has those bits */
            number /= 1e2466;
            exponent += 2466;
        }
        if (exponent < -307) {
            number = 0;
            errno = ERANGE;
        }
        else if (exponent > 308) {
            number = HUGE_VAL;
            errno = ERANGE;
        }
        else if (valid) {
            /* raise ten to the exponent by squaring, watching for an overflow */
            int overflow = 0;
            double power = 1.0;
            double square = 10.0;

            negative_exponent = exponent < 0;
            if (negative_exponent)
                exponent = -exponent;
            while (exponent > 0) {
                if (exponent & 1)
                    if (HUGE_VAL / power >= square)
                        power *= square;
                    else
                        overflow = 1;
                exponent >>= 1;
                if (exponent > 0)
                    if (HUGE_VAL / square >= square)
                        square *= square;
                    else
                        overflow = 1;
            }
            if (!overflow && power != 1.0)
                if (negative_exponent)
                    number /= power;
                else if (number <= 1.0)
                    number *= power;
                else if (HUGE_VAL / number >= power)
                    number *= power;
                else
                    overflow = 1;
            if (overflow) {
                if (negative_exponent)
                    number = 0;
                else
                    number = HUGE_VAL;
                errno = ERANGE;
            }
        }

        if (valid) {
            if (negative)
                number = -number;
        }
        else
            setstate(c == EOF ? ios::eofbit | ios::failbit : ios::failbit);
    }
    return *this;
}
