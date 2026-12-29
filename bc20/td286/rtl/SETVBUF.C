/* opts: -mm */
/* SETVBUF.C: setvbuf() */
#include <stdlib.h>
#include <_io.h>
#include <_process.h>

/* stdin and stdout have had their first call, _setupio()'s. PUTC.C reads the second one, so here they are public */
int stdinHasBuffer = 0;
int stdoutHasBuffer = 0;

int setvbuf(FILE *fp, char *buf, int type, size_t size)	/* gives fp the buffer buf of size bytes, or one malloc'ed if buf is NULL: 0, or EOF */
{
	if (fp->token != (short)fp || type > _IONBF || size > 0x7FFF)
		return EOF;
	/* match: (short), as the far pointers' offsets alone are compared */
	if (!stdoutHasBuffer && (short)fp == (short)stdout)
		stdoutHasBuffer = 1;
	else if (!stdinHasBuffer && (short)fp == (short)stdin)
		stdinHasBuffer = 1;
	if (fp->level)
		fseek(fp, 0L, SEEK_CUR);
	if (fp->flags & _F_BUF)
		free(fp->buffer);
	fp->flags &= ~(_F_BUF | _F_LBUF);
	fp->bsize = 0;
	fp->curp = fp->buffer = &fp->hold;
	if (type != _IONBF && size > 0) {
		_exitbuf = _xfflush;
		if (buf == NULL) {
			if ((buf = malloc(size)) != NULL)
				fp->flags |= _F_BUF;
			else
				return EOF;
		}
		fp->buffer = fp->curp = buf;
		fp->bsize = size;
		if (type == _IOLBF)
			fp->flags |= _F_LBUF;
	}
	return 0;
}
