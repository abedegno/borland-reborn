/* opts: -O -Z */
/* FPUTS.C: fputs(), which writes a string to a stream */
#include <stdio.h>
#include <string.h>
#include <_io.h>

/* gives the last character written, or EOF.
   bug: for an empty string too, as __fputn then gives 0. */
int fputs(const char *s, FILE *fp)
{
    unsigned n;

    n = strlen(s);
    if (__fputn(s, n, fp)) return (unsigned char)(s + n)[-1];
    return EOF;
}
