/* opts: -O -Z */
/* STRCOLL.C: strcoll(). */
#include <string.h>

int strcoll(const char *s1, const char *s2)	/* compares by the locale's order, which is always strcmp()'s */
{
	return strcmp(s1, s2);
}
