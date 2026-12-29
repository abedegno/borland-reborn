/* target: ovr132 */
/* opts: -mm -O -d -Y -Z */
/* LOADUI.C: "Open", "Program reset", and what the screen shows when a program has been loaded */
#include <dos.h>
#include "VIDEO.H"
#include "COMMANDS.H"
#include "ASK.H"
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

#define PROGRAM_IS_RESIDENT 88		/* "Can't do this when user program is resident" */
#define TITLE_PROGRAM	26		/* headings: "Enter program name to load" */

static list *openNames;			/* the names typed for "Open" */
char startStage;

static place newWindows = { 0, 1 };	/* the first window goes under the menu */

/* show the program after it has been loaded: its first line in a Module window, or a CPU window when there is no source.
   IS_NEW: it has just been loaded, so let it run up to that line */
void far pascal showNewProgram(register int isNew)
{
	place cursor;
	address start;
	sourcePlace line;
	window *w;

	getPlace(&cursor);
	start.segment = 0;
	placeCursor(&newWindows);
	rectanglesGiven = 1;
	if (!startAtEntry && hasProgramName() && (programStartPlace(&start), (char)1) && placeOf(&start, &line) > 0) {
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
			reloadingPart = 2;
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
	sourcePlace line;

	start = programAt;
	if (!startAtEntry && startStage != START_IN_DLL_ONLY) {
		programStartPlace(&start);
		if (placeOf(&start, &line) > 0)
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
			if (isWindows() && findKind(W_MODULE) && programPlace.line > 0)
				showSourceAt(&programPlace, 0);
		}
	} else if (isWindows())
		revealCpuWindow();
	startStage = START_NORMAL;
	reloadingPart = 0;
}

/* say why a program was not loaded: the number of a message */
void far pascal sayWhatFailed(register int number)
{
	place cursor;

	getPlace(&cursor);
	placeCursor(&origin);
	showMessage(&messages[number]);
	placeCursor(&cursor);
}

/* forget what belonged to the old program */
static void near forgetProgram(void)
{
	clearMessages();
	clearAllBreakpoints();
	emptyWatchList();
	dropHistory();
	eraseAllWindows();
	forgetSourceFile();
}

/* LOADED or the number of a message */
int far loadOther(register char *command)
{
	register int answer;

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
	register int answer;
	register char *name;

	if (!mayLeaveWindows())
		return 0;
	if (isResident) {
		showMessage(&errors[WHILE_RESIDENT]);
		return 0;
	}
	if ((name = chooseFileName(&headings[TITLE_PROGRAM], "*.exe", FILE_ANY, &openNames)) != 0) {
		answer = loadOther(name);
		dispose(name);
		resetProgramScreen();
		showNewProgram(1);
		if (answer != LOADED) {
			redrawOrShow();
			sayWhatFailed(answer);
		}
	}
}

/* load the program again; STAGE is for reloadingPart: 0 to leave it at its entry, 1 when the caller runs it, 2 to run it to
   its start. 1 when it is loaded */
int far pascal reloadAndRun(int stage)
{
	register int answer;

	if (!mayLeaveWindows())
		return 0;
	if (isResident) {
		showMessage(&errors[WHILE_RESIDENT]);
		return 0;
	}
	if ((answer = reloadProgram()) == LOADED) {
		resetProgramScreen();
		keepAllContents();
		redraw = 1;
		redrawCpu();
		changedKind(W_EVERY);
		if (stage) {
			reloadingPart = stage;
			if (reloadingPart == 2)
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
	if (!mayLeaveWindows())
		return 0;
	if (programIsResident)
		showMessage(&errors[PROGRAM_IS_RESIDENT]);
	else if (hasProgramName()) {
		statusToShow = 0;
		if (!isTableOfProgram())
			loadNewTable(programPath(), 0);
		return reloadAndRun(2);
	} else
		showMessage(&errors[NO_PROGRAM_HERE]);
	return 0;
}
