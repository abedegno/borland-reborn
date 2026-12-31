/* opts: -O -Z -Vs */
/* Inserting floating-point numbers. */
#include <iostream.h>
#include <string.h>

/* what fpclass() answers: the classes of IEEE 754 */
enum {
    signaling_nan, quiet_nan, minus_infinity, minus_normal, minus_denormal,
    minus_zero, plus_zero, plus_denormal, plus_normal, plus_infinity
};

/* a number taken apart, and how to print it */
struct number {
    int exponent;           /* the power of 10 */
    long double mantissa;   /* 1 <= mantissa < 10, or 0 */
    int negative;
    int zero;
    int showpoint;          /* print the point and the zeros at the end */
    int precision;          /* digits behind the point */
    int letter;             /* 'e' or 'E' */
};

#define MAXROUND 20         /* the most digits that are rounded */

static char infinity[] = "[+Infinity]";
static char minusinfinity[] = "[-Infinity]";
static char notanumber[] = "[NotANumber]";    /* match: 2.0 does not use it */

/* half a unit in each digit behind the point */
static long double half[MAXROUND + 1] = {
    .5, .05, .005, .0005, .00005, .000005, .0000005, .00000005, .000000005, .0000000005,
    .5e-10, .5e-11, .5e-12, .5e-13, .5e-14, .5e-15, .5e-16, .5e-17, .5e-18, .5e-19, .5e-20
};

/* the class of x. bug: only zero and the two normal classes are told apart, so an infinity or a
   NaN is taken for a normal number. Seen by running, with the 8087 emulator: an infinity ends the program with
   "Floating point error: Overflow". */
int fpclass(long double x)
{
    if (x < 0) return minus_normal;
    if (x == 0) return plus_zero;
    return plus_normal;
}

/* x with the sign of y */
long double fpcopysign(long double x, long double y)
{
    if (x != 0 && (x < 0) != (y < 0)) return -x;
    return x;
}

/* the power of 2 in x */
static int binaryexponent(long double x)
{
    int e = ((int *)&x)[4] & 0x7FFF;

    return e == 0 ? 0 : e - 0x3FFF;
}

/* take x apart */
static void takeapart(long double x, number *n)
{
    n->negative = 0;
    n->zero = 0;
    n->exponent = 0;
    switch (fpclass(x)) {
    case minus_infinity:
        n->negative = 1;
        x = fpcopysign(x, 1.0);
        break;
    case minus_zero:
        n->negative = 1;
        x = 0;
    case plus_zero:
        n->zero = 1;
        break;
    case minus_normal:
    case minus_denormal:
        n->negative = 1;
        x = -x;
    case plus_normal:
    case plus_denormal:
        int e = binaryexponent(x);
        e = e * 2466L / 8192;           /* times log10(2) */
        n->exponent = e;
        if (e) {
            int small = 0;
            if (e < 0) {
                e = -e;
                small = 1;
            }
            long double scale = 1;      /* 10 to the power e */
            long double power = 10.0;
            do {
                while (e && !(e & 1)) {
                    power *= power;
                    e >>= 1;
                }
                scale *= power;
                e--;
            } while (e);
            if (small) x *= scale;
            else x /= scale;
        }
        if (x < 1) {
            x *= 10.0;
            n->exponent--;
        }
    }
    n->mantissa = x;
}

#ifdef BC30
/* two questions that were never given real answers */
static inline int is_nan(number *) { return 0; }
static inline int is_finite(number *) { return 1; }

#define DIGIT char
#else
#define DIGIT int
#endif

/* take the first digit off the mantissa */
static DIGIT nextdigit(number *n)
{
    int digit = n->mantissa;

    n->mantissa = (n->mantissa - digit) * 10.0;
    return digit + '0';
}

/* write n in s without an exponent; the end of the string */
static char *fixedpoint(number *n, char *s)
{
#ifdef BC30
    int i;
    int digits;

    if (is_nan(n)) {
        strcpy(s, notanumber);
        s += strlen(s);
        return s;
    }
    digits = n->exponent + 1;
    if (digits <= 0) *s++ = '0';
#else
    int digits = n->exponent + 1;
    int i;

    if (digits <= 0) *s++ = '0';
    else if (0) {
        /* match: a test that was switched off; the compiler left the last three lines in the
           program as dead code */
        if (n->negative) strcpy(s, minusinfinity);
        else strcpy(s, infinity);
        s += strlen(s);
        return s;
    }
#endif
    else
        while (digits > 0) {
            *s++ = nextdigit(n);
            digits--;
        }
    if (n->precision || n->showpoint) *s++ = '.';
    for (i = n->precision; i > 0; i--)
        if (digits < 0) {
            *s++ = '0';
            digits++;
        }
        else *s++ = nextdigit(n);
    if (n->precision && !n->showpoint) {
        while (s[-1] == '0') s--;
        if (s[-1] == '.') s--;
    }
    *s = 0;
    return s;
}

/* round the mantissa to digits behind its point */
static void round(number *n, int digits)
{
    switch (fpclass(n->mantissa)) {
    case signaling_nan:
    case quiet_nan:
    case minus_infinity:
    case minus_zero:
    case plus_zero:
    case plus_infinity:
        break;
    default:
#ifdef BC30
        if (digits >= 0) {              /* bug: more than MAXROUND reads behind the table */
#else
        if (digits >= 0 && digits <= MAXROUND) {
#endif
            n->mantissa += half[digits];
#ifdef BC30
            if (n->mantissa >= 10.0) {
#else
            /* bug: should be >=; a mantissa that comes to exactly 10 gives the "digit" ':' */
            if (n->mantissa > 10.0) {
#endif
                n->mantissa /= 10.0;
                n->exponent++;
            }
        }
    }
}

/* write n in s with an exponent of two digits or more */
static void scientificnotation(number *n, char *s)
{
    int e;
    int negative;
    char *p;

    round(n, n->precision);
    negative = 0;
    e = n->exponent;
    if (e < 0) {
        negative = 1;
        e = -e;
    }
    n->exponent = 0;
    p = fixedpoint(n, s);
#ifdef BC30
    if (is_finite(n)) {
#endif
    *p++ = n->letter;
    if (negative) *p++ = '-';
    else *p++ = '+';
    if (e >= 1000) {
        *p++ = e / 1000 + '0';
        e %= 1000;
    }
    if (e >= 100) {
        *p++ = e / 100 + '0';
        e %= 100;
    }
    *p++ = e / 10 + '0';
    *p++ = e % 10 + '0';
    *p++ = 0;
#ifdef BC30
    }
#endif
}

/* insert a number. Without the fixed or scientific flag its size decides the notation. */
ostream& _Cdecl ostream::operator<< (long double x)
{
    number n;
    char buffer[60];
    char *prefix;

    takeapart(x, &n);
    n.letter = x_flags & uppercase ? 'E' : 'e';
    n.precision = x_precision;
    if (n.precision <= 0) n.precision = 6;
    n.showpoint = x_flags & showpoint ? 1 : 0;
    if (x_flags & fixed) {
        round(&n, n.exponent + n.precision);
        fixedpoint(&n, buffer);
    }
    else if (x_flags & scientific) scientificnotation(&n, buffer);
    else if (n.exponent < -4 || n.precision < n.exponent) scientificnotation(&n, buffer);
    else {
        round(&n, n.exponent + n.precision);
        fixedpoint(&n, buffer);
    }
    prefix = 0;
    if (n.negative) prefix = "-";
    else if (!n.zero && (x_flags & showpos)) prefix = "+";
    outstr((signed char *)buffer, (signed char *)prefix);
    return *this;
}
