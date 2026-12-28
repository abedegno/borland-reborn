/* opts: -O -Z -k- */
/* XFFLUSH.C: _xfflush(). */
#include "_clib2.h"

void _xfflush(void)	/* flushes the first four streams only: stdin, stdout, stderr and stdaux */
{
	int i;
	FILE *fp;

	for (i = 4, fp = _streams; i; i--, fp++)
		if (fp->flags & _F_RDWR)
			fflush(fp);
}
