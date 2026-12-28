/* opts: -O -Z -ml */
/* FSTRTOK.C: _fstrtok() returns the next token of s1, or of the string of the last call if s1 is 0.
   Tokens are separated by characters of s2; the one after the token is overwritten with 0. */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

static char far *next;

char far * far _fstrtok(char far *s1, const char far *s2)
{
    const char far *p;
    char far *token;
    if (s1) next = s1;
    for (; *next; next++) {             /* skip separators */
        for (p = s2; *p; p++)
            if (*p == *next) break;
        if (*p == 0) break;
    }
    if (*next == 0) return 0;
    token = next;
    for (; *next; next++)
        for (p = s2; *p; p++)
            if (*p == *next) {
                *next++ = 0;
                return token;
            }
    return token;
}
