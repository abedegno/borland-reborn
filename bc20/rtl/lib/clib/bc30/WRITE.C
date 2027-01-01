/* opts: -O1 */
/* WRITE.C: write() */
#include <io.h>
#include <fcntl.h>
#include <_io.h>
#include <_rtldll.h>

#ifndef EARLY30
#define write	__write			/* the library's own name for it */
#endif

#define ALMOST	128		/* write the buffer out when it holds this much */

int _FARFUNC write(int fd, const void *buf, unsigned len)	/* writes len bytes, in text mode with '\r' before each '\n': how many of buf's bytes were written, or -1 */
{
	unsigned done;
	register char *out;
	register unsigned count;
	unsigned left;
	char c;
	const char *in;
	_QRTLDataAccess
	char text[ALMOST + 2];

	if (fd >= _QRTLInstanceData(_nfile))
		return __IOerror(DOS_EBADF);
	if (len + 1 < 2)		/* 0, or 0xFFFF */
		return 0;
	if (_QRTLInstanceData(_openfd)[fd] & O_APPEND)
		lseek(fd, 0L, SEEK_END);
	if (!(_QRTLInstanceData(_openfd)[fd] & O_TEXT))
		return _write(fd, buf, len);
	_QRTLInstanceData(_openfd)[fd] &= ~_O_EOF;
	in = buf;
	left = len;
	out = text;
	while (left) {
		left--;
		if ((c = *in++) == '\n')
			*out++ = '\r';
		*out++ = c;
		if (out - text >= ALMOST) {
			count = out - text;
			if ((done = _write(fd, text, count)) != count)
				return done == -1 ? -1 : len - left + done - count;
			out = text;
		}
	}
	if ((count = out - text) > 0)
		if ((done = _write(fd, text, count)) != count)
			return done == -1 ? -1 : len + done - count;
	return len;
}
