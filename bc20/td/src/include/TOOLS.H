/* TOOLS.H: small tools: questions to DOS, Windows and the user (TOOLS.C, seg021), the end of the debugger (RESIDENT.C) and
   hexadecimal numbers (HEXTOOLS.C, seg022) */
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
extern char option2D25;			/* 1 while KEYS.C asks its question; nothing in Turbo Debugger looks at it */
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
extern char programIsResident;		/* 5C48h */

/* ---- HEXTOOLS.C (seg022) */
char far pascal byteAt(unsigned segment, unsigned offset);	/* 0007: of the program's memory */
int far pascal wordAt(unsigned segment, unsigned offset);	/* 002C */
int far pascal findCaller(address *from, unsigned stack, address *callee);	/* 00AA: is the word at STACK of the program's stack
							   where a call or an interrupt has to return that led to CALLEE?
							   FROM becomes the address of that instruction */
void far pascal hexByte(char *to, char c);			/* 01E2: two digits and a 0 */
void far pascal hexWord(char *to, unsigned n);			/* 0214: four digits and a 0 */
char far pascal hexDigit(int n);				/* 023A: also letters beyond F */
int far pascal lookUp(unsigned char *pairs, unsigned char key);	/* 0253: PAIRS: how many, and then a key and a value each time.
							   Gives the value, or -1 */
int far pascal twoNumbers(char *text, int *first, int *second);	/* 0286: "1,2": how many there are, or 0 when one is wrong.
							   Without a second one it is 0 */

#endif
