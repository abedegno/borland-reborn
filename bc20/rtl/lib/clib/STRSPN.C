/* opts: -O -Z */
/* STRSPN.C: strspn(). */
#include <string.h>

size_t strspn(const char *s, const char *set)	/* how many characters s starts with that are all in set */
{
	const char *p;
	size_t n;

	for (n = 0; *s; s++, n++) {
		for (p = set; *p; p++)
			if (*s == *p)
				break;
		if (*p == 0)
			break;
	}
	return n;
}
