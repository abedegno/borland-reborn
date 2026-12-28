/* opts: -B -Tm2 -O -Z */
/* RENAME.C: rename() */
#include <stdio.h>
#include <_asm.h>
#include <_io.h>

/* renames oldname to newname; 0, or -1 with errno set */
int rename(const char *oldname, const char *newname)
{
#if LDATA
	asm	push	ds
#else
	_ES = _DS;
#endif
	asm	mov	ah, 56h
	asm	LDS_	dx, oldname
	asm	LES_	di, newname
	asm	int	21h
	POP_DS
	asm	jc	failed
	return 0;
failed:
	return __IOerror(_AX);
}
