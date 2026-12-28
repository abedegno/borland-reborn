/* opts: -O -Z */
/* SPRINTF.C: sprintf() and vsprintf(). */
#include <string.h>
#include "_clib2.h"

static unsigned pascal near strputn(const void *s, unsigned n, char **dest)	/* adds n bytes to the string that ends at *dest: n */
{
	memcpy(*dest, s, n);
	*(*dest += n) = 0;
	return n;
}

int sprintf(char *buf, const char *fmt, ...)	/* formatted output to buf */
{
	*buf = 0;
	return __vprinter((putnfunc)strputn, &buf, fmt, _va_ptr);
}

int vsprintf(char *buf, const char *fmt, va_list args)	/* sprintf() with its arguments in a list */
{
	*buf = 0;
	return __vprinter((putnfunc)strputn, &buf, fmt, (void _ss *)args);
}
