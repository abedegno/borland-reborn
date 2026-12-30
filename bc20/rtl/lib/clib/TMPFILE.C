/* opts: -O -Z */
/* opts101: -O -Z -k- */
/* TMPFILE.C: tmpfile() */
#include <_io.h>

FILE *tmpfile(void)	/* a new file open for update that fclose() deletes, or NULL */
{
	FILE *fp;
	char *name;

	name = tmpnam(NULL);
	if ((fp = fopen(name, "w+b")) != NULL)
		fp->istemp = _tmpnum;	/* fclose() makes the name again from this */
	return fp;
}
