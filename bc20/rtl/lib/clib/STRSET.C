/* opts: -O -Z */
/* STRSET.C: strset(). */
#include <string.h>
#include <mem.h>

char *strset(char *s, int c)	/* changes every character of s to c */
{
	setmem(s, strlen(s), c);
	return s;
}
