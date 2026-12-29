/* WINSELF.H: Turbo Debugger for Windows as a program of Windows itself (WINKEYS.C, WINMISC.C). All names here are ours, from
   reading what the functions do; none was seen at work in a running TDW */
#ifndef WINSELF_H
#define WINSELF_H

#include "WINAPI.H"

void far ownFileName(char *to);			/* the full name of TDW.EXE; TO has 80 bytes */
void far leaveWindows(void);			/* takes back what the start has changed in Windows: the hook for events, the mouse
						   pointer, and that Windows shows no errors of files */
void far sayInWindow(char *text);		/* a message box of Windows with an OK button */
void far warnInWindow(char *text);		/* the same with an exclamation mark */
/* before the debugged program runs, and after it has stopped: Windows' mouse pointer, its errors of files and the hook for events
   are the program's or the debugger's */
void far goToProgram(void);
void far comeFromProgram(void);
void far startConversation(void);		/* tells all windows with a registered message "Turbo Pascal" that the debugger runs, and
						   where Turbo Pascal, if it answers, can leave its requests */
void far obeyTurboPascal(void);			/* does what it has asked for: load a program, or quit */
void far fromAnsi(char *text);			/* a text of a Windows file: AnsiToOem() */
void far setLockKeys(void);			/* Caps Lock, Num Lock and Scroll Lock for Windows as the debugger has them */

typedef struct {
	int dosVersion;
	unsigned long banked;		/* these are bytes; 0 without EMS */
	unsigned long notBanked;
	unsigned long largest;
	unsigned char largeFrame, smallFrame;	/* how Windows uses EMS */
} windowsMemory;
void far memoryInWindows(windowsMemory *to);	/* for "Get info" */
void far * far windowsBlock(unsigned size);	/* a block of Windows' global memory */

/* the mouse at the start: the pointer goes to the middle, and the size of the screen in points is written. 1: there is a mouse */
int far startPointer(int *width, int *height);
void far movePointer(int x, int y);
int far biosKey(int command);			/* like the BIOS' interrupt 16h: 0 waits for a key, 1 looks for one, 2 shift keys */
void far fetchEmulator(void);			/* the registers of WIN87EM.DLL to savedFpu */
void far storeEmulator(void);			/* and back: does nothing */
void far enterWindows(void);			/* at the start */
void far endConversation(void);			/* the debugger ends */

/* what WINDEBUG.DLL has told about the event that stopped the program, when it is a text for the console: its address */
extern unsigned eventSegment, eventOffset;

extern HANDLE ownInstance;		/* the debugger's own, from Windows (WINMAIN.C) */

#endif
