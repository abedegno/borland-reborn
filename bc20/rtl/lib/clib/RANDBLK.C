/* opts: -B -Tm2 -O -Z */
/* RANDBLK.C: randbrd() and randbwr() */
#include <dos.h>
#include <_clib4.h>

/* reads rcnt records from the file of fcb to the disk transfer area; DOS's status, 0 when all went well */
int randbrd(struct fcb *fcb, int rcnt)
{
	PUSH_DS
	asm	mov	ah, 27h
	asm	mov	cx, rcnt
	asm	LDS_	dx, fcb
	asm	int	21h
	asm	cbw
	POP_DS
	return _AX;
}

/* writes rcnt records from the disk transfer area to the file of fcb; DOS's status, 0 when all went well */
int randbwr(struct fcb *fcb, int rcnt)
{
	PUSH_DS
	asm	mov	ah, 28h
	asm	mov	cx, rcnt
	asm	LDS_	dx, fcb
	asm	int	21h
	asm	cbw
	POP_DS
	return _AX;
}
