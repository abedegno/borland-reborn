/* opts: -O -Z */
/* CLEARERR: forget a stream's error and end-of-file marks */
#include <stdio.h>

/* clears both flags */
void clearerr(FILE *fp)
{
    fp->flags &= ~(_F_ERR | _F_EOF);
}
