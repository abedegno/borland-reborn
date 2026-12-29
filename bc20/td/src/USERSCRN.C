/* target: ovr186 */
/* opts: -mm -O -d -Y -Z */
/* USERSCRN.C: the command that shows the program's screen */
#include "TD.H"

extern char programLoaded, screenSwapping, displayMode;

int far showUserScreen(void)
{
	if (programLoaded || screenSwapping == 0 || displayMode == 0)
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
