/* opts: -O -Z */
/* SSCANF.C: sscanf() and vsscanf(). */
#include "_clib2.h"

static int near strget(unsigned char **src)	/* the string's next character, or EOF at its end */
{
	register unsigned char c;

	return (c = *(*src)++) == 0 ? EOF : c;
}

static void near strunget(int c, char **src)	/* steps back over c */
{
	--*src;
}

int sscanf(const char *buf, const char *fmt, ...)	/* formatted input from buf */
{
	return _scanner((getfunc)strget, (ungetfunc)strunget, &buf, fmt, _va_ptr);
}

int vsscanf(const char *buf, const char *fmt, va_list args)	/* sscanf() with its arguments in a list */
{
	return _scanner((getfunc)strget, (ungetfunc)strunget, &buf, fmt, args);
}
