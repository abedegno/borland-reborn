/* LOADPROG.H: loading a program: LOADPROG.C, OPENPROG.C, without a program NOPROG.C, and putting its symbol
   table away TABLESET.C */
#ifndef LOADPROG_H
#define LOADPROG_H

#include "TDWNAMES.H"
#include "PROGRAM.H"
#include "SYMTAB.H"

/* ---- loading (LOADPROG.C) */
#define LOAD_FAILED	-1		/* answers of target->load(), besides 0 and the numbers of DOS's errors */
#define LOAD_IN_DLL	-2		/* the Windows program, here or on the other machine, has stopped in the start-up code of a DLL */
#define LOAD_GONE	-3		/* there is no program there any more: Windows loaded no module with its name (DEBUG.C of ../tdw) */
#define LOAD_NO_ROOM	6		/* there is too little memory for the program */
#define LOADED		-1		/* answer of loadCommandLine() and reloadProgram(), besides the numbers of messages */
int far pascal loadCommandLine(char *command);
int far reloadProgram(void);
int far loadRemote(char *name, char *arguments, unsigned *psp);
int far execProgram(char *name, char *arguments, unsigned *psp);
extern char startStage;
#if defined(BC30) && defined(TDW) && !defined(PROFILER)
extern char reloadingPart;		/* RUN.H. match: here, for the order of the variables */
#endif
#define START_NORMAL	0
#define START_ON_THE_WAY 1		/* the program runs to the start of its own source */
#define START_IN_DLL	2		/* it has stopped in a DLL that has symbols */
#define START_IN_DLL_ONLY 3		/* or in one that has none */
int far pascal exec(char *name, void *block);	/* DOS loads the program, but does not run it. -1 with errno */
void far programTerminated(void);	/* INT 22h: where the program ends */

/* ---- loading as the user sees it (OPENPROG.C) */
#ifdef PROFILER
#define sayWhatFailed explainWhyFailed	/* its name there has to fit another order of the stubs */
#endif
void far pascal sayWhatFailed(int number);
void far pascal showNewProgram(int isNew);
int far pascal reloadAndRun(int stage);
void far runToStart(void);
#ifndef IN_ROUTWIN			/* match: ROUTWIN.C declares them otherwise, for the order of its stubs */
int far loadOther(char *command);
#endif
int far askForProgram(void);
#ifdef PROFILER
#define startAgain	restartProgramNow	/* ROUTWIN.C has two of these functions under other names */
#endif
#ifndef IN_ROUTWIN
int far startAgain(void);
#endif

extern char startingUp;			/* the screen has not been drawn yet */
extern char statusToShow;		/* the reason for the stop is to be shown before the next key */

/* ---- without a program (NOPROG.C) */
void far noProgram(void);
void far startWithoutProgram(void);
void far makeRemotePsp(void);
void far makeProgramPsp(void);
extern void far *currentDta;		/* where DOS writes for the program */

/* ---- the current symbol table, put away and taken again (TABLESET.C). Nothing calls these */
typedef struct {
	symbolTables tables;
	debugHeader info;
	char more[sizeof(debugExtension)];	/* debugExtra */
#ifdef TDW
	tableBlock *blocks[TABLES];		/* tableBlocks */
#endif
	char *program;
#if defined(BC30) && !defined(TD286)
	char sorting;				/* SORTING_: the task had not come to its end */
#ifdef PROFILER
	void *profile;				/* what the profiler has for each table, but only in Windows: the areas, */
	list *areasRequests;			/* what the user has asked for, */
	unsigned far *globalModules;			/* and the module of each global symbol */
#endif
#endif
} savedTable;
typedef struct { char bytes[sizeof(debugExtension)]; } savedMore;
#if defined(BC30) && !defined(TD286)
#define TABLE_FAR	far		/* from 3.0 on they are in far memory */
#else
#define TABLE_FAR
#endif
void far putTableAway(savedTable TABLE_FAR **to, char *program);
void far useSavedTable(savedTable TABLE_FAR *t);
void far forgetSavedTable(savedTable TABLE_FAR *t);
#if defined(BC30) && !defined(TD286)
extern savedTable TABLE_FAR *currentTable;	/* the one that is in use, or 0 */
savedTable TABLE_FAR * far nextTable(void);	/* DLLS.C: the next one of the modules after firstTable(), or 0 */
#endif

#endif
