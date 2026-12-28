/* opts: -O -Z -k- */
/* XFCLOSE.C: _xfclose(). */
#include "_clib2.h"

void _xfclose(void)	/* closes every open stream */
{
	int i;
	FILE *fp;

	for (i = 0, fp = _streams; i < NFILES; fp++, i++)
		if (fp->flags & _F_RDWR)
			fclose(fp);
}
