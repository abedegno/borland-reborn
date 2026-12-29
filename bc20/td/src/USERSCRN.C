/* target: ovr186 */
/* tprof: ovr100 */
/* td286: seg066 */
/* opts: -mm -O -d -Y -Z */
/* USERSCRN.C: the command that shows the program's screen */
#include "MOUSE.H"
#include "COMMANDS.H"
#include "REMOTE.H"

int far showUserScreen(void)
{
	if (linkOpen || screenSwapping == 0 || displayMode == 0)
		shortBeep();
	else {
		hideMouse();
		saveOwnScreen();
		showProgramScreen();
		waitForKey();
		showOwnScreen();
		showMouse();
	}
	return 0;
}
