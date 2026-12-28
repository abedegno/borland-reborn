/* opts: -O -Z */
/* VFPRINTF.C: vfprintf(). */
#include "_clib2.h"

int vfprintf(FILE *fp, const char *fmt, va_list args)	/* fprintf() with its arguments in a list */
{
	return __vprinter((putnfunc)__fputn, fp, fmt, (void _ss *)args);
}
