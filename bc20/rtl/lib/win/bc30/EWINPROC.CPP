/* opts: -O1 */
/* library: CWIN */
/* EWINPROC.CPP: starts and ends EasyWin with the program */
extern "C" {
extern unsigned _hInstance, _hPrev;     /* what C0W keeps of WinMain's arguments */
extern int _cmdShow;
}
#include <_easywin.h>

extern "C" {
/* a program that has its own WinMain calls this to get EasyWin's window */
void _InitEasyWin(void)
{
    __InitEasyWin();
}
}

static void far ExitEasyWin(void)
{
    __ExitEasyWin();
}
#pragma exit ExitEasyWin 20

static void CreateEasyWin(void)
{
    __hInstance = _hInstance;
    __hPrev = _hPrev;
    __cmdShow = _cmdShow;
    __CreateEasyWin();
}
#pragma startup CreateEasyWin 20
