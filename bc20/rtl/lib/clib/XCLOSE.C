/* opts: -O -Z -k- */
/* XCLOSE.C: _xclose(). */
#include <io.h>
#include "_clib2.h"

void _xclose(void)	/* closes every file handle from 2 up */
{
	int fd;

	for (fd = 2; fd < NFILES; fd++)
		close(fd);
}
