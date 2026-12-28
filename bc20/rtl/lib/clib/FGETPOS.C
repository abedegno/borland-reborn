/* opts: -O -Z */
/* FGETPOS.C: fgetpos(), where a stream is */
#include <stdio.h>

/* stores the position; gives -1 on an error */
int fgetpos(FILE *fp, fpos_t *pos)
{
    if ((*pos = ftell(fp)) == -1L) return -1;
    return 0;
}
