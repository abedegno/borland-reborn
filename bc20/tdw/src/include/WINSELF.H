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
void far startConversation(void);		/* tells all windows, with DDE's message for a new conversation with "Turbo Pascal", where
						   Turbo Pascal for Windows, if it runs, can leave its requests */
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
int far biosKey(int command);			/* like the BIOS' interrupt 16h: GET_KEY, KEY_WAITS, GET_SHIFTS of KEYS.H */
void far fetchEmulator(void);			/* the registers of WIN87EM.DLL to savedFpu */
void far storeEmulator(void);			/* and back: does nothing */
void far enterWindows(void);			/* at the start */
void far endConversation(void);			/* the debugger ends */

/* what WINDEBUG.DLL has told about the event that stopped the program, when it is a text for the console: its address */
extern unsigned eventSegment, eventOffset;

#ifdef BC30
/* Windows' mouse pointer while the debugger's screen is on, and while the program's is (WINKEYS.C) */
void far hideWindowsPointer(void);
void far giveWindowsPointer(void);

/* TDVIDEO.DLL (WINVIDEO.C), with which the debugger can share a display adapter that it does not know. The functions behind
   hasVideoDll() call the one of the library: VideoGetTextSelector() and so on */
void far loadVideoDll(void);
void far unloadVideoDll(void);
int far videoTextSelector(int mono);	/* of the text's memory; 0: there is none */
int far videoDebuggerScreen(void);
int far videoWindowsScreen(void);
int far videoBigSize(void);		/* the most lines */
int far videoIsColour(void);
void far videoSetSize(int big);		/* 1: small letters, 0: 25 lines */
int far hasVideoDll(void);		/* it is loaded */
int far isEnhancedMode(void);		/* Windows runs in 386 enhanced mode */
#endif

extern HANDLE ownHandle;		/* the debugger's own, from Windows (WINMAIN.C, and WINMISC.C in TPROFW.EXE) */

#endif
