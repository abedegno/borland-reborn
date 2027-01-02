/* IDEMEM.H: the program's memory, its start and end, and the change to another program and back */
#ifndef IDEMEM_H
#define IDEMEM_H

/* runProgram's flags */
#define RUN_NOW		1		/* else it is loaded for the debugger */
#define SAME_SCREEN	2		/* the IDE's screen stays; else the user's screen comes */
#define DOS_SHELL	4		/* tells how to come back; Ctrl-Break stays the IDE's */

/* giveMemory's flags */
#define GIVE_KEEP_OVERLAY 1		/* the heap's limit is the largest overlay and not 0: the IDE goes on working */
#define GIVE_KEEP_OWNED	2		/* the blocks of keptOwner stay in memory */

/* ---- MEMORY.C */
extern char swapDiskName[];		/* a second swap file, when main() has put a drive in */
extern char ideOwner, keptOwner;	/* owners of heap blocks */
extern int openEvaluator(void);
extern void closeEvaluator(void);
extern void installDispatchVector(void);
extern void restoreDispatchVector(void);
extern void leaveScreen(int toUserScreen);
extern void restoreSystem(void);
extern void leaveIde(int toUserScreen);
extern void showTextTroubles(int troubles);
#ifdef BC30
extern void initMemory(char far *program, unsigned kilobytes);	/* at most KILOBYTES of extended memory, or ANY_MEMORY */
#define ANY_MEMORY	0xFFFF
#else
extern void initMemory(char far *program);
#endif
extern void endIde(int code);
extern unsigned setProgramTop(unsigned top);
extern void giveMemory(unsigned size, int flags);
extern void takeMemory(void);
extern int runProgram(char *program, char *arguments, int flags, int kilobytes);

extern void afterHeap(void);			/* does nothing */
#ifdef BC30
extern void disconnectProgram(void);		/* RUNDEBUG.ASM: no program can ask the IDE any more */
#endif

#endif
