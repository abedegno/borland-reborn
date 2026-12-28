/* opts: -O -Z */
/* LSEARCH.C: lsearch() and lfind(), linear search of a table. */
#include <stdlib.h>
#include <mem.h>

typedef int compare(const void *key, const void *elem);

/* Finds key among the *num elements of width bytes at base; if it is not there, adds it
 * at the end when add is set, else returns NULL. */
static void *pascal near search(const void *key, register char *base, unsigned *num, int width, compare *cmp, int add)
{
	register int n;

	for (n = *num; n > 0; n--) {
		if ((*cmp)(key, base) == 0)
			return base;
		base += width;
	}
	if (add) {
		++*num;
		movmem((void *)key, base, width);
	} else
		base = NULL;
	return base;
}

void *lsearch(const void *key, void *base, size_t *num, size_t width, compare *cmp)	/* finds key in the table, or adds it */
{
	return search(key, base, num, width, cmp, 1);
}

void *lfind(const void *key, const void *base, size_t *num, size_t width, compare *cmp)	/* finds key in the table, or returns NULL */
{
	return search(key, (void *)base, num, width, cmp, 0);
}
