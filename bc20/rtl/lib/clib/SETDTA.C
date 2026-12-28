/* opts: -B -Tm2 -O -Z */
/* SETDTA.C: setdta() */
#include <dos.h>

/* makes dta the disk transfer area */
void setdta(char far *dta)
{
	asm	push	ds
	asm	mov	ah, 1Ah
	asm	lds	dx, dta
	asm	int	21h
	asm	pop	ds
}
