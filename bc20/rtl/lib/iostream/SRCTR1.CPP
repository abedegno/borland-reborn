/* opts: -O -Z -Vs */
/* strstreambase constructor from the caller's array. */
#include <strstrea.h>

/* a stream base on an array of n bytes; writing starts at start */
_Cdecl strstreambase::strstreambase(char *s, int n, char *start) : buf(s, n, start)
{
    init(&buf);
}
