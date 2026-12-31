/* opts: -O1 */
/* _STPCPY.C: _stpcpy(), which the library itself calls instead of stpcpy(), as that is not a name of ANSI C */
#include <string.h>

char *_stpcpy(char *dest, const char *src)	/* copies src to dest: the end of dest, its terminator */
{
	register size_t len;

	len = strlen(src);
	memcpy(dest, src, len + 1);
	return dest + len;
}
