/* tprof: ovr072 ovr073 ovr074 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr081 ovr082 ovr083 */
/* tprofw bc30: seg009_0000 */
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
#ifdef BC30
#include "COLLECT.H"
#endif
#include "CONFIG.H"
#ifdef BC30
#include "COVERAGE.H"
#endif
#include "FILES.H"
#include "FILEVIEW.H"
#include "HINTTEXT.H"
#include "MENUS.H"
#include "MESSAGES.H"
#ifdef BC30
#include "MSGCOUNT.H"
#else
#include "MODWIN.H"
#endif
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
#include "TOOLS.H"
#include "WINDOWS.H"
#ifdef BC30
#include "WINPROG.H"
#endif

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
#ifdef BC30
#define TITLE_FREE	22		/* columns of the frame that the names must leave free ... */
#define FREE_WITH_MODIFIED 33		/* ... and with " (modified)" behind them */
#define OPTIMIZED_SIZE	6		/* " (opt)" */
#endif

/* numbers in errors[] and headings[] */
#define NO_SOURCE	11		/* errors: "No source file for module %s" */
#define NOTHING_COUNTED	15		/* "No modules with statistics" */
#define NO_MODULES	16		/* "No modules with line number information" */
#ifdef TDW
#define DLL_NOT_LOADED	32		/* messages */
#else
#define DLL_NOT_LOADED	33
#endif
#define PICK_FILE	6		/* "Pick a source file" */
#define ENTER_LABEL	7		/* "Enter code label to position to" */

int far changeProgramRoutines(window *w);
int far everyWithSources(window *w);
int far everyLinesModule(window *w);
int far takeModuleRoutinesOf(window *w);
int far setTheRoutine(window *w);
int far changeLineRoutineLines(window *w);
int far useTheLine(window *w);
#ifdef BC30
int far jumpAnyLine(window *w);
int far showAnyRoutine(window *w);
int far searchSource(window *w);
int far searchNext(window *w);
#ifndef TDW
int far editModuleFile(window *w);
#endif
#endif
int far addMenu(window *w);
int far removeWhat(window *w);
int far changeSourceFileOf(window *w);
int far editHere(window *w);
int far changeCallers(window *w);
#ifdef BC30
char * far pascal copyNameHere(window *w);
#endif

int far moduleWindowKey(window *w, int key);
void far showModulePane(window *w, int what);
int far markInModule(window *w, int what);
void far arrangeSource(window *w);
void far freeModule(window *w);
void far pascal loadSource(window *w, sourcePlace *place, int toFront);
int far chooseLineColour(window *w, int line);
int far pascal showLineInModule(window *w, sourcePlace *place, int toFront);

/* addMenu() and removeWhat() fill in the first text */
extern menuItem MENU_FAR changeItems[], MENU_FAR sourceItems[];
menu MENU_FAR changeMenu = { changeItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR changeItems[] = {
	{ 0, 'A', changeProgramRoutines, 0, 0, BY_VERSION(186, 193), 0, 0, MI_CLOSES, HT_CHANGE_ALL },
	{ "Modules with source", 'M', everyWithSources, 0, 0, BY_VERSION(187, 194), 0, 0, MI_CLOSES, HT_CHANGE_WITH_SOURCE },
	{ "Routines in module", 'R', takeModuleRoutinesOf, 0, 0, BY_VERSION(189, 196), 0, 0, MI_CLOSES, HT_CHANGE_IN_MODULE },
	{ "Every line in module", 'E', everyLinesModule, 0, 0, BY_VERSION(188, 195), 0, 0, MI_CLOSES, HT_CHANGE_EVERY_LINE },
	{ "Lines in routine", 'L', changeLineRoutineLines, 0, 0, BY_VERSION(191, 198), 0, 0, MI_CLOSES, HT_CHANGE_LINES_IN_ROUTINE },
	{ "Current routine   Alt-F2", 'C', setTheRoutine, 0, 0, BY_VERSION(190, 197), 0, 0, MI_CLOSES, HT_CHANGE_CURRENT_ROUTINE },
	{ "This line             F2", 'T', useTheLine, 0, 0, BY_VERSION(192, 199), 0, 0, MI_CLOSES, HT_CHANGE_THIS_LINE },
	{ 0 }
};
menu MENU_FAR sourceMenu = { sourceItems, 0, 0, 0, ML_FIRST, 'G' - '@' };
menuItem MENU_FAR sourceItems[] = {
	{ lineWord, 'L', jumpAnyLine, 0, MF_ASKS, BY_VERSION(102, 105), 0, 0, MI_CLOSES, HT_MODULE_LINE },
	{ searchText, 'S', searchSource, 0, MF_ASKS, BY_VERSION(103, 106), 0, 0, MI_CLOSES, HT_MODULE_SEARCH },
	{ nextText, 'N', searchNext, 0, 0, BY_VERSION(104, 107), 0, 0, MI_CLOSES, HT_MODULE_NEXT },
	{ gotoText, 'G', showAnyRoutine, 0, MF_ASKS, BY_VERSION(354, 361), 0, 1, MI_CLOSES, HT_MODULE_GOTO },
	{ "Add areas", 'A', addMenu, 0, MF_ARROW, BY_VERSION(205, 212), 0, 0, MI_ASKS, HT_MODULE_ADD },
	{ "Remove areas", 'R', removeWhat, 0, MF_ARROW, BY_VERSION(206, 213), 0, 0, MI_ASKS, HT_MODULE_REMOVE },
	{ "Operation", 'O', editHere, 0, MF_ASKS, BY_VERSION(353, 360), 0, 0, MI_CLOSES, HT_MODULE_OPERATION },
	{ callersTitle, 'C', changeCallers, 0, MF_ASKS, BY_VERSION(350, 357), 0, 1, MI_CLOSES, HT_MODULE_CALLERS },
	{ moduleTitle, 'M', (menuCommand)BY_VERSION(showOther, askForModuleOrDll), 0, MF_ASKS, BY_VERSION(177, 184), 0, 0, MI_CLOSES, HT_MODULE_MODULE },
	{ "File", 'F', changeSourceFileOf, 0, MF_ASKS, BY_VERSION(236, 243), 0, 0, MI_CLOSES, HT_MODULE_FILE },
#ifndef TDW
	{ editText, 'E', editModuleFile, 0, 0, BY_VERSION(105, 108), 0, 0, MI_ASKS, HT_MODULE_EDIT },
#endif
	{ 0 }
};
#define MODULE_HELP	BY_VERSION(106, 109)
paneType sourcePane = { showModulePane, moduleWindowKey, 0, markInModule, &sourceMenu, CLICK_AND_HELP(0, MODULE_HELP) };
place leastSource = { 30, 3 }, usualSource = { 50, 12 };
windowType sourceWindow = { &leastSource, SET_TEXT, WB_SINGLE, arrangeSource, freeModule, W_MODULE, sizeof(moduleData), MODULE_HELP };

char startMark;
long alsoUnused;			/* nothing uses it */
char addWanted;			/* what the commands of changeMenu do: CH_ADD or CH_REMOVE */
char stackAreas;			/* the areas that "Stack Trace" is for: FOR_ */
#define FOR_ROUTINE	0
#define FOR_MODULE	1
#define FOR_ALL		2
window *moduleWhenTiled;
list *printedModules;		/* numbers of modules; -1: all of them */

/* ---- loading the source, the pane, and choosing a module */

#ifndef TDW
#pragma codeseg SRCPANE_TEXT
#endif

area far * far pascal areaSelectedAtLine(window *w)
{
	address at;
	int found;

#ifdef BC30
	if ((found = codeAtCursor(w, &at)) > 0 && found < 4)
#else
	found = codeAtCursor(w, &at);
	if (found > 0 && found < 4)
#endif
		return areaAround(&at);
	return 0;
}

#ifdef BC30
/* another window goes to the area or the block of the cursor's line */
static void near showTheSelected(window *w)
{
	address at;
	int found;

	if (profileMode == MODE_COVERAGE) {
		if ((found = codeAtCursor(w, &at)) > 0 && found < 4)
			selectBlockAt(&at);
	} else
		selectAreaInProfile(areaSelectedAtLine(w));
}
#else
#define showTheSelected(w)	selectAreaInProfile(areaSelectedAtLine(w))
#endif

int far moduleWindowKey(window *w, int key)
{
	int done;
	int line;
	moduleData *d = w->data;

	line = cursorLine(d->view);
	done = viewKey(w, d->view, key);
	if (cursorLine(d->view) != line)
		showTheSelected(w);
	return done;
}

void far showModulePane(window *w, int what)
{
	selectPane(w, 1);
	showView(w, DATA(w)->view, what);
#ifdef BC30
	if (what == PS_DRAW && !redraw && w == frontWindow)
#else
	if (what == PS_DRAW && !redraw)
#endif
		showTheSelected(w);
}

int far markInModule(window *w, int what)
{
	int done;
	int line;
	moduleData *d = w->data;

	line = cursorLine(d->view);
	done = markView(w, d->view, what);
	if (cursorLine(d->view) != line)
		showTheSelected(w);
	return done;
}

void far pascal dropTextLines(window *w)
{
	moduleData *d = w->data;

	if (d && d->view) {
		forgetLines(d->view);
		d->view->shift = 0;
	}
}

void far arrangeSource(window *w)
{
	moduleData *d = w->data;

	if (d && d->view)
		forgetLines(d->view);
	addPane(w, 0, 0, &sourcePane);
}

/* bug (read, not run): the list LABELS is not given back */
void far freeModule(window *w)
{
	moduleData *d = w->data;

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
	moduleData *d = w->data;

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

#ifdef BC30
/* the title says when the module was compiled with optimization, and when the file is newer than the program */
void far showModuleTitle(window *w)
{
	moduleData *d;
	unsigned long time;
	unsigned long built;
	char title[TITLE_SIZE + 1];
	char modified;
	char optimized;
	char *file;

	d = w->data;
	getftime(d->view->handle, (long *)&time);
	built = fileTimeAtLink(&d->place);
	modified = built && time > built;
	optimized = compilerOptionsOf(d->place.module);
	sprintf(title, "Module: %s File: ", moduleNameAt(d->place.module));
	file = title + strlen(title);
	strncat(title, d->name, TITLE_SIZE - strlen(title));
	shortenText(file, widthOf(&w->frame) - (modified ? FREE_WITH_MODIFIED : TITLE_FREE) - (optimized ? OPTIMIZED_SIZE : 0) -
	    (file - title));
	if (optimized)
		strncat(title, " (opt)", TITLE_SIZE - strlen(title));
	if (modified)
		strncat(title, " (modified)", TITLE_SIZE - strlen(title));
	setTitle(w, title);
}

void far pascal loadSource(window *w, sourcePlace *place, int toFront)
{
	moduleData *d;

	d = w->data;
	d->place = *place;
	openSource(w, place->line);
	showModuleTitle(w);
	if (toFront)
		addWindow(w);
	w->pane = 1;
	showWindow(w);
}
#else
/* the title says when the file is newer than the program */
void far pascal loadSource(window *w, sourcePlace *place, int toFront)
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
#endif

/* besides the colour, it sets the arrow, as showView() begins at the line that it is on, and the marks that showView() and the
   printing put before the line: startMark, when an area begins there, and areaCharacter */
int far chooseLineColour(window *w, int line)
{
	moduleData *d;
	sourcePlace at;
	address code;
	int found;
#ifndef BC30
	area far *a;
#endif

	d = w->data;
	at = d->place;
	at.line = line + 1;
	found = POSITION_OF(&code, &at);
	areaCharacter = ' ';
	if (programAt.segment == code.segment && programAt.offset == code.offset && found == 1)
		d->view->arrowLine = line + 1;
	startMark = ' ';
	if (found > 0)
#ifdef BC30
		if (profileMode == MODE_COVERAGE) {
			if (found == 1 && placeOfModule(d->place.module)) {
				unsigned start;
				int length;

				rangeForLineAddress(&code, &start, &length);
				if (hasUnreachedBlock(&code, length))
					startMark = AREA_ARROW;
			}
		} else {
			area far *a;

			if ((a = findArea(&code)) != 0 && found == 1) {
				markOfArea(a);
				startMark = AREA_ARROW;
			}
		}
#else
		if ((a = findArea(&code)) != 0 && found == 1) {
			markOfArea(a);
			startMark = AREA_ARROW;
		}
#endif
	return w->colours->sourceText | w->colours->background;
}

#ifndef TDW
#pragma codeseg
#endif

/* ---- the commands */

#ifndef TDW				/* no editor is run from Windows */
int far editModuleFile(window *w)
{
	moduleData *d = w->data;

	if (editFile(d->name)) {
		closeFile(d->view->handle);
		loadSource(w, &d->place, 1);
		return 1;
	}
	return 0;
}
#endif

int far jumpAnyLine(window *w)
{
	moduleData *d = w->data;
	int moved;

	if ((moved = askWhereTo(w, d->view, &d->places)) != 0)
		selectAreaInProfile(areaSelectedAtLine(w));
	return moved;
}

char * far pascal copyNameHere(window *w)
{
	char *text;

	if (w && w->kind == W_MODULE) {
		text = textAtCursor(DATA(w)->view);
		return text;
	}
	return 0;
}

/* bug (read, not run): evaluateLocation() gives 0 for a wrong text, never -1. So the window goes to the cursor's
   line then, behind the message. When this was tried with the cursor on a line that has code, nothing changed on the
   screen */
int far showAnyRoutine(window *w)
{
	address at;
	char *proposal;
	char *text;
	int module;
	moduleData *d = w->data;

	proposal = copyNameHere(frontWindow);
#ifdef BC30
	text = editWithHistory(&headings[ENTER_LABEL], &d->labels, proposal, PASTE_ANY);
#else
	text = editWithHistory(&headings[ENTER_LABEL], &d->labels, proposal);
#endif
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

int far searchSource(window *w)
{
	moduleData *d = w->data;

	return searchFileView(w, d->view, 0, &d->searches);
}

int far searchNext(window *w)
{
	return searchFileView(w, DATA(w)->view, 1, 0);
}

#ifndef TDW
#pragma codeseg SRCFIND_TEXT
#endif

/* ---- finding the window */

static int near pascal goToSourceLine(window *w, fileView *v, int line)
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
	moduleData *d;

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

#ifndef TDW
#pragma codeseg
#endif

int far changeSourceFileOf(window *w)
{
	int done = 0;
	register int file;	/* match: register */
	moduleData *d = w->data;
	sourcePlace at;

	at = d->place;
#ifdef BC30
	file = chooseFileIn(at.module);
	if (file != -1)
#else
	if ((file = chooseFileIn(at.module)) != -1)
#endif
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

#ifdef BC30
static					/* nothing calls it any more: there is askForModuleOrDll() */
#endif
int far showOther(void)
{
	return viewModuleNumber(pickWithSource());
}

int far pascal checkFileFound(sourcePlace *place, char tell)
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

int far pascal buildModuleWindow(int tile, sourcePlace *at, place *size)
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

int far isModule(window *w, int module)
{
	return w->kind == W_MODULE && DATA(w)->place.module == module;
}

#ifndef TDW
#pragma codeseg SRCFIND_TEXT
#endif

/* shows the line PLACE in a Module window that is open: the one of its module, or else the first one. With TOFRONT that
   window becomes the current one. 0 when there is no Module window, or the source file was not found. It opens no window.
   findPlaceInModule() of Turbo Debugger's MODWIN.C */
int far pascal bringSourceLine(sourcePlace *place, char toFront)
{
	window *old = frontWindow;
	window *w;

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

int far pascal showSourceAt(sourcePlace *at, place *size)
{
	if (!findKind(W_MODULE))
		return buildModuleWindow(1, at, size);
	return bringSourceLine(at, 1);
}

/* at the program's place, if that is in it, or at its beginning */
static int near pascal viewModule(int module, int another)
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

int far pascal viewModuleNumber(int module)
{
	return viewModule(module, 0);
}

int far pascal anotherModule(int module)
{
	return viewModule(module, 1);
}

int far pascal codeAtCursor(window *w, address *to)
{
	moduleData *d = w->data;

	d->place.line = cursorLine(d->view);
	return POSITION_OF(to, &d->place);
}

#ifndef TDW
#pragma codeseg
#endif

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
	moduleData *d = w->data;
	int all = 0;

	if (addWanted == CH_REMOVE)
		all = dropRequestsForModule(d->place.module);
	requestAreasChange(moduleNameAt(d->place.module), 0, AREAS_MODULE, addWanted);
	doTheChanges(all);
	return 1;
}

int far everyLinesModule(window *w)
{
	address at;
	moduleData *d = w->data;
	int all = 0;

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

int far setTheRoutine(window *w)
{
	changeAtLine(w, 0, addWanted);
	return 1;
}

int far changeLineRoutineLines(window *w)
{
	address at;
	char name[82];
	int all;

	if (codeAtCursor(w, &at) && backToRoutine(&at) && nameAddress(&at, name, NAME_ANY)) {
		all = cancelChangeOfArea(&at, AREAS_ROUTINE_LINES, CH_ANY);
		requestAreasChange(name, &at, AREAS_ROUTINE_LINES, addWanted);
		doTheChanges(all);
	}
	return 1;
}

int far useTheLine(window *w)
{
	changeAtLine(w, 1, addWanted);
	return 1;
}

static int near runChangeMenu(void)
{
	int done;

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

#ifndef TDW
#pragma codeseg SRCFIND_TEXT
#endif

int far pascal changeAtLine(window *w, int isAddress, int what)
{
	address at;
	int number = -1;

	if (codeAtCursor(w, &at)) {
#ifdef BC30
		number = setArea(&at, isAddress, what);
		if (number != -1)
#else
		if ((number = setArea(&at, isAddress, what)) != -1)
#endif
			doTheChanges(number);
	} else
		shortBeep();
	return number != -1;
}

#ifndef TDW
#pragma codeseg
#endif

/* ---- "Callers": how many callers the areas note */
static int far setStackOption(window *w)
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

static int far noCallersFor(window *w)
{
	wantNoStack();
	return setStackOption(w);
}

static int far oneCallerFor(window *w)
{
	setCaller();
	return setStackOption(w);
}

static int far allCallersFor(window *w)
{
	noteWholeStack();
	return setStackOption(w);
}

#ifndef TDW
#pragma codeseg SRCFIND_TEXT
#endif

int far pascal showSourceCode(address *at)
{
	sourcePlace place;
	address code;
#ifdef BC30
	int found;
	window *w;

	code = *at;
	if ((found = PLACE_OF(at, &place)) > 0 && showSourceAt(&place, 0) || adjustSegment(&code.segment) && makeCpuWindow(&code, 0, 1)) {
		if (found > 0 &&
#else
	window *w;

	code = *at;
	if (PLACE_OF(at, &place) > 0 && showSourceAt(&place, 0) || adjustSegment(&code.segment) && makeCpuWindow(&code, 0, 1)) {
		if (
#endif
		 (w = findKind(W_MODULE)) != 0)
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

#ifndef TDW
#pragma codeseg
#endif

void far pascal shownPlace(window *w, sourcePlace *to)
{
	moduleData *d = w->data;

	to->module = d->place.module;
	to->file = d->place.file;
	to->line = cursorLine(d->view);
}

#ifndef TDW
#pragma codeseg SRCPANE_TEXT
#endif

#ifdef BC30
/* FOUND: only a module whose source is there */
static int near pickSourceModule(int found)
{
	sourcePlace at;
	int n;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (!sourceModules())
		showMessage(&errors[NO_MODULES]);
	else {
		n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber, (lineCounter)sourceModules, 0, 0, FIND_SORTED);
		if (n) {
			at.module = sourceModule(n);
			at.file = 0;
			if (!found || checkFileFound(&at, 1))
				return at.module;
		}
	}
	return 0;
}

int far pickWithSource(void)
{
	return pickSourceModule(1);
}

int far pickLoadedModule(void)
{
	return pickSourceModule(0);
}
#else
int far pickWithSource(void)
{
	sourcePlace at;
	int n;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (!sourceModules())
		showMessage(&errors[NO_MODULES]);
	else if ((n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber, WITHOUT_VALUE (lineCounter)sourceModules, 0, 0, FIND_SORTED)) != 0) {
		at.module = sourceModule(n);
		at.file = 0;
		if (checkFileFound(&at, 1))
			return at.module;
	}
	return 0;
}
#endif

int far pickModuleToUse(void)
{
	int n;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (symbolTable->units) {
		n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameSorted, WITHOUT_VALUE (lineCounter)countModuleRecords, 0, 0, FIND_SORTED);
		if (n)
			return sortedNameNumber(n);
#ifdef BC30
	} else {
		n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber, (lineCounter)sourceModules, 0, 0, FIND_SORTED);
		if (n)
			return sourceModule(n);
	}
#else
	} else if ((n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber, 0, (lineCounter)sourceModules, 0, 0, FIND_SORTED)) != 0)
		return sourceModule(n);
#endif
	return 0;
}

#ifndef TDW
#pragma codeseg
#endif

int far pascal chooseFileIn(int module)
{
	sourcePlace at;
#ifdef BC30
	int n;

	n = pickFromList(&headings[PICK_FILE], (lineText)fileNameFor, (lineCounter)filesCount, 0,
	    (void far *)(unsigned long)(unsigned)module, FIND_NOTHING);
	if (n) {
#else
	register int n;	/* match: register */

	if ((n = pickFromList(&headings[PICK_FILE], (lineText)fileNameFor, 0, (lineCounter)filesCount, 0,
	    (void far *)(unsigned long)(unsigned)module, FIND_NOTHING)) != 0) {
#endif
		at.file = n - 1;
		at.module = module;
		if (checkFileFound(&at, 1))
			return at.file;
	}
	return -1;
}

#ifndef TDW
#pragma codeseg SRCPANE_TEXT
#endif

int far moduleShown(void)
{
	window *w;

	if ((w = findKind(W_MODULE)) != 0)
		return DATA(w)->place.module;
	return 0;
}

int far pascal sourceLanguage(window *w)
{
	return languageOf(DATA(w)->place.module);
}

#ifndef TDW
#pragma codeseg
#endif

void far pascal arrangeTwoProfile(rectangle *screen)
{
	window *old;
	window *w;
	rectangle frame;
	place at;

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
	fileView *v;
	char *time;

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
				for (;;) {
					*scratch = 0;
					if (POSITION_OF(&code, &at) == 1 && (a = findArea(&code)) != 0) {
						c = &runCounters[a->counter];
						time = timeText(c->time);
						*(time + strlen(time) - 4) = 0;
						sprintf(scratch, "%-6s %-7ld", time, c->calls);
					}
					if (!printFileLine(v, at.line++ - 1, scratch))
						break;
				}
				closeView(v);
			}
			disposeView(v);
			at.file++;
		}
	}
	return 1;
}

/* the list that the user picks from */
char * far moduleNameToPrint(int n)
{
#ifdef BC30
	n = (int)listItem(printedModules, n);
	if (n == -1)
#else
	if ((n = (int)listItem(printedModules, n)) == -1)
#endif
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
	int done = 0;
	area far *a;
	counter far *c;
	int module;

	printedModules = newList(0);
	addItem(printedModules, (void *)-1);
	a = areaAtPlace(0);
	for (n = 0; n < areaTotal; n++, a++) {
		c = &runCounters[a->counter];
		if ((module = a->module) != 0 && (c->calls || c->time) && !findItem(printedModules, (void *)module))
			addItem(printedModules, (void *)module);
	}
	if (listCount(printedModules) > 1) {
#ifdef BC30
		module = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameToPrint, (lineCounter)linesInList, 0, 0, FIND_NOTHING);
		if (module && openPrinter()) {
#else
		if ((module = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameToPrint, 0, (lineCounter)linesInList, 0, 0, FIND_NOTHING)) != 0
		 && openPrinter()) {
#endif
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
#ifdef BC30
#define WINDOW_PROCEDURE 8
#define WHICH_MESSAGES	9
#define OPTIONS_OK	10
#else
#define OPTIONS_OK	8
#endif
extern dialogItem optionsItems[];
dialog optionDialog = { { 0, 0 }, { BY_VERSION(37, 62), 9 }, 1, 0, 0, FIRST_ACTION, "Area options", optionsItems };
dialogItem optionsItems[] = {
	{ DI_TEXT, { 1, 1 }, { 13, 4 }, BOX, "Operation" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Normal", 'N', { 0 }, BY_VERSION(353, 417), BY_VERSION(HT_MODULE_OPERATION, HT_AREAS_OPERATION) },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Stop", 'S', { 0 }, BY_VERSION(353, 417), BY_VERSION(HT_MODULE_OPERATION, HT_AREAS_OPERATION) },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Enable", 'E', { 0 }, BY_VERSION(353, 417), BY_VERSION(HT_MODULE_OPERATION, HT_AREAS_OPERATION) },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Disable", 'D', { 0 }, BY_VERSION(353, 417), BY_VERSION(HT_MODULE_OPERATION, HT_AREAS_OPERATION) },
	{ DI_TEXT, { BY_VERSION(19, 16), 1 }, { BY_VERSION(14, 20), 2 }, BOX, "Timing" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Separate", 'p', { 0 }, BY_VERSION(207, 214), HT_MODULE_TIMING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Combined", 'C', { 0 }, BY_VERSION(207, 214), HT_MODULE_TIMING },
#ifdef BC30
	{ DI_CHECK, { 40, 2 }, { 0, 0 }, DF_STOP | DF_GROUP, "Window procedure", 'W', { 0 }, 398, HT_AREAS_MESSAGES },
	{ DI_BUTTON, { 40, 4 }, { 0, 0 }, DF_STOP | DF_GROUP, "Messages...", 'M', { 0 }, 356, HT_AREA_MESSAGES },
#endif
	{ DI_BUTTON, { 2, 7 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { BY_VERSION(13, 10), 7 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { BY_VERSION(26, 22), 7 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(353, 418), HT_HELP },
	{ DI_END }
};
extern dialogItem stackItems[];
dialog stackDialog = { { 0, 0 }, { 49, 8 }, 1, 0, 0, 1, BY_VERSION("Stack Trace", "Stack trace"), stackItems };
#define FIRST_AREAS	1
#define FIRST_STACK	5
#define STACK_OK	8
dialogItem stackItems[] = {
	{ DI_TEXT, { 2, 1 }, { 18, 3 }, BOX, "Areas" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "This routine", 'r', { 0 }, BY_VERSION(352, 359), HT_CALLERS_AREAS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "This module", 'm', { 0 }, BY_VERSION(352, 359), HT_CALLERS_AREAS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "All routines", 'A', { 0 }, BY_VERSION(352, 359), HT_CALLERS_AREAS },
	{ DI_TEXT, { 24, 1 }, { 22, 3 }, BOX, "Stack" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "All callers", 'l', { 0 }, BY_VERSION(351, 358), HT_CALLERS_STACK },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Immediate caller", 'I', { 0 }, BY_VERSION(351, 358), HT_CALLERS_STACK },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "None", 'N', { 0 }, BY_VERSION(351, 358), HT_CALLERS_STACK },
	{ DI_BUTTON, { 3, 6 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 13, 6 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 27, 6 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(124, 434), HT_HELP },
	{ DI_END }
};

/* what the first dialog works on */
typedef struct {
	area far *a;
	areaOptions was;
} optionChoice;

int far operationDialog(dialog *d, int item, int event, void *context, int key)
{
	int which;
	optionChoice *c = context;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, FIRST_ACTION, c->was.action);
		d->first = FIRST_ACTION + c->was.action;
		selectRadioButton(d, FIRST_TIMING, c->was.timing);
#ifdef BC30
		switchBoxOn(d, WINDOW_PROCEDURE, c->a->options.isWindowProcedure);
		if (isWindows())
			refreshItem(d, WINDOW_PROCEDURE);
		else
			setItemOff(d, WINDOW_PROCEDURE);
		if (isChecked(d, WINDOW_PROCEDURE))
			refreshItem(d, WHICH_MESSAGES);
		else
			setItemOff(d, WHICH_MESSAGES);
#endif
		return 1;
#ifdef BC30
	case DE_PRESSED:
		if (item == WHICH_MESSAGES)
			chooseMessages(c->a);
		break;
	case DE_CHANGED:
		if (item == WINDOW_PROCEDURE)
			if (isChecked(d, WINDOW_PROCEDURE))
				refreshItem(d, WHICH_MESSAGES);
			else
				setItemOff(d, WHICH_MESSAGES);
		break;
#endif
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
#ifdef BC30
			if ((which = isChecked(d, WINDOW_PROCEDURE)) != c->a->options.isWindowProcedure)
				if (!setWindowProcedure(c->a, which)) {
					switchBoxOn(d, WINDOW_PROCEDURE, 0);
					return GO_TO(WINDOW_PROCEDURE);
				}
#endif
		}
	}
	return 0;
}

/* the area that begins at the cursor's line; it is made when there is none */
static area far * near pascal areaToChange(window *w)
{
	address at;
	int number;
	area far *a;

	if (codeAtCursor(w, &at)) {
		if ((a = findArea(&at)) == 0) {
#ifdef BC30
			number = setArea(&at, 1, SA_ADD);
			if (number != -1)
#else
			if ((number = setArea(&at, 1, SA_ADD)) != -1)
#endif
				doTheChanges(number);
			a = findArea(&at);
		}
		return a;
	}
	return 0;
}

int far editHere(window *w)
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

int far handleStackCallers(dialog *d, int item, int event, void *context, int key)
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

#ifdef BC30
/* for the local menu: what has to do with areas cannot be chosen when it is blocks that are counted */
void far allowAreaItems(void)
{
	int coverage;
	menu MENU_FAR *m;
	int i;
	int key;

	coverage = profileMode == MODE_COVERAGE ? 1 : 0;
	m = &sourceMenu;
	for (i = 0; m->items[i].text; i++) {
		key = m->items[i].key;
		if (key == 'A' || key == 'R' || key == 'O' || key == 'C')
			if (coverage)
				m->items[i].flags |= MF_DISABLED;
			else
				m->items[i].flags &= ~MF_DISABLED;
	}
}

/* ---- the dialog "Load module source or DLL symbols", for a Windows program. Turbo Debugger's has more: DLLs can be added there */
typedef struct {
	listSource modules;
	listSource dlls;
	int dll;			/* the user's choice: a DLL or program whose symbols are wanted, or 0, ... */
	int module;			/* ... or a module of this symbol table, or 0 */
} moduleChoice;
#define MODULE_LIST	0		/* items */
#define LOAD_BUTTON	1
#define DLL_LIST	4
#define SYMBOL_BUTTON	5
#define FLAGS(item)	(d->items[item].flags)
#define LINES(item)	(STATEOF(&d->items[item])->lines)

static void far viewPicked(int n)
{
	sourcePlace at;

	if (n) {
		at.module = sourceModule(n);
		at.file = 0;
		if (checkFileFound(&at, 1))
			viewModuleNumber(at.module);
	}
}

static char freshDialog;			/* the dialog has just been opened */
list *dllHistory = 0;			/* nothing uses it; the name of a new DLL is asked for in Turbo Debugger only */
extern dialogItem moduleDialogItems[];
dialog moduleDialog = { { 7, 3 }, { 74, 19 }, 0, 0, 0, 0, "Load module source or DLL symbols", moduleDialogItems };
dialogItem moduleDialogItems[] = {
	{ DI_LIST, { 1, 1 }, { 15, 13 }, DF_STOP | DF_GROUP, "Source modules", 'S', { 0 }, 421, HT_PICK_MODULE },
	{ DI_BUTTON, { 19, 2 }, { 6, 0 }, DF_AT_START | DF_STOP | DF_GROUP | DF_DEFAULT, "Load", 'L', { 0 }, 422, HT_MODULE_LOAD },
	{ DI_BUTTON, { 19, 4 }, { 0, 0 }, DF_STOP | DF_GROUP | DF_CANCEL, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 19, 6 }, { 6, 0 }, DF_STOP | DF_GROUP | DF_HELP, helpTitle, 0, { 0 }, 423, HT_HELP },
	{ DI_LIST, { 31, 1 }, { 15, 13 }, DF_STOP | DF_GROUP, "DLLs & programs", 'p', { 0 }, 419, HT_DLL_PICK },
	{ DI_BUTTON, { 50, 2 }, { 13, 0 }, DF_STOP | DF_GROUP | DF_DEFAULT, "Symbol load", 'm', { 0 }, 420, HT_DLL_LOAD },
	{ DI_END }
};
char symbolsMark[] = "\7", startupMark[] = "\x13";	/* behind the name of a DLL: it has symbols; it stops in the start-up code */

/* the button that Enter presses follows the current item: the modules or the list of DLLs */
int far moduleDialogHandler(void *box, int item, int event, void *context, int key)
{
	register dialog *d = box;		/* match: register */
	register moduleChoice *c = context;

	switch (event) {
	case DE_PREPARE: {
		dialogItem *i;

		i = &d->items[DLL_LIST];
		i->of.choice.flags = FIND_ANY;
		i->of.choice.source = &c->dlls;
		i = &d->items[MODULE_LIST];
		i->of.choice.flags = FIND_SORTED;
		i->of.choice.source = &c->modules;
		FLAGS(SYMBOL_BUTTON) &= ~DF_AT_START;
		FLAGS(SYMBOL_BUTTON) |= DF_CHANGED | DF_DEFAULT;
		FLAGS(LOAD_BUTTON) |= DF_CHANGED | DF_DEFAULT | DF_AT_START;
		freshDialog = 1;
		break;
	}
	case DE_KEY:
		if (key == K_ENTER || key == K_DOUBLE_CLICK)
			switch (item) {
			case DLL_LIST:
				FLAGS(LOAD_BUTTON) &= ~DF_DEFAULT;
				FLAGS(SYMBOL_BUTTON) |= DF_DEFAULT;
				break;
			case MODULE_LIST:
				FLAGS(SYMBOL_BUTTON) &= ~DF_DEFAULT;
				FLAGS(LOAD_BUTTON) |= DF_DEFAULT;
				break;
			}
		else {
			FLAGS(LOAD_BUTTON) |= DF_DEFAULT;
			FLAGS(SYMBOL_BUTTON) |= DF_DEFAULT;
		}
		break;
	case DE_ENTERED: {
		int n;

		if (freshDialog) {
			freshDialog = 0;
			for (n = 1; windowsModules() >= n && moduleHandle(n) != symbolsModuleHandle; n++)
				;
			if (windowsModules() < n)
				n = 1;
			highlightALine(LINES(DLL_LIST), n);
		}
		switch (item) {
		case DLL_LIST:
			FLAGS(LOAD_BUTTON) &= ~(DF_ON | DF_AT_START);
			FLAGS(LOAD_BUTTON) |= DF_CHANGED;
			FLAGS(SYMBOL_BUTTON) |= DF_CHANGED | DF_ON | DF_AT_START;
			break;
		case MODULE_LIST:
			FLAGS(SYMBOL_BUTTON) &= ~(DF_ON | DF_AT_START);
			FLAGS(SYMBOL_BUTTON) |= DF_CHANGED;
			FLAGS(LOAD_BUTTON) |= DF_CHANGED | DF_ON | DF_AT_START;
			break;
		default:
			break;
		}
		break;
	}
	case DE_DONE:
		c->dll = 0;
		c->module = 0;
		if (item == LOAD_BUTTON) {
			if (!hasProgramName()) {
				showMessage(&messages[NO_PROGRAM_TO_RUN]);
				return GO_TO(LOAD_BUTTON);
			}
			c->module = chosenNumber(d, MODULE_LIST);
		} else if (item == SYMBOL_BUTTON) {
			if (!hasProgramName()) {
				showMessage(&messages[NO_PROGRAM_TO_RUN]);
				return GO_TO(SYMBOL_BUTTON);
			}
			if (!moduleHandle(c->dll = chosenNumber(d, DLL_LIST))) {
				showMessage(&messages[DLL_NOT_LOADED]);
				return GO_TO(SYMBOL_BUTTON);
			}
		}
		break;
	}
	return 0;
}

/* bug (read, not run): the name is the format of sprintf(), so a % in it does harm */
char * far dllListLine(int n)
{
	sprintf(scratch, nameIn(dllName(n)));
	if (moduleHasSymbols(n))
		strcat(scratch, symbolsMark);
	if (stopsAtStart(n))
		strcat(scratch, startupMark);
	return scratch;
}

int far askForModuleOrDll(void)
{
	moduleChoice choice;

	if (isWindows()) {
		choice.modules.text = (lineText)moduleNameNumber;
		choice.modules.count = (lineCounter)sourceModules;
		choice.modules.colour = 0;
		choice.modules.context = 0;
		choice.modules.key = 0;
		choice.dlls.text = (lineText)dllListLine;
		choice.dlls.count = (lineCounter)windowsModules;
		choice.dlls.colour = 0;
		choice.dlls.context = 0;
		choice.dlls.key = 0;
		if (runDialogBox(&moduleDialog, (dialogHandler)moduleDialogHandler, &choice)) {
			if (choice.dll)
				loadNewTable(dllName(choice.dll), 1);	/* match: without a prototype, so 1 goes as an int */
			viewPicked(choice.module);
			return 1;
		}
	} else
		return viewModuleNumber(pickWithSource());
	return 0;
}

/* ---- after another symbol table was loaded: one Module window stays, and shows the program's place or the first module
   with source; the others are closed. Without a table all are, for *CLOSE is not 0 from the start */
int far updateModule(window *w, char *close)
{
	int n;
	int module;
	moduleData *d;
	sourcePlace at;

	if (w->kind == W_MODULE)
		if (*close) {
			bringToFront(w);
			closeCurrent();
			forgetClosed();
		} else {
			n = 1;
			d = w->data;
			d->place.module = 0;
			d->place.file = 0;
			(*close)++;
			if (PLACE_OF(&programAt, &at))
				showSourceAt(&at, 0);
			else
				while ((module = sourceModule(n)) != 0 && !viewModuleNumber(module))
					n++;
		}
	return 0;
}

void far modulesLoaded(char failed)
{
	char close = failed;

	findWindow((windowTest)updateModule, &close);
	if (failed)
		revealCpuWindow();
}

#endif
