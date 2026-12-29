/* CODEWIN.H: the CPU window: CODEWIN.C (ovr085). Not together with CPUWIN.H, which has Turbo Debugger's CPU window: some functions have
   the same names there, but other parameters */
#ifndef CODEWIN_H
#define CODEWIN_H

#include "WINDOWS.H"

/* In Turbo Debugger's CPU window of five panes only that of the code is left */
#define MIX_NO		0		/* only instructions: source lines where there is no name */
#define MIX_YES		1		/* the lines of the source, too */
#define MIX_BOTH	2		/* the line of the source instead of the instruction */
int far pascal instructionAddress(window *w, address *to);	/* 0F4C: of the selected line. Always 1 */
int far pascal showCodeAt(window *w, address *at);	/* 1322: always 1 */
int far pascal displayProgramInCpu(window *w);		/* 13B2: W shows where the program stands */
void far revealCpuWindow(void);				/* 13E7: opens it when there is none; it goes to the program */
void far followProgram(int always);			/* 140C: the lines are made anew when the program has another CS, or ALWAYS */
void far dropCpuTexts(void);				/* 144E: the names of places in the code are new */
int far pascal makeCpuWindow(address *code, place *size, int mixed);	/* 1524: MIXED: MIX_. SIZE 0: the usual one. CODE becomes
							   the address in the overlay's stub */
int far pascal howCpuIsMixed(window *w);			/* 164A: MIX_ */
void far moveCpuWindowTo(address *at);			/* 165D: when there is a CPU window */

#endif
