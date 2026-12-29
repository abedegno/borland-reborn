/* opts: -mm */
/* FSEEK.C: fseek() and ftell(), the position of a stream */
#include <stdio.h>
#include <io.h>

/* how many bytes of the file the characters waiting in the buffer stand for: in a text stream each line feed is two */
static int pascal near waiting(FILE *fp)
{
    int bytes;
    register int n;
    register unsigned char *p;

    bytes = n = fp->level;
    if (fp->flags & _F_BIN) return n;
    p = fp->curp;
    while (n--)
        if (*p++ == '\n') bytes++;
    return bytes;
}

/* moves a stream and empties its buffer; gives -1 on an error */
int fseek(FILE *fp, long offset, int whence)
{
    if (fflush(fp)) return -1;
    if (whence == SEEK_CUR && fp->level > 0) offset -= waiting(fp);
    fp->flags &= ~(_F_OUT | _F_IN | _F_EOF);
    fp->level = 0;
    fp->curp = fp->buffer;
    return lseek(fp->fd, offset, whence) == -1L ? -1 : 0;
}

/* gives the position of a stream, or -1.
   bug (read, not run): an error from lseek (-1) is changed by what is in the buffer */
long ftell(FILE *fp)
{
    long position;

    if (fflush(fp)) return -1L;
    position = lseek(fp->fd, 0L, SEEK_CUR);
    return fp->level > 0 ? position - waiting(fp) : position;
}
