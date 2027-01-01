/* opts: -O1 */
/* TMPNAM.C: tmpnam() */
#include <stdio.h>
#include <_io.h>
#include <_rtldll.h>

char *tmpnam(char *s)	/* a name no file in the current directory has, in s or a static buffer */
{
	return __tmpnam(s, &_RTLInstanceData(_tmpnum));
}
