/* opts: -O -Z */
/* STRRCHR.C: strrchr(). */
#include <string.h>

char *strrchr(const char *s, int c)	/* the last c in s (the terminator counts), or NULL */
{
	size_t n;
	const char *p;

	n = strlen(s) + 1;
	for (p = s + n; n; n--)
		if (*--p == (char)c)
			return (char *)p;
	return NULL;
}
