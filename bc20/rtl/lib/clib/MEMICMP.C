/* opts: -O -Z */
/* MEMICMP.C: memicmp(). */
#include <mem.h>
#include <ctype.h>

int memicmp(const void *s1, const void *s2, size_t n)	/* compares n bytes, upper and lower case letters the same */
{
	int diff;

	while (n-- > 0) {
		diff = toupper(*(unsigned char *)s1) - toupper(*(unsigned char *)s2);
		if (diff)
			return diff;
		((char *)s1)++;
		((char *)s2)++;
	}
	return 0;
}
