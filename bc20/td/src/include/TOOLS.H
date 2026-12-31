/* TOOLS.H: small tools: questions to DOS, Windows and the user (TOOLS.C), the end of the debugger (RESIDENT.C) and
   hexadecimal numbers (HEXTOOLS.C) */
#ifndef TOOLS_H
#define TOOLS_H

#include "TD.H"

void far restoreScreens(void);
void far cleanUp(void);				/* undoes all that the debugger has done to the computer */
void far fatal(char *format, ...);		/* ends the debugger with a message, as for printf() */
int far askYesOrNo(void);			/* waits for the key: 1 for y, 0 for n, -1 for Esc */
int far askRetry(int ax);			/* an error of a disk or a device, for INT 24h: 1 to try again */
int far keepRunning(void);
int far runShell(char *command);		/* COMMAND.COM, with one command or, for 0, until EXIT; -1 when it does not start */
void far pascal setSearchDirectory(char *name);
#ifdef TD286
char far * far realBreakFlag(void);	/* ../td286/src/REALPART.C */
#define ctrlBreakHit	(*realBreakFlag())	/* the flag is in real memory, where the handlers of the part in real mode see it */
#else
extern char ctrlBreakHit;		/* the user has pressed Ctrl-Break in the debugger */
#endif
extern char errorBoxRuns;		/* askRetry() runs */
void interrupt far breakHandler();	/* sets it */
void far failDosCall(int unused);

/* ---- a call of a routine by its number, which this debugger does not use: TOOLS.C tells more */
void far useNumberedCalls(void);
void far dropNumberedCalls(void);
#ifdef TD286
void far numberedCall(void);		/* ../td286/src/REALPART.C: does nothing */
#else
void interrupt numberedCall(void);	/* in the start-up module */
#endif
#ifdef TD286
#define hasNumberedCalls	callTableKnown	/* match: the name that puts it in its place there */
#endif
/* TOOLS.C has hasNumberedCalls; STARTUP.C declares it itself, because here the variable would get another address */

/* ---- programs of Windows, which run on another machine */
int far isWindows(void);			/* such a program is debugged */
int far debugsWindows(void);			/* the same, with a message when it is not */
int far isLoadedSegment(int segment);		/* it belongs to the program and not to Windows */
int far mayLeaveWindows(void);			/* 0: the program was stopped within Windows, and the user does not want to go on */
void far rememberDlls(void);			/* before the program is loaded again: the names of its modules */
int far dllNumber(char *name);			/* the place of a name in them, or 0 */
void far forgetDlls(void);			/* after that */
int far remoteConsole(int what);		/* the program writes to its console, or reads a key from it */
extern char waitAfterMessage;		/* 1: Turbo Profiler waits for a key after some messages. Turbo Debugger never looks at it */

/* ---- the end of the program (RESIDENT.C) */
void far goResident(void);			/* the command "Resident" */
void far dropProgram(void);			/* a program that has gone resident comes to its end */
void far leave(void);				/* ends the debugger, unless keys are being played back */
void far quit(int code);			/* closes the files, and back to DOS with this code */
void far noFiles(void);				/* does nothing: _exitopen until the library sets it */
extern char isResident;				/* the debugger has gone resident */
extern char programIsResident;			/* the program has */

/* ---- HEXTOOLS.C */
char far pascal byteAt(unsigned segment, unsigned offset);	/* of the program's memory */
int far pascal wordAt(unsigned segment, unsigned offset);
int far pascal findCaller(address *from, unsigned stack, address *callee);	/* is the word at STACK of the program's stack
							   where a call or an interrupt has to return that led to CALLEE?
							   FROM becomes the address of that instruction */
void far pascal hexByte(char *to, char c);			/* two digits and a 0 */
void far pascal hexWord(char *to, unsigned n);			/* four digits and a 0 */
char far pascal hexDigit(int n);				/* also letters beyond F */
int far pascal lookUp(unsigned char *pairs, unsigned char key);	/* PAIRS: how many, and then a key and a value each time.
							   Gives the value, or -1 */
int far pascal twoNumbers(char *text, int *first, int *second);	/* "1,2": how many there are, or 0 when one is wrong.
							   Without a second one it is 0 */

#ifdef BC30
/* ---- texts by the rules of the country (TOOLS.C). They do what functions of Windows do, for the programs that do not run there */
#ifdef TD286		/* match: the names that put them in their places there */
#define capitalOf	capitalOnes
#define sortPlaceOf	sortNumbers
#endif
#ifdef TDW		/* match: with these names they would be Windows' own functions for the linker. The first two say here what they do: Windows'
			   function behind ansiToOem() is OemToAnsi(), and the reverse */
#define ansiToOem	textFromDos
#define oemToAnsi	textForDos
#define ansiUpper	countryCapitals
#define ansiLower	countrySmallLetters
#endif
extern unsigned char capitalOf[256], sortPlaceOf[256];	/* of each character; REALPART.C fills them */
int far pascal ansiToOem(char *from, char *to);		/* there is only one character set here: these two copy */
int far pascal oemToAnsi(char *from, char *to);
char far * far pascal ansiUpper(char *s);
char far * far pascal ansiLower(char *s);
int far pascal compareTexts(char *a, char *b);		/* in the order of the country's alphabet: -1, 0 or 1 */
#endif
#endif
