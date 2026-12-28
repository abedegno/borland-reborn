/* opts: -B -Tm2 -O -Z */
/* ROTL.C: _rotl() */
#include <stdlib.h>

/* value rotated left by count bits */
unsigned _rotl(unsigned value, int count)
{
	asm	mov	ax, value
	asm	mov	cx, count
	asm	rol	ax, cl
	return _AX;
}
