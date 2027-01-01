/* opts: -O -Z -rd -zR* -zTDATA */
/* opts30: -O -Z -zR* -zTDATA */
/* library: MATH */
/* Numbers to strings of digits. */
#include <stdlib.h>
#include <_math.h>

#include <_rtldll.h>

#ifdef _RTLDLL
#define digits  _RTLInstanceData(_cvtBuf)
#else
static char digits[42];                 /* the result; the next call overwrites it */
#endif

/* ecvt: ndig digits of value; *dec is the position of the decimal point, *sign not 0 for a minus */
char *ecvt(double value, int ndig, int *dec, int *sign)
{
    *dec = __xcvt(&value, ndig > 1 ? ndig : 1, sign, digits, F_8BYTE);
    return digits;
}

/* fcvt: the same with ndig digits after the decimal point */
char *fcvt(double value, int ndig, int *dec, int *sign)
{
    *dec = __xcvt(&value, ndig > 0 ? -ndig : 0, sign, digits, F_8BYTE);
    return digits;
}
