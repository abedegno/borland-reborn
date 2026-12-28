/* opts: -O -Z */
/* STRPBRK.C: strpbrk(). */
#include <string.h>

char *strpbrk(const char *s, const char *set)	/* the first character of s that is in set, or NULL */
{
	register const char *p;

	for (; *s; s++)
		for (p = set; *p; p++)
			if (*s == *p)
				return (char *)s;
	return NULL;
}
