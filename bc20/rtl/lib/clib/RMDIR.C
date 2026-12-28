/* opts: -B -Tm2 -O -Z */
/* RMDIR.C: rmdir() */
#include <dir.h>
#include <_asm.h>
#include <_io.h>

/* removes the empty directory path; 0, or -1 with errno set */
int rmdir(const char *path)
{
	PUSH_DS
	asm	mov	ah, 3Ah
	asm	LDS_	dx, path
	asm	int	21h
	POP_DS
	asm	jc	failed
	return 0;
failed:
	return __IOerror(_AX);
}
