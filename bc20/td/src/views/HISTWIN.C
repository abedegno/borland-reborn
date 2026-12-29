/* target: ovr173 */
/* tdw: seg041_0000 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr174 */
/* HISTWIN.C: the Execution history window. Its first pane has the instructions that can be taken back (HISTORY.C), the second
   the places where the program has read a key (KEYLOG.C); Turbo Debugger for Windows does not have it. The functions of the
   panes are in an overlay of their own */
#include "MSGWIN.H"
#include "MESSAGES.H"
#include "HINTTEXT.H"
#include "COMMANDS.H"
#include "KEYLOG.H"
#include "RUN.H"
#include "HISTORY.H"
#include "LOADPROG.H"
#include "OVERLAYS.H"
#include "BREAKS.H"
#include "WATCHES.H"
#include "CPUWIN.H"
#include "MODWIN.H"
#include "HISTWIN.H"
#include "CONFIG.H"
#include "TEXTS.H"

/* what the window keeps. The lines of both lists are made in TEXT */
typedef struct {
	listPane *steps;
#ifndef TDW
	listPane *stops;
#endif
	char text[LONGEST_LINE];
} historyData;
#define DATA(w)		((historyData *)(w)->data)

extern menuItem stepItems[], stopItems[];
menu stepMenu = { stepItems, 0, 0, 0, ML_FIRST, 0 };
menuItem stepItems[] = {
	{ "Inspect", 'I', showInstruction, 0, 0, 560, 0, 0, MI_CLOSES, HT_CALLS_INSPECT },
	{ "Reverse execute", 'R', reverseExecute, 0, 0, 561, 0, 1, MI_CLOSES, HT_HISTORY_REVERSE },
	{ "Full history          ", 'F', (menuCommand)toggleFullHistory, wholeHistorySetting, 0, 562, 0, 0, MI_SETTING, HT_HISTORY_FULL },
	{ 0 }
};
#ifndef TDW
menu stopMenu = { stopItems, 0, 0, 0, ML_FIRST, 0 };
menuItem stopItems[] = {
	{ "Inspect", 'I', showKeystrokeCode, 0, 0, 563, 0, 0, MI_CLOSES, HT_HISTORY_INSPECT },
	{ "Keystroke restore", 'K', restoreKeystroke, 0, 0, 564, 0, 0, MI_CLOSES, HT_HISTORY_REPLAY },
	{ 0 }
};
#endif
#define STEPS_HELP	582
#define STOPS_HELP	583
paneType stepsPane = { showStepPane, instructionPaneKey, 0, markSteps, &stepMenu, STEPS_HELP };
#ifndef TDW
paneType stopsPane = { showKeystrokes, stopsPaneKey, 0, markStopLine, &stopMenu, STOPS_HELP };
#endif
place leastHistory = { 30, 6 }, historyWindowSize = { 45, 8 };
windowType historyWindow = { &leastHistory, SET_OTHER, WB_SINGLE, arrangeHistory, disposeHistoryLists, W_HISTORY, sizeof(historyData) };

/* ---- the panes */
#ifndef TDW
#pragma codeseg HISTPANE_TEXT
#endif
int far instructionPaneKey(register window *w, register int key)
{
	return listKey(w, DATA(w)->steps, key);
}

void far showStepPane(register window *w, register int what)
{
	selectPane(w, 1);
	showList(w, DATA(w)->steps, what);
}

int far markSteps(register window *w, register int what)
{
	return markCurrentItem(w, DATA(w)->steps, what, 0);
}

#ifndef TDW
int far stopsPaneKey(register window *w, register int key)
{
	return listKey(w, DATA(w)->stops, key);
}

void far showKeystrokes(register window *w, register int what)
{
	selectPane(w, 2);
	showList(w, DATA(w)->stops, what);
}

int far markStopLine(register window *w, register int what)
{
	return markCurrentItem(w, DATA(w)->stops, what, 0);
}
#endif

/* the keys have the lower half */
void far arrangeHistory(register window *w)
{
#ifndef TDW
	place size;

	size.column = 0;
	size.row = insideHeight(w) / 2;
	addPane(w, 1, &size, &stopsPane);
#endif
	addPane(w, 0, 0, &stepsPane);
}

void far disposeHistoryLists(register window *w)
{
	register historyData *d;

	if (w && (d = w->data) != 0) {
		dispose(d->steps);
#ifndef TDW
		dispose(d->stops);
#endif
	}
}

/* these two make the lines, in the window's TEXT */
char * far instructionText(register int n, register char *to)
{
	address at;

	stepAddress(&at, n);
	writeCodePlace(&at, to, LONGEST_LINE, 1);
	return to;
}

#ifndef TDW
/* why the program had stopped, and where */
char * far keystrokeLine(int n, register char *to)
{
	address at;
	char state;
	int length;

	if ((state = getStop(n, &at)) == PS_REPLAYED)
		return "End of recording";
	if (state == PS_ENDED)
		return "Terminated";
	sprintf(to, stateTexts[state], noText);
	length = strlen(to);
	if (to[length - 1] != ' ') {
		strcat(to, blankText);
		length++;
	}
	writeCodePlace(&at, to + length, LONGEST_LINE - length, 0);
	return to;
}
#endif

/* ---- the window */
#ifndef TDW
#pragma codeseg
#endif
/* 0 when there is no memory for it */
int far pascal newHistoryWindow(place *size)
{
	int done = 1;
	rectangle frame;
	place *wanted;
	register window *w;
	register historyData *d;

	if (!showKind(W_HISTORY)) {
		wanted = size ? size : &historyWindowSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &historyWindow)) != 0) {
			d = w->data;
			if ((d->steps = newFunctionPane((lineText)instructionText, 0, (lineCounter)numberOfSteps, d->text)) == 0)
				return noRoomForWindow(w);
#ifndef TDW
			if ((d->stops = newFunctionPane((lineText)keystrokeLine, 0, (lineCounter)stopCount, d->text)) == 0)
				return noRoomForWindow(w);
#endif
			setCurrentTitle(w, historyTitle);
			addWindow(w);
			changePane(w, 1);
		} else
			done = 0;
	}
	if (done)
		updateHistoryCounts();
	return done;
}

int far showRecordedSteps(void)
{
	return newHistoryWindow(0);
}

int far showInstruction(register window *w)
{
	address at;

	if (numberOfSteps()) {
		stepAddress(&at, DATA(w)->steps->line);
		showCode(&at, 0);
	}
	return 0;
}

#ifndef TDW
int far showKeystrokeCode(register window *w)
{
	address at;

	if (stopCount()) {
		getStop(DATA(w)->stops->line, &at);
		showCode(&at, 0);
	}
	return 0;
}

/* loads the program again and lets it run with the recorded keys, up to the selected one */
int far restoreKeystroke(register window *w)
{
	int result;

	if (stopCount()) {
		clearMessages();
		clearAllBreakpoints();
		emptyWatchList();
		playUntil(DATA(w)->stops->line);
		if (hasProgramName())
			if ((result = reloadProgram()) == LOADED) {
				redraw = 1;
				keepAllContents();
				restoreStandardLayout();
				redrawCpu();
				changedKind(W_EVERY);
				forgetSourceFile();
				reloadingPart = RELOAD_TO_START;
				runToStart();
			} else {
				recordAgain();
				placeCursor(&origin);
				showMessage(&messages[result]);
			}
	}
	return 0;
}
#endif

/* takes back all instructions down to the selected one */
int far reverseExecute(register window *w)
{
	register int n;

	n = numberOfSteps() - DATA(w)->steps->line + 1;
	if (numberOfSteps()) {
		while (n--)
			undoInstruction();
		programAt = programCounter;
		codeToStubSegment(&programAt);
		placeOf(&programAt, &programPlace);
		showWhereStopped();
	}
	return 1;
}

int far toggleFullHistory(void)
{
	recordAll = 1 - recordAll;
	return 1;
}

char * far wholeHistorySetting(void)
{
	return noYesBothTexts[recordAll];
}

void far updateHistoryCounts(void)
{
	register historyData *d;
	register window *w;

	if ((w = findKind(W_HISTORY)) != 0) {
		d = w->data;
		d->steps->line = larger(numberOfSteps(), 1);
#ifndef TDW
		d->stops->line = larger(stopCount(), 1);
#endif
		changedKind(W_HISTORY);
	}
}
