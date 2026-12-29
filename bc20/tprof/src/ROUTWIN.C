/* tprof: ovr071 */
/* opts: -mm -O -d -Y -Z */
/* ROUTWIN.C: the Routines window, and loading a program: "Open" and "Program reset".

   The window is what Turbo Profiler has made of Turbo Debugger's Variables window (VARWIN.C). The left pane has the global
   routines, the right one the routines of one module. The numbers of symbols are not kept in a list. A pane only knows the
   symbol of one of its lines, and goes from there to the line that is wanted, forwards or backwards */
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "ASK.H"
#include "CALLWIN.H"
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
	int globalLine;			/* a line of the left pane, from 1, ... */
	int globalNumber;		/* ... and the number of its symbol */
	listPane *locals;
	int localLine;			/* the same for the right pane */
	int localNumber;
} routinesData;

#define ENTER_PROGRAM	9		/* headings: "Enter program name to load" */

int far viewSelectedArea(window *w);
int far showCallersOf(window *w);
int far inspectItsSource(window *w);
int far viewRoutineProfile(window *w);
int far showOtherModule(window *w);
void far showProgramNames(window *w, int what);
int far keyInProgram(window *w, int key);
int far markAllList(window *w, int what);
void far showRoutinesLocal(window *w, int what);
int far keyInModule(window *w, int key);
int far markInLocals(window *w, int what);
void far addRoutineLists(window *w);
void far disposeRoutines(window *w);
char * far globalOfLine(int n, window *w);
int far countLinesInProgram(window *w);
int far colourRoutineLine(int n, window *w);
char * far localOfLine(int n, window *w);
int far countInModule(window *w);
int far localColour(int n, window *w);

extern menuItem globalItems[], moduleRoutineItems[];
menu globalMenu = { globalItems, 0, 0, 0, ML_FIRST, 0 };
menuItem globalItems[] = {
	{ areasTitle, 'A', viewSelectedArea, 0, 0, 303, 0, 0, MI_CLOSES, HT_ROUTINES_AREAS },
	{ callersTitle, 'C', showCallersOf, 0, 0, 304, 0, 0, MI_CLOSES, HT_ROUTINES_CALLERS },
	{ moduleTitle, 'M', inspectItsSource, 0, 0, 305, 0, 0, MI_CLOSES, HT_ROUTINES_MODULE },
	{ profileTitle, 'P', viewRoutineProfile, 0, 0, 306, 0, 0, MI_CLOSES, HT_ROUTINES_PROFILE },
	{ 0 }
};
menu moduleRoutineMenu = { moduleRoutineItems, 0, 0, 0, ML_FIRST, 0 };
menuItem moduleRoutineItems[] = {
	{ "Local module", 'L', showOtherModule, 0, 0, 307, 0, 1, MI_CLOSES, HT_LOCALS_LOCAL_MODULE },
	{ areasTitle, 'A', viewSelectedArea, 0, 0, 308, 0, 0, MI_CLOSES, HT_LOCALS_AREAS },
	{ callersTitle, 'C', showCallersOf, 0, 0, 309, 0, 0, MI_CLOSES, HT_LOCALS_CALLERS },
	{ moduleTitle, 'M', inspectItsSource, 0, 0, 310, 0, 0, MI_CLOSES, HT_LOCALS_MODULE },
	{ profileTitle, 'P', viewRoutineProfile, 0, 0, 311, 0, 0, MI_CLOSES, HT_LOCALS_PROFILE },
	{ 0 }
};
#define PROGRAM_HELP	301
#define MODULE_HELP	302
paneType moduleRoutinePane = { showRoutinesLocal, keyInModule, 0, markInLocals, &moduleRoutineMenu, MODULE_HELP };
paneType globalPane = { showProgramNames, keyInProgram, 0, markAllList, &globalMenu, PROGRAM_HELP };
place leastRoutines = { 35, 3 }, usualRoutines = { 66, 9 };
windowType routineWindow = { &leastRoutines, SET_DATA, WB_SINGLE, addRoutineLists, disposeRoutines, W_ROUTINES, sizeof(routinesData),
	PROGRAM_HELP };

list *programNames;			/* typed for "Open" */

/* ---- the panes */
#define GLOBAL_PANE	1
#define LOCAL_PANE	2

void far disposeRoutines(register window *w)
{
	register routinesData *d = w->data;

	if (w && d) {
		dispose(d->globals);
		dispose(d->locals);
	}
}

void far showProgramNames(register window *w, int what)
{
	register routinesData *d = w->data;

	selectPane(w, GLOBAL_PANE);
	if (d->units)
		showList(w, d->globals, what);
	else
		showListAndCursor(w, d->globals, what);
}

void far showRoutinesLocal(register window *w, register int what)
{
	selectPane(w, LOCAL_PANE);
	showList(w, ((routinesData *)w->data)->locals, what);
}

int far keyInProgram(register window *w, int key)
{
	register routinesData *d = w->data;

	if (d->units)
		return listKey(w, d->globals, key);
	return findSortedLine(w, d->globals, key);
}

int far keyInModule(register window *w, register int key)
{
	return listKey(w, ((routinesData *)w->data)->locals, key);
}

int far markAllList(register window *w, int what)
{
	register routinesData *d = w->data;

	return markCurrentItem(w, d->globals, what, d->units ? 0 : 1);
}

int far markInLocals(register window *w, register int what)
{
	return markCurrentItem(w, ((routinesData *)w->data)->locals, what, 0);
}

void far addRoutineLists(register window *w)
{
	place size;

	WHOLE(size) = insideWidth(w) / 2;	/* the columns; no rows: as high as the window */
	addPane(w, 1, &size, &moduleRoutinePane);
	addPane(w, 0, 0, &globalPane);
}

/* the number of the symbol in line N of the left pane */
static int far pascal symbolOfGlobal(unsigned n, window *w)
{
	register int distance;
	register routinesData *d = w->data;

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
	register int distance;
	register routinesData *d = w->data;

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

int far countLinesInProgram(window *w)
{
	return routineGlobals;
}

static int far numberOfGlobal(register int n, register window *w)
{
	n = symbolOfGlobal(n, w);
	return symbolTable->globalCount ? numberOfGlobalByName(n) : n;
}

char * far globalOfLine(register int n, register window *w)
{
	if (symbolTable->globalCount)
		return routineNameOf(numberOfGlobal(n, w), (int)w);
	return qualifiedNameWithUnit(symbolOfGlobal(n, w), (int)w);
}

/* routines that are areas have another colour */
static int near pascal colourOfSymbol(register window *w, register int number)
{
	address at;

	addressOfNumbered(number, &at);
	return findArea(&at) ? w->colours->markedText | w->colours->background : w->colours->text | w->colours->background;
}

int far colourRoutineLine(register int n, register window *w)
{
	return colourOfSymbol(w, numberOfGlobal(n, w));
}

int far localColour(register int n, register window *w)
{
	return colourOfSymbol(w, symbolOfLocal(n, w));
}

int far countInModule(register window *w)
{
	register routinesData *d = w->data;

	return d->inModule;
}

char * far localOfLine(register int n, register window *w)
{
	return routineNameOf(symbolOfLocal(n, w), (int)w);
}

/* ---- the window */
void far pascal listRoutinesOfModule(register window *w, int module)
{
	register routinesData *d = w->data;

	d->module = module;
	if (d->module)
		d->inModule = routinesInModule(d->module);
	else
		d->inModule = 0;
	if (d->units)
		d->globalNumber = nextRoutineSymbolFrom(1, 0, 1);
	else
		d->globalNumber = nextRoutineInTheNameOrder(1, 0, 1);
	d->localNumber = nextFunctionInAModule(1, d->module, 1);
	d->globalLine = d->localLine = 1;
}

void far refreshRoutines(void)
{
	register window *w;

	if ((w = findKind(W_ROUTINES)) != 0)
		listRoutinesOfModule(w, programPlace.module);
}

int far pascal openRoutineWindow(place *size)
{
	rectangle frame;
	place *wanted;
	register window *w;
	register routinesData *d;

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
			d->globals = newFunctionPane((lineText)globalOfLine, 0, (lineCounter)countLinesInProgram, w);
			selectPane(w, LOCAL_PANE);
			d->locals = newFunctionPane((lineText)localOfLine, 0, (lineCounter)countInModule, w);
			if (!d->globals || !d->locals)
				return noRoomForWindow(w);
			d->globals->from.functions.colour = (lineColourer)colourRoutineLine;
			d->locals->from.functions.colour = (lineColourer)localColour;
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

int far pascal selectedRoutineAddress(register window *w, address *to)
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

static area far * near pascal selectedArea(register window *w)
{
	address at;

	return selectedRoutineAddress(w, &at) ? findArea(&at) : 0;
}

/* ---- the commands of the local menus. They go to the area of the selected routine.
   match: the first four have no answer, as AX has what the last call left */
int far viewRoutineProfile(register window *w)
{
	area far *a;

	a = selectedArea(w);
	newProfileWindow(0, a ? areaNumber(a) : 0, 0);
}

int far showCallersOf(register window *w)
{
	area far *a;

	a = selectedArea(w);
	showTheCallersOfArea(0, a ? areaNumber(a) : 0);
}

int far inspectItsSource(register window *w)
{
	area far *a;

	a = selectedArea(w);
	if (a)
		inspectAreaCode(a);
}

int far viewSelectedArea(register window *w)
{
	area far *a;
	address at;

	a = selectedArea(w);
	if (a) {
		at.segment = a->at.segment;
		at.offset = a->at.offset;
		/* match: with an `if' the jumps are others */
		switch (showInAreas(&at)) {
		case 0:
			break;
		default:
			return;
		}
	}
	makeAreasWindow(0);
}

int far showOtherModule(register window *w)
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
int far loadOther(register char *command)
{
	register int answer;

	saveAreasNow();
	resetTheCounters();
	placeCursor(&origin);
	disposeOfAllAreas();
	eraseAllWindows();
	drawTopLine();
	forgetRun();
	forgetSourceFile();
	answer = loadCommandLine(command);
	forgetLastFound();
	return answer;
}

void far loadProgramNamed(register char *name)
{
	register int answer;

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
	register char *name;

	if ((name = chooseFileName(&headings[ENTER_PROGRAM], "*.exe", FILE_ANY, &programNames)) != 0)
		loadProgramNamed(name);
}

/* 1 when it is loaded. WITHTABLE: the symbol table is read again, too */
static int far loadOnceMore(int withTable)
{
	int module = chosenModule;
	int unused;
	register int answer;
	register int done = 0;

	forgetRun();
	if ((answer = withTable ? loadCommandLine(0) : reloadProgram()) == LOADED) {
		unused = chosenModule;		/* nothing uses it */
		redraw = 1;
		if (profileMode != MODE_COVERAGE)
			resetTheCounters();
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
	register int done = 0;

	if (hasProgramName()) {
		if (!headerOfSymbols.symbols) {
			unloadProgram();
			disposeFarBlocks();
			if (newAreas() == NO_ROOM_FOR_AREAS)
				disposeFarBlocks();
			done = loadOnceMore(0);
		} else
			done = loadOnceMore(1);
		if (!done)
			doTheChanges(1);
	}
	return done;
}

void far pascal explainWhyFailed(register int number)
{
	place cursor;

	getPlace(&cursor);
	placeCursor(&origin);
	showMessage(&messages[number]);
	if (waitAfterMessage == 1)
		readKey();
	placeCursor(&cursor);
}
