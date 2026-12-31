/* opts: -O -Z -k- */
/* XFCLOSE.C: _xfclose() */
#include <_io.h>
#include <io.h>

#ifdef BC30
#define FILES	_nfile
#else
#define FILES	FOPEN_MAX
#endif

void _xfclose(void)	/* closes every open stream */
{
#ifdef BC30
	unsigned i;
#else
	int i;
#endif
	FILE *fp;

	for (i = 0, fp = _streams; i < FILES; fp++, i++)
		if (fp->flags & _F_RDWR)
			fclose(fp);
}
