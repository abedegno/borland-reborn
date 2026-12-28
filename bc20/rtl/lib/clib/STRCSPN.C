/* opts: -O -Z */
/* STRCSPN.C: strcspn(). */
#include <string.h>

size_t strcspn(const char *s, const char *set)	/* how many characters s starts with that are not in set */
{
	register const char *p;
	size_t n;

	for (n = 0; *s; s++, n++)
		for (p = set; *p; p++)
			if (*s == *p)
				goto done;	/* match: return n here makes a jump over a jump */
done:
	return n;
}
