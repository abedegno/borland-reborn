/* opts: -O */
/* FSEEK.C: fseek() and ftell(), the position of a stream */
#include <stdio.h>
#include <stdlib.h>
#include <io.h>

/* how many bytes of the file the characters waiting in the buffer stand for: in a text
   stream each line feed is two.
   bug: looks at the characters before the pointer, which are the right ones for a stream being
   written only; in one being read those waiting come after it. */
static int pascal near waiting(FILE *fp)
{
    int bytes;
    register int n;
    register unsigned char *p;

    bytes = n = fp->level < 0 ? fp->bsize + fp->level + 1 : abs(fp->level);
    if (fp->flags & _F_BIN) return n;
    p = fp->curp;
    while (n--)
        if (*--p == '\n') bytes++;
    bytes;                      /* match: one more use puts it, and not fp, in cx */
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

/* gives the position of a stream.
   bug: an error from tell (-1) is changed by what is in the buffer. */
long ftell(FILE *fp)
{
    long position;

    position = tell(fp->fd);
    if (fp->level < 0) position += waiting(fp);
    else position -= waiting(fp);
    return position;
}
