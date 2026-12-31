/* opts: -O1 */
/* FPUTS.C: fputs(), which writes a string to a stream */
#include <stdio.h>
#include <_io.h>
#include <string.h>

/* gives the last character written, 0 if there is none, or EOF */
int fputs(const char *s, FILE *fp)
{
    register unsigned n;

    if (s == NULL) return 0;
    if ((n = strlen(s)) == 0) return 0;
    if (__fputn(s, n, fp)) return (unsigned char)(s + n)[-1];
    return EOF;
}
