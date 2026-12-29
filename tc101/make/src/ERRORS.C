/* target: ERRORS */
/* opts: -mc -O -Z -d -a */
/* ERRORS.C: fatal errors, errors and plain messages. While a makefile is read, errfname and
 * lineno name the place, and both kinds of error print it. fatal() ends MAKE; error() counts
 * (MAIN.C stops before building when errcount is not 0). VMSG.C does the formatting. */
#include <stdarg.h>
#include "MAKE.H"

void _exit(int status);
void pascal vmsg(char *fmt, va_list ap);

int errcount = 0;
char *errfname;
int lineno;
long reserved;			/* never used */

/* prints "Fatal" with the file and line, then the message, and ends MAKE with exit code 1 */
void fatal(char *fmt, ...)
{
	va_list ap;

	va_start(ap, fmt);
	msg(fatalmsg);
	if (errfname)
		msg(" %s", errfname);
	if (lineno)
		msg(" %d", lineno);
	msg(": ");
	vmsg(fmt, ap);
	msg("\n");
	_exit(1);
}

/* prints "Error" with the file and line, then the message, and counts it in errcount */
void error(char *fmt, ...)
{
	va_list ap;

	va_start(ap, fmt);
	errcount++;
	msg(errormsg);
	if (errfname)
		msg(" %s", errfname);
	if (lineno)
		msg(" %d", lineno);
	msg(": ");
	vmsg(fmt, ap);
	msg("\n");
}

void msg(char *fmt, ...)	/* prints a message with MAKE's own printf (vmsg()) */
{
	va_list ap;

	va_start(ap, fmt);
	vmsg(fmt, ap);
}
