/* opts: -B -O -Z */
/* FREAD.C: fread(), which reads an array from a stream */
#include <stdio.h>
#include <io.h>
#include <_asm.h>

/* reads n bytes; gives how many are missing.
   bug (seen by running): in a text stream whose buffer is one byte the inner loop ends before it reads
   anything. c has no value then: if it happens to be EOF nothing is read, as in the test; else the outer loop would go on for ever. */
static unsigned pascal near getbytes(register void *s, unsigned n, FILE *fp)
{
    int c;
    register int chunk;     /* match: signed; an unsigned one is tested in AX */

    while (n) {
        n++;
        chunk = (unsigned)fp->bsize > n ? n : fp->bsize;
        if ((fp->flags & _F_BIN) && fp->bsize && (unsigned)fp->bsize < n && fp->level == 0) {
            n--;                            /* whole buffers straight from the file */
            chunk = 0;
            while ((unsigned)fp->bsize <= n) {
                chunk += fp->bsize;
                n -= fp->bsize;
            }
            c = _read(fp->fd, s, chunk);
            (char *)s += c;
            if (c != chunk) {
                n += chunk - c;
                fp->flags |= _F_EOF;
                break;
            }
        }
        else {
            while (--n && --chunk && (c = getc(fp)) != EOF) *((char *)s)++ = c;
            if (c == EOF) {
                fp->flags |= _F_EOF;
                break;
            }
        }
    }
    return n;
}

/* gives the number of whole elements read. With far data an array of 64K or more is read
   element by element; with near data there can be none. */
size_t fread(void *ptr, register size_t size, size_t n, FILE *fp)
{
    unsigned long total;
#if LDATA
    register unsigned left;

    if (size == 0) return 0;
    if ((total = (unsigned long)size * n) < 0x10000L)
        return ((unsigned)total - getbytes(ptr, (unsigned)total, fp)) / size;
    for (left = n + 1; --left && getbytes(ptr, size, fp) == 0; )
        ptr = (char huge *)ptr + size;
    return n - left;
#else

    if (size == 0) return 0;
    if ((total = (unsigned long)size * n) < 0x10000L)
        return ((unsigned)total - getbytes(ptr, (unsigned)total, fp)) / size;
    return 0;
#endif
}
