/* tdw: seg002_16DA */
/* opts: -mm -O -d */
/* tdw bc30: seg006_042E */
/* tprofw bc30: seg008_159E */
/* WINMAIN.C: Windows starts the debugger here. It has the place of MAIN.C, whose overlays Windows does not need */
#ifdef BC30					/* match: before TASKS.H, for the order of the variables */
#include "WINSELF.H"
#include "PROGRAM.H"
#endif
#include "TASKS.H"
#include "CONFIG.H"
#include "PROGRAM.H"
#include "BREAKS.H"
#include "RUN.H"
#include "LOADPROG.H"
#include "WINAPI.H"
#include "WINDEBUG.H"
#include "WINSELF.H"
#ifdef PROFILER
#include "COLLECT.H"
#endif

#define MOST_ARGUMENTS	32
#define LINE_LENGTH	128

char linkOpen = 0;			/* there is no other machine; what is left of ../td/src still asks */
#ifndef PROFILER			/* there it lies with WINMISC.C's variables */
HANDLE ownHandle;			/* the debugger's own, from Windows */
#endif
taskState atEnd;			/* where quit() jumps */

/* takes the command line apart for runDebugger(). quit() comes back to the setjmp() with the exit code + 1.
   bug (read, not run): a command line of 32 words or more (127 characters have room for 64) writes past argv[] */
int far pascal WinMain(HANDLE instance, HANDLE before, char far *line, int show)
{
	int code;
	int argc;
	char copy[LINE_LENGTH];
	char *argv[MOST_ARGUMENTS];
	char **p = argv;
	char *q;

	argc = 1;
#if defined(BC30) && !defined(PROFILER)
	AnsiToOem(line, line);
#endif
	ownHandle = instance;
	*p++ = "";				/* the program's name is not in LINE */
	q = copy;
	while ((*q++ = *line++) != 0)
		;
	for (q = strtok(copy, " "); q; q = strtok(0, " ")) {
		*p++ = q;
		argc++;
	}
	enterWindows();
	if ((code = setjmp(&atEnd)) != 0) {
		leaveWindows();
		programState = PS_NONE;
		freeProgram();
#ifdef BC30
		unloadVideoDll();
#endif
		return code - 1;
	}
#ifdef PROFILER
	ownSP = _SP;
#endif
	runDebugger(argc, argv);
}
