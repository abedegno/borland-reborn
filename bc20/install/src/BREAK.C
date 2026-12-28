/* opts: -ms -O -Z -k- -y -d */
/* BREAK.C: Ctrl-Break and DOS's Ctrl-C do nothing while the installer runs */
#include <dos.h>

void interrupt (*oldint1b)();
int oldcbrk;

void interrupt ignorebreak()
{
}

void catchbreak(void)
{
	oldcbrk = getcbrk();
	setcbrk(0);
	setvect(0x23, ignorebreak);
	oldint1b = getvect(0x1b);
	setvect(0x1b, ignorebreak);
}

void releasebreak(void)
{
	setvect(0x1b, oldint1b);
	setcbrk(oldcbrk);
}
