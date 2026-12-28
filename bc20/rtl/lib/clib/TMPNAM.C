/* opts: -O -Z */
/* TMPNAM.C: tmpnam(), and __mkname(), which makes its names. */
#include <stdlib.h>
#include <string.h>
#include <io.h>
#include "_clib2.h"

int _tmpnum;			/* the number in the last name */
static char namebuf[L_tmpnam];

char *pascal near __mkname(char *s, unsigned num)	/* makes the name TMPnum.$$$ in s, or in a static buffer for NULL */
{
	if (s == NULL)
		s = namebuf;
	*s = 0;
	strcat(s, "TMP");
	ultoa(num, s + 3, 10);
	strcat(s, ".$$$");
	return s;
}

char *tmpnam(char *s)	/* a name no file in the current directory has, in s or a static buffer */
{
	do		/* +1, or +2 over 0 */
		s = __mkname(s, _tmpnum += _tmpnum == -1 ? 2 : 1);
	while (access(s, 0) != -1);
	return s;
}
