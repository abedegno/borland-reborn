/* opts: -O -Z -rd -zR* -zTDATA */
/* opts30: -O -Z -zR* -zTDATA */
/* library: MATH */
/* A number to text. */
#include <stdlib.h>
#include <_math.h>

/* gcvt: value with ndec significant digits, as printf's %g writes it */
char *gcvt(double value, int ndec, char *buf)
{
    __realcvt(&value, ndec, buf, 'g', 0, F_8BYTE);
    return buf;
}
