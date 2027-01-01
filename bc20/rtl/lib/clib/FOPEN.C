/* opts: -O -Z -k- */
/* FOPEN.C: fopen(), freopen() and fdopen(), which open a stream */
/* match: -k- leaves out the stack frame of functions that do not need one */
#include <stdio.h>
#include <fcntl.h>
#include <io.h>
#include <sys\stat.h>
#include <_io.h>
#include <_process.h>
#include <_rtldll.h>

/* reads a type string such as "r+b"; stores the flags and the permission for open, and
   gives the stream's flags, or 0 if the string is wrong */
static unsigned pascal near gettype(register const char *type, unsigned *openflags, unsigned *permission)
{
    unsigned oflags;
    unsigned flags;
    unsigned mode;
    char c;

    oflags = 0;
    mode = 0;
    flags = 0;
    if ((c = *type++) == 'r') {
        oflags = O_RDONLY;
        flags = _F_READ;
    }
    else if (c == 'w') {
        oflags = O_CREAT | O_WRONLY | O_TRUNC;
        mode = S_IWRITE;
        flags = _F_WRIT;
    }
    else if (c == 'a') {
        oflags = O_WRONLY | O_CREAT | O_APPEND;
        mode = S_IWRITE;
        flags = _F_WRIT;
    }
    else return 0;
    c = *type;
    type++;
    if (c == '+' || *type == '+' && (c == 't' || c == 'b')) {
        if (c == '+') c = *type;
        oflags = (oflags & ~(O_WRONLY | O_RDONLY)) | O_RDWR;
        mode = S_IREAD | S_IWRITE;
        flags = _F_READ | _F_WRIT;
    }
    if (c == 't') oflags |= O_TEXT;
    else if (c == 'b') {
        oflags |= O_BINARY;
        flags |= _F_BIN;
    }
    else {
        if ((oflags |= _RTLInstanceData(_fmode) & (O_TEXT | O_BINARY)) & O_BINARY) flags |= _F_BIN;
    }
    _exitfopen = _xfclose;
    *openflags = oflags;
    *permission = mode;
    return flags;
}

/* sets up a table entry; opens the file unless the entry has a handle. NULL on an error. */
static FILE * pascal near openstream(FILE *fp, const char *path, const char *type)
{
    unsigned openflags;
    unsigned permission;

    if ((fp->flags = gettype(type, &openflags, &permission)) == 0 ||
        fp->fd < 0 && (fp->fd = open(path, openflags, permission)) < 0) {
        fp->fd = -1;
        fp->flags = 0;
        return NULL;
    }
    if (isatty(fp->fd)) fp->flags |= _F_TERM;
    if (setvbuf(fp, NULL, fp->flags & _F_TERM ? _IOLBF : _IOFBF, BUFSIZ)) {
        fclose(fp);
        return NULL;
    }
    fp->istemp = 0;
    return fp;
}

/* finds a free entry in the table; NULL if there is none.
   bug: when all are in use it looks at up to two entries past the end of the table, and
   gives one of those if the byte in the place of its handle is below 0. */
static FILE * near freestream(void)
{
    register FILE *fp;

    fp = _RTLInstanceData(_streams);
    do {
        if (fp->fd < 0) break;
    } while (fp++ < &_RTLInstanceData(_streams)[FOPEN_MAX]);
    if (fp->fd >= 0) return NULL;
    return fp;
}

/* opens a file as a stream */
FILE *fopen(const char *path, const char *type)
{
    register FILE *fp;

    if ((fp = freestream()) == NULL) return NULL;
    return openstream(fp, path, type);
}

/* closes a stream and opens another file in its place */
FILE *freopen(const char *path, const char *type, FILE *fp)
{
    if (fp->token != (short)fp) return NULL;
    fclose(fp);
    return openstream(fp, path, type);
}

/* makes a stream of an open handle */
FILE *fdopen(int handle, char *type)
{
    register FILE *fp;

    if (handle < 0 || (fp = freestream()) == NULL) return NULL;
    fp->fd = handle;
    return openstream(fp, NULL, type);
}
