/* opts: -ms -O -Z -k- -y -d */
/* BREAK.C: Ctrl-Break and DOS's Ctrl-C do nothing while the installer runs */
#include <dos.h>

void interrupt (*oldint1b)();
int oldcbrk;			/* DOS's flag for Ctrl-Break */

/* the BIOS and DOS call these interrupts */
#define INT_BREAK	0x1b	/* Ctrl-Break was pressed */
#define INT_CTRLC	0x23	/* DOS has seen Ctrl-C */

void interrupt ignorebreak()
{
}

void catchbreak(void)
{
	oldcbrk = getcbrk();
	setcbrk(0);
	setvect(INT_CTRLC, ignorebreak);
	oldint1b = getvect(INT_BREAK);
	setvect(INT_BREAK, ignorebreak);
}

/* undo catchbreak() */
void releasebreak(void)
{
	setvect(INT_BREAK, oldint1b);
	setcbrk(oldcbrk);
}
