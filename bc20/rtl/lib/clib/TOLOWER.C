/* opts: -O -Z */
/* TOLOWER.C: tolower(). */
#include <stdio.h>
#include <ctype.h>
#undef tolower

int tolower(int c)	/* c as a lower case letter if it is an upper case one */
{
	if (c == EOF)
		return EOF;
	if (isupper((unsigned char)c))
		return _tolower((unsigned char)c);
	return (unsigned char)c;
}
