/* opts: -O -Z */
/* FPRINTF.C: fprintf(), formatted output to a stream */
#include <stdio.h>
#include <_io.h>

/* printf to a stream */
int fprintf(FILE *fp, const char *format, ...)
{
    return __vprinter((putnfunc)__fputn, fp, format, _va_ptr);
}
