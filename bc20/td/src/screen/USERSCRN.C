/* target: ovr186 */
/* tprof: ovr100 */
/* td286: seg066 */
/* td286 bc30: seg070 */
/* tdw: seg020_1F6E */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr109 */
/* tdw bc30: seg025_043C */
/* tprofw bc30: seg020_0000 */
/* td bc30: ovr196 */
/* USERSCRN.C: "User screen" of the Window menu: shows the program's screen until a key is pressed. It only beeps when the program
   has a screen of its own to look at, on another machine or another monitor, or when the screens are not swapped */
#include "MOUSE.H"
#include "COMMANDS.H"
#include "REMOTE.H"

/* the 0 is for the menus */
int far showUserScreen(void)
{
#ifdef TDW
	if (screenSwapping == SWAP_NONE || displayMode == DISPLAY_TWO)
#else
	if (linkOpen || screenSwapping == SWAP_NONE || displayMode == DISPLAY_TWO)
#endif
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
