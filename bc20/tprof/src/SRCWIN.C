/* tprof: ovr072 ovr073 ovr074 */
/* opts: -mm -O -d -Y -Z */
/* SRCWIN.C: the Module window, which shows the source of a module. It is Turbo Debugger's MODWIN.C with other commands: areas are
   chosen at the cursor, and the Execution Profile window follows it. There are three overlays:
   the commands and the printing of modules; loading the source, the pane's functions and the choice of a module; and
   finding the window */
#include <fcntl.h>
#include "ADDRTEXT.H"
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "ASK.H"
#include "CODEWIN.H"
#include "CONFIG.H"
#include "FILES.H"
#include "FILEVIEW.H"
#include "HINTTEXT.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "MODWIN.H"
#include "OVERLAYS.H"
#include "PRINT.H"
#include "PROFWIN.H"
#include "PROGRAM.H"
#include "ROUTINES.H"
#include "SHELL.H"
#include "SRCWIN.H"
#include "SYMBOLS.H"
#include "TEXTS.H"
#include "TIMES.H"
#include "WINDOWS.H"

int getftime(int file, long *to);

/* what a Module window keeps */
typedef struct {
	fileView *view;
	list *places;			/* what was typed: numbers of lines, ... */
	list *searches;
	list *labels;
	sourcePlace place;		/* what it shows. The line is only right when it was just asked for */
	sourcePlace previous;
	char *name;			/* of the file */
} moduleData;
#define DATA(w)		((moduleData *)(w)->data)
#define THE_LINE(v)	((int)(v)->top + (v)->row + 1)	/* of the cursor, from 1 on */

#define READ_TEXT	(O_RDONLY | O_BINARY)
#define TITLE_SIZE	81

/* numbers in errors[] and headings[] */
#define NO_SOURCE	11		/* errors: "No source file for module %s" */
#define NOTHING_COUNTED	15		/* "No modules with statistics" */
#define NO_MODULES	16		/* "No modules with line number information" */
#define PICK_FILE	6		/* "Pick a source file" */
#define ENTER_LABEL	7		/* "Enter code label to position to" */

int far changeProgramRoutines(window *w);
int far everyWithSources(window *w);
int far takeModuleRoutinesOf(window *w);
int far everyLinesModule(window *w);
int far changeLineRoutineLines(window *w);
int far setTheRoutine(window *w);
int far useTheLine(window *w);
int far addMenu(window *w);
int far removeWhat(window *w);
int far editHere(window *w);
int far changeCallers(window *w);
int far changeSourceFileOf(window *w);
int far operationDialog(dialog *d, int item, int event, void *context, int key);
int far handleStackCallers(dialog *d, int item, int event, void *context, int key);

/* addMenu() and removeWhat() fill in the first text */
extern menuItem changeItems[], sourceItems[];
menu changeMenu = { changeItems, 0, 0, 0, ML_FIRST, 0 };
menuItem changeItems[] = {
	{ 0, 'A', changeProgramRoutines, 0, 0, 186, 0, 0, MI_CLOSES, HT_CHANGE_ALL },
	{ "Modules with source", 'M', everyWithSources, 0, 0, 187, 0, 0, MI_CLOSES, HT_CHANGE_WITH_SOURCE },
	{ "Routines in module", 'R', takeModuleRoutinesOf, 0, 0, 189, 0, 0, MI_CLOSES, HT_CHANGE_IN_MODULE },
	{ "Every line in module", 'E', everyLinesModule, 0, 0, 188, 0, 0, MI_CLOSES, HT_CHANGE_EVERY_LINE },
	{ "Lines in routine", 'L', changeLineRoutineLines, 0, 0, 191, 0, 0, MI_CLOSES, HT_CHANGE_LINES_IN_ROUTINE },
	{ "Current routine   Alt-F2", 'C', setTheRoutine, 0, 0, 190, 0, 0, MI_CLOSES, HT_CHANGE_CURRENT_ROUTINE },
	{ "This line             F2", 'T', useTheLine, 0, 0, 192, 0, 0, MI_CLOSES, HT_CHANGE_THIS_LINE },
	{ 0 }
};
menu sourceMenu = { sourceItems, 0, 0, 0, ML_FIRST, 'G' - '@' };
menuItem sourceItems[] = {
	{ lineWord, 'L', jumpAnyLine, 0, MF_ASKS, 102, 0, 0, MI_CLOSES, HT_MODULE_LINE },
	{ searchText, 'S', searchSource, 0, MF_ASKS, 103, 0, 0, MI_CLOSES, HT_MODULE_SEARCH },
	{ nextText, 'N', searchNext, 0, 0, 104, 0, 0, MI_CLOSES, HT_MODULE_NEXT },
	{ gotoText, 'G', showAnyRoutine, 0, MF_ASKS, 354, 0, 1, MI_CLOSES, HT_MODULE_GOTO },
	{ "Add areas", 'A', addMenu, 0, MF_ARROW, 205, 0, 0, MI_ASKS, HT_MODULE_ADD },
	{ "Remove areas", 'R', removeWhat, 0, MF_ARROW, 206, 0, 0, MI_ASKS, HT_MODULE_REMOVE },
	{ "Operation", 'O', editHere, 0, MF_ASKS, 353, 0, 0, MI_CLOSES, HT_MODULE_OPERATION },
	{ callersTitle, 'C', changeCallers, 0, MF_ASKS, 350, 0, 1, MI_CLOSES, HT_MODULE_CALLERS },
	{ moduleTitle, 'M', (menuCommand)showOther, 0, MF_ASKS, 177, 0, 0, MI_CLOSES, HT_MODULE_MODULE },
	{ "File", 'F', changeSourceFileOf, 0, MF_ASKS, 236, 0, 0, MI_CLOSES, HT_MODULE_FILE },
	{ editText, 'E', editModuleFile, 0, 0, 105, 0, 0, MI_ASKS, HT_MODULE_EDIT },
	{ 0 }
};
#define MODULE_HELP	106
paneType sourcePane = { showModulePane, moduleWindowKey, 0, markInModule, &sourceMenu, MODULE_HELP };
place leastSource = { 30, 3 }, usualSource = { 50, 12 };
windowType sourceWindow = { &leastSource, SET_TEXT, WB_SINGLE, arrangeSource, freeModule, W_MODULE, sizeof(moduleData), MODULE_HELP };

list *printedModules;		/* numbers of modules; -1: all of them */
char addWanted;			/* what the commands of changeMenu do: CH_ADD or CH_REMOVE */
char stackAreas;			/* the areas that "Stack Trace" is for: FOR_ */
#define FOR_ROUTINE	0
#define FOR_MODULE	1
#define FOR_ALL		2
long alsoUnused;			/* nothing uses it */
char startMark;
window *moduleWhenTiled;

/* ---- loading the source, the pane, and choosing a module */
#pragma codeseg SRCPANE_TEXT

area far * far pascal areaSelectedAtLine(register window *w)
{
	address at;
	register int found;

	found = codeAtCursor(w, &at);
	if (found > 0 && found < 4)
		return areaAround(&at);
	return 0;
}

int far moduleWindowKey(register window *w, int key)
{
	int done;
	int line;
	register moduleData *d = w->data;

	line = cursorLine(d->view);
	done = viewKey(w, d->view, key);
	if (cursorLine(d->view) != line)
		selectAreaInProfile(areaSelectedAtLine(w));
	return done;
}

void far showModulePane(register window *w, register int what)
{
	selectPane(w, 1);
	showView(w, DATA(w)->view, what);
	if (what == PS_DRAW && !redraw)
		selectAreaInProfile(areaSelectedAtLine(w));
}

int far markInModule(register window *w, int what)
{
	int done;
	int line;
	register moduleData *d = w->data;

	line = cursorLine(d->view);
	done = markView(w, d->view, what);
	if (cursorLine(d->view) != line)
		selectAreaInProfile(areaSelectedAtLine(w));
	return done;
}

void far pascal dropTextLines(register window *w)
{
	register moduleData *d = w->data;

	if (d && d->view) {
		forgetLines(d->view);
		d->view->shift = 0;
	}
}

void far arrangeSource(window *w)
{
	register moduleData *d = w->data;

	if (d && d->view)
		forgetLines(d->view);
	addPane(w, 0, 0, &sourcePane);
}

/* bug (read, not run): the list LABELS is not given back */
void far freeModule(window *w)
{
	register moduleData *d = w->data;

	if (w && d) {
		disposeView(d->view);
		disposeListAndItems(d->places);
		disposeListAndItems(d->searches);
		dispose(d->name);
	}
}

/* the file of the window's place */
static void near pascal openSource(window *w, int line)
{
	char name[80];
	register moduleData *d = w->data;

	closeView(d->view);
	if (findSourceFile(name, &d->place)) {
		d->view->kind = FV_ARROWS;
		openView(d->view, name, READ_TEXT);
		assignString(&d->name, name);
		selectPane(w, 1);
		goToLine(w, d->view, line);
		switchToModule(d->place.module);
	}
}

/* the title says when the file is newer than the program */
void far pascal loadSource(register window *w, register sourcePlace *place, int toFront)
{
	moduleData *d;
	unsigned long time;
	unsigned long built;
	char title[TITLE_SIZE + 1];

	d = w->data;
	d->place = *place;
	openSource(w, place->line);
	getftime(d->view->handle, (long *)&time);
	strcpy(title, "Module: ");
	strncat(title, moduleNameAt(place->module), TITLE_SIZE - strlen(title));
	strncat(title, "  File: ", TITLE_SIZE - strlen(title));
	strncat(title, d->name, TITLE_SIZE - strlen(title));
	built = fileTimeAtLink(place);
	if (built && time > built)
		strncat(title, " (modified)", TITLE_SIZE - strlen(title));
	setTitle(w, title);
	if (toFront)
		addWindow(w);
	w->pane = 1;
	showWindow(w);
}

/* besides the colour, it sets the arrow, as showView() begins at the line that it is on, and the marks that showView() and the
   printing put before the line: startMark, when an area begins there, and areaCharacter */
int far chooseLineColour(register window *w, int line)
{
	moduleData *d;
	sourcePlace at;
	address code;
	area far *a;
	register int found;

	d = w->data;
	at = d->place;
	at.line = line + 1;
	found = positionOfLine(&code, &at);
	areaCharacter = ' ';
	if (programAt.segment == code.segment && programAt.offset == code.offset && found == 1)
		d->view->arrowLine = line + 1;
	startMark = ' ';
	if (found > 0)
		if ((a = findArea(&code)) != 0 && found == 1) {
			markOfArea(a);
			startMark = AREA_ARROW;
		}
	return w->colours->sourceText | w->colours->background;
}

int far pickWithSource(void)
{
	sourcePlace at;
	register int n;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (!sourceModules())
		showMessage(&errors[NO_MODULES]);
	else if ((n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber, 0, (lineCounter)sourceModules, 0, 0, FIND_SORTED)) != 0) {
		at.module = sourceModule(n);
		at.file = 0;
		if (checkFileFound(&at, 1))
			return at.module;
	}
	return 0;
}

int far pickModuleToUse(void)
{
	register int n;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (symbolTable->units) {
		if ((n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameSorted, 0, (lineCounter)countModuleRecords, 0, 0, FIND_SORTED)) != 0)
			return sortedNameNumber(n);
	} else if ((n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber, 0, (lineCounter)sourceModules, 0, 0, FIND_SORTED)) != 0)
		return sourceModule(n);
	return 0;
}

int far moduleShown(void)
{
	register window *w;

	if ((w = findKind(W_MODULE)) != 0)
		return DATA(w)->place.module;
	return 0;
}

int far pascal sourceLanguage(register window *w)
{
	return languageOf(DATA(w)->place.module);
}

/* ---- the commands */
#pragma codeseg

int far editModuleFile(register window *w)
{
	register moduleData *d = w->data;

	if (editFile(d->name)) {
		closeFile(d->view->handle);
		loadSource(w, &d->place, 1);
		return 1;
	}
	return 0;
}

int far jumpAnyLine(register window *w)
{
	moduleData *d = w->data;
	int moved;

	if ((moved = askWhereTo(w, d->view, &d->places)) != 0)
		selectAreaInProfile(areaSelectedAtLine(w));
	return moved;
}

char * far pascal copyNameHere(register window *w)
{
	register char *text;

	if (w && w->kind == W_MODULE) {
		text = textAtCursor(DATA(w)->view);
		return text;
	}
	return 0;
}

/* bug (read, not run): evaluateLocation() gives 0 for a wrong text, never -1. So the window goes to the cursor's
   line then, behind the message. When this was tried with the cursor on a line that has code, nothing changed on the
   screen */
int far showAnyRoutine(register window *w)
{
	address at;
	char *proposal;
	char *text;
	int module;
	register moduleData *d = w->data;

	proposal = copyNameHere(frontWindow);
	text = editWithHistory(&headings[ENTER_LABEL], &d->labels, proposal);
	dispose(proposal);
	if (text) {
		module = d->place.module;
		at = programAt;
		codeAtCursor(w, &at);
		if (evaluateLocation(text, module, &at, 1) != -1) {
			toStubAddress(&at);
			showSourceCode(&at);
		}
		return 1;
	}
	return 0;
}

int far searchSource(register window *w)
{
	register moduleData *d = w->data;

	return searchFileView(w, d->view, 0, &d->searches);
}

int far searchNext(register window *w)
{
	return searchFileView(w, DATA(w)->view, 1, 0);
}

int far changeSourceFileOf(window *w)
{
	int done = 0;
	sourcePlace at;
	register int file;
	moduleData *d = w->data;

	at = d->place;
	if ((file = chooseFileIn(at.module)) != -1)
		if (file != at.file) {
			at.file = file;
			if (!programPlace.line)
				at.line = 1;
			if (programPlace.module != at.module || programPlace.file != file) {
				d->view->arrowLine = 0;
				at.line = 1;
			}
			done = showLineInModule(w, &at, 1);
		} else
			done = 1;
	return done;
}

int far showOther(void)
{
	return viewModuleNumber(pickWithSource());
}

int far pascal checkFileFound(register sourcePlace *place, char tell)
{
	char name[80];

	if (findSourceFile(name, place))
		return 1;
	if (tell && !rectanglesGiven) {
		redrawOrShow();
		showMessage(&errors[NO_SOURCE], moduleNameAt(place->module));
	}
	return 0;
}

int far pascal buildModuleWindow(int tile, register sourcePlace *at, place *size)
{
	rectangle frame;
	place *wanted = &usualSource;
	place whole;
	moduleData *d;
	window *w;

	if (checkFileFound(at, tile >= 0 && size == 0)) {
		if (tile < 0) {
			tile = 0;
			whole.column = 79;
			whole.row = heightOf(&ownScreen) / 2;
			wanted = &whole;
		}
		if (size)
			wanted = size;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &sourceWindow)) != 0) {
			if (&whole == wanted) {
				moduleWhenTiled = w;
				tiled = 1;
			}
			if (at->line < 0)
				at->line = -at->line;
			d = w->data;
			if ((d->view = newFileView(chooseLineColour)) == 0)
				return noRoomForWindow(w);
			redraw = 1;
			loadSource(w, at, 1);
			changePane(w, 1);
			return 1;
		}
	}
	return 0;
}

int far isModule(register window *w, register int module)
{
	return w->kind == W_MODULE && DATA(w)->place.module == module;
}

/* ---- the areas that come or go. match: addWanted is a char, but some functions get it as an int */
int far changeProgramRoutines(window *w)
{
	requestAreasChange(0, 0, AREAS_ALL, addWanted);
	doTheChanges(0);
	return 1;
}

int far everyWithSources(window *w)
{
	addAreasOfModules(addWanted);
	doTheChanges(1);
	return 1;
}

/* when areas are removed, what was asked for before in this module is not needed any more; then all has to be made anew */
int far takeModuleRoutinesOf(window *w)
{
	register moduleData *d = w->data;
	register int all = 0;

	if (addWanted == CH_REMOVE)
		all = dropRequestsForModule(d->place.module);
	requestAreasChange(moduleNameAt(d->place.module), 0, AREAS_MODULE, addWanted);
	doTheChanges(all);
	return 1;
}

int far everyLinesModule(window *w)
{
	address at;
	register moduleData *d = w->data;
	register int all = 0;

	if (addWanted == CH_REMOVE)
		all = dropRequestsForModule(d->place.module);
	else {
		at.segment = 0;
		at.offset = d->place.module;
		all = cancelChangeOfArea(&at, AREAS_LINES, CH_ANY);
	}
	requestAreasChange(moduleNameAt(d->place.module), 0, AREAS_LINES, addWanted);
	doTheChanges(all);
	return 1;
}

int far setTheRoutine(register window *w)
{
	changeAtLine(w, 0, addWanted);
	return 1;
}

int far changeLineRoutineLines(register window *w)
{
	address at;
	char name[82];
	register int all;

	if (codeAtCursor(w, &at) && backToRoutine(&at) && nameAddress(&at, name, NAME_ANY)) {
		all = cancelChangeOfArea(&at, AREAS_ROUTINE_LINES, CH_ANY);
		requestAreasChange(name, &at, AREAS_ROUTINE_LINES, addWanted);
		doTheChanges(all);
	}
	return 1;
}

int far useTheLine(register window *w)
{
	changeAtLine(w, 1, addWanted);
	return 1;
}

static int near runChangeMenu(void)
{
	register int done;

	if ((done = runMenu(&changeMenu)) != 0)
		redraw = 1;
	return done;
}

int far addMenu(window *w)
{
	addWanted = CH_ADD;
	changeMenu.items->text = "All routines";
	return runChangeMenu();
}

int far removeWhat(window *w)
{
	addWanted = CH_REMOVE;
	changeMenu.items->text = "All areas";
	return runChangeMenu();
}

/* ---- "Callers": how many callers the areas note */
static int far setStackOption(register window *w)
{
	switch (stackAreas) {
	case FOR_ALL:
		requestAreasChange(0, 0, AREAS_ALL, CH_OPTION);
		doTheChanges(0);
		break;
	case FOR_MODULE:
		requestAreasChange(moduleNameAt(DATA(w)->place.module), 0, AREAS_MODULE, CH_OPTION);
		doTheChanges(0);
		break;
	case FOR_ROUTINE:
		changeAtLine(w, 0, SA_ALWAYS);		/* with newOption */
	}
	return 1;
}

static int far noCallersFor(register window *w)
{
	wantNoStack();
	return setStackOption(w);
}

static int far oneCallerFor(register window *w)
{
	setCaller();
	return setStackOption(w);
}

static int far allCallersFor(register window *w)
{
	noteWholeStack();
	return setStackOption(w);
}

void far pascal shownPlace(window *w, register sourcePlace *to)
{
	register moduleData *d = w->data;

	to->module = d->place.module;
	to->file = d->place.file;
	to->line = cursorLine(d->view);
}

int far pascal chooseFileIn(register int module)
{
	sourcePlace at;
	register int n;

	if ((n = pickFromList(&headings[PICK_FILE], (lineText)fileNameFor, 0, (lineCounter)filesCount, 0,
	    (void far *)(unsigned long)(unsigned)module, FIND_NOTHING)) != 0) {
		at.file = n - 1;
		at.module = module;
		if (checkFileFound(&at, 1))
			return at.file;
	}
	return -1;
}

void far pascal arrangeTwoProfile(register rectangle *screen)
{
	window *old;
	rectangle frame;
	place at;
	register window *w;

	if (tiled) {
		old = frontWindow;
		if ((w = findKind(W_PROFILE)) != 0) {
			frame = *screen;
			at.column = 0;
			restoreWindow(w);
			at.row = heightOf(screen) / 2 + 1;
			frame.top = 1;
			frame.bottom = at.row;
			redraw = 1;
			if (moduleWhenTiled && changeRectangle(moduleWhenTiled, &frame)) {
				frame.top = at.row + 1;
				frame.bottom = screen->bottom - 1;
				changeRectangle(w, &frame);
			}
			if (old != moduleWhenTiled)
				bringToFront(old);
		}
	}
}

/* ---- printing the source of modules with the counts of each line */
int far printTheSource(int module)
{
	sourcePlace at;
	int files;
	address code;
	area far *a;
	counter far *c;
	char name[80];
	register fileView *v;
	register char *time;

	at.file = 0;
	files = filesCount(at.module = module);
	while (!printFailed && files--) {
		at.line = 1;
		if ((v = newFileView(0)) != 0) {
			if (findSourceFile(name, &at)) {
				printLine("Program: %s  File %s", programPath(), name);
				printLine("");
				printLine("Time  Counts");
				openView(v, name, READ_TEXT);
				do {
					*scratch = 0;
					if (positionOfLine(&code, &at) == 1 && (a = findArea(&code)) != 0) {
						c = &runCounters[a->counter];
						time = timeText(c->time);
						*(time + strlen(time) - 4) = 0;
						sprintf(scratch, "%-6s %-7ld", time, c->calls);
					}
				} while (printFileLine(v, at.line++ - 1, scratch));
				closeView(v);
			}
			disposeView(v);
			at.file++;
		}
	}
	return 1;
}

/* the list that the user picks from */
char * far moduleNameToPrint(register int n)
{
	if ((n = (int)listItem(printedModules, n)) == -1)
		return "All modules";
	return moduleNameAt(n);
}

int far linesInList(void)
{
	return listCount(printedModules);
}

int far chooseModuleList(void)
{
	int n;
	area far *a;
	counter far *c;
	register int module;
	register int done = 0;

	printedModules = newList(0);
	addItem(printedModules, (void *)-1);
	a = areaAtPlace(0);
	for (n = 0; n < areaTotal; n++, a++) {
		c = &runCounters[a->counter];
		if ((module = a->module) != 0 && (c->calls || c->time) && !findItem(printedModules, (void *)module))
			addItem(printedModules, (void *)module);
	}
	if (listCount(printedModules) > 1) {
		if ((module = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameToPrint, 0, (lineCounter)linesInList, 0, 0, FIND_NOTHING)) != 0
		 && openPrinter()) {
			setState(STATE_WAIT);
			module = (int)listItem(printedModules, module);
			done = 1;
			if (module == -1) {
				removeItem(printedModules, (void *)-1);
				forEach(printedModules, (visitor)printTheSource, 0);
			} else
				printTheSource(module);
		}
	} else
		showMessage(&errors[NOTHING_COUNTED]);
	disposeList(printedModules);
	if (done)
		endPrinting();
	return done;
}

/* ---- "Area options" */
#define FIRST_ACTION	1
#define FIRST_TIMING	6
#define OPTIONS_OK	8
extern dialogItem optionsItems[];
dialog optionDialog = { { 0, 0 }, { 37, 9 }, 1, 0, 0, FIRST_ACTION, "Area options", optionsItems };
dialogItem optionsItems[] = {
	{ DI_TEXT, { 1, 1 }, { 13, 4 }, BOX, "Operation" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Normal", 'N', { 0 }, 353, HT_MODULE_OPERATION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Stop", 'S', { 0 }, 353, HT_MODULE_OPERATION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Enable", 'E', { 0 }, 353, HT_MODULE_OPERATION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Disable", 'D', { 0 }, 353, HT_MODULE_OPERATION },
	{ DI_TEXT, { 19, 1 }, { 14, 2 }, BOX, "Timing" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Separate", 'p', { 0 }, 207, HT_MODULE_TIMING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Combined", 'C', { 0 }, 207, HT_MODULE_TIMING },
	{ DI_BUTTON, { 2, 7 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 13, 7 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 26, 7 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 353, HT_HELP },
	{ DI_END }
};
extern dialogItem stackItems[];
dialog stackDialog = { { 0, 0 }, { 49, 8 }, 1, 0, 0, 1, "Stack Trace", stackItems };
#define FIRST_AREAS	1
#define FIRST_STACK	5
#define STACK_OK	8
dialogItem stackItems[] = {
	{ DI_TEXT, { 2, 1 }, { 18, 3 }, BOX, "Areas" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "This routine", 'r', { 0 }, 352, HT_CALLERS_AREAS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "This module", 'm', { 0 }, 352, HT_CALLERS_AREAS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "All routines", 'A', { 0 }, 352, HT_CALLERS_AREAS },
	{ DI_TEXT, { 24, 1 }, { 22, 3 }, BOX, "Stack" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "All callers", 'l', { 0 }, 351, HT_CALLERS_STACK },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Immediate caller", 'I', { 0 }, 351, HT_CALLERS_STACK },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "None", 'N', { 0 }, 351, HT_CALLERS_STACK },
	{ DI_BUTTON, { 3, 6 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 13, 6 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 27, 6 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 124, HT_HELP },
	{ DI_END }
};

/* what the first dialog works on */
typedef struct {
	area far *a;
	areaOptions was;
} optionChoice;

int far operationDialog(register dialog *d, int item, int event, void *context, int key)
{
	int which;
	register optionChoice *c = context;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, FIRST_ACTION, c->was.action);
		d->first = FIRST_ACTION + c->was.action;
		selectRadioButton(d, FIRST_TIMING, c->was.timing);
		return 1;
	case DE_DONE:
		if (item == OPTIONS_OK) {
			if ((which = whichIsOn(d, FIRST_ACTION)) != c->was.action)
				switch (which) {
				case ACTION_NORMAL:
					areaNormalAction(c->a);
					break;
				case ACTION_STOP:
					toggleStops(c->a);
					break;
				case ACTION_ENABLE:
					toggleAreaEnable(c->a);
					break;
				case ACTION_DISABLE:
					toggleDisableAtArea(c->a);
					break;
				}
			if ((which = whichIsOn(d, FIRST_TIMING)) != c->was.timing)
				switch (which) {
				case TIMING_SEPARATE:
					setSeparate(c->a);
					break;
				case TIMING_COMBINED:
					makeCombined(c->a);
					break;
				}
		}
	}
	return 0;
}

/* the area that begins at the cursor's line; it is made when there is none */
static area far * near pascal areaToChange(register window *w)
{
	address at;
	area far *a;
	register int number;

	if (codeAtCursor(w, &at)) {
		if ((a = findArea(&at)) == 0) {
			if ((number = setArea(&at, 1, SA_ADD)) != -1)
				doTheChanges(number);
			a = findArea(&at);
		}
		return a;
	}
	return 0;
}

int far editHere(register window *w)
{
	optionChoice choice;

	if ((choice.a = areaToChange(w)) != 0) {
		redrawAll();
		choice.was = choice.a->options;
		runDialogBox(&optionDialog, operationDialog, &choice);
		return 1;
	}
	return 0;
}

int far handleStackCallers(register dialog *d, int item, register int event, void *context, int key)
{
	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, FIRST_AREAS, FOR_ROUTINE);
		selectRadioButton(d, FIRST_STACK, 2 - CALLERS_NONE);
		return 1;
	case DE_DONE:
		if (item == STACK_OK) {
			stackAreas = whichIsOn(d, FIRST_AREAS);
			switch (2 - whichIsOn(d, FIRST_STACK)) {	/* the buttons are in the reverse order */
			case CALLERS_ALL:
				allCallersFor(frontWindow);
				break;
			case CALLERS_ONE:
				oneCallerFor(frontWindow);
				break;
			case CALLERS_NONE:
				noCallersFor(frontWindow);
				break;
			}
		}
	}
	return 0;
}

int far changeCallers(window *w)
{
	runDialogBox(&stackDialog, handleStackCallers, 0);
	return 0;
}

/* ---- finding the window */
#pragma codeseg SRCFIND_TEXT

static int near pascal goToSourceLine(window *w, register fileView *v, register int line)
{
	int moved;

	moved = goToLine(w, v, line);
	v->shift = 0;
	v->markFrom = 0;
	v->arrowLine = line;
	return moved;
}

/* the line of PLACE is negative when the program stands inside of it; see placeOf() */
int far pascal showLineInModule(window *w, sourcePlace *place, int toFront)
{
	sourcePlace at;
	register moduleData *d;

	at = *place;
	d = w->data;
	if (w->flags & WF_ICON)
		toggleIcon(w);
	d->place.line = THE_LINE(d->view);
	d->previous = d->place;
	d->view->shift = 0;
	d->view->markFrom = 0;
	if (at.line <= 0) {
		at.line = -at.line;
		changeOfKind(w, W_MODULE);
	}
	if (at.module)
		if (place->module != d->place.module || d->place.file != at.file) {
			if (!checkFileFound(&at, 0))
				return 0;
			loadSource(w, &at, toFront);
			if (w == frontWindow)
				showModulePane(w, PS_ENTER);
		} else {
			switchToModule(at.module);
			if (goToSourceLine(w, d->view, at.line))
				if (!(w->flags & WF_CHANGED))
					showModulePane(w, PS_DRAW);
				else
					redraw = 1;
			showModulePane(w, PS_ENTER);
			if (w != frontWindow && toFront)
				addWindow(w);
		}
	return 1;
}

int far pascal bringSourceLine(register sourcePlace *place, char toFront)
{
	window *old = frontWindow;
	register window *w;

	if ((w = findWindow((windowTest)isModule, (void *)place->module)) != 0) {
		if (showLineInModule(w, place, toFront)) {
			if (!(w->flags & WF_CHANGED))
				showModulePane(w, PS_DRAW);
			else
				redraw = 1;
			if (!toFront && frontWindow != old)
				bringToFront(old);
			return 1;
		}
	} else if ((w = findKind(W_MODULE)) != 0 && showLineInModule(w, place, toFront)) {
		if (!(w->flags & WF_CHANGED))
			showModulePane(w, PS_DRAW);
		else
			redraw = 1;
		return 1;
	}
	return 0;
}

int far pascal showSourceAt(register sourcePlace *at, register place *size)
{
	if (!findKind(W_MODULE))
		return buildModuleWindow(1, at, size);
	return bringSourceLine(at, 1);
}

/* at the program's place, if that is in it, or at its beginning */
static int near pascal viewModule(register int module, register int another)
{
	sourcePlace at;

	if (module > 0) {
		at = programPlace;
		if (programPlace.line <= 0 || programPlace.module != module) {
			at.module = module;
			at.file = 0;
			at.line = 1;
		}
		if (another)
			return buildModuleWindow(1, &at, 0);
		return showSourceAt(&at, 0);
	}
	return 0;
}

int far pascal viewModuleNumber(register int module)
{
	return viewModule(module, 0);
}

int far pascal anotherModule(register int module)
{
	return viewModule(module, 1);
}

int far pascal codeAtCursor(register window *w, address *to)
{
	register moduleData *d = w->data;

	d->place.line = cursorLine(d->view);
	return positionOfLine(to, &d->place);
}

int far pascal changeAtLine(window *w, int isAddress, register int what)
{
	address at;
	register int number = -1;

	if (codeAtCursor(w, &at)) {
		if ((number = setArea(&at, isAddress, what)) != -1)
			doTheChanges(number);
	} else
		shortBeep();
	return number != -1;
}

int far pascal showSourceCode(register address *at)
{
	sourcePlace place;
	address code;
	window *w;

	code = *at;
	if (placeOf(at, &place) > 0 && showSourceAt(&place, 0) || adjustSegment(&code.segment) && makeCpuWindow(&code, 0, 1)) {
		if ((w = findKind(W_MODULE)) != 0)
			selectAreaInProfile(areaSelectedAtLine(w));
		return 1;
	}
	return 0;
}

int far pascal inspectAreaCode(area far *a)
{
	address at;

	at = a->at;
	return showSourceCode(&at);
}
