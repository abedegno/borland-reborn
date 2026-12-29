/* IDEMAIN.H: the start of the IDE, and the commands that compile and make (01E9) */
#ifndef IDEMAIN_H
#define IDEMAIN_H

#define DONE		(-92)		/* what a command returns when there is nothing more to do */

/* ---- IDEMAIN.C */
extern int batchMode;			/* the command line's /m or /b, or 0 */
#define MAKE_ONLY	1
#define BUILD_ONLY	2
extern int dualMonitor;			/* /d */
extern char firstFile[];		/* " ", or the first file of the project */
extern char exeFile[], objectFile[];	/* names for the Compile menu, with the drive */
extern char askedProject[];		/* the command line's */
extern unsigned askedFiles;		/* handle of the command line's files, one text behind the other, or 0 */
extern char sourceFile[];		/* the file being compiled */
extern char ideDirectory[];		/* where BC.EXE is */
extern long extendedMemory, expandedMemory;	/* what the heap got */

extern int showMessageWindow(void);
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

#endif
