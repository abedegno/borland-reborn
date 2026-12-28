/* opts: -O -Z */
/* POKE.C: poke() and pokeb() as functions; DOS.H has them as macros too. */
#include <dos.h>
#undef poke
#undef pokeb

void poke(unsigned segment, unsigned offset, int value)	/* sets the word at segment:offset */
{
	*(int far *)MK_FP(segment, offset) = value;
}

void pokeb(unsigned segment, unsigned offset, char value)	/* sets the byte at segment:offset */
{
	*(char far *)MK_FP(segment, offset) = value;
}
