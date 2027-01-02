/* IDEMAIN.H: the start of the IDE, and the commands that compile and make */
#ifndef IDEMAIN_H
#define IDEMAIN_H

#ifdef BC30
#define DONE		(-89)		/* what a command returns when there is nothing more to do */
#else
#define DONE		(-92)
#endif
#define STOPPED		0x7FFF		/* compileFile(): an error ended it */

/* ---- IDEMAIN.C */
extern int batchMode;			/* the command line's /m or /b, or 0 */
#define MAKE_ONLY	1
#define BUILD_ONLY	2
extern int dualMonitor;			/* /d */
extern char firstFile[];		/* " ", or the first file that was compiled */
extern unsigned commandArguments;	/* handle of the command line's files, one text behind the other, or 0 */
extern char givenFile[];		/* the command line's project; later, a project name that has no items */
extern char targetMade[], objName[];	/* the .EXE and .OBJ files that the commands make, with the drive; or empty */
#ifdef BC30
#define runningJob	COMPILER_USE
#endif
#if !defined(BC30) || !defined(COMPILING)	/* IDE.H has declared it */
extern int runningJob;			/* the compiler's COMPILER_USE: 0 none, or one of these */
#endif
#define COMPILE_JOB	1
#define LINK_JOB	2
#define EVALUATE_JOB	3		/* one expression, for the debugger */
#define JOB	(*(unsigned char *)&runningJob)	/* as the compiler's files see it. MEMORY.C compares the whole word */
extern char currentFile[];		/* the file that is being compiled */
extern char systemPath[];		/* where BC.EXE is */

/* ---- IDESTATE.C */
extern long extendedMemory, expandedMemory;	/* what the heap got */
extern char chosenDirectory[];			/* nothing in the program reads it */

extern int removeMessages(void);
extern void takeOptions(void);
extern int compileFile(char *name);
#ifdef BC30
extern int translateFile(char *name, int why);
#define TO_TRANSLATE	0
#define TO_IMPLIB	1			/* makes the import library of the DLL */
#define TO_BIND		2			/* puts the resources into the program */
#define TO_LIBRARY	3			/* puts the object files into a library */
#else
extern int translateFile(char *name);
#endif
extern char *programSource(char *to);
extern void nameResults(void);
extern int buildAll(void);
extern int makeProgram(void);
extern int linkProgram(void);
extern int compileOnTop(void);
extern int makeAndRun(int how);

extern int lcdColours;				/* /l */
extern char sourceDirectories[];			/* /n */
extern void leaveForGood(int code);		/* STARTUP.C */

#endif
