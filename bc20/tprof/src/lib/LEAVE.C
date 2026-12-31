/* tprof: seg018 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg022 */
/* tprofw bc30: seg020_0044 */
/* LEAVE.C: the end of the profiler. Turbo Debugger has the same functions in RESIDENT.C, with much more around them */
#include "AREAWIN.H"
#include "TASKS.H"
#include "TOOLS.H"
#ifdef TDW
#include "WINSELF.H"
#endif

#ifndef TDW
void (far *_exitopen)(void) = noFiles;	/* the library puts the routine that closes the files here */
#endif

/* the command that ends the profiler */
void far leave(void)
{
	saveAreasNow();
	cleanUp();
#ifndef TDW
	__OvrExit();
#endif
	quit(0);
}

#ifdef TDW
/* ends the profiler: back into WinMain(), which returns CODE to Windows */
void far quit(int code)
{
	endConversation();
	longjmp(&atEnd, code + 1);
}
#else
void far noFiles(void)
{
}

void far quit(int code)
{
	(*_exitopen)();
	_exit(code);
}
#endif
