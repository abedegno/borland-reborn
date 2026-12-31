/* opts: -mm */
/* PUTS.C: puts(), which only Turbo Debugger 3.0 has */
#include <string.h>
#include <_io.h>

int puts(register const char *s)	/* writes s and a newline to stdout: '\n', or EOF on an error */
{
	if (__fputn(s, strlen(s), stdout))
		return EOF;
	return fputc('\n', stdout) != '\n' ? EOF : '\n';
}
