/* opts: -O -Z */
/* FFLUSH.C: fflush(), which empties a stream's buffer */
#include <stdio.h>
#include <io.h>
#include <_io.h>

#if defined BC30 && !defined EARLY30
#define write   __write         /* the library's own name for it */
#endif

/* writes the buffer of an output stream; an input stream that is line buffered, or that has
   a character put back and no buffer, forgets what it holds. NULL flushes every stream.
   Gives 0, or EOF. */
int fflush(FILE *fp)
{
#ifdef BC30
    register int n;             /* match: 3.0 gives the two registers the other way round */
#else
    int n;
#endif

    if (fp == NULL) flushall();
    else {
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
    }
    return 0;
}
