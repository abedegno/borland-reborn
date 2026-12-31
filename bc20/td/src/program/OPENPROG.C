/* target: ovr132 */
/* tdw: seg005_182E */
/* td286: seg030 */
/* td286 bc30: seg031 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg007_0000 */
/* td bc30: ovr138 */
/* OPENPROG.C: "Open", "Program reset", and what the screen shows when a program has been loaded */
#include <dos.h>
#include "VIDEO.H"
#include "COMMANDS.H"
#include "ASK.H"
#if defined(BC30) && defined(TDW) && !defined(PROFILER)		/* match: before RUN.H, for the order of the variables */
#include "LOADPROG.H"
#endif
#include "RUN.H"
#include "LOADPROG.H"
#include "MSGWIN.H"
#include "BREAKS.H"
#include "WATCHES.H"
#include "CPUWIN.H"
#include "MODWIN.H"
#include "STACKWIN.H"
#include "CONFIG.H"
#include "TOOLS.H"
#ifdef BC30
#include "CLIPBRD.H"
#endif

#define PROGRAM_IS_RESIDENT BY_VERSION(88, 85)		/* "Can't do this when user program is resident" */
#define TITLE_PROGRAM	26		/* headings: "Enter program name to load" */

static list *openList;			/* the names typed for "Open" */
char startStage;

static place newWindows = { 0, 1 };	/* the first window goes under the menu */

/* show the program after it has been loaded: its first line in a Module window, or a CPU window when there is no source.
   IS_NEW: it has just been loaded, so let it run up to that line */
void far pascal showNewProgram(int isNew)
{
	place cursor;
	address start;
	sourcePlace line;
	window *w;

	getPlace(&cursor);
	start.segment = 0;
	placeCursor(&newWindows);
	rectanglesGiven = 1;
	if (!startAtEntry && hasProgramName() && (programStartPlace(&start), (char)1) && PLACE_OF(&start, &line) > 0) {
		if (isNew)
			programPlace = line;
		switchToModule(line.module);
		if (!loadWindowsFromFile(0)) {
			if (!buildModuleWindow(-1, &line, 0))
				showACpu(0);
			else {
				w = frontWindow;
				openWatchesWindow(0);
				bringToFront(w);
			}
		}
		if (isNew && compareAddresses(&start, &programCounter)) {
			if (programShown)
				moveCursor(&cursor);
			rectanglesGiven = 0;
			reloadingPart = RELOAD_TO_START;
			runToAddress(&start);
		} else
			findPlaceInModule(&programPlace, 0);
	} else if (!loadWindowsFromFile(0))
		showACpu(0);
	if (programShown)
		moveCursor(&cursor);
	rectanglesGiven = 0;
}

/* the program stands at its entry: let it run to main(), unless the configuration says to stay */
void far runToStart(void)
{
	address start;

	start = programAt;
	if (!startAtEntry && startStage != START_IN_DLL_ONLY) {
		sourcePlace line;

		programStartPlace(&start);
		if (PLACE_OF(&start, &line) > 0)
			programPlace = line;
		switchToModule(line.module);
		if (compareAddresses(&start, &programCounter)) {
			if (startStage)
				startStage = START_NORMAL;
			else
				startStage = START_ON_THE_WAY;
			runToAddress(&start);
		} else {
			changedKind(W_MODULE);
#ifndef TD286
			if (isWindows() && findKind(W_MODULE) && programPlace.line > 0)
				showSourceAt(&programPlace, 0);
#endif
		}
	}
#ifndef TD286
	else if (isWindows())
		revealCpuWindow();
#endif
	startStage = START_NORMAL;
	reloadingPart = RELOAD_TO_ENTRY;
}

/* say why a program was not loaded: the number of a message */
void far pascal sayWhatFailed(int number)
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
	placeCursor(&cursor);
}

/* forget what belonged to the old program */
static void near forgetProgram(void)
{
#ifndef TD286
	clearMessages();
#endif
#ifdef BC30
	emptyClipboard();
#endif
	clearAllBreakpoints();
	emptyWatchList();
	dropHistory();
	eraseAllWindows();
	forgetSourceFile();
}

/* LOADED or the number of a message */
int far loadOther(char *command)
{
	int answer;

	placeCursor(&origin);
	redraw = 1;
	forgetProgram();
	answer = loadCommandLine(command);
	forgetLastFound();
	return answer;
}

/* "Open": 0 when it cannot be done. match: the last return is missing, for AX has what the last call left */
int far askForProgram(void)
{
	int answer;
	char *name;

#ifndef TD286
	if (!mayLeaveWindows())
		return 0;
#endif
#ifndef TDW
	if (isResident) {
		showMessage(&errors[WHILE_RESIDENT]);
		return 0;
	}
#endif
	name = chooseFileName(&headings[TITLE_PROGRAM], "*.exe", FILE_ANY, &openList);
	if (name) {
		answer = loadOther(name);
		dispose(name);
#ifndef TDW
		resetProgramScreen();
#endif
		showNewProgram(1);
		if (answer != LOADED) {
			redrawOrShow();
			sayWhatFailed(answer);
		}
	}
}

/* load the program again; STAGE is for reloadingPart: RELOAD_. 1 when it is loaded */
int far pascal reloadAndRun(int stage)
{
	int answer;

#ifndef TD286
	if (!mayLeaveWindows())
		return 0;
#endif
#ifndef TDW
	if (isResident) {
		showMessage(&errors[WHILE_RESIDENT]);
		return 0;
	}
#endif
	if ((answer = reloadProgram()) == LOADED) {
#ifndef TDW
		resetProgramScreen();
#endif
		keepAllContents();
		redraw = 1;
		redrawCpu();
		changedKind(W_EVERY);
		if (stage) {
			if ((reloadingPart = stage) == RELOAD_TO_START)
				runToStart();
		}
	} else {
		forgetProgram();
		redrawOrShow();
		sayWhatFailed(answer);
		return 0;
	}
	return 1;
}

/* "Program reset": 1 when it is loaded */
int far startAgain(void)
{
#ifndef TD286
	if (!mayLeaveWindows())
		return 0;
#endif
#ifndef TDW
	if (programIsResident)
		showMessage(&errors[PROGRAM_IS_RESIDENT]);
	else
#endif
	if (hasProgramName()) {
		statusToShow = 0;
#ifndef TD286
		if (!isTableOfProgram())
			loadNewTable(programPath(), 0);
#endif
		return reloadAndRun(RELOAD_TO_START);
	} else
		showMessage(&errors[NO_PROGRAM_HERE]);
	return 0;
}
