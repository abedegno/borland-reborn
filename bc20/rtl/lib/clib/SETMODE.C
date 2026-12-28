/* opts: -B -O -Z */
/* SETMODE.C: setmode(). */
#include <io.h>
#include <fcntl.h>
#include "_clib2.h"

#define EBADF_DOS	6		/* DOS's errors: bad handle */
#define EINVFNC_DOS	1		/* and bad function */

int setmode(int fd, register int mode)	/* sets a file to text or binary: the old mode, or -1 */
{
	register int newmode;

	if (fd < 0 || fd >= NFILES || _openfd[fd] == 0xFFFF)
		return __IOerror(EBADF_DOS);
	if ((newmode = mode & (O_TEXT | O_BINARY)) == mode && newmode != (O_TEXT | O_BINARY)) {
		mode = _openfd[fd];	/* from here on, the old flags */
		_openfd[fd] = mode & ~(O_TEXT | O_BINARY) | newmode;
		return mode & (O_TEXT | O_BINARY);
	}
	return __IOerror(EINVFNC_DOS);
}
