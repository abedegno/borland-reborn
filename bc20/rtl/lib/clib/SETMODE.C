/* opts: -B -O -Z */
/* SETMODE.C: setmode() */
#include <io.h>
#include <fcntl.h>
#include <_io.h>

int setmode(int fd, register int mode)	/* sets a file to text or binary: the old mode, or -1 */
{
	register int newmode;

	if (fd < 0 || fd >= HANDLE_MAX || _openfd[fd] == 0xFFFF)
		return __IOerror(DOS_EBADF);
	if ((newmode = mode & (O_TEXT | O_BINARY)) == mode && newmode != (O_TEXT | O_BINARY)) {
		mode = _openfd[fd];	/* from here on, the old flags */
		_openfd[fd] = mode & ~(O_TEXT | O_BINARY) | newmode;
		return mode & (O_TEXT | O_BINARY);
	}
	return __IOerror(DOS_EINVFNC);
}
