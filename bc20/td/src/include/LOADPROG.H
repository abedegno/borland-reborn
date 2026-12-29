/* LOADPROG.H: loading a program: LOADPROG.C (ovr155), LOADUI.C (ovr132), without a program NOPROG.C (ovr090), and putting its symbol
   table away TABLESET.C (ovr189) */
#ifndef LOADPROG_H
#define LOADPROG_H

#include "PROGRAM.H"
#include "SYMTAB.H"

/* ---- loading (LOADPROG.C, ovr155) */
#define LOAD_FAILED	-1		/* answers of target->load(), besides 0 and the numbers of DOS's errors */
#define LOAD_IN_DLL	-2		/* the program on the other machine has stopped in the start-up code of a DLL */
#define LOAD_GONE	-3		/* inferred: there is no program there any more */
#define LOADED		-1		/* answer of loadCommandLine() and reloadProgram(), besides the numbers of messages */
int far loadRemote(char *name, char *arguments, unsigned *psp);
int far execProgram(char *name, char *arguments, unsigned *psp);
int far pascal loadCommandLine(char *command);
int far reloadProgram(void);
extern char stoppedInDll;		/* 9D06h: the last load answered LOAD_IN_DLL */
extern char startStage;			/* 9794h */
#define START_NORMAL	0
#define START_ON_THE_WAY 1		/* the program runs to the start of its own source */
#define START_IN_DLL	2		/* it has stopped in a DLL that has symbols */
#define START_IN_DLL_ONLY 3		/* or in one that has none */
int far pascal exec(char *name, void *block);	/* DOS's function 4B01h: loads and does not run. -1 with errno */
void far programTerminated(void);	/* INT 22h: where the program ends */

/* ---- loading as the user sees it (LOADUI.C, ovr132) */
int far pascal reloadAndRun(int stage);
int far loadOther(char *command);
int far askForProgram(void);
#ifdef PROFILER
#define startAgain	restartProgramNow	/* ROUTWIN.C has two of these functions under other names */
#endif
int far startAgain(void);
void far pascal showNewProgram(int isNew);
void far runToStart(void);
#ifdef PROFILER
#define sayWhatFailed explainWhyFailed	/* its name there has to fit another order of the stubs */
#endif
void far pascal sayWhatFailed(int number);

extern char startingUp;			/* 1FA6h: the screen has not been drawn yet */
extern char statusToShow;		/* 89F0h: the reason for the stop is to be shown before the next key */

/* ---- without a program (NOPROG.C, ovr090) */
void far startWithoutProgram(void);
void far makeRemotePsp(void);
void far makeProgramPsp(void);
void far noProgram(void);
extern void far *currentDta;		/* 9D02h: where DOS writes for the program */

/* ---- the current symbol table, put away and taken again (TABLESET.C, ovr189). Nothing calls these */
typedef struct {
	symbolTables tables;
	debugHeader info;
	char more[32];			/* debugExtra, with what a newer version may have behind it */
	char *program;
} savedTable;
typedef struct { char bytes[32]; } savedMore;
void far putTableAway(savedTable **to, char *program);
void far useSavedTable(savedTable *t);
void far forgetSavedTable(savedTable *t);

#endif
