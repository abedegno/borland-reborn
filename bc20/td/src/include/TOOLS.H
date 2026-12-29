/* TOOLS.H: small tools: questions to DOS, Windows and the user (TOOLS.C), the end of the debugger (RESIDENT.C) and
   hexadecimal numbers (HEXTOOLS.C) */
#ifndef TOOLS_H
#define TOOLS_H

#include "TD.H"

void far restoreScreens(void);
void far cleanUp(void);
int far askYesOrNo(void);
int far askRetry(int ax);
int far keepRunning(void);
int far runShell(char *command);
void far useNumberedCalls(void);
void far dropNumberedCalls(void);
void far pascal setSearchDirectory(char *name);
int far debugsWindows(void);
int far dllNumber(char *name);
void far rememberDlls(void);
void far forgetDlls(void);
int far isWindows(void);
int far isLoadedSegment(int segment);
int far mayLeaveWindows(void);
int far remoteConsole(int what);
extern char ctrlBreakHit;
extern char waitAfterMessage;		/* 1: Turbo Profiler waits for a key after some messages. Turbo Debugger never looks at it */
extern char hasNumberedCalls;
void interrupt numberedCall(void);			/* seg001_02CA, in the start-up module */
void far failDosCall(int unused);
void interrupt far breakHandler();
void far fatal(char *format, ...);

/* ---- the end of the program (RESIDENT.C) */
void far dropProgram(void);
void far goResident(void);
void far leave(void);
void far noFiles(void);
void far quit(int code);
extern char isResident;
extern char programIsResident;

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

#endif
