/* opts: -B -Tm2 -O -Z */
/* ROTR.C: _rotr() */
#include <stdlib.h>
#undef _rotr			/* 3.0's header has it as a macro for the compiler's own */

/* value rotated right by count bits */
unsigned _rotr(unsigned value, int count)
{
	asm	mov	ax, value
	asm	mov	cx, count
	asm	ror	ax, cl
	return _AX;
}
