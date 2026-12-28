/* opts: -O -Z */
/* FSETPOS.C: fsetpos(), which goes back to a position from fgetpos */
#include <stdio.h>

/* gives 0, or -1 on an error */
int fsetpos(FILE *fp, const fpos_t *pos)
{
    return fseek(fp, *pos, SEEK_SET);
}
