/* WINDEBUG.H: the debugged program, as WINDEBUG.DLL lets the debugger at it (DEBUG.C). The DOS debugger has the functions of
   REMOTE.H here, and WREMOTE does their work on the other machine: DEBUG.C is WREMOTE's source of that name in another form.
   The names are ours, from reading this code */
#ifndef WINDEBUG_H
#define WINDEBUG_H

#include "PROGRAM.H"

#define NO_PROCESS	(-1)		/* the module of a program that is still being loaded */

/* Loads the program and runs it to its start. NOTIFY is asked at a message (0) and at a question (1), as remoteConsole() is.
   0, or LOAD_FAILED, LOAD_IN_DLL, LOAD_GONE of LOADPROG.H; 6: there is not enough memory */
int far loadDebuggee(char *name, char *arguments, int (far *notify)(int what));
void far endDebuggee(void);
void far noDebuggee(void);			/* does nothing */
int far runDebuggee(void);			/* until it stops; the reason is PS_ of PROGRAM.H, or one of these. PS_EXCEPTION:
						   eventSegment is its number, and eventOffset the error code */
#define STOP_MODULE	0x17			/* a module was loaded */
#define STOP_MESSAGE	0x18			/* the program writes a text: eventSegment, eventOffset */
#define STOP_QUESTION	0x19			/* Windows wants an answer: answerWindows() */
void far answerWindows(int key);
extern unsigned eventSegment, eventOffset;
int far moduleSegment(int number, int module);	/* of segment NUMBER of a module; module 0: the program itself */

/* the program's memory, in words as far as that goes */
void far peekBlock(unsigned segment, unsigned offset, char *to, int length);
void far pokeBlock(unsigned segment, unsigned offset, char *from, int length);
unsigned far pascal lowSelector(unsigned segment);	/* DLLS.C: for a segment of the first megabyte */
unsigned far selectorIfAny(unsigned segment);		/* the same, and 0 where Windows has none */
extern int memoryMissing;				/* the last access has failed */
void far * far blockOfHandle(int handle, int isLocal);

int far programTask(void);

/* What LoadModule() wants; WINDEBUG.DLL passes it on. The debugger keeps the address in the same place at which the program stood
   when it had been loaded: programEntry. The two lie over each other in TDW.EXE; that it was one structure is inferred */
typedef struct {
	unsigned offset;			/* only of programEntry */
	unsigned environment;			/* here the block for LoadModule() begins */
	char far *arguments;
	int far *show;
	void far *reserved;
} loadParameters;
extern loadParameters parametersOfLoad;
#define programEntry	(*(address *)&parametersOfLoad)

#endif
