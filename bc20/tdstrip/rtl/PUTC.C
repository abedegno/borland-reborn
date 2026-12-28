/* opts: -O -y */
/* PUTC.C: fputc(), fputchar(), _fputc() and __fputn(), writing to a stream */
#include <string.h>
/* match: stdio.h declares _fputc() with a char; the original pushes the whole word at s in __fputn(), so
 * here it takes an int */
#define _fputc _fputcChar
#include <stdio.h>
#undef _fputc
int _fputc(int c, FILE *fp);
#include <io.h>
#include <_io.h>

static unsigned char ch;	/* the character being written */
static char cr = '\r';

int _fputc(int c, FILE *fp)	/* putc() on a full or unbuffered stream: undoes putc()'s count and calls fputc() */
{
	--fp->level;
	return fputc((char)c, fp);
}

int fputc(int c, FILE *fp)	/* writes a character: the character, or EOF on an error */
{
	ch = c;
	if (fp->level < -1) {
		++fp->level;
		*fp->curp++ = ch;
		if (fp->flags & _F_LBUF && (ch == '\n' || ch == '\r'))
			if (fflush(fp))
				return EOF;
		return ch;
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
		*fp->curp++ = ch;
		if (fp->flags & _F_LBUF && (ch == '\n' || ch == '\r'))
			if (fflush(fp))
				return EOF;
		return ch;
	}
	if (ch == '\n' && !(fp->flags & _F_BIN) && _write(fp->fd, &cr, 1) != 1
	 || _write(fp->fd, &ch, 1) != 1)
		if (!(fp->flags & _F_TERM))
		{
			fp->flags |= _F_ERR;
			return EOF;
		}
	return ch;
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
			/* match: the word there; only its low byte is written */
			if (putc(*(int *)((char *)s)++, fp) == EOF)
				return 0;
	} else if (write(fp->fd, (void *)s, n) < n)
		return 0;
	return count;
}
