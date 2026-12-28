/* opts: -O -Z */
/* FSCANF: formatted input from a stream */
#include <stdio.h>
#include <_clib1.h>

/* scanf from a stream */
int fscanf(FILE *fp, const char *format, ...)
{
    return _scanner(_Nfgetc, _Nungetc, fp, format, &format + 1);
}
