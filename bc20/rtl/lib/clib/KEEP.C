/* opts: -O -Z */
/* KEEP.C: keep() */
#include <dos.h>
#include <_process.h>

void _restorezero(void);		/* puts back the interrupt vectors the start-up code took */

void keep(unsigned char status, unsigned size)	/* ends the program but leaves its first size paragraphs in memory */
{
	_restorezero();
	_DX = size;
	_AL = status;
	_AH = 0x31;
	geninterrupt(0x21);
}
