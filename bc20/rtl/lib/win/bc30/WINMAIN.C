/* opts: -O1 */
/* library: CWIN */
/* WINMAIN.C: the WinMain() of a program that has only main(). A program with its own does not get this one, nor
   EasyWin. */
#ifndef _RTLDLL                         /* the DLL has none: its library has this module empty */
#pragma inline
#include <windows.h>
#include <dos.h>
#include <stdlib.h>

int _Cdecl main(int argc, char **argv, char **env);

asm	extrn	__InitEasyWin:near	/* brings in EASYWIN, whose window opens when the program writes */

#pragma argsused
int PASCAL WinMain(HANDLE instance, HANDLE previous, LPSTR commandLine, int show)
{
    return main(_argc, _argv, environ);
}
#endif
