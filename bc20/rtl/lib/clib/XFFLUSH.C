/* opts: -O -Z -k- */
/* XFFLUSH.C: _xfflush() */
#include <_io.h>
#include <_rtldll.h>

void _FARFUNC _xfflush(void)	/* flushes the first four streams only: stdin, stdout, stderr and stdaux */
{
	int i;
	FILE *fp;

	for (i = 4, fp = _RTLInstanceData(_streams); i; i--, fp++)
		if (fp->flags & _F_RDWR)
			fflush(fp);
}
