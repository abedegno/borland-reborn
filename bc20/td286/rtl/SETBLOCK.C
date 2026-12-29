/* opts: -mm */
/* SETBLOCK.C: setblock() */
#include <dos.h>
#include <_io.h>

/* resizes the DOS memory block at segx to newsize paragraphs; -1, or with errno set the most it could be */
int setblock(unsigned segx, unsigned newsize)
{
	asm	mov	ah, 4Ah
	asm	mov	bx, newsize
	asm	mov	es, segx
	asm	int	21h
	asm	jc	failed
	return -1;
failed:
	asm	push	bx
	__IOerror(_AX);
	asm	pop	ax
	return _AX;
}
