/* opts: -O -Z */
/* SETVBUF.C: setvbuf() */
#include <stdio.h>
#include <stdlib.h>
#include <_process.h>
#include <_io.h>

static int stdin_set = 0;		/* stdin and stdout have had their first call, _setupio()'s */
static int stdout_set = 0;

int setvbuf(FILE *fp, char *buf, int type, size_t size)	/* gives fp the buffer buf of size bytes, or one malloc'ed if buf is NULL: 0, or EOF */
{
	if (fp->token != (short)fp || type > _IONBF || size > 0x7FFF)
		return EOF;
	/* match: (short), as the far pointers' offsets alone are compared */
	if (!stdout_set && (short)fp == (short)stdout)
		stdout_set = 1;
	else if (!stdin_set && (short)fp == (short)stdin)
		stdin_set = 1;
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
