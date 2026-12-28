/* opts: -O -Z */
/* PUTCH.C: putch() */
#include <stdio.h>
#include <conio.h>
#include <_video.h>

int putch(int c)	/* writes a character to the text window */
{
	return __cputn(&c, 1, NULL);
}
