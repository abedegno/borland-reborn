/* RUNNING.H: the runs of the program, and what is shown when it stops: RUNNING.C (seg004) */
#ifndef RUNNING_H
#define RUNNING_H

#include "RUN.H"

/* RUN.H declares getPsp() 0004, setPsp() 0021, switchPsp() 004D, runProgram() 0197, stateText() 01B6,
   showStatus() 01DB and canRunFreely() 0472, which Turbo Debugger has too */
extern int runsWanted;			/* 155Ch: how often the program is to run */
extern int finishedRunTotal;			/* 6D62h */
extern char hasStartedProgram;			/* 6D6Ah: the program has been started, and has not ended yet */
extern char lastModeUsed;			/* 6E3Fh: profileMode when the program was let go on (MODE_) */
int far askToReload(void);		/* 0065: the program has ended; 1 when it is loaded again */
void far pascal setProfileMode(int mode);	/* 020D: MODE_; clears the counters */
void far pascal stopForUser(int state);	/* 0229: the program has stopped, PS_: shows the results; does not return */
int far runNumber(void);		/* 0442: of the present run, from 1 */
int far betweenRuns(void);		/* 044F: no run is unfinished (inferred; nothing calls it) */
void far forgetRun(void);		/* 048F */

/* why the program has stopped, for stopForUser(): these reasons are the profiler's own. PROGRAM.H has the others, PS_ */
#define PS_NO_AREA	3		/* PS_BREAKPOINT: one that is not the profiler's */
#define PS_FULL		6		/* no memory for the paths of callers. In TD PS_RUNNING */
#define PS_NO_CALL	10		/* PS_BREAK_KEY2: the program cannot be followed: "Unable to determine procedure type" */

#endif
