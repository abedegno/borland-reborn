/* target: ERRORS */
/* opts: -mc -O -Z -d -a -y */
/* ERRORS.C: fatal errors, errors and plain messages. While a makefile is read, errfile and
 * lineno name the place, and both kinds of error print it. fatal() ends MAKE; error() counts
 * (MAIN.C stops before building when errcount is not 0). VMSG.C does the formatting. */
#include <stdarg.h>
#include <stdlib.h>
#include "MAKE.H"

void vmsg(char *fmt, va_list ap);

char *errfile = 0;
int lineno = 0;
long reserved = 0;		/* never used */
int errcount = 0;

/* prints "Fatal" with the file and line, then the message, and ends MAKE with exit code 1 */
void fatal(char *fmt, ...)
{
	va_list ap;

	va_start(ap, fmt);
	msg(fatalmsg);
	if (errfile)
		msg(" %s", errfile);
	if (lineno)
		msg(" %d", lineno);
	msg(": ");
	vmsg(fmt, ap);
	msg("\n");
	quit(1);
}

/* prints "Error" with the file and line, then the message, and counts it in errcount */
void error(char *fmt, ...)
{
	va_list ap;

	va_start(ap, fmt);
	errcount++;
	msg(errormsg);
	if (errfile)
		msg(" %s", errfile);
	if (lineno)
		msg(" %d", lineno);
	msg(": ");
	vmsg(fmt, ap);
	msg("\n");
}

/* ends MAKE */
void pascal quit(int status)
{
#ifdef PROTMODE
	unhookbreak();
#endif
	exit(status);
}

void msg(char *fmt, ...)	/* prints a message with MAKE's own printf (vmsg()) */
{
	va_list ap;

	va_start(ap, fmt);
	vmsg(fmt, ap);
}
