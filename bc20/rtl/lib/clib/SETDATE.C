/* opts: -B -Tm2 -O -Z */
/* SETDATE.C: setdate() and settime() */
#include <dos.h>
#include <_clib4.h>

/* sets DOS's date from *datep */
void setdate(struct date *datep)
{
	asm	mov	ah, 2Bh
	asm	LES_	si, datep
	asm	mov	cx, ES_ [si]
	asm	mov	dx, ES_ [si + 2]
	asm	int	21h
}

/* sets DOS's time from *timep */
void settime(struct time *timep)
{
	asm	mov	ah, 2Dh
	asm	LES_	si, timep
	asm	mov	cx, ES_ [si]
	asm	mov	dx, ES_ [si + 2]
	asm	int	21h
}
