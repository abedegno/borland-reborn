/* WINSELF.H: Turbo Debugger for Windows as a program of Windows itself (segment 37, not recovered yet). The names are ours, from
   what the functions do */
#ifndef WINSELF_H
#define WINSELF_H

void far ownFileName(char *to);			/* the full name of TDW.EXE; TO has 80 bytes */
void far leaveWindows(void);			/* takes back what the start has changed in Windows: the hook for events, the mouse
						   pointer, and that Windows shows no errors of files */
void far sayInWindow(char *text);		/* a message box of Windows with an OK button */
void far warnInWindow(char *text);		/* the same with an exclamation mark */
void far goToProgram(void);			/* before the debugged program runs, and after that: Windows' mouse pointer, its errors */
void far comeFromProgram(void);			/* of files, and the hook for events are the program's or the debugger's */
void far startConversation(void);		/* tells all windows with a registered message "Turbo Pascal" that the debugger runs, and
						   where Turbo Pascal, if it answers, can leave its requests */
void far obeyTurboPascal(void);			/* does what it has asked for: load a program, or quit */
void far fromAnsi(char *text);			/* a text of a Windows file: AnsiToOem() */
void far setLockKeys(void);			/* Caps Lock, Num Lock and Scroll Lock for Windows as the debugger has them */

/* what WINDEBUG.DLL has told about the event that stopped the program, when it is a text for the console: its address */
extern unsigned eventSegment, eventOffset;

#endif
