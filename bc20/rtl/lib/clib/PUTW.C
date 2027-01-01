/* opts: -O -Z */
/* PUTW.C: putw() */
#include <stdio.h>
#include <_rtldll.h>

int _FARFUNC putw(int w, FILE *fp)	/* writes a word, low byte first: w, or EOF on an error */
{
	if (putc(((char *)&w)[0], fp) != EOF && putc(((char *)&w)[1], fp) != EOF)
		return w;
	return EOF;
}
