/* opts: -O -Z */
/* FCLOSE.C: fclose(), which closes a stream */
#include <stdio.h>
#include <stdlib.h>
#include <io.h>
#include <_io.h>

/* writes what is left in the buffer, frees it, closes the file, and deletes it if it
   came from tmpfile. Gives 0, or EOF. */
int fclose(FILE *fp)
{
#ifdef BC30
    register int result;        /* match: 3.0 gives the two registers the other way round */
#else
    int result;
#endif

    result = EOF;
    if (fp->token != (short)fp) return result;
    if (fp->bsize) {
        if (fp->level < 0 && fflush(fp)) return result;
        if (fp->flags & _F_BUF) free(fp->buffer);
    }
    if (fp->fd >= 0) result = close(fp->fd);
    fp->flags = 0;
    fp->bsize = 0;
    fp->level = 0;
    fp->fd = -1;
    if (fp->istemp) {
#ifdef BC30
        unlink(__mkname(NULL, NULL, fp->istemp));
#else
        unlink(__mkname(NULL, fp->istemp));
#endif
        fp->istemp = 0;
    }
    return result;
}
