/* opts: -B -Tm2 -O -Z */
/* ROTR.C: _rotr() */
#include <stdlib.h>

/* value rotated right by count bits */
unsigned _rotr(unsigned value, int count)
{
	asm	mov	ax, value
	asm	mov	cx, count
	asm	ror	ax, cl
	return _AX;
}
