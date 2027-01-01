/* opts: -O -Z -k- */
/* XFCLOSE.C: _xfclose() */
#include <_io.h>
#include <io.h>
#include <_rtldll.h>

#ifdef BC30
#define FILES	_QRTLInstanceData(_nfile)
#else
#define FILES	FOPEN_MAX
#endif

void _FARFUNC _xfclose(void)	/* closes every open stream */
{
#ifdef BC30
	unsigned i;
#else
	int i;
#endif
	FILE *fp;
	_QRTLDataAccess

	for (i = 0, fp = _QRTLInstanceData(_streams); i < FILES; fp++, i++)
		if (fp->flags & _F_RDWR)
			fclose(fp);
}
