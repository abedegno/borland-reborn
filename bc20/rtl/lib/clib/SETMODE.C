/* opts: -B -O -Z */
/* opts30: -O1 */
/* SETMODE.C: setmode() */
#include <io.h>
#include <fcntl.h>
#include <_io.h>
#include <_rtldll.h>

#ifdef BC30
#define FIRST	register
#else
#define FIRST
#endif

int setmode(FIRST int fd, register int mode)	/* sets a file to text or binary: the old mode, or -1 */
{
	register int newmode;
	_QRTLDataAccess

#ifdef BC30
	if ((unsigned)fd >= _QRTLInstanceData(_nfile))
#else
	if (fd < 0 || fd >= HANDLE_MAX || _QRTLInstanceData(_openfd)[fd] == 0xFFFF)
#endif
		return __IOerror(DOS_EBADF);
	if ((newmode = mode & (O_TEXT | O_BINARY)) == mode && newmode != (O_TEXT | O_BINARY)) {
		mode = _QRTLInstanceData(_openfd)[fd];	/* from here on, the old flags */
		_QRTLInstanceData(_openfd)[fd] = mode & ~(O_TEXT | O_BINARY) | newmode;
		return mode & (O_TEXT | O_BINARY);
	}
	return __IOerror(DOS_EINVFNC);
}
