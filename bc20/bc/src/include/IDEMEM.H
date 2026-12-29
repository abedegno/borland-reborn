/* IDEMEM.H: the program's memory, its start and end, and the change to another program and back (02EE) */
#ifndef IDEMEM_H
#define IDEMEM_H

/* runProgram's flags */
#define RUN_NOW		1		/* else it is loaded for the debugger */
#define SAME_SCREEN	2		/* leave the IDE's screen */
#define DOS_SHELL	4		/* tells how to come back; Ctrl-Break stays the IDE's */

/* ---- MEMORY.C */
extern char swapDiskName[];		/* a second swap file, when main() has put a drive in */
extern char ideOwner, keptOwner;	/* owners of heap blocks */
extern int openEvaluator(void);
extern void closeEvaluator(void);
extern void installEmulatorVector(void);
extern void restoreEmulatorVector(void);
extern void leaveScreen(int toUserScreen);
extern void restoreSystem(void);
extern void leaveIde(int toUserScreen);
extern void showTextTroubles(int troubles);
extern void initMemory(char far *program);
extern void endIde(int code);
extern unsigned setProgramTop(unsigned top);
extern void giveMemory(unsigned size, int flags);
extern void takeMemory(void);
extern int runProgram(char near *program, char near *arguments, int flags, int kilobytes);

extern void afterHeap(void);			/* 0596:44B2: does nothing */

#endif
