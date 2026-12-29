/* opts: -mm */
/* FFLUSH.C: fflush(), which empties a stream's buffer */
#include <stdio.h>
#include <io.h>

/* writes the buffer of an output stream. An input stream that is line buffered, or that has a character put back and no buffer,
   forgets what it holds. Gives 0, or EOF */
int fflush(register FILE *fp)
{
    register int n;

    if (fp->token != (short)fp) return EOF;
    if (fp->level >= 0) {
        if (fp->flags & _F_LBUF || fp->curp == &fp->hold) {
            fp->level = 0;
            if (fp->curp == &fp->hold) fp->curp = fp->buffer;
        }
        return 0;
    }
    n = fp->bsize + fp->level + 1;
    fp->level -= n;
    if (write(fp->fd, fp->curp = fp->buffer, n) != n && !(fp->flags & _F_TERM)) {
        fp->flags |= _F_ERR;
        return EOF;
    }
    return 0;
}
