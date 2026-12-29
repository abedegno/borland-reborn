/* IDEMAIN.H: the start of the IDE, and the commands that compile and make (01E9) */
#ifndef IDEMAIN_H
#define IDEMAIN_H

#define DONE		(-92)		/* what a command returns when there is nothing more to do */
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
extern int runningJob;			/* DS:8C04, the compiler's COMPILER_USE: 0 none, or one of these */
#define COMPILE_JOB	1
#define LINK_JOB	2
#define EVALUATE_JOB	3		/* one expression, for the debugger */
#define JOB	(*(unsigned char *)&runningJob)	/* as the compiler's files see it. MEMORY.C compares the whole word */
extern char currentFile[];		/* the file that is being compiled */
extern char systemPath[];		/* where BC.EXE is */

/* ---- IDESTATE.C */
extern long extendedMemory, expandedMemory;	/* DS:8AFA 8AFE: what the heap got */
extern char chosenDirectory[];			/* DS:8B02: nothing in the program reads it */

extern int removeMessages(void);
extern void takeOptions(void);
extern int compileFile(char *name);
extern int translateFile(char *name);
extern char *programSource(char *to);
extern void nameResults(void);
extern int buildAll(void);
extern int makeProgram(void);
extern int linkProgram(void);
extern int compileOnTop(void);
extern int makeAndRun(int how);

extern int lcdColours;				/* DS:9A86: /l */
extern char fileFromSwitch[];			/* DS:00C0: /n */
extern void leaveForGood(int code);		/* 123A:0162, STARTUP.C */

#endif
