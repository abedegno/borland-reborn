/* opts: -O -Z -Vs */
/* ios constructor from a buffer. */
#include <iostream.h>

/* a stream state on a buffer */
_Cdecl ios::ios(streambuf *sb)
{
    userwords = 0;
    init(sb);
}
