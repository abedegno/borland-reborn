/* opts: -O -Z */
/* FPUTS: write a string to a stream */
#include <stdio.h>
#include <string.h>
#include <_clib1.h>

/* gives the last character written, or EOF */
int fputs(const char *s, FILE *fp)
{
    unsigned n;

    n = strlen(s);
    if (__fputn(s, n, fp)) return (unsigned char)(s + n)[-1];
    return EOF;
}
