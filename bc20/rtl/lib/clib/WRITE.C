/* opts: -O -Z */
/* WRITE.C: write(). */
#include <io.h>
#include <fcntl.h>

#define O_CTRLZ	0x0200		/* a flag of _openfd[]: at a Ctrl-Z, the end of a text file */
#define ALMOST	128		/* write the buffer out when it holds this much */

/* bug: done is unsigned, so done < 0 is never true: after a failed _write() in text mode the
 * result is a wrong count, not -1. */
int write(int fd, void *buf, unsigned len)	/* writes len bytes, in text mode with '\r' before each '\n': how many of buf's bytes were written, or -1 */
{
	unsigned done;
	register char *out;
	register unsigned count;
	unsigned left;
	char c;
	char *in;
	char text[ALMOST + 2];

	if (len + 1 < 2)		/* 0, or 0xFFFF */
		return 0;
	if (_openfd[fd] & O_BINARY)
		return _write(fd, buf, len);
	_openfd[fd] &= ~O_CTRLZ;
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
				return done < 0 ? -1 : len - left + done - count;
			out = text;
		}
	}
	if ((count = out - text) > 0)
		if ((done = _write(fd, text, count)) != count)
			return done < 0 ? -1 : len + done - count;
	return len;
}
