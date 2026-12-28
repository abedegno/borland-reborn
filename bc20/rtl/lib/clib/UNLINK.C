/* opts: -B -Tm2 -O -Z */
/* UNLINK.C: unlink() */
#include <dos.h>
#include <_asm.h>
#include <_io.h>

/* deletes the file path; 0, or -1 with errno set */
int unlink(const char *path)
{
	PUSH_DS
	asm	mov	ah, 41h
	asm	LDS_	dx, path
	asm	int	21h
	POP_DS
	asm	jc	failed
	return 0;
failed:
	return __IOerror(_AX);
}
