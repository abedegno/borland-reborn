/* opts: -O -Z */
/* STRXFRM.C: strxfrm() */
#include <string.h>

/* bug of 2.0: dest gets no terminator when src is not empty; when src is empty, the test comes
 * after the step past its terminator, and the copy goes on through whatever follows. */
size_t strxfrm(char *dest, const char *src, size_t n)	/* copies at most n characters of src, for the locale's order: strlen(src) */
{
	size_t len;

	len = strlen(src);
#ifdef BC30
	while (n-- && (*dest++ = *src++) != 0)
		;
	dest[-1] = 0;		/* bug: takes the last character away when n is not larger than the length */
#else
	while (n--) {
		*dest = *src;
		src++;
		dest++;
		if (*src == 0)
			break;
	}
#endif
	return len;
}
