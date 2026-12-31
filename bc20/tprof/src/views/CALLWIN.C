/* tprof: ovr083 ovr084 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr092 ovr093 */
/* tprofw bc30: seg012_0000 */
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
#define PICK_CALLER	BY_VERSION(20, 21)	/* headings: "Pick a caller" */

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
int far showCallerProfile(window *w);
int far showCallerAreas(window *w);
int far showCallerInModule(window *w);
#ifdef BC30
int far alternatePathOrder(window *w);
#else
int far orderPathsByCalls(window *w);
int far orderByFrequency(window *w);
int far chosenPathOrder(window *w);
int far selectOrder(window *w);
#endif
char * far sortCallersText(void);
void far pascal collectCalled(callersData *d);
void far pascal listPaths(window *w);
int far calledKey(window *w, int key);
int far pathToKey(window *w, int key);
void far showTheCalled(window *w, int what);
void far showCallPaths(window *w, int what);
int far markTheArea(window *w, int what);
int far markThePath(window *w, int what);
void far arrangeCallersWindow(window *w);
int far disposeAPathText(pair *p, void *context);
void far pascal disposePathTexts(pairs *l);
void far closeCallersWindow(window *w);

char calledText[] = "Called";
char frequencyText[] = "Frequency";
char *orderTexts[] = { calledText, frequencyText };	/* by BY_ */
extern menuItem MENU_FAR calledItems[], MENU_FAR callerItems[], MENU_FAR pathItems[];
menu MENU_FAR calledMenu = { calledItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR calledItems[] = {
	{ inspectText, 'I', (menuCommand)inspectCalledArea, 0, 0, BY_VERSION(219, 226), 0, 0, MI_CLOSES, HT_CALLS_MODULE },
	{ 0 }
};
menu MENU_FAR callerMenu = { callerItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR callerItems[] = {
	{ areasTitle, 'A', showCallerAreas, 0, MF_ASKS, BY_VERSION(322, 330), 0, 0, MI_CLOSES, HT_CALLER_AREAS },
	{ moduleTitle, 'M', showCallerInModule, 0, MF_ASKS, BY_VERSION(323, 331), 0, 0, MI_CLOSES, HT_CALLER_MODULE },
	{ profileTitle, 'P', showCallerProfile, 0, MF_ASKS, BY_VERSION(324, 332), 0, 0, MI_CLOSES, HT_CALLER_PROFILE },
	{ 0 }
};
#ifndef BC30
extern menuItem MENU_FAR orderItems[];
menu MENU_FAR orderMenu = { orderItems, chosenPathOrder, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR orderItems[] = {
	{ calledText, 'C', orderPathsByCalls, 0, 0, 326, 0, 0, MI_CLOSES, HT_CALLS_BY_TIME },
	{ frequencyText, 'F', orderByFrequency, 0, 0, 325, 0, 0, MI_CLOSES, HT_CALLS_BY_COUNT },
	{ 0 }
};
#endif
menu MENU_FAR pathMenu = { pathItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR pathItems[] = {
	{ inspectText, 'I', (menuCommand)&callerMenu, 0, MF_ARROW, BY_VERSION(320, 328), 1, 0, MI_CLOSES, HT_CALLS_INSPECT },
	{ "Sort            ", 'S', BY_VERSION(selectOrder, alternatePathOrder), sortCallersText, BY_VERSION(MF_ARROW, 0), BY_VERSION(321, 329), 0, 0, MI_SETTING, HT_CALLS_SORT },
	{ 0 }
};
#define CALLERS_HELP	BY_VERSION(140, 147)	/* topic in the help file */
paneType pathsPane = { showCallPaths, pathToKey, 0, markThePath, &pathMenu, CLICK_AND_HELP(0, BY_VERSION(141, 148)) };
paneType calledPane = { showTheCalled, calledKey, 0, markTheArea, &calledMenu, CLICK_AND_HELP(0, CALLERS_HELP) };
place leastCallersWindow = { 40, 7 }, callersWindowSize = { 60, 9 };
windowType callersWindowType = { &leastCallersWindow, SET_DATA, WB_SINGLE, arrangeCallersWindow, closeCallersWindow, W_CALLERS,
	sizeof(callersData), CALLERS_HELP };

void far calledLine(char *to, int n);

#ifndef TDW
#pragma codeseg CALLPANE_TEXT
#endif

/* ---- the panes */

int far calledKey(window *w, int key)
{
	int line;
	callersData *d = w->data;
	int answer;

#ifdef BC30
	answer = 1;
	if (key == K_ENTER)
		inspectCalledArea(w);
	else {
#endif
	answer = listKey(w, DATA(w)->areaLines, key);
	if (d->shownLine != (line = d->areaLines->line)) {
		d->shownLine = line;
		listPaths(w);
		changePane(w, AREAS_PANE);
	}
#ifdef BC30
	}
#endif
	return answer;
}

int far pathToKey(window *w, int key)
{
	return listKey(w, DATA(w)->pathLines, key);
}

/* bug (read, not run): staleCallers stays 1, once it is set: both lists are made anew each time from then on */
void far showTheCalled(window *w, int what)
{
	callersData *d = w->data;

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

void far showCallPaths(window *w, int what)
{
	selectPane(w, PATHS_PANE);
	showList(w, DATA(w)->pathLines, what);
}

int far markTheArea(window *w, int what)
{
	return markCurrentItem(w, DATA(w)->areaLines, what, 0);
}

int far markThePath(window *w, int what)
{
	return markCurrentItem(w, DATA(w)->pathLines, what, 0);
}

/* the areas have a third of the width, but not more than a name needs */
void far arrangeCallersWindow(window *w)
{
	place size;

	size.column = insideWidth(w) / 3;
	if (size.column > nameWidth)
		size.column = nameWidth;
	size.row = 0;
	addPane(w, 1, &size, &pathsPane);
	addPane(w, 0, 0, &calledPane);
}

int far disposeAPathText(pair *p, void *context)
{
	dispose(p->first);
	return 1;
}

void far pascal disposePathTexts(pairs *l)
{
	visitPairs(l, disposeAPathText, 0);
}

void far closeCallersWindow(window *w)
{
	callersData *d = w->data;

	if (w && d) {
		dispose(d->areaLines);
		dispose(d->pathLines);
		disposeList(d->called);
		disposePathTexts(d->paths);
		freeListOfPairs(d->paths);
	}
}

void far calledLine(char *to, int n)
{
	areaName(to, areaAtPlace(n - 1));
}

#ifndef TDW
#pragma codeseg
#endif

/* ---- the lists */

static area far * near pascal selectedArea(window *w)
{
	int number;
	callersData *d = w->data;

	return (number = (int)listItem(d->called, d->areaLines->line)) != 0 ? areaAtPlace(number - 1) : 0;
}

/* the paths by how often they were taken, those with the greatest count first.
   bug (read, not run): a count that is 0 in its low 16 bits, or negative there, changes the order.

   Until 2.0 it had more of them (seen by running): the list is not in the order of the frequencies. The search ends at the first of the two paths, so
   that only one count is known and the other one stays 0: the path that comes first in the counter's list counts as the
   greater one, whatever the counts are. And as `number' is already one further, path K gets the count of path K - 1, and the
   first path none. Together they give the order 1, N, N - 1 ... 2. After the command the pane
   still shows the old order, until something else draws it again, for example Tab */
int far compareCallFrequency(pair *a, pair *b)
{
#ifdef BC30
	int number;
	int callsA, callsB;
	callerRecord *path;

	number = 0;
	callsA = 0;
	callsB = 0;
	for (path = runCounters[calledArea->counter].callers; path && (!callsA || !callsB); path = path->next) {
		number++;
		if (!callsA && (int)a->second == number)
			callsA = path->calls;
		else if (!callsB && (int)b->second == number)
			callsB = path->calls;
	}
	return callsB - callsA;
#else
	int number = 0;
	register callerRecord *path;	/* match: register */
	register int callsB;	/* match: register */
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
#endif
}

/* makes the list of the second pane anew.
   bug (read, not run): calledArea is that of the front window, which can be another one than W, and need not be a
   Callers window. In memory it was seen to be 0 then */
void far pascal listPaths(window *w)
{
	callersData *d = w->data;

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

void far pascal collectCalled(callersData *d)
{
	area far *a;
	int i;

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
	window *w;
	callersData *d;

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
#ifndef BC30
			if (number && (at = findItem(d->called, (void *)number)) != 0)
				d->areaLines->top = d->areaLines->line = at;
#endif
			redraw = 1;
			listPaths(w);
			setCurrentTitle(w, callersTitle);
			addWindow(w);
#ifdef BC30
		} else
			return 0;
	} else {
		d = (w = frontWindow)->data;
		changeOfKind(w, W_CALLERS);
	}
	if (number && (at = findItem(d->called, (void *)number)) != 0) {
		d->areaLines->top = d->areaLines->line = at;
		changePane(w, AREAS_PANE);
	}
#else
			changePane(w, AREAS_PANE);
		} else
			return 0;
	}
#endif
	return 1;
}

int far openACallersWindow(place *size)
{
	return showTheCallersOfArea(size, 0);
}

/* ---- printing */

int far printCallersPath(pair *p, void *context)
{
	printLine(p->first);
	dispose(p->first);
	return 1;
}

int far printCallersOf(int number)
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

void far pascal printCallers(window *w)
{
	callersData *d = w->data;

	if (listCount(d->called)) {
		printLine("Routine caller statistics");
		printLine("Name");
		printLine("  Count  Called from");
		printLine("");
		forEach(d->called, (visitor)printCallersOf, w);
	}
}

/* ---- the menus */

int far inspectCalledArea(window *w)
{
	area far *a;

	if ((a = selectedArea(w)) != 0)
		inspectAreaCode(a);
	/* match: no return; the answer is what that function has left in AX */
}

/* the lines of the list in pickCaller(): the callers of a path, whose number is CONTEXT */
char * far callerLine(int n, int path)
{
	area far *a;
#ifdef BC30
	char text[128];

	a = *(callersOfPath(calledArea, path) + n - 1);
	addressText(&a->at, text, a->kind);
	strcpy(scratch, text);
#else

	a = *(callersOfPath(calledArea, path) + n - 1);
	addressText(&a->at, scratch, a->kind);
#endif
	return scratch;
}

int far callerCount(int path)
{
	return depthOfPath(calledArea, path);
}

/* one of the callers in the selected path, or 0 */
static area far * far pickCaller(window *w)
{
	callersData *d = w->data;
	int path;
	int n;

	path = (int)secondOf(d->paths, d->pathLines->line);
	if ((calledArea = selectedArea(w)) != 0 && callerCount(path)) {
		n = pickFromList(&headings[PICK_CALLER], (lineText)callerLine, WITHOUT_VALUE (lineCounter)callerCount, 0,
			(void far *)(long)path, FIND_NOTHING);
		if (n)
			return *(callersOfPath(calledArea, path) + n - 1);
	}
	return 0;
}

int far showCallerProfile(window *w)
{
	area far *a;

	return (a = pickCaller(w)) != 0 ? newProfileWindow(0, areaNumber(a), 0) : 0;
}

int far showCallerAreas(window *w)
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

int far showCallerInModule(window *w)
{
	area far *a;

	return (a = pickCaller(w)) != 0 ? inspectAreaCode(a) : 0;
}

char * far sortCallersText(void)
{
	return orderTexts[DATA(frontWindow)->order];
}

static void near pascal showNewOrder(window *w)
{
	listPaths(w);
	if (menusOpen || dialogState) {
		changeOfKind(w, W_CALLERS);
		updateScreen(0);
	} else
		showCallPaths(w, PS_ENTER);
}

#ifdef BC30
int far alternatePathOrder(window *w)
{
	callersData *d = DATA(frontWindow);

	d->order = 1 - d->order;
	showNewOrder(frontWindow);
	return 0;
}
#else
int far orderPathsByCalls(window *w)
{
	DATA(w)->order = BY_CALL;
	showNewOrder(w);
	return 0;
}

int far orderByFrequency(window *w)
{
	DATA(w)->order = BY_FREQUENCY;
	showNewOrder(w);
	return 0;
}

int far chosenPathOrder(window *w)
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
#endif

void far noteAllCallers(void)
{
	if (!hasCallers()) {
		noteWholeStack();
		requestAreasChange(0, 0, AREAS_ALL, CH_OPTION);
		doTheChanges(0);
	}
}

void far refreshCallersWindow(window *w)
{
	collectCalled(w->data);
	showNewOrder(w);
}
