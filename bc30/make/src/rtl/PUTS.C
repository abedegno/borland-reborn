/* opts: -O */
/* PUTS.C: puts() */
#include <string.h>
#include <_io.h>

int puts(register const char *s)	/* writes s and a newline to stdout: '\n', or EOF on an error */
{
	unsigned len;

	if (s == NULL) return 0;
	len = strlen(s);
	if (__fputn(s, len, stdout) != len)
		return EOF;
	return fputc('\n', stdout) != '\n' ? EOF : '\n';
}
