/* opts: -O -Z */
/* PUTCH.C: putch(). */
#include <conio.h>
#include "_clib2.h"

int putch(int c)	/* writes a character to the text window */
{
	return __cputn(&c, 1, NULL);
}
