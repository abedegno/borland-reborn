/* LOGWIN.H: the Log window (LOGWIN.C, ovr069 and ovr070) */
#ifndef LOGWIN_H
#define LOGWIN_H

#include "WINDOWS.H"

int far pascal openSizedLog(place *size);				/* 0097: with SIZE 0 it gets the usual size; 0 when it fails */
int far openLog(void);							/* 0139 */
void far closeLog(void);						/* 0074: for a while, as DOS closes it (inferred) */
int far openLogOutput(window *w);						/* 01CD: 1 when it is open */
int far closeLogFile(window *w);					/* 030C */
int far dropLogContents(void);							/* 0342 */
int far putComment(void);						/* 0408 */
int far toggleLogging(void);							/* 0459 */
char * far pauseSetting(void);						/* 0479 */
void far reportLog(char *format, ...);					/* 048A */
void far putString(char *s);						/* 04B6: recordLine() for a pointer to a function */
int far showWindowsHeaps(void);						/* 0657 */
void far showNewestLine(void);						/* opens the Log window, with the newest line selected */

int far passLogKey(window *w, int key);					/* ovr070_0000 */
void far drawLog(window *w, int what);					/* ovr070_001B */
int far markLogLine(window *w, int what);					/* ovr070_0040 */
void far arrangeLogPane(window *w);						/* ovr070_005E */
void far disposeLogList(window *w);						/* ovr070_0076 */
extern unsigned char logLength;						/* 2D2Bh: lines that the log keeps, 50 */
void far pascal recordLine(char *text);					/* ovr069_03F1 */

#endif
