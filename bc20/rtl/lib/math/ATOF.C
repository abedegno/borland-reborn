/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* Text to double. */
#include <stdlib.h>
#include <stddef.h>

/* atof: the number at the start of s */
double atof(const char *s)
{
    return strtod(s, NULL);
}
