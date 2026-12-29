/* D6.H: package D6: the Module window (MODWIN.C), the Stack window (STACKWIN.C) and the Execution history window
   (HISTWIN.C). Include it after B2.H and E1.H; what needs E8.H's activation is only there with that header */
#ifndef D6_H
#define D6_H

/* ---- MODWIN.C (ovr175): the window and the commands of its local menu. A module is given by its number, a place in it by a
   sourcePlace. A SIZE of 0 is the usual one */
int far pascal viewModuleNumber(int module);		/* 0455: in the Module window that is there, or a new one; 0 when it cannot */
int far pascal anotherModule(int module);		/* 0468: in another Module window */
int far pascal buildModuleWindow(int tile, sourcePlace *at, place *size);	/* 02CC: opens a Module window. TILE -1: it shares the
							   screen with the Watches window. 0 when the source is not found */
void far pascal leaveModuleWindow(window *w);		/* 047C: its cursor goes away, before the program runs */
char * far pascal symbolNameInModule(window *w);	/* 0617: wordAtCursor() for a Module window only */
fileView * far viewOfModuleWindow(window *w);		/* 065C */
int far pascal showSourceAt(sourcePlace *at, place *size);	/* 03B6: in the Module window that is there, or a new one */
int far chooseFileIn(int module);			/* 04F4: the user picks a file of the module: from 0 on, or -1 */
void far modulesLoaded(char failed);			/* 0C86: there is a new symbol table, or none: the Module windows follow */
int far showOther(void);				/* 004D: "Module..." of the local menu */
char * far pascal wordAtCursor(window *w, int full);	/* 0555: of a Module or File window, a new block; 0 in other windows. FULL: an
							   overloaded function with its arguments (inferred) */
void far pascal shownPlace(window *w, modulePlace *to);	/* 0494 */
int far pascal sourceLanguage(window *w);		/* 0645: LANGUAGE_ */
char * far dllListLine(int n);				/* 0AF2: for the list of DLLs, in scratch */
void far openItsAgain(window *w);			/* 066B: its file, after DOS has closed it */
void far forgetCursorPlace(void);			/* 063A: wordAtCursor() has been used */
int far updateModule(window *w, char *close);		/* 0C03: a windowTest that every window fails */
int far askForModuleOrDll(void);			/* 0B4C: "Module..." of the View menu */
void far viewPicked(int n);				/* 04BD: the N-th module in the order of their names */
int far editModuleFile(window *w);			/* 010B */
int far watchWord(window *w);				/* 0000 */
int far pascal checkFileFound(sourcePlace *place, char tell);	/* 027F: 1 when there is the source; TELL: a message if not */
int far moduleDialogHandler(dialog *d, int item, int event, void *context, int key);	/* 069B */
int far showAnyRoutine(window *w);			/* 01E9: "Goto" */
int far searchSource(window *w);			/* 01AD */
int far previousTo(window *w);				/* 005D */
int far jumpAnyLine(window *w);				/* 0147 */
int far searchNext(window *w);				/* 01CD */
int far showSourceOrigin(window *w);			/* 00A4 */
int far inspectExpressionInSource(window *w);		/* 00D4 */

/* ---- MODWIN.C (ovr176) */
int far askModule(void);				/* 010B: the user picks a module, and it shows. Always 0 */
int far pickModule(void);				/* 0118: the same, but only gives its number in the list; 0 for none */
void far pascal resizeWatches(rectangle *screen);	/* 01AE: tiled windows for another number of lines */
void far pascal shrinkModuleLines(int lines);		/* 0124: the tiled Module window becomes so many lines lower */
int far switchSourceInWindow(window *w);		/* 0000: "File" of the local menu */

/* ---- MODWIN.C (ovr177): the window's pane, and finding the window */
int far chooseLineColour(window *w, int line);		/* 02AC: the pane's viewColourer */
void far freeModule(window *w);				/* 00BF: the window is closed */
void far arrangeSource(window *w);			/* 0092 */
int far isModule(window *w, int module);		/* 04C0: a windowTest: W shows that module */
void far pascal dropTextLines(window *w);		/* 006A: its lines are read again, as when tabs have another width */
void far pascal loadSource(window *w, sourcePlace *place, int toFront);	/* 0173: another file, or the same one again */
int far pascal findPlaceInModule(sourcePlace *place, char toFront);	/* 04E4: 0 when there is no Module window for it */
int far pascal showCode(address *at, char inside);	/* 05EA: the source of the code at AT, or a CPU window. INSIDE: also when AT is
							   inside a line; 0 when nothing can be shown */
int far pascal codeAtCursor(window *w, address *to);	/* 0497: codeOfLine() of the cursor's line */
void far pascal updateArrowsIn(sourcePlace *place);	/* 05D0: the program has come to PLACE: draws the windows again that have the
							   arrow or get it */
void far pascal showModule(window *w);			/* 0481: draws it */
int far moduleWindowKey(window *w, int key);		/* 0000 */
void far showModulePane(window *w, int what);		/* 001B: PS_ */
int far redrawArrow(window *w, sourcePlace *place);	/* 0595: a windowTest that every window fails */
int far markInModule(window *w, int what);		/* 004F: PM_ */
int far pascal showLineInModule(window *w, sourcePlace *place, int toFront);	/* 0360: in W. 0 when the source is not found */

/* ---- STACKWIN.C (ovr184) */
int far pascal openStack(place *size);			/* 0076 */
int far pascal placeOfCall(window *w, address *to);	/* 0107: where the selected function runs; 0 when there is none */
int far showCodeOfCall(window *w);			/* 002F: "Inspect" of the local menu */
int far showLocalsOfCall(window *w);			/* 013E: "Locals" */
#ifdef E8_H
int far pascal callInStack(window *w, activation **to);	/* 0000: the selected one; 0 when there is none */
extern pairs *stackCalls;				/* 9EB4h: the active functions: names, and activations */
#endif

/* ---- STACKWIN.C (ovr185) */
void far disposeCallPane(window *w);			/* 006F */
void far dropHistory(void);				/* 011E: empties the list of active functions. Not of a history */
void far createCallList(void);				/* 010D */
void far refreshStackWindows(void);			/* 00EC: the program has stopped */
void far updateCalls(void);				/* 00CA: finds the active functions, if staleStack is set */
void far addStackPane(window *w);			/* 008D */
pairs * far callList(void);				/* 0101: stackCalls, up to date */
int far renewStack(window *w);				/* 00A5: a windowTest: the first Stack window is drawn again */
int far callStackKey(window *w, int key);		/* 0042 */
void far showActiveCalls(window *w, int what);		/* 0000: PS_ */
int far markCallLine(window *w, int what);		/* 0024: PM_ */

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

/* ---- other packages: functions of CPUWIN.C and COMMANDS.C, and texts that several files share */
int far pascal makeCpuWindow(address *code, address *data, unsigned sp, int pane, place *size, int mixed);	/* CPUWIN.C */
void far revealCpuWindow(void);				/* CPUWIN.C: the CPU window, open or new, goes to the program */
void far pascal writeCodePlace(address *at, char *to, int size, int both);	/* ovr123_094F: the address and the instruction */
void far restoreStandardLayout(void);			/* ovr105_03E2 */
void far closeCurrent(void);				/* UNDOCLOS.C */
extern char *logPlaceTexts[];				/* 5AA0h: "No", "Yes" */
extern char hasSymbolTable;				/* SYMLOAD.C */
extern char originText[], previousText[];		/* 5764h, 57F6h */
#endif
