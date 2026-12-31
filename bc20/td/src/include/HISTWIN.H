/* HISTWIN.H: the Execution history window (HISTWIN.C) */
#ifndef HISTWIN_H
#define HISTWIN_H

#include "WINDOWS.H"

/* ---- HISTWIN.C */
int far showRecordedSteps(void);			/* "Execution history" of the View menu */
int far pascal newHistoryWindow(place *size);
void far updateHistoryCounts(void);			/* a History window selects the newest lines */
int far showInstruction(window *w);			/* "Inspect" of the first pane */
int far reverseExecute(window *w);
int far toggleFullHistory(void);
char * far wholeHistorySetting(void);			/* "Full history": "No" or "Yes" */
int far showKeystrokeCode(window *w);			/* of the second */
int far restoreKeystroke(window *w);

/* ---- HISTWIN.C */
int far instructionPaneKey(window *w, int key);
void far showStepPane(window *w, int what);
int far markSteps(window *w, int what);
#ifdef BC30
int far copyStep(int n);				/* line N goes to the clipboard; 0 when there is nothing, or no memory */
void far clipSteps(window *w, int what);		/* PC_ */
#endif
int far stopsPaneKey(window *w, int key);
void far showKeystrokes(window *w, int what);
int far markStopLine(window *w, int what);
#ifdef BC30
int far copyStop(int n);
void far clipStops(window *w, int what);
#endif
void far arrangeHistory(window *w);
void far disposeHistoryLists(window *w);

#endif
