/* opts: -O -Z */
/* PRINTF.C: printf() */
#include <_io.h>
#include <_rtldll.h>

int _FARFUNC printf(const char *fmt, ...)	/* formatted output to stdout */
{
	return __vprinter((putnfunc)__fputn, stdout, fmt, _va_ptr);
}
