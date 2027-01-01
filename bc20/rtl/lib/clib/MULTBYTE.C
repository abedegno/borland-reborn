/* opts: -O -Z */
/* MULTBYTE.C: mblen(), mbtowc(), wctomb(), mbstowcs() and wcstombs(), where every
 * multibyte character is one byte and a wchar_t is a char. */
#include <stdlib.h>
#include <_rtldll.h>

int _FARFUNC mblen(const char *s, size_t n)	/* the length of the character at s: 1, or 0 for NULL or the terminator */
{
	if (s == NULL)
		return 0;
	if (*s == 0)
		return 0;
	return 1;
}

int mbtowc(wchar_t *pwc, const char *s, size_t n)	/* reads the character at s into *pwc: its length */
{
	if (s == NULL)
		return 0;
	if (pwc)
		*pwc = *s;
	if (*s == 0)
		return 0;
	return 1;
}

int wctomb(char *s, wchar_t wc)	/* writes the character wc at s: its length */
{
	if (s == NULL)
		return 0;
	*s = wc;
	return 1;
}

size_t _FARFUNC mbstowcs(wchar_t *pwcs, const char *s, size_t n)	/* copies s to pwcs, n characters at most: how many, without the terminator */
{
	size_t i;

	for (i = 0; i < n && *s; i++) {
		*pwcs = *s;
		s++;
		pwcs++;
	}
	if (i < n)
		*pwcs = 0;
	return i;
}

size_t wcstombs(char *s, const wchar_t *pwcs, size_t n)	/* copies pwcs to s, n bytes at most: how many, without the terminator */
{
	size_t i;

	for (i = 0; i < n && *pwcs; i++) {
		*s = *pwcs;
		pwcs++;
		s++;
	}
	if (i < n)
		*s = 0;
	return i;
}
