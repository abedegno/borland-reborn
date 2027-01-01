/* opts: -O -Z */
/* VPRINTF.C: vprintf() */
#include <_io.h>
#include <_rtldll.h>

int _FARFUNC vprintf(const char *fmt, va_list args)	/* printf() with its arguments in a list */
{
	return __vprinter((putnfunc)__fputn, stdout, fmt, (void _ss *)args);
}
