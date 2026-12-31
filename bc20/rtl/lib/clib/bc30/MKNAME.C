/* opts: -O1 */
/* MKNAME.C: __mkname() and __tmpnam(), which make names for temporary files */
char *pascal near __utoa(unsigned value, char *text);
#include <stdio.h>
#include <_io.h>
#include <string.h>
#include <dos.h>

#ifdef _RTLDLL
#include <_rtldll.h>
#define namebuf (__GetRTLInstanceData()->tempName)
#else
static char namebuf[L_tmpnam];
#endif

/* makes the name prefix, num, ".$$$" in s, or in a static buffer for NULL; the prefix is TMP for NULL */
char *pascal near __mkname(char *s, char *prefix, unsigned num)
{
	if (s == NULL)
		s = namebuf;
	__utoa(num, _stpcpy(s, prefix == NULL ? "TMP" : prefix));
	strcat(s, ".$$$");
	return s;
}

/* a name no file in the current directory has, in s or the static buffer */
char *pascal near __tmpnam(char *s, int *num)
{
	unsigned attrib;

	do		/* +1, or +2 over 0 */
		s = __mkname(s, NULL, *num += *num == -1 ? 2 : 1);
	while (_dos_getfileattr(s, &attrib) == 0);
	return s;
}
