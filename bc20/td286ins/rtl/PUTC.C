/* opts: -B -Tm2 -O */
/* PUTC.C: fputc(), fputchar(), _fputc() and __fputn(), writing to a stream */
#include <string.h>
#include <stdio.h>
#include <io.h>
#include <_io.h>

static unsigned char out;	/* the character being written */
static char cr = '\r';

int _fputc(char c, FILE *fp)	/* putc() on a full or unbuffered stream: undoes putc()'s count and calls fputc() */
{
	--fp->level;
	return fputc(c, fp);
}

int fputc(int c, FILE *fp)	/* writes a character: the character, or EOF on an error */
{
	out = c;
	if (fp->level < -1) {
		++fp->level;
		*fp->curp++ = out;
		if (fp->flags & _F_LBUF && (out == '\n' || out == '\r'))
			if (fflush(fp))
				return EOF;
		return out;
	}
	if (fp->flags & (_F_ERR | _F_IN) || !(fp->flags & _F_WRIT)) {
		fp->flags |= _F_ERR;
		return EOF;
	}
	fp->flags |= _F_OUT;
	if (fp->bsize) {
		if (fp->level && fflush(fp))
			return EOF;
		fp->level = -fp->bsize;
		*fp->curp++ = out;
		if (fp->flags & _F_LBUF && (out == '\n' || out == '\r'))
			if (fflush(fp))
				return EOF;
		return out;
	}
	if (out == '\n' && !(fp->flags & _F_BIN) && _write(fp->fd, &cr, 1) != 1
	 || _write(fp->fd, &out, 1) != 1)
		if (!(fp->flags & _F_TERM))
		{
			fp->flags |= _F_ERR;
			return EOF;
		}
	return out;
}

int fputchar(register int c)	/* writes a character to stdout */
{
	return fputc(c, stdout);
}

/* bug: _write() and write() return -1 for an error, which here is compared as 65535 and is
 * not less than n: the error goes unnoticed. */
unsigned pascal near __fputn(const void *s, unsigned n, FILE *fp)	/* writes n bytes: n, or 0 on an error */
{
	unsigned count;

	count = n;
	if (fp->flags & _F_LBUF) {
		while (n--)
			if (fputc(*((char *)s)++, fp) == EOF)
				return 0;
	} else if (fp->flags & _F_BIN) {
		if (fp->bsize) {
			if (fp->bsize < n) {	/* more than a buffer: straight to the file */
				if (fp->level && fflush(fp))
					return 0;
				if (_write(fp->fd, (void *)s, n) < n)
					return 0;
				return count;
			} else {
				if (fp->level + (int)n >= 0)	/* no room left for it */
					if (fp->level == 0)
						fp->level = -1 - fp->bsize;
					else if (fflush(fp))
						return 0;
				memcpy(fp->curp, s, n);
				fp->level = fp->level + n;	/* match: not +=, which BCC turns into one add */
				fp->curp += n;
			}
		} else {
			if (_write(fp->fd, (void *)s, n) < n)
				return 0;
			return count;
		}
	} else if (fp->bsize) {
		while (n--)
			if (putc(*((char *)s)++, fp) == EOF)
				return 0;
	} else if (write(fp->fd, (void *)s, n) < n)
		return 0;
	return count;
}
