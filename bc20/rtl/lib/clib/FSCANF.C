/* opts: -O -Z */
/* FSCANF.C: fscanf(), formatted input from a stream */
#include <stdio.h>
#include <_io.h>

/* scanf from a stream */
int fscanf(FILE *fp, const char *format, ...)
{
    return _scanner((getfunc)_Nfgetc, (ungetfunc)_Nungetc, fp, format, _va_ptr);
}
