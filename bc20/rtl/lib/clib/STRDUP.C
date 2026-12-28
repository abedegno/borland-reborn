/* opts: -O -Z */
/* STRDUP.C: strdup(). */
#include <string.h>
#include <stdlib.h>

char *strdup(const char *s)	/* a copy of s in memory from malloc(), or NULL */
{
	char *copy;
	size_t size;

	size = strlen(s) + 1;
	if ((copy = malloc(size)) != NULL)
		memcpy(copy, s, size);
	return copy;
}
