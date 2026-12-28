/* opts: -O -Z -k- */
/* XCLOSE.C: _xclose() */
#include <io.h>
#include <_io.h>

void _xclose(void)	/* closes every file handle from 2 up */
{
	int fd;

	for (fd = 2; fd < HANDLE_MAX; fd++)
		close(fd);
}
