/* opts: -O -Z */
/* VSCANF.C: vscanf(). */
#include "_clib2.h"

int vscanf(const char *fmt, va_list args)	/* scanf() with its arguments in a list */
{
	return _scanner((getfunc)_Nfgetc, (ungetfunc)_Nungetc, stdin, fmt, args);
}
