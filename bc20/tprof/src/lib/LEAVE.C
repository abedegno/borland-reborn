/* tprof: seg018 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg022 */
/* LEAVE.C: the end of the profiler. Turbo Debugger has the same functions in RESIDENT.C, with much more around them */
#include "AREAWIN.H"
#include "TASKS.H"
#include "TOOLS.H"

void (far *_exitopen)(void) = noFiles;	/* the library puts the routine that closes the files here */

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

void far quit(int code)
{
	(*_exitopen)();
	_exit(code);
}
