/* opts: -O -Z */
/* STRTOL.C: strtol(). */
#include <errno.h>
#include "_clib2.h"

static int near strget(char **src)	/* the string's next character, or EOF at its end */
{
	register int c;

	return (c = *(*src)++) == 0 ? EOF : c;
}

static void near strunget(int c, char **src)	/* steps back over c */
{
	--*src;
}

long strtol(const char *s, char **endptr, int radix)	/* the number at the start of s, 0 if there is none, with errno ERANGE if it is too big; *endptr gets where it ends */
{
	int count = 0;		/* how many characters _scantol() read */
	int status;		/* what it found: none (0 or less), a number (1), one too big (2) */
	long ret;

	errno = 0;
	ret = _scantol((getfunc)strget, (ungetfunc)strunget, &s, radix, 0x7FFF, &count, &status);
	if (status <= 0)
		s -= count;
	else if (status == 2)
		errno = ERANGE;
	if (endptr)
		*endptr = (char *)s;
	return ret;
}
