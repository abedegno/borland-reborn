/* opts: -O -Z -k- */
/* XCLOSE.C: _xclose() */
#include <io.h>
#include <_io.h>

#ifdef BC30
#define LAST	_nfile
#else
#define LAST	HANDLE_MAX
#endif

void _xclose(void)	/* closes every file handle from 2 up */
{
#ifdef BC30
	unsigned fd;
#else
	int fd;
#endif

	for (fd = 2; fd < LAST; fd++)
		close(fd);
}
