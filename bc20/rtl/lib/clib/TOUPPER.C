/* opts: -O -Z */
/* TOUPPER.C: toupper(). */
#include <stdio.h>
#include <ctype.h>
#undef toupper

int toupper(int c)	/* c as an upper case letter if it is a lower case one */
{
	if (c == EOF)
		return EOF;
	if (islower((unsigned char)c))
		return _toupper((unsigned char)c);
	return (unsigned char)c;
}
