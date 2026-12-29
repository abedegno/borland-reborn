/* tprof: seg018 */
/* opts: -mm -O -d -Y -Z */
/* LEAVE.C: the end of the profiler. Turbo Debugger has the same functions in RESIDENT.C, with much more around them */
#include "TOOLS.H"
#include "TASKS.H"
#include "SYMBOLS.H"
#include "DIALOG.H"
#include "WINDOWS.H"
#include "P1.H"
#include "P3.H"

void far noFiles(void);

void (far *_exitopen)(void) = noFiles;	/* 46E2h: the library puts the routine that closes the files here */

/* the command that ends the profiler */
void far leave(void)
{
	saveAreasNow();
	cleanUp();
	__OvrExit();
	quit(0);
}

void far noFiles(void)
{
}

void far quit(register int code)
{
	(*_exitopen)();
	_exit(code);
}
