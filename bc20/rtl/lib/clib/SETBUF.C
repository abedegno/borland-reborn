/* opts: -O -Z */
/* SETBUF.C: setbuf(). */
#include <stdio.h>

void setbuf(FILE *fp, char *buf)	/* gives fp the buffer buf, of BUFSIZ bytes; NULL: none */
{
	setvbuf(fp, buf, buf ? _IOFBF : _IONBF, BUFSIZ);
}
