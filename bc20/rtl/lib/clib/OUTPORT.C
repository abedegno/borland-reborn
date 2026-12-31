/* opts: -B -Tm2 -O -Z */
/* OUTPORT.C: outport() and outportb() */
#include <dos.h>
#undef outportb				/* the header has them as macros */
#undef outpw
#undef outp

/* writes a word to a port and the next */
void outport(int portid, int value)
{
	asm	mov	dx, portid
	asm	mov	ax, value
	asm	out	dx, ax
}

/* writes a byte to a port */
void outportb(int portid, unsigned char value)
{
	asm	mov	dx, portid
	asm	mov	al, value
	asm	out	dx, al
}

#ifdef BC30				/* the same under Microsoft's names; both give the value back */
unsigned outpw(unsigned portid, unsigned value)
{
	asm	mov	dx, portid
	asm	mov	ax, value
	asm	out	dx, ax
	return _AX;
}

int outp(unsigned portid, int value)
{
	asm	mov	dx, portid
	asm	mov	al, byte ptr value
	asm	out	dx, al
	asm	xor	ah, ah
	return _AX;
}
#endif
