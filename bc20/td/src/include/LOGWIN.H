/* LOGWIN.H: the Log window (LOGWIN.C) */
#ifndef LOGWIN_H
#define LOGWIN_H

#include "WINDOWS.H"

void far pascal recordLine(char *text);
void far closeLog(void);						/* before DOS closes it at the end of the program */
int far pascal openSizedLog(place *size);				/* with SIZE 0 it gets the usual size; 0 when it fails */
int far openLog(void);
void far reportLog(char *format, ...);
void far showNewestLine(void);						/* opens the Log window, with the newest line selected */
int far openLogOutput(window *w);						/* 1 when it is open */
int far closeLogFile(window *w);
int far dropLogContents(void);
int far putComment(void);
int far toggleLogging(void);
char * far pauseSetting(void);

int far passLogKey(window *w, int key);
void far drawLog(window *w, int what);
int far markLogLine(window *w, int what);
#if defined(BC30) && !defined(TD286)		/* match: the order of the overlay's entries */
int far copyLogLine(int n, void *context);
void far clipOfLog(window *w, int what);
#endif
void far arrangeLogPane(window *w);
void far disposeLogList(window *w);
extern unsigned char logLength;						/* lines that the log keeps, 50 */
int far showWindowsHeaps(void);

#endif
