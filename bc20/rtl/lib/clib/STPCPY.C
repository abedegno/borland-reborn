/* opts: -O -Z */
/* STPCPY.C: stpcpy(). */
#include <string.h>

char *stpcpy(char *dest, const char *src)	/* copies src to dest: the end of dest, its terminator */
{
	register size_t len;

	len = strlen(src);
	memcpy(dest, src, len + 1);
	return dest + len;
}
