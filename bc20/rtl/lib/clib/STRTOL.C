/* opts: -O -Z */
/* STRTOL.C: strtol() */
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

long _FARFUNC strtol(const char *s, char **endptr, int radix)	/* the number at the start of s, 0 if there is none, with errno ERANGE if it is too big; *endptr gets where it ends */
{
	int count = 0;		/* how many characters _scantol() read */
	int status;		/* what it found: none (0 or less), a number (1), one too big (2) */
	long ret;
#ifdef BC30
	int negative;
#endif

	errno = 0;
#ifdef BC30
	while (isspace(*s)) {
		s++;
		count++;
	}
	negative = *s == '-';
#endif
	ret = _scantol((getfunc)strget, (ungetfunc)strunget, &s, radix, 0x7FFF, &count, &status);
	if (status <= 0)
		s -= count;
	else if (status == 2)
		errno = ERANGE;
#ifdef BC30
	else if (status == 1 && (ret >= 0) == negative) {	/* too big for the sign. bug: "-0" is taken for that too */
		errno = ERANGE;
		ret = negative ? LONG_MIN : LONG_MAX;
	}
#endif
	if (endptr)
		*endptr = (char *)s;
	return ret;
}
