/* opts: -O -Z */
/* STRTOUL.C: strtoul() */
#include <errno.h>
#include <ctype.h>
#include <limits.h>
#include <_io.h>
#include <_rtldll.h>

static int near strget(char **src)	/* the string's next character, or EOF at its end */
{
	register int c;

	return (c = *(*src)++) == 0 ? EOF : c;
}

static void near strunget(int c, char **src)	/* steps back over c */
{
	--*src;
}

unsigned long _FARFUNC strtoul(const char *s, char **endptr, int radix)	/* the unsigned number at the start of s, 0 if there is none (or a '-'), with errno ERANGE if it is too big; *endptr gets where it ends */
{
	int count = 0;		/* how many characters were read */
	int status = 0;		/* what _scantol() found: none (0 or less), a number (1), one too big (2) */
	unsigned long ret = 0;

	while (isspace(*s)) {
		s++;
		count++;
	}
	if (*s != '-') {
		errno = 0;
		ret = _scantol((getfunc)strget, (ungetfunc)strunget, &s, radix, 0x7FFF, &count, &status);
	}
	if (status <= 0)
		s -= count;
	else if (status == 2) {
		ret = ULONG_MAX;
		errno = ERANGE;
	}
	if (endptr)
		*endptr = (char *)s;
	return ret;
}
