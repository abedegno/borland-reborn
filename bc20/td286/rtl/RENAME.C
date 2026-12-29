/* opts: -mm */
/* RENAME.C: rename() */
#include <stdio.h>
#include <_io.h>

/* renames oldname to newname; 0, or -1 with errno set */
int rename(const char *oldname, const char *newname)
{
	asm	push	ds
	asm	pop	es
	asm	mov	ah, 56h
	asm	mov	dx, oldname
	asm	mov	di, newname
	asm	int	21h
	asm	jc	failed
	return 0;
failed:
	return __IOerror(_AX);
}
