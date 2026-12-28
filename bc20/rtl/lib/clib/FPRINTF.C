/* opts: -O -Z */
/* FPRINTF: formatted output to a stream */
#include <stdio.h>
#include <_clib1.h>

/* printf to a stream */
int fprintf(FILE *fp, const char *format, ...)
{
    return __vprinter(__fputn, fp, format, (void _ss *)(&format + 1));
}
