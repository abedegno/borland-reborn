/* opts: -mm */
/* SPRINTF.C: sprintf() and vsprintf() */
#include <string.h>
#include <_io.h>

/* adds n bytes to the string that ends at *dest */
static unsigned pascal strputn(const void *s, unsigned n, char **dest)
{
	memcpy(*dest, s, n);
	*(*dest += n) = 0;
	return 0;
}

int sprintf(char *buf, const char *fmt, ...)
{
	*buf = 0;
	return __vprinter((putnfunc)strputn, &buf, fmt, (void *)(&fmt + 1));
}

int vsprintf(char *buf, const char *fmt, va_list args)
{
	*buf = 0;
	return __vprinter((putnfunc)strputn, &buf, fmt, args);
}
