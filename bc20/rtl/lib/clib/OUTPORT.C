/* opts: -B -Tm2 -O -Z */
/* OUTPORT.C: outport() and outportb() */
#include <dos.h>
#undef outportb				/* the header has it as a macro */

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
