/* opts: -O -Z */
/* VPRINTF.C: vprintf(). */
#include "_clib2.h"

int vprintf(const char *fmt, va_list args)	/* printf() with its arguments in a list */
{
	return __vprinter((putnfunc)__fputn, stdout, fmt, (void _ss *)args);
}
