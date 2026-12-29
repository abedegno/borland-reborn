/* tprof: ovr083 ovr084 */
/* opts: -mm -O -d -Y -Z */
/* CALLWIN.C: the Callers window. The first pane has the areas for which it was noted who called them, the second the ways
   on which the program came to the selected one: the callers, and how often. The functions of the panes are in an overlay
   of their own */
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "ASK.H"
#include "CALLWIN.H"
#include "COLLECT.H"
#include "COMMANDS.H"
#include "CONFIG.H"
#include "DIALOG.H"
#include "HINTTEXT.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "PRINT.H"
#include "PROFWIN.H"
#include "PROGRAM.H"
#define OLD_ADDRESSTEXT			/* see ROUTINES.H */
#include "ROUTINES.H"
#include "SRCWIN.H"
#include "STRINGS.H"
#include "TEXTS.H"

#define AREAS_PANE	1
#define PATHS_PANE	2
#define PICK_CALLER	20		/* headings: "Pick a caller" */

/* what the window keeps */
typedef struct {
	listPane *areaLines;
	listPane *pathLines;
	list *called;			/* the areas with callers: their numbers, from 1 */
	pairs *paths;			/* from listCallers(): a text, and the number of the path */
	int shownLine;			/* the area that the second pane belongs to */
	int order;			/* BY_ */
} callersData;
#define DATA(w)		((callersData *)(w)->data)
#define BY_CALL		0		/* in the order in which the program came there first */
#define BY_FREQUENCY	1

char staleCallers;
area far *calledArea;			/* for compareCallFrequency() and the list of pickCaller() */

int far inspectCalledArea(window *w);
int far showCallerAreas(window *w);
int far showCallerInModule(window *w);
int far showCallerProfile(window *w);
int far orderPathsByCalls(window *w);
int far orderByFrequency(window *w);
int far chosenPathOrder(window *w);
int far selectOrder(window *w);
char * far sortCallersText(void);
void far showCallPaths(window *w, int what);
int far pathToKey(window *w, int key);
int far markThePath(window *w, int what);
void far showTheCalled(window *w, int what);
int far calledKey(window *w, int key);
int far markTheArea(window *w, int what);
void far arrangeCallersWindow(window *w);
void far closeCallersWindow(window *w);

char calledText[] = "Called";
char frequencyText[] = "Frequency";
char *orderTexts[] = { calledText, frequencyText };	/* by BY_ */
extern menuItem calledItems[], callerItems[], orderItems[], pathItems[];
menu calledMenu = { calledItems, 0, 0, 0, ML_FIRST, 0 };
menuItem calledItems[] = {
	{ inspectText, 'I', (menuCommand)inspectCalledArea, 0, 0, 219, 0, 0, MI_CLOSES, HT_CALLS_MODULE },
	{ 0 }
};
menu callerMenu = { callerItems, 0, 0, 0, ML_FIRST, 0 };
menuItem callerItems[] = {
	{ areasTitle, 'A', showCallerAreas, 0, MF_ASKS, 322, 0, 0, MI_CLOSES, HT_CALLER_AREAS },
	{ moduleTitle, 'M', showCallerInModule, 0, MF_ASKS, 323, 0, 0, MI_CLOSES, HT_CALLER_MODULE },
	{ profileTitle, 'P', showCallerProfile, 0, MF_ASKS, 324, 0, 0, MI_CLOSES, HT_CALLER_PROFILE },
	{ 0 }
};
menu orderMenu = { orderItems, chosenPathOrder, 0, 0, ML_FIRST, 0 };
menuItem orderItems[] = {
	{ calledText, 'C', orderPathsByCalls, 0, 0, 326, 0, 0, MI_CLOSES, HT_CALLS_BY_TIME },
	{ frequencyText, 'F', orderByFrequency, 0, 0, 325, 0, 0, MI_CLOSES, HT_CALLS_BY_COUNT },
	{ 0 }
};
menu pathMenu = { pathItems, 0, 0, 0, ML_FIRST, 0 };
menuItem pathItems[] = {
	{ inspectText, 'I', (menuCommand)&callerMenu, 0, MF_ARROW, 320, 1, 0, MI_CLOSES, HT_CALLS_INSPECT },
	{ "Sort            ", 'S', selectOrder, sortCallersText, MF_ARROW, 321, 0, 0, MI_SETTING, HT_CALLS_SORT },
	{ 0 }
};
paneType pathsPane = { showCallPaths, pathToKey, 0, markThePath, &pathMenu, 141 };
paneType calledPane = { showTheCalled, calledKey, 0, markTheArea, &calledMenu, 140 };
place leastCallersWindow = { 40, 7 }, callersWindowSize = { 60, 9 };
#define CALLERS_HELP	140		/* topic in the help file */
windowType callersWindowType = { &leastCallersWindow, SET_DATA, WB_SINGLE, arrangeCallersWindow, closeCallersWindow, W_CALLERS,
	sizeof(callersData), CALLERS_HELP };

void far pascal disposePathTexts(pairs *l);
void far calledLine(char *to, int n);

/* ---- the lists */

static area far * near pascal selectedArea(register window *w)
{
	int number;
	register callersData *d = w->data;

	return (number = (int)listItem(d->called, d->areaLines->line)) != 0 ? areaAtPlace(number - 1) : 0;
}

/* bugs (seen by running): the list is not in the order of the frequencies. The search ends at the first of the two paths, so
   that only one count is known and the other one stays 0: the path that comes first in the counter's list counts as the
   greater one, whatever the counts are. And as `number' is already one further, path K gets the count of path K - 1, and the
   first path none. Together they give the order 1, N, N - 1 ... 2. After the command the pane
   still shows the old order, until something else draws it again, for example Tab.
   bug (read, not run): a count that is 0 in its low 16 bits, or negative there, changes that order again */
int far compareCallFrequency(pair *a, pair *b)
{
	int number = 0;
	register callerRecord *path;
	register int callsB;
	int callsA;

	callsA = 0;
	callsB = 0;
	for (path = runCounters[calledArea->counter].callers; path && !callsA && !callsB; path = path->next) {
		number++;
		if (!callsA && (int)a->second - 1 == number)
			callsA = path->calls;
		else if (!callsB && (int)b->second - 1 == number)
			callsB = path->calls;
	}
	return callsA - callsB;
}

/* makes the list of the second pane anew.
   bug (read, not run): calledArea is that of the front window, which can be another one than W, and need not be a
   Callers window. In memory it was seen to be 0 then */
void far pascal listPaths(register window *w)
{
	register callersData *d = w->data;

	disposePathTexts(d->paths);
	freeListOfPairs(d->paths);
	d->paths = newPairList(0);
	d->pathLines->from.items.lines = d->paths;
	if (getSizeOfList(d->areaLines) > 0) {
		listCallers(d->paths, areaAtPlace((int)selectedItem(d->areaLines) - 1));
		if (d->order == BY_FREQUENCY) {
			calledArea = selectedArea(frontWindow);
			sortPairList(d->paths, (int (far *)(void *, void *))compareCallFrequency);
		}
	}
	showCallPaths(w, PS_DRAW);
}

void far pascal collectCalled(register callersData *d)
{
	area far *a;
	register int i;

	disposeList(d->called);
	d->areaLines->from.items.lines = d->called = newList(0);
	for (i = 0; i < areaTotal; i++) {
		a = areaAtPlace(i);
		if (runCounters[a->counter].callers)
			addItem(d->called, (void *)(i + 1));
	}
}

/* ---- the window */

int far pascal showTheCallersOfArea(place *size, int number)
{
	rectangle frame;
	place *wanted;
	int at;
	register window *w;
	register callersData *d;

	if (!hasProgramName()) {
		showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
	if (!showKind(W_CALLERS)) {
		wanted = size ? size : &callersWindowSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &callersWindowType)) != 0) {
			d = w->data;
			d->paths = newPairList(0);
			d->pathLines = buildListPane(0, d->paths, LP_PAIRS);
			d->areaLines = buildListPane((lineFormatter)calledLine, 0, LP_LIST);
			collectCalled(d);
			if (number && (at = findItem(d->called, (void *)number)) != 0)
				d->areaLines->top = d->areaLines->line = at;
			redraw = 1;
			listPaths(w);
			setCurrentTitle(w, callersTitle);
			addWindow(w);
			changePane(w, AREAS_PANE);
		} else
			return 0;
	}
	return 1;
}

int far openACallersWindow(register place *size)
{
	return showTheCallersOfArea(size, 0);
}

/* ---- printing */

int far printCallersPath(register pair *p, void *context)
{
	printLine(p->first);
	dispose(p->first);
	return 1;
}

int far printCallersOf(register int number)
{
	pairs *paths = newPairList(0);

	number--;
	paddedAreaName(scratch, areaAtPlace(number));
	printLine(scratch);
	listCallers(paths, areaAtPlace(number));
	visitPairs(paths, printCallersPath, 0);
	freeListOfPairs(paths);
	printLine("");
	return 1;
}

void far pascal printCallers(register window *w)
{
	register callersData *d = w->data;

	if (listCount(d->called)) {
		printLine("Routine caller statistics");
		printLine("Name");
		printLine("  Count  Called from");
		printLine("");
		forEach(d->called, (visitor)printCallersOf, w);
	}
}

/* ---- the menus */

int far inspectCalledArea(register window *w)
{
	area far *a;

	if ((a = selectedArea(w)) != 0)
		inspectAreaCode(a);
	/* match: no return; the answer is what that function has left in AX */
}

/* the lines of the list in pickCaller(): the callers of a path, whose number is CONTEXT */
char * far callerLine(register int n, register int path)
{
	area far *a;

	a = *(callersOfPath(calledArea, path) + n - 1);
	addressText(&a->at, scratch, a->kind);
	return scratch;
}

int far callerCount(register int path)
{
	return depthOfPath(calledArea, path);
}

/* one of the callers in the selected path, or 0 */
static area far * far pickCaller(window *w)
{
	int n;
	register callersData *d = w->data;
	register int path;

	path = (int)secondOf(d->paths, d->pathLines->line);
	if ((calledArea = selectedArea(w)) != 0 && callerCount(path)
	&& (n = pickFromList(&headings[PICK_CALLER], (lineText)callerLine, 0, (lineCounter)callerCount, 0,
		(void far *)(long)path, FIND_NOTHING)) != 0)
		return *(callersOfPath(calledArea, path) + n - 1);
	return 0;
}

int far showCallerProfile(register window *w)
{
	area far *a;

	return (a = pickCaller(w)) != 0 ? newProfileWindow(0, areaNumber(a), 0) : 0;
}

int far showCallerAreas(register window *w)
{
	area far *a;
	address at;

	if ((a = pickCaller(w)) != 0) {
		at.segment = a->at.segment;
		at.offset = a->at.offset;
		return showInAreas(&at);
	}
	return 0;
}

int far showCallerInModule(register window *w)
{
	area far *a;

	return (a = pickCaller(w)) != 0 ? inspectAreaCode(a) : 0;
}

char * far sortCallersText(void)
{
	return orderTexts[DATA(frontWindow)->order];
}

static void near pascal showNewOrder(register window *w)
{
	listPaths(w);
	if (menusOpen || dialogState) {
		changeOfKind(w, W_CALLERS);
		updateScreen(0);
	} else
		showCallPaths(w, PS_ENTER);
}

int far orderPathsByCalls(register window *w)
{
	DATA(w)->order = BY_CALL;
	showNewOrder(w);
	return 0;
}

int far orderByFrequency(register window *w)
{
	DATA(w)->order = BY_FREQUENCY;
	showNewOrder(w);
	return 0;
}

int far chosenPathOrder(register window *w)
{
	return DATA(w)->order;
}

int far selectOrder(window *w)
{
	menuCommand command;

	if ((command = pickItem(&orderMenu, 0)) != 0) {
		command(frontWindow);
		return 1;
	}
	return 0;
}

void far noteAllCallers(void)
{
	if (!hasCallers()) {
		noteWholeStack();
		requestAreasChange(0, 0, AREAS_ALL, CH_OPTION);
		doTheChanges(0);
	}
}

void far refreshCallersWindow(register window *w)
{
	collectCalled(w->data);
	showNewOrder(w);
}

#pragma codeseg CALLPANE_TEXT

/* ---- the panes */

int far calledKey(register window *w, int key)
{
	int line;
	int answer;
	callersData *d = w->data;

	answer = listKey(w, DATA(w)->areaLines, key);
	if (d->shownLine != (line = d->areaLines->line)) {
		d->shownLine = line;
		listPaths(w);
		changePane(w, AREAS_PANE);
	}
	return answer;
}

int far pathToKey(register window *w, register int key)
{
	return listKey(w, DATA(w)->pathLines, key);
}

/* bug (read, not run): staleCallers stays 1, once it is set: both lists are made anew each time from then on */
void far showTheCalled(register window *w, int what)
{
	register callersData *d = w->data;

	if (staleCallers) {
		collectCalled(d);
		listPaths(w);
	}
	if (what == PS_LEAVE)
		d->areaLines->marked = d->areaLines->line;
	else if (what == PS_ENTER)
		d->areaLines->marked = 0;
	selectPane(w, AREAS_PANE);
	showList(w, d->areaLines, what);
}

void far showCallPaths(register window *w, register int what)
{
	selectPane(w, PATHS_PANE);
	showList(w, DATA(w)->pathLines, what);
}

int far markTheArea(register window *w, register int what)
{
	return markCurrentItem(w, DATA(w)->areaLines, what, 0);
}

int far markThePath(register window *w, register int what)
{
	return markCurrentItem(w, DATA(w)->pathLines, what, 0);
}

/* the areas have a third of the width, but not more than a name needs */
void far arrangeCallersWindow(register window *w)
{
	place size;

	size.column = insideWidth(w) / 3;
	if (size.column > nameWidth)
		size.column = nameWidth;
	size.row = 0;
	addPane(w, 1, &size, &pathsPane);
	addPane(w, 0, 0, &calledPane);
}

int far disposeAPathText(register pair *p, void *context)
{
	dispose(p->first);
	return 1;
}

void far pascal disposePathTexts(register pairs *l)
{
	visitPairs(l, disposeAPathText, 0);
}

void far closeCallersWindow(register window *w)
{
	register callersData *d = w->data;

	if (w && d) {
		dispose(d->areaLines);
		dispose(d->pathLines);
		disposeList(d->called);
		disposePathTexts(d->paths);
		freeListOfPairs(d->paths);
	}
}

void far calledLine(register char *to, register int n)
{
	areaName(to, areaAtPlace(n - 1));
}
