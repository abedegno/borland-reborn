/* opts: -B -Tm2 -O -Z */
/* REMOVE.C: remove() */
#include <stdio.h>
#include <_asm.h>
#include <_io.h>

/* deletes the file filename; 0, or -1 with errno set */
int remove(const char *filename)
{
	PUSH_DS
	asm	mov	ah, 41h
	asm	LDS_	dx, filename
	asm	int	21h
	POP_DS
	asm	jc	failed
	return 0;
failed:
	return __IOerror(_AX);
}
