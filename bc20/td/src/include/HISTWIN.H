/* HISTWIN.H: the Execution history window (HISTWIN.C, ovr173 and ovr174) */
#ifndef HISTWIN_H
#define HISTWIN_H

#include "WINDOWS.H"

/* ---- HISTWIN.C (ovr173) */
int far showRecordedSteps(void);			/* 00E2: "Execution history" of the View menu */
int far reverseExecute(window *w);			/* 01FE */
char * far wholeHistorySetting(void);			/* 026F: "Full history": "No" or "Yes" */
int far restoreKeystroke(window *w);			/* 015F */
void far updateHistoryCounts(void);			/* 027E: a History window selects the newest lines */
int far pascal newHistoryWindow(place *size);		/* 0000 */
int far toggleFullHistory(void);			/* 025D */
int far showInstruction(window *w);			/* 00EE: "Inspect" of the first pane */
int far showKeystrokeCode(window *w);			/* 0125: of the second */

/* ---- HISTWIN.C (ovr174) */
char * far keystrokeLine(int n, char *to);		/* 015A */
void far arrangeHistory(window *w);			/* 00BF */
void far disposeHistoryLists(window *w);		/* 0100 */
char * far instructionText(int n, char *to);		/* 0128 */
int far instructionPaneKey(window *w, int key);		/* 0000 */
int far stopsPaneKey(window *w, int key);		/* 005E */
void far showStepPane(window *w, int what);		/* 001B */
void far showKeystrokes(window *w, int what);		/* 007A */
int far markSteps(window *w, int what);			/* 0040 */
int far markStopLine(window *w, int what);		/* 00A0 */

#endif
