/* in 3.0: 74 at 1B20 */
/* cc in 3.0: BC20 */
/* opts in 3.0: -mm -p -O -Z */
/* HIDEMOUS.C: hides the mouse pointer while much is drawn. The functions for the screen would hide and show it each time; without a mouse
   they do not */
#include <dos.h>

#define SHOW_POINTER	1		/* INT 33h, AX */
#define HIDE_POINTER	2

extern char mousePresent;
static char hadMouse = 0;		/* mousePresent, while it is 0 here */

void far takeMouseAway(void)
{
	if (mousePresent) {
		hadMouse = mousePresent;
		mousePresent = 0;
		_AX = HIDE_POINTER;
		geninterrupt(0x33);
	}
}

void far bringMouseBack(void)
{
	if (hadMouse) {
		mousePresent = hadMouse;
		_AX = SHOW_POINTER;
		geninterrupt(0x33);
	}
}
