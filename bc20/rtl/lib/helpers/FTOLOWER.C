/* opts: -O -Z -ml */
/* match: -ml, as the library has the large model's object in every model. */
/* _ftolower: tolower for the far string functions, far in every model. */
#include <stdio.h>
#include <ctype.h>
#include <_HELP.H>

int far _ftolower(int ch)
{
    if (ch == EOF) return EOF;
    if (isupper((unsigned char)ch)) return (unsigned char)ch + 'a' - 'A';
    return (unsigned char)ch;
}
