/* opts: -O1 */
/* PUTS.C: puts() */
#include <stdio.h>
#include <string.h>
#include <_io.h>
#include <_rtldll.h>

int _FARFUNC puts(register const char *s)	/* writes s and a newline to stdout: '\n', or EOF on an error */
{
	unsigned len;

	if (s == NULL) return 0;
	len = strlen(s);
	if (__fputn(s, len, stdout) != len)
		return EOF;
	return fputc('\n', stdout) != '\n' ? EOF : '\n';
}
