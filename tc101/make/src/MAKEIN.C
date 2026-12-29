/* target: MAKEIN */
/* opts: -mc -O -Z -d -a */
/* MAKEIN.C: reading the makefile a character at a time, through a 1 KB buffer. The
 * name is known from MAKE 3.5, where an assertion says "makein.c". nextch() hands the parser
 * characters with \r dropped, continuation lines (\ newline) joined, runs of blanks folded
 * to one space and # comments removed; it counts lines in lineno (ERRORS.C) for messages.
 * tellin() and openat() let PARSE.C leave a makefile for an !include and come back. */
#include <io.h>
#include "MAKE.H"

#define BUFSIZE		0x400
#define CTRL_Z		0x1A

int fdin;
char *bufend;			/* the end of what is in inbuffer */
char *inptr;			/* the next character in inbuffer */
char inbuffer[BUFSIZE];

/* opens a makefile for nextch(); 0 when it does not exist */
int pascal openfile(char *name)
{
	register int fd;

	fd = _open(name, 0);
	if (fd < 0)
		return 0;
	fdin = fd;
	bufend = inbuffer;
	inptr = inbuffer;
	return 1;
}

/* the file position of the next character */
long tellin(void)
{
	return lseek(fdin, 0L, 1) - (bufend - inptr);
}

/* opens a makefile again at a position tellin() gave */
int pascal openat(char *name, long pos)
{
	register int fd;

	fd = _open(name, 0);
	if (fd < 0)
		return 0;
	fdin = fd;
	bufend = inbuffer;
	inptr = inbuffer;
	lseek(fd, pos, 0);
	return 1;
}

void closein(void)	/* closes the makefile being read */
{
	_close(fdin);
}

/* puts back the character nextch() gave last */
void pascal unget(int c)
{
	if (c == -1)
		return;
	/* bug: only one character is safe. When c was the first in inbuffer, nextch() puts it back and
	 * returns a blank or \, and putting that back too leaves inptr before inbuffer. */
	inptr--;
	if (c == '\n')
		lineno--;
}

/* the next character, without \r; ^Z or the end of the file is -1 */
int rawch(void)
{
	register int c;

	do {
		if (inptr >= bufend) {
			c = _read(fdin, inbuffer, BUFSIZE);
			if (c <= 0)
				return -1;
			bufend = inbuffer + c;
			inptr = inbuffer;
		}
		c = *inptr++;
	} while (c == '\r');
	if (c == '\n')
		lineno++;
	else if (c == CTRL_Z)
		return -1;
	return c;
}

/* the next character for the parser (see the top of the file) */
int nextch(void)
{
	register int c;

again:
	c = rawch();
	if (c == '\\') {
		c = rawch();
		if (c == '?')
			return c;
		if (c == '\n')
			goto again;
		if (c == '\\')
			return c;
		unget(c);
		return '\\';
	}
	if (c == ' ' || c == '\t' || c == '\v' || c == '\f') {
		do
			c = rawch();
		while (c == ' ' || c == '\v' || c == '\f' || c == '\t');
		if (c != '#') {
			unget(c);
			return ' ';
		}
		while (c && c != '\n')		/* bug: never ends at the end of the file (-1) */
			c = rawch();
	} else if (c == '#')
		while (c && c != '\n' && c != -1)
			c = rawch();
	return c;
}
