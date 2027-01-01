/* opts: -O -Z */
/* opts101: -O -Z -k- */
/* TMPFILE.C: tmpfile() */
#ifdef BC30
#define TMPFILE		/* match: in the huge model a declaration before the definition changes the code */
#endif
#include <_io.h>
#include <_rtldll.h>

#if defined(BC30) && !defined(_RTLDLL)
int _tmpnum;		/* the number in the last name */
#endif

FILE *tmpfile(void)	/* a new file open for update that fclose() deletes, or NULL */
{
	FILE *fp;
	char *name;

#ifdef BC30
	name = __tmpnam(NULL, &_RTLInstanceData(_tmpnum));
#else
	name = tmpnam(NULL);
#endif
	if ((fp = fopen(name, "w+b")) != NULL)
		fp->istemp = _RTLInstanceData(_tmpnum);	/* fclose() makes the name again from this */
	return fp;
}
