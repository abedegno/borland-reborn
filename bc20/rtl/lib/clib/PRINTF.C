/* opts: -O -Z */
/* PRINTF.C: printf(). */
#include "_clib2.h"

int printf(const char *fmt, ...)	/* formatted output to stdout */
{
	return __vprinter((putnfunc)__fputn, stdout, fmt, _va_ptr);
}
