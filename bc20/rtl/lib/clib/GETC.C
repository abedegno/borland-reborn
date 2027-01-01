/* opts: -B -Tm2 -O -Z -k- */
/* GETC.C: fgetc() and its relations, which read a character from a stream */
#include <stdio.h>
#include <io.h>
#include <_asm.h>
#include <_rtldll.h>
#ifdef BC30
#include <_io.h>
#define READ __read
#else
#define READ read
#endif
/* writes out what the terminal streams hold, before the program waits for input */
static void near flushTerminals(void)
{
    register FILE *fp;
    register int n;
    for (n = FOPEN_MAX, fp = _RTLInstanceData(_streams); n--; fp++)
        if ((fp->flags & (_F_TERM | _F_OUT)) == (_F_TERM | _F_OUT))
            fflush(fp);
}
/* fills the stream's buffer; 0, or EOF at the end of the file and on an error */
static int pascal near fillBuffer(FILE *fp)
{
    if (fp->flags & _F_TERM)
        flushTerminals();
    if ((fp->level = READ(fp->fd, fp->curp = fp->buffer, fp->bsize)) > 0) {
        fp->flags &= ~_F_EOF;
        return 0;
    }
    if (fp->level == 0)
        fp->flags = (fp->flags & ~(_F_IN | _F_OUT)) | _F_EOF;
    else {
        fp->level = 0;
        fp->flags |= _F_ERR;
    }
    return EOF;
}
/* what the getc macro calls when it has counted level down below 0 */
int _fgetc(FILE *fp)
{
    ++fp->level;
    return fgetc(fp);
}
NEAR_ENTRY(__Nfgetc)
#ifdef BC30
/* reads a character */
int fgetc(FILE *fp)
{
    static unsigned char c;
    if (fp == NULL) {
end:
        return EOF;
    }
    if (fp->level > 0) {
take:
        fp->level--;
        return (unsigned char)*fp->curp++;
    }
    if (fp->level < 0 || (fp->flags & (_F_ERR | _F_OUT)) || !(fp->flags & _F_READ)) goto error;
    fp->flags |= _F_IN;
    if (fp->bsize) {
        if (fillBuffer(fp))
            asm jmp short end
        goto take;                      /* match: with goto and return BCC shortens the paths */
    }
    do {
        if (fp->flags & _F_TERM)
            flushTerminals();
        if (READ(fp->fd, &c, 1) == 0) {
            if (eof(fp->fd) != 1) {
error:
                fp->flags |= _F_ERR;
                return EOF;
            }
            fp->flags = (fp->flags & ~(_F_IN | _F_OUT)) | _F_EOF;
            return EOF;
        }
    } while (c == '\r' && !(fp->flags & _F_BIN));       /* a text file drops carriage returns */
    fp->flags &= ~_F_EOF;
    return c;
}
#else
/* reads a character
   bug (seen by running): for an unbuffered stream a read that fails, giving -1, is taken for a success, and
   the character read before is returned again. */
int fgetc(FILE *fp)
{   /* match: four of the jumps are in assembler because BCC did not shorten the paths here */
    static unsigned char c;
    if (fp->level > 0) {
take:
#ifdef TC101
        fp->level = fp->level - 1;
#else
        fp->level--;
#endif
        return (unsigned char)*fp->curp++;
    }
    if (fp->level < 0 || (fp->flags & (_F_ERR | _F_OUT)) || !(fp->flags & _F_READ)) {
error:
        fp->flags |= _F_ERR;
end:
        return EOF;
    }
    fp->flags |= _F_IN;
    if (fp->bsize) {
        if (fillBuffer(fp))
            asm jmp short end
        asm jmp short take
    }
    do {
        if (fp->flags & _F_TERM)
            flushTerminals();
        if (READ(fp->fd, &c, 1) == 0) {
            if (eof(fp->fd) != 1)
                asm jmp short error
            fp->flags = (fp->flags & ~(_F_IN | _F_OUT)) | _F_EOF;
            asm jmp short end
            return EOF;
        }
    } while (c == '\r' && !(fp->flags & _F_BIN));       /* a text file drops carriage returns */
    fp->flags &= ~_F_EOF;
    return c;
}
#endif
#if !defined(BC30) || !defined(_Windows)
/* reads a character from stdin */
int fgetchar(void)
{
    return fgetc(stdin);
}
#endif
