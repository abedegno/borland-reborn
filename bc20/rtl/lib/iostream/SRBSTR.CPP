/* opts: -O -Z -Vs */
/* strstreambuf::str. */
#include <strstrea.h>

/* give the array to the caller, who must free it or unfreeze it */
char *_Cdecl strstreambuf::str()
{
    freeze();
    return base();
}
