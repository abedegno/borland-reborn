/* opts: -O -Z */
/* STRNCAT.C: strncat(). */
#include <string.h>
#include <mem.h>

char *strncat(char *dest, const char *src, size_t maxlen)	/* adds at most maxlen characters of src to dest, and a terminator */
{
	register size_t n;
	size_t destlen;

	destlen = strlen(dest);
	n = strlen(src);
	if (n > maxlen)
		n = maxlen;
	movmem((void *)src, dest + destlen, n);
	dest[destlen + n] = 0;
	return dest;
}
