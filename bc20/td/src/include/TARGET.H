/* TARGET.H: how the debugger gets at the program, by where that runs (EMPTY.C) */
#ifndef TARGET_H
#define TARGET_H

#include "TD.H"

typedef struct {
	unsigned char (far *readPortByte)(int port);
	void (far *writePortByte)(int port, unsigned char value);
	int (far *readPortWord)(int port);
	void (far *writePortWord)(int port, int value);
	void (far *endProgram)(void);			/* and give its memory back */
	void (far *makePsp)(void);
	int (far *load)(char *name, char *arguments, unsigned *psp);	/* LOAD_ or a number of DOS */
	void (far pascal *hookOverlays)(void far *hook);	/* watch what its overlays do */
	void (far *goOn)(void);				/* let it run */
	char (far pascal *readByte)(address *from);
	void (far pascal *writeByte)(address *to, char c);
	/* these two take far pointers: Turbo Debugger 286 shows that DUMPCMDS.C makes one of each address with MK_FP() */
	void (far pascal *fillMemory)(void far *to, char c, int n);
	void (far pascal *moveMemory)(void far *to, void far *from, int n);
	int (far pascal *loadMemory)(int file, address to, long n);	/* 1, or -1 when the file does not have as much */
	int (far pascal *storeMemory)(int file, address from, long n);	/* 1, or -1 when the disk is full */
#ifdef PROFILER
	void (far *unused[3])(void);			/* emptyFunction() in all tables; no use was found */
#endif
} targetRoutines;
#ifdef TDW
/* DLLS.C: the blocks of memory, for localTarget */
void far pascal fillHere(address to, char c, int n);
void far pascal moveHere(address to, address from, int n);
int far pascal loadHere(int file, address to, long n);
int far pascal storeHere(int file, address from, long n);
#endif

extern targetRoutines *target;		/* CMDLINE.C sets it by the options */
extern targetRoutines localTarget;	/* a program on this machine, */
extern targetRoutines remoteTarget;	/* on the one that TDREMOTE serves, */
extern targetRoutines monitorTarget;	/* or under TD386 */

#endif
