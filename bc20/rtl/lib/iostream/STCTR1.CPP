/* opts: -O -Z -Vs */
/* ios constructor without a buffer. */
#include <iostream.h>

/* for derived classes: they call init() themselves */
_Cdecl ios::ios()
{
    userwords = 0;
}
