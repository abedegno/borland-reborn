/* opts: -O -Z */
/* REWIND.C: rewind(). */
#include <stdio.h>

void rewind(FILE *fp)	/* goes back to the start of the file and clears its error */
{
	if (fseek(fp, 0L, SEEK_SET) == 0)
		fp->flags &= ~_F_ERR;
}
