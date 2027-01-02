/* LOADPROG.H: loading a program, starting it and ending it */
#ifndef LOADPROG_H
#define LOADPROG_H

#ifdef BC30
#define DEBUG_PROGRAM_STATE	DEBUG_STATE	/* the compiler's name */
#endif
extern int DEBUG_PROGRAM_STATE;		/* what runs in the debugger */
#define PROGRAM_LOADED	2
#define PROGRAM_ENDED	3

extern unsigned debuggedPsp;		/* prefix of the debugged program, or 0 */

/* ---- LOADPROG.ASM */
extern void loadCommandLine(char far *arguments);
extern int loadProgram(char far *path);		/* 0; -2 not found, -4 not enough memory, -6 another error */
extern int startProgram(void);			/* to its end; its exit code */
extern unsigned startDebugging(void);		/* the paragraph of its first segment */
extern void endProgram(void);

#endif
