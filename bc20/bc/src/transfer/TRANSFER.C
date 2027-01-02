/* target: ovr188 */
/* opts: -mm -p -Y -O -Z -d -y -zRTRANSFER_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* in 3.0: 99 at 0000 */
/* opts in 3.0: -mm -zRTRANSFER_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* TRANSFER.C: the programs of the system menu, as the IDE comes; Options|Transfer changes them */
#include "TRANSFER.H"

transferProgram transferPrograms[] = {
	{ 0, "~GREP", "grep", "-n+ $MEM(64) $NOSWAP $PROMPT $CAP MSG(GREP2MSG)void *.c ", SHIFT_F2 },
	{ TRANSLATOR, "~Turbo Assembler", "TASM", "/MX /ZI /O $TASM", SHIFT_F3 },
#ifdef TC101
	{ 0, "Turbo ~Debugger", "td", " $EXENAME", SHIFT_F4 },
	{ 0, "Turbo ~Profiler", "tprof", " $EXENAME", SHIFT_F5 },
#else
	{ 0, "Turbo ~Debugger", "td", "$EXENAME", SHIFT_F4 },
	{ 0, "Turbo ~Profiler", "tprof", "$EXENAME", SHIFT_F5 },
#endif
#ifndef TC101
	{ TRANSLATOR, "R~esource Compiler", "RC", "$RC", SHIFT_F6 },
	{ TRANSLATOR, "~Import Librarian", "IMPLIB", "$IMPLIB", SHIFT_F7 },
#endif
	LAST_PROGRAM
};
