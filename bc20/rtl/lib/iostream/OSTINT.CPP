/* opts: -O -Z -Vs */
/* Inserting integers: long and unsigned long, which iostream.h uses for the shorter ones too. */
#include <iostream.h>

#define BUFFER 16       /* the longest, 32 bits in octal, takes 11 digits and the zero byte */

static char lowerdigits[16] = {
    '0','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f'
};
static char upperdigits[16] = {
    '0','1','2','3','4','5','6','7','8','9','A','B','C','D','E','F'
};

/* write n in decimal so that it ends at end, which gets the zero byte; the first digit */
static char *_Cdecl decimal(char *end, unsigned long n)
{
    *end = 0;
    do {
        *--end = (int)(n % 10) + '0';
        n /= 10;
    } while (n);
    return end;
}

/* the same in octal */
static char *_Cdecl octal(char *end, unsigned long n)
{
    *end = 0;
    do {
        *--end = (n & 7) + '0';
        n /= 8;
    } while (n);
    return end;
}

/* the same in hexadecimal */
static char *_Cdecl hexadecimal(char *end, unsigned long n, int upper)
{
    char *digits = upper ? upperdigits : lowerdigits;

    *end = 0;
    do {
        *--end = digits[(int)n & 15];
        n /= 16;
    } while (n);
    return end;
}

/* insert a signed number; only in decimal does it get a sign */
ostream& _Cdecl ostream::operator<< (long n)
{
    char *prefix = 0;
    char *s;
    int base = x_flags & hex ? 16 : x_flags & oct ? 8 : 10;
    int negative = base == 10 && n < 0;
    unsigned long u = negative ? -n : n;
    int upper;
    char buffer[BUFFER];

    if (base == 10) {
        s = decimal(&buffer[BUFFER - 1], u);
        if (u)
            if (negative) prefix = "-";
            else if (x_flags & showpos) prefix = "+";
    }
    else if (base == 16) {
        upper = x_flags & uppercase ? 1 : 0;
        s = hexadecimal(&buffer[BUFFER - 1], u, upper);
        if (x_flags & showbase) prefix = upper ? "0X" : "0x";
    }
    else {
        s = octal(&buffer[BUFFER - 1], u);
        if (x_flags & showbase) prefix = "0";
    }
    outstr((signed char *)s, (signed char *)prefix);
    return *this;
}

/* insert an unsigned number */
ostream& _Cdecl ostream::operator<< (unsigned long n)
{
    char *prefix = 0;
    char *s;
    int upper;
    char buffer[BUFFER];

    if (x_flags & hex) {
        upper = x_flags & uppercase ? 1 : 0;
        s = hexadecimal(&buffer[BUFFER - 1], n, upper);
        if (x_flags & showbase) prefix = upper ? "0X" : "0x";
    }
    else if (x_flags & oct) {
        s = octal(&buffer[BUFFER - 1], n);
        if (x_flags & showbase) prefix = "0";
    }
    else {
        s = decimal(&buffer[BUFFER - 1], n);
        if (n && (x_flags & showpos)) prefix = "+";
    }
    outstr((signed char *)s, (signed char *)prefix);
    return *this;
}
