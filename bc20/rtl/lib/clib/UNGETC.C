/* opts: -B -Tm2 -O -Z */
/* UNGETC.C: ungetc(), and _Nungetc(), the same by a near call */
#include <stdio.h>
#include <_asm.h>
#include <_io.h>

#undef ungetc

NEAR_ENTRY(__Nungetc)
/* puts c back in fp's buffer for the next read; c, or EOF when it is EOF or fp is being written */
int ungetc(int c, FILE *fp)
{
	if (c != EOF) {
		if (fp->level < 0)
			return EOF;
		fp->flags &= ~_F_EOF;
		if (++fp->level > 1)
			return *--fp->curp = c;
		fp->curp = &fp->hold;
		return fp->hold = c;
	}
	return c;
}
