/* opts: -B -Tm2 -O -Z */
/* SETFTIME.C: setftime() */
#include <io.h>
#include <_asm.h>
#include <_io.h>

/* sets the time and date of an open file from *ftimep; 0, or -1 with errno set */
int setftime(int handle, struct ftime *ftimep)
{
	asm	mov	ax, 5701h
	asm	mov	bx, handle
	asm	LES_	di, ftimep
	asm	mov	cx, ES_ [di]
	asm	mov	dx, ES_ [di + 2]
	asm	int	21h
	asm	jc	failed
	return 0;
failed:
	return __IOerror(_AX);
}
