/* opts: -O -Z */
/* FSEEK.C: fseek() and ftell(), the position of a stream, as it was before Borland C++ 2.0. The released one (../../../rtl/lib/clib/FSEEK.C)
   does the same */
#include <stdio.h>
#include <stdlib.h>
#include <io.h>

/* how many bytes of the file the characters waiting in the buffer stand for: in a text
   stream each line feed is two */
static int pascal near waiting(FILE *fp)
{
    int bytes;
    register int n;
    register unsigned char *p;

    if (fp->level < 0)
        bytes = n = fp->bsize + fp->level + 1;
    else
        bytes = n = abs(fp->level);
    if (fp->flags & _F_BIN) return bytes;
    p = fp->curp;
    if (fp->level < 0) {                /* written: those before the pointer */
        while (n--)
            if (*--p == '\n') bytes++;
    }
    else                                /* read ahead: those after it */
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

/* gives the position of a stream.
   bug (seen by running): an error from tell (-1) is changed by what is in the buffer. */
long ftell(FILE *fp)
{
    long position;

    position = tell(fp->fd);
    if (fp->level < 0) position += waiting(fp);
    else position -= waiting(fp);
    return position;
}
