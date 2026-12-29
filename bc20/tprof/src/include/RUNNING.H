/* RUNNING.H: the runs of the program, and what is shown when it stops: RUNNING.C */
#ifndef RUNNING_H
#define RUNNING_H

#include "RUN.H"

/* RUN.H declares getPsp(), setPsp(), switchPsp(), runProgram(), stateText(), showStatus() and
   canRunFreely(), which Turbo Debugger has too */
extern int runsWanted;			/* how often the program is to run */
extern int finishedRunTotal;
extern char hasStartedProgram;		/* the program has been started, and has not ended yet */
extern char lastModeUsed;		/* profileMode when the program was let go on (MODE_) */
int far askToReload(void);		/* the program has ended; 1 when it is loaded again */
void far pascal setProfileMode(int mode);	/* MODE_; clears the counters */
void far pascal stopForUser(int state);	/* the program has stopped, PS_: shows the results; does not return */
int far runNumber(void);		/* of the present run, from 1 */
int far betweenRuns(void);		/* 1 before the first run and after the last. Nothing calls it */
void far forgetRun(void);

/* why the program has stopped, for stopForUser(): these reasons are the profiler's own. PROGRAM.H has the others, PS_ */
#define PS_TOO_DEEP	2		/* the program is in more areas than COLLECT.C can keep: "Procedure stack overflow". In TD
					   PS_STEP */
#define PS_NO_AREA	3		/* PS_BREAKPOINT: one that is not the profiler's */
#define PS_FULL		6		/* no memory for the paths of callers. In TD PS_RUNNING */
#define PS_NO_CALL	10		/* PS_BREAK_KEY2: the program cannot be followed: "Unable to determine procedure type" */

#endif
