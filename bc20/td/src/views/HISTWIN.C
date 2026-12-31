/* target: ovr173 */
/* tdw: seg041_0000 */
/* td286: seg060 */
/* td286 bc30: seg064 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr174 */
/* tdw bc30: seg053_0000 */
/* td bc30: ovr183 ovr184 */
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
#ifdef BC30
#include "CLIPBRD.H"
#include "MEMORY.H"
#include "SYMBOLS.H"
#define NEW_LINES(text, count, to)	newFunctionPane((lineText)text, (lineCounter)count, 0, to)
#else
#define NEW_LINES(text, count, to)	newFunctionPane((lineText)text, 0, (lineCounter)count, to)
#endif

/* what the window keeps. The lines of both lists are made in TEXT */
typedef struct {
	listPane *steps;
#ifndef TDW
	listPane *stops;
#endif
	char text[LONGEST_LINE];
} historyData;
#define DATA(w)		((historyData *)(w)->data)

extern menuItem MENU_FAR stepItems[], MENU_FAR stopItems[];
menu MENU_FAR stepMenu = { stepItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR stepItems[] = {
	{ "Inspect", 'I', showInstruction, 0, 0, BY_VERSION(560, 570), 0, 0, MI_CLOSES, HT_CALLS_INSPECT },
	{ "Reverse execute", 'R', reverseExecute, 0, 0, BY_VERSION(561, 571), 0, 1, MI_CLOSES, HT_HISTORY_REVERSE },
	{ "Full history          ", 'F', (menuCommand)toggleFullHistory, wholeHistorySetting, 0, BY_VERSION(562, 572), 0, 0, MI_SETTING, HT_HISTORY_FULL },
	{ 0 }
};
#ifndef TDW
menu MENU_FAR stopMenu = { stopItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR stopItems[] = {
	{ "Inspect", 'I', showKeystrokeCode, 0, 0, BY_VERSION(563, 573), 0, 0, MI_CLOSES, HT_HISTORY_INSPECT },
	{ "Keystroke restore", 'K', restoreKeystroke, 0, 0, BY_VERSION(564, 574), 0, 0, MI_CLOSES, HT_HISTORY_REPLAY },
	{ 0 }
};
#endif
#define STEPS_HELP	BY_VERSION(582, 596)
#define STOPS_HELP	BY_VERSION(583, 597)
paneType stepsPane = { showStepPane, instructionPaneKey, BY_VERSION(0, clipSteps), markSteps, &stepMenu, CLICK_AND_HELP(0, STEPS_HELP) };
#ifndef TDW
paneType stopsPane = { showKeystrokes, stopsPaneKey, BY_VERSION(0, clipStops), markStopLine, &stopMenu, CLICK_AND_HELP(0, STOPS_HELP) };
#endif
place leastHistory = { 30, 6 }, historyWindowSize = { 45, 8 };
windowType historyWindow = { &leastHistory, SET_OTHER, WB_SINGLE, arrangeHistory, disposeHistoryLists, W_HISTORY, sizeof(historyData) };

/* ---- the panes */
#ifndef TDW
#pragma codeseg HISTPANE_TEXT
#endif
int far instructionPaneKey(window *w, int key)
{
	return listKey(w, DATA(w)->steps, key);
}

void far showStepPane(window *w, int what)
{
	selectPane(w, 1);
	showList(w, DATA(w)->steps, what);
}

int far markSteps(window *w, int what)
{
	return markCurrentItem(w, DATA(w)->steps, what, 0);
}

#ifdef BC30
/* line N goes to the clipboard, as the address of its instruction */
int far copyStep(int n)
{
	address at;
	clip *c;

	if (numberOfSteps() && (c = newZeroed(sizeof(clip))) != 0) {
		stepAddress(&at, n);
		c->kind = CK_ADDRESS;
		c->of.place.at = at;
		c->of.place.nameKind = NAME_ANY;
		addToClipboard(c);
		return 1;
	}
	return 0;
}

/* the panes' functions for the clipboard. Nothing can be pasted here */
void far clipSteps(window *w, int what)
{
	historyData *d = DATA(w);

	if (what == PC_COPY)
		forSelectedLines(w, d->steps, (int (far *)(int n, void *context))copyStep, 0);
}
#endif

#ifndef TDW
int far stopsPaneKey(window *w, int key)
{
	return listKey(w, DATA(w)->stops, key);
}

void far showKeystrokes(window *w, int what)
{
	selectPane(w, 2);
	showList(w, DATA(w)->stops, what);
}

int far markStopLine(window *w, int what)
{
	return markCurrentItem(w, DATA(w)->stops, what, 0);
}
#endif

#ifdef BC30
/* The same for a place where a key was read. Turbo Debugger for Windows has the two functions, too, though it has no such pane */
int far copyStop(int n)
{
	address at;
	clip *c;

	if (stopCount() && (c = newZeroed(sizeof(clip))) != 0) {
		getStop(n, &at);
		c->kind = CK_ADDRESS;
		c->of.place.at = at;
		c->of.place.nameKind = NAME_ANY;
		addToClipboard(c);
		return 1;
	}
	return 0;
}

/* bug (read, not run): it asks the list of the other pane which lines are selected */
void far clipStops(window *w, int what)
{
	historyData *d = DATA(w);

	if (what == PC_COPY)
		forSelectedLines(w, d->steps, (int (far *)(int n, void *context))copyStop, 0);
}
#endif

/* the keys have the lower half */
void far arrangeHistory(window *w)
{
#ifndef TDW
	place size;

	size.column = 0;
	size.row = insideHeight(w) / 2;
	addPane(w, 1, &size, &stopsPane);
#endif
	addPane(w, 0, 0, &stepsPane);
}

void far disposeHistoryLists(window *w)
{
	historyData *d;

	if (w && (d = w->data) != 0) {
		dispose(d->steps);
#ifndef TDW
		dispose(d->stops);
#endif
	}
}

/* these two make the lines, in the window's TEXT */
char * far instructionText(int n, char *to)
{
	address at;

	stepAddress(&at, n);
	writeCodePlace(&at, to, LONGEST_LINE, 1);
	return to;
}

#ifndef TDW
/* why the program had stopped, and where */
char * far keystrokeLine(int n, char *to)
{
	address at;
	char state;
	int length;

	state = getStop(n, &at);
	if (state == PS_REPLAYED)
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
	window *w;
	historyData *d;

	if (!showKind(W_HISTORY)) {
		wanted = size ? size : &historyWindowSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &historyWindow)) != 0) {
			d = w->data;
			if ((d->steps = NEW_LINES(instructionText, numberOfSteps, d->text)) == 0)
				return noRoomForWindow(w);
#ifndef TDW
			if ((d->stops = NEW_LINES(keystrokeLine, stopCount, d->text)) == 0)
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

int far showInstruction(window *w)
{
	address at;

	if (numberOfSteps()) {
		stepAddress(&at, DATA(w)->steps->line);
		showCode(&at, 0);
	}
	return 0;
}

#ifndef TDW
int far showKeystrokeCode(window *w)
{
	address at;

	if (stopCount()) {
		getStop(DATA(w)->stops->line, &at);
		showCode(&at, 0);
	}
	return 0;
}

/* loads the program again and lets it run with the recorded keys, up to the selected one */
int far restoreKeystroke(window *w)
{
	int result;

	if (stopCount()) {
#ifndef TD286					/* TD286.EXE knows nothing of Windows */
		clearMessages();
#endif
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
int far reverseExecute(window *w)
{
	int n;

	n = numberOfSteps() - DATA(w)->steps->line + 1;
	if (numberOfSteps()) {
		while (n--)
			undoInstruction();
		programAt = programCounter;
		codeToStubSegment(&programAt);
		PLACE_OF(&programAt, &programPlace);
		showWhereStopped();
	}
	return 1;
}

int far toggleFullHistory(void)
{
#ifdef BC30
	if ((recordAll = 1 - recordAll) != 0)
		clearHistory(1);
#else
	recordAll = 1 - recordAll;
#endif
	return 1;
}

char * far wholeHistorySetting(void)
{
	return noYesBothTexts[recordAll];
}

void far updateHistoryCounts(void)
{
	historyData *d;
	window *w;

	w = findKind(W_HISTORY);
	if (w) {
		d = w->data;
		d->steps->line = larger(numberOfSteps(), 1);
#ifndef TDW
		d->stops->line = larger(stopCount(), 1);
#endif
		changedKind(W_HISTORY);
	}
}
