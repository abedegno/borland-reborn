/* opts: -mm */
/* PUTC.C: fputc(), fputchar(), _fputc() and __fputn(), writing to a stream */
/* match: stdio.h declares _fputc() with a char; here __fputn() pushes the whole word at s */
#define _fputc _fputcChar
#include <stdio.h>
#undef _fputc
int _fputc(int c, FILE *fp);
#include <io.h>
#include <_io.h>

extern int stdoutHasBuffer;	/* SETVBUF.C */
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
output:
	fp->flags |= _F_OUT;
	if (fp->bsize) {
		if (fp->level) {
			if (fflush(fp))
				return EOF;
		} else
			/* match: -1 - fp->bsize takes the two registers the other way round */
			fp->level = (_AX = 0xFFFF) - (_DX = fp->bsize);
		goto again;
	} else {
		if (!stdoutHasBuffer && stdout == fp) {		/* the first character for stdout: it gets its buffer now */
			if (!isatty(fp->fd))
				fp->flags &= ~_F_TERM;
			setvbuf(fp, 0, fp->flags & _F_TERM ? _IONBF : _IOFBF, BUFSIZ);
			goto output;
		}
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

/* writes n bytes, and returns how many were not written.
   bug (read, not run): a write that fails gives -1, which counts as one byte too many left over */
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
