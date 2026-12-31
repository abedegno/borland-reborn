/* tprof: ovr071 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr080 */
/* tprofw bc30: seg008_1652 */
/* ROUTWIN.C: the Routines window, and loading a program: "Open" and "Program reset".

   The window is what Turbo Profiler has made of Turbo Debugger's Variables window (VARWIN.C). The left pane has the global
   routines, the right one the routines of one module. The numbers of symbols are not kept in a list. ROUTINES.C knows the
   symbol of one line, and goes from there to the line that is wanted; until 2.0 each pane knew one, and went backwards, too */
#ifdef BC30
#define IN_ROUTWIN
#endif
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "ASK.H"
#include "CALLWIN.H"
#include "COMMANDS.H"
#include "CONFIG.H"
#include "HINTTEXT.H"
#include "KEYS.H"
#include "LISTPANE.H"
#include "LOADPROG.H"
#include "MAINCMDS.H"
#include "MEMORY.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "MODWIN.H"
#include "OVERWIN.H"
#include "PROFWIN.H"
#include "ROUTINES.H"
#include "ROUTWIN.H"
#include "RUNNING.H"
#include "SCREEN.H"
#include "SRCWIN.H"
#include "TEXTS.H"
#include "TOOLS.H"

typedef struct {
	int module;			/* whose routines are in the right pane, or 0 */
	int unused;			/* TD had the function there whose variables show */
	int inModule;			/* routines of it */
	int units;			/* of Turbo Pascal; if there are some the left pane is not sorted */
	listPane *globals;
#ifdef BC30
	listPane *locals;
#else
	int globalLine;			/* a line of the left pane, from 1, ... */
	int globalNumber;		/* ... and the number of its symbol */
	listPane *locals;
	int localLine;			/* the same for the right pane */
	int localNumber;
#endif
} routinesData;

#define ENTER_PROGRAM	9		/* headings: "Enter program name to load" */

int far viewRoutineProfile(window *w);
int far viewSelectedArea(window *w);
int far showCallersOf(window *w);
int far inspectItsSource(window *w);
int far showOtherModule(window *w);
void far disposeRoutines(window *w);
void far showProgramNames(window *w, int what);
void far showRoutinesLocal(window *w, int what);
int far keyInProgram(window *w, int key);
int far keyInModule(window *w, int key);
int far markAllList(window *w, int what);
int far markInLocals(window *w, int what);
void far addRoutineLists(window *w);
int far countLinesInProgram(window *w);
char * far globalOfLine(int n, window *w);
int far colourRoutineLine(int n, window *w);
int far localColour(int n, window *w);
int far countInModule(window *w);
char * far localOfLine(int n, window *w);

extern menuItem MENU_FAR globalItems[], MENU_FAR moduleRoutineItems[];
menu MENU_FAR globalMenu = { globalItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR globalItems[] = {
	{ areasTitle, 'A', viewSelectedArea, 0, 0, BY_VERSION(303, 311), 0, 0, MI_CLOSES, HT_ROUTINES_AREAS },
	{ callersTitle, 'C', showCallersOf, 0, 0, BY_VERSION(304, 312), 0, 0, MI_CLOSES, HT_ROUTINES_CALLERS },
	{ moduleTitle, 'M', inspectItsSource, 0, 0, BY_VERSION(305, 313), 0, 0, MI_CLOSES, HT_ROUTINES_MODULE },
	{ profileTitle, 'P', viewRoutineProfile, 0, 0, BY_VERSION(306, 314), 0, 0, MI_CLOSES, HT_ROUTINES_PROFILE },
	{ 0 }
};
menu MENU_FAR moduleRoutineMenu = { moduleRoutineItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR moduleRoutineItems[] = {
	{ "Local module", 'L', showOtherModule, 0, 0, BY_VERSION(307, 315), 0, 1, MI_CLOSES, HT_LOCALS_LOCAL_MODULE },
	{ areasTitle, 'A', viewSelectedArea, 0, 0, BY_VERSION(308, 316), 0, 0, MI_CLOSES, HT_LOCALS_AREAS },
	{ callersTitle, 'C', showCallersOf, 0, 0, BY_VERSION(309, 317), 0, 0, MI_CLOSES, HT_LOCALS_CALLERS },
	{ moduleTitle, 'M', inspectItsSource, 0, 0, BY_VERSION(310, 318), 0, 0, MI_CLOSES, HT_LOCALS_MODULE },
	{ profileTitle, 'P', viewRoutineProfile, 0, 0, BY_VERSION(311, 319), 0, 0, MI_CLOSES, HT_LOCALS_PROFILE },
	{ 0 }
};
#define PROGRAM_HELP	BY_VERSION(301, 309)
#define MODULE_HELP	BY_VERSION(302, 310)
paneType moduleRoutinePane = { showRoutinesLocal, keyInModule, 0, markInLocals, &moduleRoutineMenu, CLICK_AND_HELP(0, MODULE_HELP) };
paneType globalPane = { showProgramNames, keyInProgram, 0, markAllList, &globalMenu, CLICK_AND_HELP(0, PROGRAM_HELP) };
place leastRoutines = { 35, 3 }, usualRoutines = { 66, 9 };
windowType routineWindow = { &leastRoutines, SET_DATA, WB_SINGLE, addRoutineLists, disposeRoutines, W_ROUTINES, sizeof(routinesData),
	PROGRAM_HELP };

list *programNames;			/* typed for "Open" */

/* ---- the panes */
#define GLOBAL_PANE	1
#define LOCAL_PANE	2

void far disposeRoutines(window *w)
{
	routinesData *d = w->data;

	if (w && d) {
		dispose(d->globals);
		dispose(d->locals);
	}
}

void far showProgramNames(window *w, int what)
{
	routinesData *d = w->data;

	selectPane(w, GLOBAL_PANE);
	if (d->units)
		showList(w, d->globals, what);
	else
		showListAndCursor(w, d->globals, what);
}

void far showRoutinesLocal(window *w, int what)
{
	selectPane(w, LOCAL_PANE);
	showList(w, ((routinesData *)w->data)->locals, what);
}

int far keyInProgram(window *w, int key)
{
	routinesData *d = w->data;

	if (d->units)
		return listKey(w, d->globals, key);
	return findSortedLine(w, d->globals, key);
}

int far keyInModule(window *w, int key)
{
	return listKey(w, ((routinesData *)w->data)->locals, key);
}

int far markAllList(window *w, int what)
{
	routinesData *d = w->data;

	return markCurrentItem(w, d->globals, what, d->units ? 0 : 1);
}

int far markInLocals(window *w, int what)
{
	return markCurrentItem(w, ((routinesData *)w->data)->locals, what, 0);
}

void far addRoutineLists(window *w)
{
	place size;

	WHOLE(size) = insideWidth(w) / 2;	/* the columns; no rows: as high as the window */
	addPane(w, 1, &size, &moduleRoutinePane);
	addPane(w, 0, 0, &globalPane);
}

#ifdef BC30
/* the number of the symbol in line N of the left pane */
static int far pascal symbolOfGlobal(unsigned n, window *w)
{
	int number = 0;
	routinesData *d = w->data;

	if (routineGlobals)
		if (!d->units)
			number = globalRoutine(n);
		else
			number = procedureInUnit(n);
	return number;
}

/* the same for the right pane */
static int far pascal symbolOfLocal(unsigned n, window *w)
{
	int number = 0;
	routinesData *d = w->data;

	if (d->inModule)
		number = routineOfModule(d->module, n);
	return number;
}
#else
/* the number of the symbol in line N of the left pane */
static int far pascal symbolOfGlobal(unsigned n, window *w)
{
	int distance;
	routinesData *d = w->data;

	if (routineGlobals)
		if (!d->units) {
			if ((distance = n - d->globalLine) > 0)
				while (distance--) {
					d->globalLine++;
					d->globalNumber = nextRoutineInTheNameOrder(d->globalNumber, 0, 0);
				}
			else if (distance < 0)
				if (n / 2 > -distance)
					while (distance++) {
						d->globalLine--;
						d->globalNumber = previousGlobalByName(d->globalNumber, 0);
					}
				else {		/* it is nearer to the start */
					d->globalLine = 1;
					d->globalNumber = nextRoutineInTheNameOrder(1, 0, 1);
					symbolOfGlobal(n, w);
				}
		} else {
			d->globalLine = n;
			d->globalNumber = procedureInUnit(n);
		}
	return d->globalNumber;
}

/* the same for the right pane */
static int far pascal symbolOfLocal(unsigned n, window *w)
{
	int distance;
	routinesData *d = w->data;

	if (d->inModule)
		if ((distance = n - d->localLine) > 0)
			while (distance--) {
				d->localLine++;
				d->localNumber = nextFunctionInAModule(d->localNumber, d->module, 0);
			}
		else if (distance < 0)
			if (n / 2 > -distance)
				while (distance++) {
					d->localLine--;
					d->localNumber = precedingInAModule(d->localNumber, d->module);
				}
			else {
				d->localLine = 1;
				d->localNumber = nextFunctionInAModule(1, d->module, 1);
				symbolOfLocal(n, w);
			}
	return d->localNumber;
}
#endif

int far countLinesInProgram(window *w)
{
	return routineGlobals;
}

static int far numberOfGlobal(int n, window *w)
{
	n = symbolOfGlobal(n, w);
	return symbolTable->globalCount ? numberOfGlobalByName(n) : n;
}

char * far globalOfLine(int n, window *w)
{
	if (symbolTable->globalCount)
		return routineNameOf(numberOfGlobal(n, w), (int)w);
	return qualifiedNameWithUnit(symbolOfGlobal(n, w), (int)w);
}

/* routines that are areas have another colour */
static int near pascal colourOfSymbol(window *w, int number)
{
	address at;

	addressOfNumbered(number, &at);
	return findArea(&at) ? w->colours->markedText | w->colours->background : w->colours->text | w->colours->background;
}

int far colourRoutineLine(int n, window *w)
{
	return colourOfSymbol(w, numberOfGlobal(n, w));
}

int far localColour(int n, window *w)
{
	return colourOfSymbol(w, symbolOfLocal(n, w));
}

int far countInModule(window *w)
{
	routinesData *d = w->data;

	return d->inModule;
}

char * far localOfLine(int n, window *w)
{
	return routineNameOf(symbolOfLocal(n, w), (int)w);
}

/* ---- the window */
void far pascal listRoutinesOfModule(window *w, int module)
{
	routinesData *d = w->data;

	d->module = module;
	if (d->module)
		d->inModule = routinesInModule(d->module);
	else
		d->inModule = 0;
#ifdef BC30
	forgetRoutineSearches();
#else
	if (d->units)
		d->globalNumber = nextRoutineSymbolFrom(1, 0, 1);
	else
		d->globalNumber = nextRoutineInTheNameOrder(1, 0, 1);
	d->localNumber = nextFunctionInAModule(1, d->module, 1);
	d->globalLine = d->localLine = 1;
#endif
}

void far refreshRoutines(void)
{
	window *w;

	w = findKind(W_ROUTINES);
	if (w)
		listRoutinesOfModule(w, programPlace.module);
}

int far pascal openRoutineWindow(place *size)
{
	rectangle frame;
	place *wanted;
	window *w;
	routinesData *d;

	if (!hasProgramName()) {
		showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
	if (!showKind(W_ROUTINES)) {
		wanted = size ? size : &usualRoutines;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &routineWindow)) != 0) {
			d = w->data;
			redraw = 1;
			selectPane(w, GLOBAL_PANE);
#ifdef BC30
			d->globals = newFunctionPane((lineText)globalOfLine, (lineCounter)countLinesInProgram, (lineColourer)colourRoutineLine,
				w);
#else
			d->globals = NEW_LINES(globalOfLine, countLinesInProgram, w);
#endif
			selectPane(w, LOCAL_PANE);
#ifdef BC30
			d->locals = newFunctionPane((lineText)localOfLine, (lineCounter)countInModule, (lineColourer)localColour, w);
#else
			d->locals = NEW_LINES(localOfLine, countInModule, w);
#endif
			if (!d->globals || !d->locals)
				return noRoomForWindow(w);
#ifndef BC30
			d->globals->from.functions.colour = (lineColourer)colourRoutineLine;
			d->locals->from.functions.colour = (lineColourer)localColour;
#endif
			d->units = countUnits();
			listRoutinesOfModule(w, programPlace.module);
			setCurrentTitle(w, routinesTitle);
			addWindow(w);
			changePane(w, GLOBAL_PANE);
		} else
			return 0;
	}
	return 1;
}

int far pascal selectedRoutineAddress(window *w, address *to)
{
	routinesData *d = w->data;		/* match: D comes first, and NUMBER is not `register' */
	int number;

	if (w->pane == GLOBAL_PANE)
		number = numberOfGlobal(d->globals->line, w);
	else
		number = symbolOfLocal(d->locals->line, w);
	if (number)
		addressOfNumbered(number, to);
	return number;
}

static area far * near pascal selectedArea(window *w)
{
	address at;

	return selectedRoutineAddress(w, &at) ? findArea(&at) : 0;
}

/* ---- the commands of the local menus. They go to the area of the selected routine.
   match: the first four have no answer, as AX has what the last call left */
int far viewRoutineProfile(window *w)
{
	area far *a;

	a = selectedArea(w);
	newProfileWindow(0, a ? areaNumber(a) : 0, 0);
}

int far showCallersOf(window *w)
{
	area far *a;

	a = selectedArea(w);
	showTheCallersOfArea(0, a ? areaNumber(a) : 0);
}

int far inspectItsSource(window *w)
{
	area far *a;

	a = selectedArea(w);
	if (a)
		inspectAreaCode(a);
}

int far viewSelectedArea(window *w)
{
	area far *a;
	address at;

	/* match: the switch, for with an `if' the jumps are others */
#ifdef BC30
	a = selectedArea(w);
	if (!a)
		goto open;
	at.segment = a->at.segment;
	at.offset = a->at.offset;
	switch (showInAreas(&at)) {
	case 0:
open:
		makeAreasWindow(0);
	}
#else
	a = selectedArea(w);
	if (a) {
		at.segment = a->at.segment;
		at.offset = a->at.offset;
		switch (showInAreas(&at)) {
		case 0:
			break;
		default:
			return;
		}
	}
	makeAreasWindow(0);
#endif
}

int far showOtherModule(window *w)
{
	int module;

	if ((module = pickModuleToUse()) != 0) {
		listRoutinesOfModule(w, module);
		showRoutinesLocal(w, PS_DRAW);
		showRoutinesLocal(w, PS_ENTER);
	}
	return module;
}

/* ---- loading a program */
int far loadOther(char *command)
{
	int answer;

	saveAreasNow();
	resetTheCounters();
	placeCursor(&origin);
	disposeOfAllAreas();
	eraseAllWindows();
	drawTopLine();
	forgetRun();
	forgetSourceFile();
	answer = loadCommandLine(command);
#if defined(BC30) && !defined(TDW)
	zeroTheOverlayCounts();
#endif
	forgetLastFound();
	return answer;
}

void far loadProgramNamed(char *name)
{
	int answer;

	answer = loadOther(name);
	dispose(name);
	if (answer != LOADED) {
		redrawOrShow();
		explainWhyFailed(answer);
	}
	showNewProgram(1);
}

void far askProgram(void)
{
	char *name;

	name = chooseFileName(&headings[ENTER_PROGRAM], "*.exe", FILE_ANY, &programNames);
	if (name)
		loadProgramNamed(name);
}

/* 1 when it is loaded. WITHTABLE: the symbol table is read again, too */
static int far loadOnceMore(int withTable)
{
	int module = chosenModule;
	int answer;
	int unused;
	int done = 0;

	forgetRun();
#ifdef BC30
	if (withTable)
		rememberDlls();
#endif
	if ((answer = withTable ? loadCommandLine(0) : reloadProgram()) == LOADED) {
		unused = chosenModule;		/* nothing uses it */
#ifdef BC30
		if (withTable)
			forgetDlls();
		redraw = 1;
		if (profileMode != MODE_COVERAGE && runsWanted == finishedRunTotal)
			resetTheCounters();
#else
		redraw = 1;
		if (profileMode != MODE_COVERAGE)
			resetTheCounters();
#endif
		changedKind(W_EVERY);
		done = 1;
	} else if (!programShown) {
		placeCursor(&origin);
		showMessage(&messages[answer]);
	}
	switchToModule(module);
	return done;
}

int far restartProgramNow(void)
{
	if (!hasProgramName()) {
		showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
	return loadOnceMore(0);
}

int far reloadTheProgram(void)
{
	int done = 0;

	if (hasProgramName()) {
#ifdef BC30
		saveAreasNow();
#endif
		if (!headerOfSymbols.symbols) {
			unloadProgram();
			disposeFarBlocks();
			if (newAreas() == NO_ROOM_FOR_AREAS)
				disposeFarBlocks();
			done = loadOnceMore(0);
		} else
			done = loadOnceMore(1);
#ifdef BC30
		chooseFirstAreas();
#else
		if (!done)
#endif
			doTheChanges(1);
	}
	return done;
}

void far pascal explainWhyFailed(int number)
{
	place cursor;

	getPlace(&cursor);
	placeCursor(&origin);
#ifdef TDW
	if (programShown)
		takeScreenBack();
	showPointer();
#endif
	showMessage(&messages[number]);
#ifndef BC30
	if (waitAfterMessage == 1)
		readKey();
#endif
	placeCursor(&cursor);
}
