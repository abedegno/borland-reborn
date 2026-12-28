/* opts: -O -Z */
/* VFSCANF.C: vfscanf(). */
#include "_clib2.h"

int vfscanf(FILE *fp, const char *fmt, va_list args)	/* fscanf() with its arguments in a list */
{
	return _scanner((getfunc)_Nfgetc, (ungetfunc)_Nungetc, fp, fmt, args);
}
