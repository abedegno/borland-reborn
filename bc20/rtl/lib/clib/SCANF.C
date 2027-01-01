/* opts: -O -Z */
/* SCANF.C: scanf() */
#include <_io.h>
#include <_rtldll.h>

int _FARFUNC scanf(const char *fmt, ...)	/* formatted input from stdin */
{
	return _scanner((getfunc)_Nfgetc, (ungetfunc)_Nungetc, stdin, fmt, _va_ptr);
}
