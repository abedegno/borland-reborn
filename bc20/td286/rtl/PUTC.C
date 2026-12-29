/* opts: -mm */
/* PUTC.C: fputc(), fputchar(), _fputc() and __fputn(), writing to a stream */
/* match: stdio.h declares _fputc() with a char; here __fputn() pushes the whole word at s */
#define _fputc _fputcChar
#include <stdio.h>
#undef _fputc
int _fputc(int c, FILE *fp);
#include <io.h>
#include <_io.h>

#ifndef TD286L
extern int stdoutHasBuffer;	/* SETVBUF.C */
#endif
static char cr = '\r';

/* putc() on a full or unbuffered stream: undoes putc()'s count and calls fputc() */
int _fputc(int c, FILE *fp)
{
	--fp->level;
	return fputc((char)c, fp);
}

/* writes a character: the character, or EOF on an error */
int fputc(int c, FILE *fp)
{
	unsigned char ch = c;

again:
	if (++fp->level < 0) {
		(++fp->curp)[-1] = ch;
		if (fp->flags & _F_LBUF && (ch == '\n' || ch == '\r'))
			if (fflush(fp))
				return EOF;
		return ch;
	}
	--fp->level;
	if (fp->flags & (_F_ERR | _F_IN) || !(fp->flags & _F_WRIT)) {
		fp->flags |= _F_ERR;
		return EOF;
	}
#ifndef TD286L
output:
#endif
	fp->flags |= _F_OUT;
	if (fp->bsize) {
		if (fp->level) {
			if (fflush(fp))
				return EOF;
		} else
#ifdef TD286L
			fp->level = -1 - fp->bsize;
#else			/* match: written as above it takes the two registers the other way round */
			fp->level = (_AX = 0xFFFF) - (_DX = fp->bsize);
#endif
		goto again;
	} else {
#ifndef TD286L
		if (!stdoutHasBuffer && stdout == fp) {		/* the first character for stdout: it gets its buffer now */
			if (!isatty(fp->fd))
				fp->flags &= ~_F_TERM;
			setvbuf(fp, 0, fp->flags & _F_TERM ? _IONBF : _IOFBF, BUFSIZ);
			goto output;
		}
#endif
		if (ch == '\n' && !(fp->flags & _F_BIN) && _write(fp->fd, &cr, 1) != 1
		 || _write(fp->fd, &c, 1) != 1)
			if (!(fp->flags & _F_TERM)) {
				fp->flags |= _F_ERR;
				return EOF;
			}
		return ch;
	}
}

/* writes a character to stdout */
int fputchar(register int c)
{
	return fputc(c, stdout);
}

#ifdef TD286L
/* writes n bytes: n, or 0 on an error.
   bug (read, not run): _write() gives -1 for an error, which is compared as 65535 here and goes unnoticed */
unsigned pascal __fputn(const void *s, register unsigned n, register FILE *fp)
{
	unsigned count;

	count = n;
	if (fp->flags & _F_LBUF) {
		while (n--)
			if (fputc(*((char *)s)++, fp) == EOF)
				return 0;
	} else if (fp->flags & _F_BIN && fp->bsize && fp->bsize < n) {	/* more than a buffer: straight to the file */
		if (fp->level && fflush(fp))
			return 0;
		if (_write(fp->fd, (void *)s, n) < n)
			return 0;
	} else
		/* match: the word there; only its low byte is written */
		while (n--)
			if (putc(*(int *)((char *)s)++, fp) == EOF)
				return 0;
	return count;
}
#else
/* writes n bytes, and returns how many were not written.
   bug (read, not run): a write that fails gives -1, which counts as one byte too many left over; and when more than a buffer is
   written and what waits in the buffer cannot be flushed first, it returns 0, as if all had been written */
unsigned pascal __fputn(const void *s, register unsigned n, register FILE *fp)
{
	unsigned written;

	++n;
	if (fp->flags & _F_LBUF)
		while (--n && fputc(*((char *)s)++, fp) != EOF)
			continue;
	else if (fp->flags & _F_BIN && fp->bsize && fp->bsize < n) {	/* more than a buffer: straight to the file */
		if (fp->level && fflush(fp))
			return 0;
		--n;
		written = _write(fp->fd, (void *)s, n);
		n -= written;
	} else
		/* match: the word there; only its low byte is written */
		while (--n && putc(*(int *)((char *)s)++, fp) != EOF)
			continue;
	return n;
}
#endif
