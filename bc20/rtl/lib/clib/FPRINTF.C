/* opts: -O -Z */
/* FPRINTF.C: fprintf(), formatted output to a stream */
#include <stdio.h>
#ifdef BC30
unsigned pascal near __fputn(const void *s, unsigned n, FILE *fp);      /* match: declared before _io.h */
#endif
#include <_io.h>

/* printf to a stream */
int fprintf(FILE *fp, const char *format, ...)
{
    return __vprinter((putnfunc)__fputn, fp, format, _va_ptr);
}
