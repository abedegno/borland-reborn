/* opts: -O -Z */
/* PEEK.C: peek() and peekb() as functions; DOS.H has them as macros too. */
#include <dos.h>
#undef peek
#undef peekb

int peek(unsigned segment, unsigned offset)	/* the word at segment:offset */
{
	return *(int far *)MK_FP(segment, offset);
}

char peekb(unsigned segment, unsigned offset)	/* the byte at segment:offset */
{
	return *(char far *)MK_FP(segment, offset);
}
