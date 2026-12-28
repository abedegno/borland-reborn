/* opts: -O -Z */
/* STRTOK.C: strtok(). */
#include <string.h>

static char *rest;		/* where the last token ended */

char *strtok(char *s, const char *delims)	/* the next token of the string s (NULL: the same string as last time) ended by any of delims, or NULL */
{
	const char *p;
	char *token;

	if (s)
		rest = s;
	while (*rest) {		/* skip the delimiters before it */
		for (p = delims; *p; p++)
			if (*p == *rest)
				break;
		if (*p == 0)
			break;
		rest++;
	}
	if (*rest == 0)
		return NULL;
	token = rest;
	while (*rest) {
		for (p = delims; *p; p++)
			if (*p == *rest) {
				*rest = 0;
				rest++;
				return token;
			}
		rest++;
	}
	return token;
}
