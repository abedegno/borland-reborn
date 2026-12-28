/* opts: -B -Tm2 -O -Z */
/* UNGETC.C: ungetc() */
#include <stdio.h>
#include <_clib4.h>

#undef ungetc

/* _Nungetc: ungetc() by a near call, for the library's own use in every model: it makes the return
 * address far where ungetc()'s is, and goes on into ungetc(), which must follow. BCC puts asm lines
 * outside functions in _DATA, hence the segment lines. */
asm	_DATA	ends
asm	_TEXT	segment
asm	public	__Nungetc
asm	__Nungetc	label	near
#if LCODE
asm	pop	ax
asm	push	cs
asm	push	ax
#endif
asm	_TEXT	ends
asm	_DATA	segment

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
