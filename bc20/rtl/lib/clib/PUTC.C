/* opts: -O -Z */
/* opts30: -O1 */
/* PUTC.C: fputc(), fputchar(), _fputc() and __fputn(), writing to a stream */
#include <string.h>
#include <io.h>
#include <_io.h>
#ifdef BC30
#include <fcntl.h>

extern unsigned _openfd[];
#ifndef EARLY30
int __write(int fd, void *buf, unsigned len);	/* write(), which is not a name of ANSI C */
#define write	__write
#endif
/* a file opened with "a" is always written at its end; 2.0 left that to write() */
#define TO_END(fp)	if (_openfd[(fp)->fd] & O_APPEND) lseek((fp)->fd, 0L, SEEK_END)
#endif

#ifdef BC30
static unsigned char ch;		/* the character being written */
#else
static volatile unsigned char ch;	/* the character being written; match: volatile, as fputc() loads it again after setting it */
#endif
static char cr = '\r';

int _fputc(char c, FILE *fp)	/* putc() on a full or unbuffered stream: undoes putc()'s count and calls fputc() */
{
	--fp->level;
	return fputc(c, fp);
}

int fputc(int c, FILE *fp)	/* writes a character: the character, or EOF on an error */
{
	ch = c;
	if (fp->level < -1) {
#ifdef TC101
		fp->level = fp->level + 1;
#else
		fp->level++;
#endif
		*fp->curp++ = ch;
		if (fp->flags & _F_LBUF && (ch == '\n' || ch == '\r'))
			if (fflush(fp))
				return EOF;
		return ch;
	}
	if (fp->flags & (_F_ERR | _F_IN) || !(fp->flags & _F_WRIT)) {
err:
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
#ifdef BC30
	TO_END(fp);
#endif
	if (ch == '\n' && !(fp->flags & _F_BIN) && _write(fp->fd, &cr, 1) != 1
	 || _write(fp->fd, &ch, 1) != 1)
		if (!(fp->flags & _F_TERM))
			goto err;
	return ch;
}

int fputchar(register int c)	/* writes a character to stdout */
{
	return fputc(c, stdout);
}

/* bug (seen by running): _write() and write() return -1 for an error, which here is compared as 65535 and is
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
#ifdef BC30
				TO_END(fp);
#endif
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
#ifdef BC30
			TO_END(fp);
#endif
			if (_write(fp->fd, (void *)s, n) < n)
				return 0;
			return count;
		}
	} else if (fp->bsize) {
		while (n--)
			if (putc(*((unsigned char *)s)++, fp) == EOF)
				return 0;
	} else if (write(fp->fd, (void *)s, n) < n)
		return 0;
	return count;
}
