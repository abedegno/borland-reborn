/* opts: -O -Z */
/* FCLOSE: close a stream */
#include <stdio.h>
#include <stdlib.h>
#include <io.h>
#include <_clib1.h>

/* writes what is left in the buffer, frees it, closes the file, and deletes it if it
   came from tmpfile. Gives 0, or EOF. */
int fclose(FILE *fp)
{
    int result;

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
        unlink(__MKNAME(NULL, fp->istemp));
        fp->istemp = 0;
    }
    return result;
}
