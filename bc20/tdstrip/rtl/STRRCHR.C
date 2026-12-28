/* opts: -O -Z */
/* STRRCHR.C: strrchr() */
#include <string.h>

char *strrchr(const char *s, int c)	/* the last c in s (bug: not the terminator), or NULL */
{
	size_t n;
	const char *p;

	n = strlen(s);
	for (p = s + n; n; n--)
		if (*--p == (char)c)
			return (char *)p;
	return NULL;
}
