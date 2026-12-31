/* target: ovr175 */
/* td286: seg061 */
/* td286 bc30: seg065 */
/* tdw: seg019_0000 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr176 ovr177 */
/* tdw bc30: seg022_066E */
/* td bc30: ovr185 ovr186 ovr187 */
/* MODWIN.C: the Module window, which shows the source of a module. It has three overlays: one with the commands of its local
   menu, MODPICK_TEXT with the choice of a module and what the tiled windows need, and MODPANE_TEXT with the functions of its
   pane. VIEWFILE.C shows the file.
   Turbo Debugger for Windows has no overlays, and all of it in one segment: that is probably the order in which Borland had
   the functions, with a change of overlay wherever the next one belongs to another */
#include <fcntl.h>
#include "WINPROG.H"
#include "MESSAGES.H"
#include "HINTTEXT.H"
#include "COMMANDS.H"
#include "ASK.H"
#include "FILEWIN.H"
#include "SYMLOAD.H"
#include "EXPR.H"
#include "OVERLAYS.H"
#include "BREAKS.H"
#include "WATCHES.H"
#include "INSPECT.H"
#include "CPUWIN.H"
#include "MODWIN.H"
#include "CONFIG.H"
#include "SHELL.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef BC30
#include "CLIPBRD.H"
#include "MEMORY.H"
#endif

int getftime(int file, long *to);

/* what a Module window keeps */
typedef struct {
	fileView *view;
	list *places;			/* what was typed: numbers of lines, ... */
	list *searches;
	list *addresses;
	sourcePlace place;		/* what it shows. The line is only right when it was just asked for */
	sourcePlace previous;		/* for "Previous"; module 0: there is none */
	char *name;			/* of the file */
} moduleData;
#define DATA(w)		((moduleData *)(w)->data)
#define THE_LINE(v)	((int)(v)->top + (v)->row + 1)	/* of the cursor, from 1 on */

/* the colours of a line, and of one with a breakpoint */
#define C_LINE(w)	((w)->colours->sourceText | (w)->colours->background)
#define C_BREAKPOINT(w)	((w)->colours->selectedText | (w)->colours->breakpointBackground)

#define READ_TEXT	(O_RDONLY | O_BINARY)
#define TITLE_SIZE	81
#define TITLE_FREE	22		/* columns of the frame that the names must leave free ... */
#define FREE_WITH_MODIFIED 33		/* ... and with " (modified)" behind them */
#define OPTIMIZED_SIZE	6		/* " (opt)" */

/* messages */
#define NO_SOURCE	BY_VERSION(31, 28)		/* errors: "Source file %s not found" */
#define NO_MODULES	BY_VERSION(32, 29)		/* "No modules have line number information" */
#ifdef TDW				/* three messages fewer before them */
#define CANNOT_ADD	BY_VERSION(87, 84)		/* "DLL already in list" */
#define NOT_LOADED	BY_VERSION(88, 85)		/* "DLL not loaded" */
#else
#define CANNOT_ADD	90		/* "DLL already in list" */
#define NOT_LOADED	91		/* "DLL not loaded" */
#endif
#ifdef BC30				/* there these two are in messages */
#ifdef TDW
#define DLL_NOT_LOADED	32
#define ALREADY_IN_LIST	34
#else
#define DLL_NOT_LOADED	33
#define ALREADY_IN_LIST	35
#endif
#endif
#define ASK_CODE	22		/* headings: "Enter address to position to" */
#define PICK_MODULE	23		/* "Pick a module" */
#define PICK_FILE	24		/* "Pick a source file" */

#if defined(BC30) && !defined(TD286)	/* match: the order of the variables */
static int namePosition;
static sourcePlace placeOfWord;
window *moduleWhenTiled;
#else
window *moduleWhenTiled;
static sourcePlace placeOfWord;		/* the word that wordAtCursor() has found, with the number of the file ... */
static int namePosition;			/* ... and its column; -1: this is not to be used any more */
#endif

extern menuItem MENU_FAR moduleItems[];
menu MENU_FAR moduleMenu = { moduleItems, 0, 0, 0, ML_FIRST, 'G' - '@' };
menuItem MENU_FAR moduleItems[] = {
	{ inspectText, 'I', inspectExpressionInSource, 0, 0, BY_VERSION(232, 234), 0, 0, MI_CLOSES, HT_MODULE_INSPECT },
	{ watchText, 'W', watchWord, 0, 0, BY_VERSION(357, 368), 0, 1, MI_CLOSES, HT_MODULE_WATCH },
	{ moduleTitle, 'M', (menuCommand)BY_VERSION(showOther, askForModuleOrDll), 0, MF_ASKS, BY_VERSION(316, 330), 0, 0, MI_CLOSES, HT_MODULE_MODULE },
	{ fileTitle, 'F', switchSourceInWindow, 0, MF_ASKS, BY_VERSION(234, 236), 0, 1, MI_CLOSES, HT_MODULE_FILE },
	{ previousText, 'P', previousTo, 0, 0, BY_VERSION(235, 237), 0, 0, MI_ASKS, HT_MODULE_PREVIOUS },
	{ "Line", 'L', jumpAnyLine, 0, MF_ASKS, BY_VERSION(229, 231), 0, 0, MI_CLOSES, HT_MODULE_LINE },
	{ searchText, 'S', searchSource, 0, MF_ASKS, BY_VERSION(230, 232), 0, 0, MI_CLOSES, HT_MODULE_SEARCH },
	{ nextText, 'N', searchNext, 0, 0, BY_VERSION(231, 233), 0, 0, MI_CLOSES, HT_MODULE_NEXT },
	{ originText, 'O', showSourceOrigin, 0, 0, BY_VERSION(251, 253), 0, 0, MI_CLOSES, HT_MODULE_ORIGIN },
	{ gotoText, 'G', showAnyRoutine, 0, MF_ASKS, BY_VERSION(373, 384), 0, 0, MI_CLOSES, HT_MODULE_GOTO },
#ifndef TDW
	{ editText, 'E', editModuleFile, 0, 0, BY_VERSION(233, 235), 0, 0, MI_ASKS, HT_MODULE_EDIT },
#endif
	{ 0 }
};
#define MODULE_HELP	BY_VERSION(133, 136)		/* number of a help text */
paneType modulePane = { showModulePane, moduleWindowKey, BY_VERSION(0, clipModule), markInModule, &moduleMenu, CLICK_AND_HELP(0, MODULE_HELP) };
place leastModule = { 52, 3 }, usualModuleSize = { 59, 12 };
windowType moduleWindow = { &leastModule, SET_TEXT, WB_SINGLE, arrangeSource, freeModule, W_MODULE, sizeof(moduleData), MODULE_HELP };

/* TD286 calls checkFileFound() as a static function, also from above its definition; in the overlays of TD.EXE it has an entry
   in the stub */
#ifdef TD286
#define LOCAL		static
#else
#define LOCAL
#endif
LOCAL int far pascal checkFileFound(sourcePlace *place, char tell);	/* 1 when there is the source; TELL: a message if not */

#if defined(TD286) && defined(BC30) && !defined(INSTALLER)
static void far viewPicked(int n);
#endif

/* ---- the pane */
#ifndef TDW
#pragma codeseg MODPICK_TEXT		/* match: this one is linked first, and has no function yet */
#pragma codeseg MODPANE_TEXT
#endif
int far moduleWindowKey(window *w, int key)
{
	return viewKey(w, DATA(w)->view, key);
}

void far showModulePane(window *w, int what)
{
	w->attribute = C_LINE(w);
	selectPane(w, 1);
	showView(w, DATA(w)->view, what);
}

int far markInModule(window *w, int what)
{
	return markView(w, DATA(w)->view, what);
}

#ifdef BC30
/* the pane's function for the clipboard: the marked text or the name at the cursor, and the code of the line */
void far clipModule(window *w, int what)
{
	clip *c;

	if (what == PC_COPY && (c = newZeroed(sizeof(clip))) != 0) {
		moduleData *d = w->data;
		address at;
		int hasCode;
		char *text;

		hasCode = codeAtCursor(w, &at);
		text = textAtCursor(d->view);
		if (hasCode) {
			if (text) {
				c->kind = CK_MODULE;
				c->of.module.text = text;
				c->of.module.at = at;
				c->of.module.nameKind = NAME_ANY;
			} else {
				c->kind = CK_ADDRESS;
				c->of.place.at = at;
				c->of.place.nameKind = NAME_ANY;
			}
		} else if (text) {
			c->kind = CK_STRING;
			c->of.text = text;
		} else {
			dispose(c);
			return;
		}
		addToClipboard(c);
	}
}

#endif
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
	addPane(w, 0, 0, &modulePane);
}

void far freeModule(window *w)
{
	moduleData *d = w->data;

	if (w && d) {
		disposeView(d->view);
		disposeListAndItems(d->places);
		disposeListAndItems(d->searches);
		disposeListAndItems(d->addresses);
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
	redraw = 1;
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
	char title[TITLE_SIZE + 1];
	char modified;
	char *file;
	unsigned long time;
	unsigned long built;

	d = w->data;
	d->place = *place;
	openSource(w, place->line);
	getftime(d->view->handle, (long *)&time);
	built = fileTimeAtLink(place);
	modified = built && time > built;
	sprintf(title, "Module: %s File: ", moduleNameAt(place->module));
	file = title + strlen(title);
	strncat(title, d->name, TITLE_SIZE - strlen(title));
	shortenText(file, widthOf(&w->frame) - (modified ? FREE_WITH_MODIFIED : TITLE_FREE) - (file - title));
	if (modified)
		strncat(title, " (modified)", TITLE_SIZE - strlen(title));
	setTitle(w, title);
	redraw = 1;
	if (toFront)
		addWindow(w);
	w->pane = 1;
	showWindow(w);
}
#endif

/* the pane's viewColourer. It sets the arrow, too: showView() begins at the line that it is on */
int far chooseLineColour(window *w, int line)
{
	int number;
	sourcePlace at;
	moduleData *d = w->data;

	at = d->place;
	at.line = line + 1;
	if (memcmp(&programPlace, &at, sizeof(sourcePlace)) == 0 && d->view->arrowLine == 0)
		d->view->arrowLine = line + 1;
	return breakpointAtPlace(&at) ? C_BREAKPOINT(w) : C_LINE(w);
}

#ifndef TDW
#pragma codeseg
#endif
/* "Watch": the word at the cursor, or else what the user types */
int far watchWord(window *w)
{
	char *text;

	text = wordAtCursor(w, 0);
	if (text == 0)
		text = askForWatch();
	if (text) {
		if (evaluateText(text, 0)) {
			storeWatchLine(text);
			bringToFront(w);
			return 1;
		}
		dispose(text);
	}
	return 0;
}

#ifndef TDW
#pragma codeseg MODPANE_TEXT
#endif
static int near pascal goToSourceLine(window *w, fileView *v, int line)
{
	int moved;

	moved = goToLine(w, v, line);
	v->shift = 0;
	v->markFrom = 0;
	v->arrowLine = line;
	return moved;
}

/* the line of PLACE is negative when the program stands inside of it; see PLACE_OF() */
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

void far pascal showModule(window *w)
{
	showModulePane(w, PS_DRAW);
}

/* ---- commands of the local menu */
#ifndef TDW
#pragma codeseg
#endif
/* "Module" */
int far showOther(void)
{
	return viewModuleNumber(askModule());
}

#ifndef TDW
#pragma codeseg MODPICK_TEXT
#endif
/* "File": another file of the same module. It begins at line 1; but when the program
   stands in that file, the line stays as it is in the window's place */
int far switchSourceInWindow(window *w)
{
	int done = 0;
	moduleData *d = w->data;
	sourcePlace at;
	register int file;	/* match: register */

	at = d->place;
	file = chooseFileIn(at.module);
	if (file != -1)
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

#ifndef TDW
#pragma codeseg
#endif
/* "Previous": where the window was before the last jump */
int far previousTo(window *w)
{
	int done = 0;
	sourcePlace at;
	moduleData *d = w->data;

	if (d->previous.module) {
		at = d->previous;
		done = showLineInModule(w, &at, 1);
	}
	return done;
}

/* "Origin": where the program stands */
int far showSourceOrigin(window *w)
{
	int done = 0;

	if (programPlace.line)
		done = showLineInModule(w, &programPlace, 1);
	if (!done)
		shortBeep();
	return done;
}

/* "Inspect" */
int far inspectExpressionInSource(window *w)
{
	char *text;
	int done = 0;

	text = wordAtCursor(w, 1);
	if (text == 0)
		text = getInspectedVariable();
	if (text)
		done = inspectExpression(text);
	forgetCursorPlace();
	return done;
}

#ifndef TDW
/* "Edit" */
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

/* "Line" */
int far jumpAnyLine(window *w)
{
	int moved;
	sourcePlace at;
	moduleData *d = w->data;

	at = d->place;
	at.line = THE_LINE(d->view);
	if ((moved = askWhereTo(w, d->view, &d->places)) != 0)
		d->previous = at;
	return moved;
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

/* "Goto". bug (read, not run): after Esc TEXT is 0, and strcmp() compares with what is at the start of the data segment */
int far showAnyRoutine(window *w)
{
	moduleData *d = w->data;
	address at;
	char *text;
	char *proposal;

	proposal = wordAtCursor(frontWindow, 0);
	text = editWithHistory(&headings[ASK_CODE], &d->addresses, proposal
#ifdef BC30
	    , PASTE_LOCATION | PASTE_ENTERS
#endif
	    );
	if (strcmp(proposal, text) == 0) {
		dispose(text);
		text = wordAtCursor(frontWindow, 1);	/* now the function that is meant there, if it is overloaded */
	}
	dispose(proposal);
	if (text) {
		if (evaluateAddress(text, &at, programCs)) {
			toStubAddress(&at);
			showCode(&at, 1);
		}
		return 1;
	}
	return 0;
}

/* ---- opening the window */
LOCAL int far pascal checkFileFound(sourcePlace *place, char tell)
{
	char name[80];

	if (findSourceFile(name, place))
		return 1;
	if (tell && !rectanglesGiven) {
		redrawOrShow();
		showMessage(&errors[NO_SOURCE], name);
	}
	return 0;
}

int far pascal buildModuleWindow(int tile, sourcePlace *at, place *size)
{
	rectangle frame;
	place *wanted = &usualModuleSize;
	place whole;
	window *w;

	if (checkFileFound(at, tile >= 0 && size == 0)) {
		if (tile < 0) {
			tile = 0;
			whole.column = 79;
			whole.row = heightOf(&ownScreen) - 3;
			wanted = &whole;
		}
		if (size)
			wanted = size;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &moduleWindow)) != 0) {
			moduleData *d;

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

int far pascal showSourceAt(sourcePlace *at, place *size)
{
	if (!findKind(W_MODULE))
		return buildModuleWindow(1, at, size);
	return findPlaceInModule(at, 1);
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

/* ---- the cursor and the arrow */
#ifndef TDW
#pragma codeseg MODPANE_TEXT
#endif
int far pascal codeAtCursor(window *w, address *to)
{
	moduleData *d = w->data;

	d->place.line = cursorLine(d->view);
	return POSITION_OF(to, &d->place);
}

#ifdef BC30
int far pascal codesAtCursor(window *w, list *all)
{
	address first;
	moduleData *d = w->data;

	d->place.line = cursorLine(d->view);
	return positionOfLine(&first, &d->place, all);
}

#endif
/* a windowTest: W shows that module */
int far isModule(window *w, int module)
{
	return w->kind == W_MODULE && DATA(w)->place.module == module;
}

/* shows the line PLACE in a Module window that is open: the one of its module, or else the first one. With TOFRONT that
   window becomes the current one. 0 when there is no Module window, or the source file was not found. It opens no window */
int far pascal findPlaceInModule(sourcePlace *place, char toFront)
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

/* a windowTest that every window fails, so that findWindow() goes through all */
int far redrawArrow(window *w, sourcePlace *place)
{
	if (w->kind == W_MODULE && (isModule(w, place->module) || DATA(w)->view->arrowLine))
		changeOfKind(w, W_MODULE);
	return 0;
}

void far pascal updateArrowsIn(sourcePlace *place)
{
	findWindow((windowTest)redrawArrow, place);
}

#ifndef TDW
#pragma codeseg
#endif
void far pascal leaveModuleWindow(window *w)
{
	showModulePane(w, PS_LEAVE);
}

void far pascal shownPlace(window *w, sourcePlace *to)
{
	moduleData *d = w->data;

	to->module = d->place.module;
	to->file = d->place.file;
	to->line = cursorLine(d->view);
}

#ifndef BC30				/* there it stands below */
void far viewPicked(int n)
{
	sourcePlace at;

	if (n) {
		at.module = sourceModule(n);
		at.file = 0;
		if (checkFileFound(&at, 1))
			viewModuleNumber(at.module);
	}
}
#endif

/* ---- choosing a module or a file */
#ifndef TDW
#pragma codeseg MODPICK_TEXT
#endif
/* SHOW: open the window, and give 0; else give the number that was picked */
static int near pickSourceModule(int show)
{
	int n;

	if (!hasProgramName() && !hasSymbolTable)
		showMessage(&errors[NO_PROGRAM]);
	else if (!sourceModules())
		showMessage(&errors[NO_MODULES]);
	else {
		n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber,
#ifndef BC30
		    0,
#endif
		    (lineCounter)sourceModules, 0, 0, 1);
		if (show)
			viewPicked(n);
		else
			return n;
	}
	return 0;
}

int far askModule(void)
{
	return pickSourceModule(1);
}

int far pickModule(void)
{
	return pickSourceModule(0);
}

#ifndef TDW
#pragma codeseg
#endif
int far chooseFileIn(int module)
{
	sourcePlace at;
	int n;

	n = pickFromList(&headings[PICK_FILE], (lineText)fileNameFor,
#ifndef BC30
	    0,
#endif
	    (lineCounter)filesCount, 0,
	    (void far *)(unsigned long)(unsigned)module, 0);
	if (n) {
		at.file = n - 1;
		at.module = module;
		if (checkFileFound(&at, 1))
			return at.file;
	}
	return -1;
}

#ifndef TDW
#pragma codeseg MODPANE_TEXT
#endif
int far pascal showCode(address *at, char inside)
{
	sourcePlace place;
	address code;

	code = *at;
	if (PLACE_OF(&code, &place) < 0 && inside)
		place.line = -place.line;
	if (place.line > 0 && showSourceAt(&place, 0))
		return 1;
	if (adjustSegment(&code.segment)) {
		address data;

		data.segment = programDs;
		data.offset = 0;
		makeCpuWindow(&code, &data, programSp, CPU_CODE, 0, 1);
		return 1;
	}
	return 0;
}

/* ---- the tiled windows */
#ifndef TDW
#pragma codeseg MODPICK_TEXT
#endif
void far pascal shrinkModuleLines(int lines)
{
	rectangle frame;
	moduleData *d;

	if (moduleWhenTiled) {
		if (!(moduleWhenTiled->flags & WF_ZOOMED)) {
			frame = moduleWhenTiled->frame;
			d = moduleWhenTiled->data;
			frame.bottom -= lines;
			useRectangle(moduleWhenTiled, &frame);
#if defined(BC30) && !defined(TD286)
			if (d->view->row >= insideHeight(moduleWhenTiled)) {
#else
			if (insideHeight(moduleWhenTiled) <= d->view->row) {
#endif
				d->view->row -= lines;
				d->view->top += lines;
			}
			showModule(moduleWhenTiled);
		} else
			moduleWhenTiled->restored.bottom -= lines;
	}
}

/* the Watches window keeps its height, and the Module window gets the rest */
void far pascal resizeWatches(rectangle *screen)
{
	window *old;
	rectangle frame;
	place at;
	window *w;

	if (tiled) {
		old = frontWindow;
		w = findKind(W_WATCHES);
		frame = *screen;
		at.column = 0;
		restoreWindow(w);
		at.row = heightOf(screen) - insideHeight(w) - 3;
		frame.top = 1;
		frame.bottom = at.row - 1;
		redraw = 1;
		if (moduleWhenTiled && changeRectangle(moduleWhenTiled, &frame))
			moveRectangle(&w->frame, &at);
		if (old != moduleWhenTiled)
			bringToFront(old);
	}
}

/* ---- what the window shows */
#ifndef TDW
#pragma codeseg
#endif
char * far pascal wordAtCursor(window *w, int full)
{
	fileView *v;
	char *text;
	moduleData *d;

	if (w && (w->kind == W_MODULE || w->kind == W_FILE)) {
		d = w->data;
		v = w->kind == W_MODULE ? d->view : viewOfFileWindow(w);
		text = textAtCursor(v);
		if (w->kind == W_MODULE) {
			int name;

			placeOfWord.module = d->place.module;
			placeOfWord.file = moduleFile(d->place.file + 1, d->place.module);
			placeOfWord.line = cursorLine(d->view);
			namePosition = placeInLine(d->view, placeOfWord.line, columnFound());
			if (full && (name = overloadNameHere(&placeOfWord, namePosition)) != 0) {
				dispose(text);
				nameText(name, scratch);
				text = copyText(scratch);
			}
		}
		return text;
	}
	return 0;
}

char * far pascal symbolNameInModule(window *w)
{
	if (w && w->kind == W_MODULE)
		return wordAtCursor(w, 1);
	return 0;
}

void far forgetCursorPlace(void)
{
	namePosition = -1;
}

int far pascal sourceLanguage(window *w)
{
	return languageOf(DATA(w)->place.module);
}

fileView * far viewOfModuleWindow(window *w)
{
	return DATA(w)->view;
}

void far openItsAgain(window *w)
{
	moduleData *d = w->data;
	readFile *f;

	if (d->view->handle == 0) {
		f = openBufferedFile(d->name, READ_TEXT);
		if (f)
			d->view->handle = f->handle;
	}
}

#ifdef BC30
#ifdef TD286
static
#endif
void far viewPicked(int n)
{
	sourcePlace at;

	if (n) {
		at.module = sourceModule(n);
		at.file = 0;
		if (checkFileFound(&at, 1))
			viewModuleNumber(at.module);
	}
}

#endif
/* ---- the dialog "Load module source or DLL symbols", for a Windows program. TD286.EXE does not debug those, and asks for a module */
#ifdef TD286
int far askForModuleOrDll(void)
{
	return viewModuleNumber(askModule());
}
#else

typedef struct {
	listSource modules;
	listSource dlls;
	int dll;			/* the user's choice: a DLL or program whose symbols are wanted, or 0, ... */
	int module;			/* ... or a module of this symbol table, or 0 */
} moduleChoice;
#define MODULE_LIST	0		/* items */
#define LOAD_BUTTON	1
#define DLL_LIST	4
#define DLL_NAME	5
#define SYMBOLS_NO	7
#define SYMBOLS_YES	8
#define STARTUP_NO	10
#define STARTUP_YES	11
#define SYMBOL_BUTTON	12
#define ADD_BUTTON	13
#define FLAGS(item)	(d->items[item].flags)
#define LINES(item)	(STATEOF(&d->items[item])->lines)

static char freshDialog;			/* the dialog has just been opened */
list *dllHistory = 0;
extern dialogItem moduleDialogItems[];
dialog moduleDialog = { { 7, 3 }, { 74, 19 }, 0, 0, 0, 0, "Load module source or DLL symbols", moduleDialogItems };
dialogItem moduleDialogItems[] = {
	{ DI_LIST, { 1, 1 }, { 15, 13 }, DF_STOP | DF_GROUP, "Source modules", 'S', { 0 }, BY_VERSION(638, 652), HT_PICK_MODULE },
	{ DI_BUTTON, { 19, 2 }, { 6, 0 }, DF_AT_START | DF_STOP | DF_GROUP | DF_DEFAULT, "Load", 'L', { 0 }, BY_VERSION(639, 653), HT_MODULE_LOAD },
	{ DI_BUTTON, { 19, 4 }, { 0, 0 }, DF_STOP | DF_GROUP | DF_CANCEL, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 19, 6 }, { 6, 0 }, DF_STOP | DF_GROUP | DF_HELP, helpTitle, 0, { 0 }, BY_VERSION(640, 654), HT_HELP },
	{ DI_LIST, { 31, 1 }, { 15, 10 }, DF_STOP | DF_GROUP, "DLLs & programs", 'p', { 0 }, BY_VERSION(630, 644), HT_DLL_PICK },
	{ DI_INPUT, { 31, 13 }, { 15, 1 }, DF_STOP | DF_GROUP, "DLL name", 'a', INPUT_OF(&dllHistory, PASTE_ANY), BY_VERSION(635, 649), HT_DLL_NAME },
	{ DI_TEXT, { 49, 5 }, { 15, 2 }, DF_STOP | DF_GROUP | DF_HIDDEN, "Load symbols", 0 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "No", 'N', { 0 }, BY_VERSION(637, 651), HT_DLL_SYMBOLS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Yes", 'Y', { 0 }, BY_VERSION(637, 651), HT_DLL_SYMBOLS },
	{ DI_TEXT, { 49, 9 }, { 15, 2 }, DF_STOP | DF_GROUP | DF_HIDDEN, "Debug startup", 0 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "No", 'o', { 0 }, BY_VERSION(634, 648), HT_DLL_STARTUP },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Yes", 'e', { 0 }, BY_VERSION(634, 648), HT_DLL_STARTUP },
	{ DI_BUTTON, { 50, 2 }, { 13, 0 }, DF_STOP | DF_GROUP | DF_DEFAULT, "Symbol load", 'm', { 0 }, BY_VERSION(631, 645), HT_DLL_LOAD },
	{ DI_BUTTON, { 50, 14 }, { 13, 0 }, DF_STOP | DF_GROUP, "Add DLL", 'd', { 0 }, BY_VERSION(636, 650), HT_DLL_ADD },
	{ DI_END }
};
char symbolsMark[] = "\7", startupMark[] = "\x13";	/* behind the name of a DLL: it has symbols; it stops in the start-up code */

/* the button that Enter presses follows the current item: the modules, the list of DLLs, or the name of a new one.
   bug (read, not run): the text of the name, a new block, is never given back */
#ifdef BC30
int far moduleDialogHandler(void *box, int item, int event, void *context, int key)
{
	register dialog *d = box;		/* match: register */
	register moduleChoice *c = context;

#else
int far moduleDialogHandler(register dialog *d, int item, int event, void *context, int key)	/* match: register */
{
	register moduleChoice *c = context;	/* match: register */

#endif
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
		FLAGS(ADD_BUTTON) &= ~DF_AT_START;
		FLAGS(ADD_BUTTON) |= DF_CHANGED;
#ifdef BC30
		selectRadioButton(d, SYMBOLS_NO, 0);
		selectRadioButton(d, STARTUP_NO, 0);
		FLAGS(LOAD_BUTTON) |= DF_CHANGED | DF_DEFAULT | DF_AT_START;
#else
		FLAGS(LOAD_BUTTON) |= DF_CHANGED | DF_DEFAULT | DF_AT_START;
		selectRadioButton(d, SYMBOLS_NO, 0);
		selectRadioButton(d, STARTUP_NO, 0);
		setInputString(d, DLL_NAME, noText, 0);
#endif
		freshDialog = 1;
		break;
	}
	case DE_KEY:
		if (key == K_ENTER || key == K_DOUBLE_CLICK)
			switch (item) {
			case DLL_LIST:
				FLAGS(LOAD_BUTTON) &= ~DF_DEFAULT;
				FLAGS(ADD_BUTTON) &= ~DF_DEFAULT;
				FLAGS(SYMBOL_BUTTON) |= DF_DEFAULT;
				break;
			case MODULE_LIST:
				FLAGS(SYMBOL_BUTTON) &= ~DF_DEFAULT;
				FLAGS(ADD_BUTTON) &= ~DF_DEFAULT;
				FLAGS(LOAD_BUTTON) |= DF_DEFAULT;
				break;
			case DLL_NAME:
				FLAGS(LOAD_BUTTON) &= ~DF_DEFAULT;
				FLAGS(SYMBOL_BUTTON) &= ~DF_DEFAULT;
				FLAGS(ADD_BUTTON) |= DF_DEFAULT;
#ifdef BC30
				setInputString(d, DLL_NAME, 0, KEEP_TEXT);
#endif
				break;
			}
		else {
			FLAGS(LOAD_BUTTON) |= DF_DEFAULT;
			FLAGS(SYMBOL_BUTTON) |= DF_DEFAULT;
			FLAGS(ADD_BUTTON) |= DF_DEFAULT;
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
		n = moduleHasSymbols(chosenNumber(d, DLL_LIST));
		if (whichIsOn(d, SYMBOLS_NO) != n)
			selectRadioButton(d, SYMBOLS_NO, n);
		n = stopsAtStart(chosenNumber(d, DLL_LIST));
		if (whichIsOn(d, STARTUP_NO) != n)
			selectRadioButton(d, STARTUP_NO, n);
		switch (item) {
		case DLL_LIST:
			FLAGS(LOAD_BUTTON) &= ~(DF_ON | DF_AT_START);
			FLAGS(LOAD_BUTTON) |= DF_CHANGED;
			FLAGS(ADD_BUTTON) &= ~(DF_ON | DF_AT_START);
			FLAGS(ADD_BUTTON) |= DF_CHANGED;
			FLAGS(SYMBOL_BUTTON) |= DF_CHANGED | DF_ON | DF_AT_START;
			break;
		case MODULE_LIST:
			FLAGS(SYMBOL_BUTTON) &= ~(DF_ON | DF_AT_START);
			FLAGS(SYMBOL_BUTTON) |= DF_CHANGED;
			FLAGS(ADD_BUTTON) &= ~(DF_ON | DF_AT_START);
			FLAGS(ADD_BUTTON) |= DF_CHANGED;
			FLAGS(LOAD_BUTTON) |= DF_CHANGED | DF_ON | DF_AT_START;
			break;
		case DLL_NAME:
			FLAGS(SYMBOL_BUTTON) &= ~(DF_ON | DF_AT_START);
			FLAGS(SYMBOL_BUTTON) |= DF_CHANGED;
			FLAGS(LOAD_BUTTON) &= ~(DF_ON | DF_AT_START);
			FLAGS(LOAD_BUTTON) |= DF_CHANGED;
			FLAGS(ADD_BUTTON) |= DF_CHANGED | DF_ON | DF_AT_START;
			break;
		}
		break;
	}
	case DE_CHANGED:
		switch (item) {
		case SYMBOLS_NO:
			setHasSymbols(chosenNumber(d, DLL_LIST), 0);
			FLAGS(DLL_LIST) |= DF_CHANGED;
			break;
		case SYMBOLS_YES:
			setHasSymbols(chosenNumber(d, DLL_LIST), 1);
			FLAGS(DLL_LIST) |= DF_CHANGED;
			break;
		case STARTUP_NO:
			setStopsAtStart(chosenNumber(d, DLL_LIST), 0);
			FLAGS(DLL_LIST) |= DF_CHANGED;
			break;
		case STARTUP_YES:
			setStopsAtStart(chosenNumber(d, DLL_LIST), 1);
			FLAGS(DLL_LIST) |= DF_CHANGED;
			break;
#ifdef BC30
		default:
			break;
#endif
		}
		break;
	case DE_DONE:
		if (item == ADD_BUTTON) {
			char *text;
			char name[80];

			text = itemText(d, DLL_NAME);
			if (*text) {
				strcpy(name, text);
				if (!extensionIn(name))
					addExt(name, "dll");
				setInputString(d, DLL_NAME, 0, KEEP_TEXT);
				if (fileFound(name)) {
					if (!moduleAdded(name, 0, 0)) {
#ifdef BC30
						showMessage(&messages[ALREADY_IN_LIST]);
#else
						setInputString(d, DLL_NAME, 0, KEEP_TEXT);
						showMessage(&errors[CANNOT_ADD]);
#endif
						return GO_TO(DLL_NAME);
					}
					highlightALine(LINES(DLL_LIST), 1);
					setHasSymbols(1, 1);
					setStopsAtStart(1, 1);
					FLAGS(DLL_LIST) |= DF_CHANGED;
					return GO_TO(DLL_LIST);
				}
				showMessage(&messages[FILE_NOT_FOUND]);
				return GO_TO(DLL_NAME);
			}
			return GO_TO(DLL_NAME);
		}
		c->dll = 0;
		c->module = 0;
#ifdef BC30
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
#else
		if (item == LOAD_BUTTON)
			c->module = chosenNumber(d, MODULE_LIST);
		else if (item == SYMBOL_BUTTON) {
			c->dll = chosenNumber(d, DLL_LIST);
			if (!moduleHandle(c->dll)) {
				showMessage(&errors[NOT_LOADED]);
				return GO_TO(SYMBOL_BUTTON);
			}
		}
#endif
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
#ifdef BC30
		choice.modules.colour = 0;
#endif
		choice.modules.context = 0;
		choice.modules.key = 0;
		choice.dlls.text = (lineText)dllListLine;
		choice.dlls.count = (lineCounter)windowsModules;
#ifdef BC30
		choice.dlls.colour = 0;
#endif
		choice.dlls.context = 0;
		choice.dlls.key = 0;
		if (runDialogBox(&moduleDialog, (dialogHandler)moduleDialogHandler, &choice)) {
			if (choice.dll)
				loadNewTable(dllName(choice.dll), 1);
			viewPicked(choice.module);
			return 1;
		}
	} else
		return viewModuleNumber(askModule());
	return 0;
}
#endif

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
