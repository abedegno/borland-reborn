/* opts: -mm */
/* STRRCHR.C: strrchr() */
#include <string.h>

/* the last c in s, or 0; for c 0 the terminator */
char *strrchr(const char *s, int c)
{
	register const char *p;

	for (p = s + strlen(s); p >= s; p--)
		if (*p == (char)c)
			return (char *)p;
	return 0;
}
