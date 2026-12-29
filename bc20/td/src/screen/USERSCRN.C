/* target: ovr186 */
/* tprof: ovr100 */
/* td286: seg066 */
/* opts: -mm -O -d -Y -Z */
/* USERSCRN.C: "User screen" of the Window menu: shows the program's screen until a key is pressed. It only beeps when the program
   has a screen of its own to look at, on another machine or another monitor, or when the screens are not swapped */
#include "MOUSE.H"
#include "COMMANDS.H"
#include "REMOTE.H"

/* the 0 is for the menus */
int far showUserScreen(void)
{
	if (linkOpen || screenSwapping == SWAP_NONE || displayMode == DISPLAY_TWO)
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
