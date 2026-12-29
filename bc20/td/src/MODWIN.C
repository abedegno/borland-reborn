/* target: ovr175 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr176 ovr177 */
/* MODWIN.C: the Module window, which shows the source of a module. The commands of its local menu are in ovr175, the choice
   of a module and what the tiled windows need in ovr176, and the functions of its pane in ovr177. VIEWFILE.C shows the file */
#include <fcntl.h>
#include "D3.H"
#include "A4.H"
#include "C2.H"
#include "C3.H"
#include "D6.H"

/* D2.H, E2.H and E3.H, which do not go together with D3.H */
char * far askForWatch(void);
int far storeWatchLine(char *text);
char * far getInspectedVariable(void);
int far pascal evaluateText(char *text, int complete);
int far overloadNameHere(sourcePlace *p, int offset);	/* the name with its arguments, or 0 */
int far pascal inspectExpression(char *text);
void far pascal toStubAddress(address *at);		/* C3.H: this part of it is only there with C1.H */
int far pascal editFile(char *name);	/* DOSSHELL.C: runs the user's editor; 0 when he has given none */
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
#define C_LINE(w)	((w)->colours->unknown2 | (w)->colours->background)
#define C_BREAKPOINT(w)	((w)->colours->unknown0 | (w)->colours->unknown12[1])

#define READ_TEXT	(O_RDONLY | O_BINARY)
#define TITLE_SIZE	81

/* messages */
#define NO_SOURCE	31		/* errors: "Source file %s not found" */
#define NO_MODULES	32		/* "No modules have line number information" */
#define NO_PROGRAM_YET	33		/* "No program loaded" */
#define CANNOT_ADD	90		/* "DLL already in list" */
#define NOT_LOADED	91		/* "DLL not loaded" */
#define ASK_CODE	22		/* headings: "Enter address to position to" */
#define PICK_MODULE	23		/* "Pick a module" */
#define PICK_FILE	24		/* "Pick a source file" */

extern unsigned programSp, programDs;	/* C1.H */

char dialogNew;				/* the dialog has just been opened */
window *tiledModule;
sourcePlace selectedPlace;		/* the word that wordAtCursor() has found, with the number of the file ... */
int namePosition;			/* ... and its column; -1: this is not to be used any more */

extern char watchText[], inspectText[], gotoText[], searchText[], nextText[], editText[];
extern menuItem moduleItems[];
menu moduleMenu = { moduleItems, 0, 0, 0, ML_FIRST, 'G' - '@' };
menuItem moduleItems[] = {
	{ inspectText, 'I', inspectExpressionInSource, 0, 0, 232, 0, 0, MI_CLOSES, HT_MODULE_INSPECT },
	{ watchText, 'W', watchWord, 0, 0, 357, 0, 1, MI_CLOSES, HT_MODULE_WATCH },
	{ moduleTitle, 'M', (menuCommand)showOther, 0, MF_ASKS, 316, 0, 0, MI_CLOSES, HT_MODULE_MODULE },
	{ fileTitle, 'F', switchSourceInWindow, 0, MF_ASKS, 234, 0, 1, MI_CLOSES, HT_MODULE_FILE },
	{ previousText, 'P', previousTo, 0, 0, 235, 0, 0, MI_ASKS, HT_MODULE_PREVIOUS },
	{ "Line", 'L', jumpAnyLine, 0, MF_ASKS, 229, 0, 0, MI_CLOSES, HT_MODULE_LINE },
	{ searchText, 'S', searchSource, 0, MF_ASKS, 230, 0, 0, MI_CLOSES, HT_MODULE_SEARCH },
	{ nextText, 'N', searchNext, 0, 0, 231, 0, 0, MI_CLOSES, HT_MODULE_NEXT },
	{ originText, 'O', showSourceOrigin, 0, 0, 251, 0, 0, MI_CLOSES, HT_MODULE_ORIGIN },
	{ gotoText, 'G', showAnyRoutine, 0, MF_ASKS, 373, 0, 0, MI_CLOSES, HT_MODULE_GOTO },
	{ editText, 'E', editModuleFile, 0, 0, 233, 0, 0, MI_ASKS, HT_MODULE_EDIT },
	{ 0 }
};
#define MODULE_HELP	133
paneType modulePane = { showModulePane, moduleWindowKey, 0, markInModule, &moduleMenu, MODULE_HELP };
place leastModule = { 52, 3 }, usualModuleSize = { 59, 12 };
windowType moduleWindow = { &leastModule, 2, WB_SINGLE, arrangeSource, freeModule, W_MODULE, sizeof(moduleData), MODULE_HELP };

/* ---- commands of the local menu */
int far watchWord(register window *w)
{
	register char *text;

	if ((text = wordAtCursor(w, 0)) == 0)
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

int far showOther(void)
{
	return viewModuleNumber(askModule());
}

int far previousTo(register window *w)
{
	int done = 0;
	sourcePlace at;
	register moduleData *d = w->data;

	if (d->previous.module) {
		at = d->previous;
		done = showLineInModule(w, &at, 1);
	}
	return done;
}

int far showSourceOrigin(register window *w)
{
	register int done = 0;

	if (currentPlace.line)
		done = showLineInModule(w, &currentPlace, 1);
	if (!done)
		shortBeep();
	return done;
}

int far inspectExpressionInSource(window *w)
{
	register char *text;
	register int done = 0;

	if ((text = wordAtCursor(w, 1)) == 0)
		text = getInspectedVariable();
	if (text)
		done = inspectExpression(text);
	forgetCursorPlace();
	return done;
}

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
	int moved;
	sourcePlace at;
	register moduleData *d = w->data;

	at = d->place;
	at.line = THE_LINE(d->view);
	if ((moved = askWhereTo(w, d->view, &d->places)) != 0)
		d->previous = at;
	return moved;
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

/* bug: after Esc TEXT is 0, and strcmp() compares with what is at the start of the data segment */
int far showAnyRoutine(window *w)
{
	moduleData *d = w->data;
	address at;
	register char *text;
	register char *proposal;

	proposal = wordAtCursor(currentWindow, 0);
	if (strcmp(proposal, text = editWithHistory(&headings[ASK_CODE], &d->addresses, proposal)) == 0) {
		dispose(text);
		text = wordAtCursor(currentWindow, 1);	/* now the function that is meant there, if it is overloaded */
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
int far pascal checkFileFound(register sourcePlace *place, char tell)
{
	char name[80];

	if (findSourceFile(name, place))
		return 1;
	if (tell && !placesGiven) {
		redrawOrShow();
		showMessage(&errors[NO_SOURCE], name);
	}
	return 0;
}

int far pascal buildModuleWindow(int tile, register sourcePlace *at, place *size)
{
	rectangle frame;
	place *wanted = &usualModuleSize;
	place whole;
	moduleData *d;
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
			if (&whole == wanted) {
				tiledModule = w;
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

int far pascal showSourceAt(register sourcePlace *at, register place *size)
{
	if (!findKind(W_MODULE))
		return buildModuleWindow(1, at, size);
	return findPlaceInModule(at, 1);
}

/* at the program's place, if that is in it, or at its beginning */
static int near pascal viewModule(register int module, register int another)
{
	sourcePlace at;

	if (module > 0) {
		at = currentPlace;
		if (currentPlace.line <= 0 || currentPlace.module != module) {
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

void far pascal leaveModuleWindow(register window *w)
{
	showModulePane(w, PS_LEAVE);
}

void far pascal shownPlace(window *w, modulePlace *to)
{
	register moduleData *d = w->data;

	to->module = d->place.module;
	to->unknown2 = d->place.file;
	to->line = cursorLine(d->view);
}

void far viewPicked(register int n)
{
	sourcePlace at;

	if (n) {
		at.module = sourceModule(n);
		at.file = 0;
		if (checkFileFound(&at, 1))
			viewModuleNumber(at.module);
	}
}

int far chooseFileIn(register int module)
{
	sourcePlace at;
	register int n;

	if ((n = pickFromList(&headings[PICK_FILE], (lineText)fileNameFor, 0, (lineCounter)filesCount, 0,
	    (void far *)(unsigned long)(unsigned)module, 0)) != 0) {
		at.file = n - 1;
		at.module = module;
		if (checkFileFound(&at, 1))
			return at.file;
	}
	return -1;
}

/* ---- what the window shows */
char * far pascal wordAtCursor(window *w, int full)
{
	fileView *v;
	char *text;
	int name;
	register moduleData *d;

	if (w && (w->kind == W_MODULE || w->kind == W_FILE)) {
		d = w->data;
		v = w->kind == W_MODULE ? d->view : viewOfFileWindow(w);
		text = textAtCursor(v);
		if (w->kind == W_MODULE) {
			selectedPlace.module = d->place.module;
			selectedPlace.file = moduleFile(d->place.file + 1, d->place.module);
			selectedPlace.line = cursorLine(d->view);
			namePosition = placeInLine(d->view, selectedPlace.line, columnFound());
			if (full && (name = overloadNameHere(&selectedPlace, namePosition)) != 0) {
				dispose(text);
				nameText(name, scratch);
				text = copyText(scratch);
			}
		}
		return text;
	}
	return 0;
}

char * far pascal symbolNameInModule(register window *w)
{
	if (w && w->kind == W_MODULE)
		return wordAtCursor(w, 1);
	return 0;
}

void far forgetCursorPlace(void)
{
	namePosition = -1;
}

int far pascal sourceLanguage(register window *w)
{
	return languageOf(DATA(w)->place.module);
}

fileView * far viewOfModuleWindow(register window *w)
{
	return DATA(w)->view;
}

void far openItsAgain(window *w)
{
	register moduleData *d = w->data;
	register readFile *f;

	if (d->view->handle == 0)
		if ((f = openBufferedFile(d->name, READ_TEXT)) != 0)
			d->view->handle = f->handle;
}

/* ---- choosing a module or a file, and the tiled windows */
#pragma codeseg MODPICK_TEXT

int far switchSourceInWindow(window *w)
{
	int done = 0;
	sourcePlace at;
	register int file;
	moduleData *d = w->data;

	at = d->place;
	if ((file = chooseFileIn(at.module)) != -1)
		if (file != at.file) {
			at.file = file;
			if (!currentPlace.line)
				at.line = 1;
			if (currentPlace.module != at.module || currentPlace.file != file) {
				d->view->arrowLine = 0;
				at.line = 1;
			}
			done = showLineInModule(w, &at, 1);
		} else
			done = 1;
	return done;
}

/* SHOW: open the window, and give 0; else give the number that was picked */
static int near pickSourceModule(register int show)
{
	register int n;

	if (!hasProgramName() && !hasSymbolTable)
		showMessage(&errors[NO_PROGRAM_YET]);
	else if (!sourceModules())
		showMessage(&errors[NO_MODULES]);
	else {
		n = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber, 0, (lineCounter)sourceModules, 0, 0, 1);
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

void far pascal shrinkModuleLines(int lines)
{
	rectangle frame;
	register moduleData *d;

	if (tiledModule) {
		if (!(tiledModule->flags & WF_ZOOMED)) {
			frame = tiledModule->frame;
			d = tiledModule->data;
			frame.bottom -= lines;
			useRectangle(tiledModule, &frame);
			if (insideHeight(tiledModule) <= d->view->row) {
				d->view->row -= lines;
				d->view->top += lines;
			}
			showModule(tiledModule);
		} else
			tiledModule->restored.bottom -= lines;
	}
}

/* the Watches window keeps its height, and the Module window gets the rest */
void far pascal resizeWatches(register rectangle *screen)
{
	window *old;
	rectangle frame;
	place at;
	register window *w;

	if (tiled) {
		old = currentWindow;
		w = findKind(W_WATCHES);
		frame = *screen;
		at.column = 0;
		restoreWindow(w);
		at.row = heightOf(screen) - insideHeight(w) - 3;
		frame.top = 1;
		frame.bottom = at.row - 1;
		redraw = 1;
		if (tiledModule && changeRectangle(tiledModule, &frame))
			moveRectangle(&w->frame, &at);
		if (old != tiledModule)
			bringToFront(old);
	}
}

/* ---- the pane */
#pragma codeseg MODPANE_TEXT

int far moduleWindowKey(register window *w, register int key)
{
	return viewKey(w, DATA(w)->view, key);
}

void far showModulePane(register window *w, register int what)
{
	w->attribute = C_LINE(w);
	selectPane(w, 1);
	showView(w, DATA(w)->view, what);
}

int far markInModule(register window *w, register int what)
{
	return markView(w, DATA(w)->view, what);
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
	addPane(w, 0, 0, &modulePane);
}

void far freeModule(window *w)
{
	register moduleData *d = w->data;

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
	char modified;
	char *file;
	unsigned long time;
	unsigned long built;
	char title[TITLE_SIZE + 1];

	d = w->data;
	d->place = *place;
	openSource(w, place->line);
	getftime(d->view->handle, (long *)&time);
	built = fileTimeAtLink(place);
	modified = built && time > built;
	sprintf(title, "Module: %s File: ", moduleNameAt(place->module));
	file = title + strlen(title);
	strncat(title, d->name, TITLE_SIZE - strlen(title));
	shortenText(file, widthOf(&w->frame) - (modified ? 33 : 22) - (file - title));
	if (modified)
		strncat(title, " (modified)", TITLE_SIZE - strlen(title));
	setTitle(w, title);
	redraw = 1;
	if (toFront)
		addWindow(w);
	w->pane = 1;
	showWindow(w);
}

/* sets the arrow, too: showView() begins at the line that it is on */
int far chooseLineColour(register window *w, int line)
{
	int number;
	sourcePlace at;
	register moduleData *d = w->data;

	at = d->place;
	at.line = line + 1;
	if (memcmp(&currentPlace, &at, sizeof(sourcePlace)) == 0 && d->view->arrowLine == 0)
		d->view->arrowLine = line + 1;
	return breakpointAtPlace(&at) ? C_BREAKPOINT(w) : C_LINE(w);
}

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
			if (w == currentWindow)
				showModulePane(w, PS_ENTER);
		} else {
			switchToModule(at.module);
			if (goToSourceLine(w, d->view, at.line))
				if (!(w->flags & WF_CHANGED))
					showModulePane(w, PS_DRAW);
				else
					redraw = 1;
			showModulePane(w, PS_ENTER);
			if (w != currentWindow && toFront)
				addWindow(w);
		}
	return 1;
}

void far pascal showModule(register window *w)
{
	showModulePane(w, PS_DRAW);
}

int far pascal codeAtCursor(register window *w, address *to)
{
	register moduleData *d = w->data;

	d->place.line = cursorLine(d->view);
	return codeOfLine(to, &d->place);
}

int far isModule(register window *w, register int module)
{
	return w->kind == W_MODULE && DATA(w)->place.module == module;
}

int far pascal findPlaceInModule(register sourcePlace *place, char toFront)
{
	window *old = currentWindow;
	register window *w;

	if ((w = findWindow((windowTest)isModule, (void *)place->module)) != 0) {
		if (showLineInModule(w, place, toFront)) {
			if (!(w->flags & WF_CHANGED))
				showModulePane(w, PS_DRAW);
			else
				redraw = 1;
			if (!toFront && currentWindow != old)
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

int far redrawArrow(register window *w, register sourcePlace *place)
{
	if (w->kind == W_MODULE && (isModule(w, place->module) || DATA(w)->view->arrowLine))
		changeOfKind(w, W_MODULE);
	return 0;
}

void far pascal updateArrowsIn(register sourcePlace *place)
{
	findWindow((windowTest)redrawArrow, place);
}

#define CPU_CODE	1		/* a pane of the CPU window */
int far pascal showCode(register address *at, char inside)
{
	sourcePlace place;
	address code;
	address data;

	code = *at;
	if (placeOf(&code, &place) < 0 && inside)
		place.line = -place.line;
	if (place.line > 0 && showSourceAt(&place, 0))
		return 1;
	if (adjustSegment(&code.segment)) {
		data.segment = programDs;
		data.offset = 0;
		makeCpuWindow(&code, &data, programSp, CPU_CODE, 0, 1);
		return 1;
	}
	return 0;
}

/* ---- the dialog "Load module source or DLL symbols", for a Windows program */
#pragma codeseg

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

list *dllHistory = 0;
extern dialogItem moduleDialogItems[];
dialog moduleDialog = { { 7, 3 }, { 74, 19 }, 0, 0, 0, "Load module source or DLL symbols", moduleDialogItems };
dialogItem moduleDialogItems[] = {
	{ DI_LIST, { 1, 1 }, { 15, 13 }, DF_STOP | DF_GROUP, "Source modules", 'S', { 0 }, 638, HT_PICK_MODULE },
	{ DI_BUTTON, { 19, 2 }, { 6, 0 }, DF_AT_START | DF_STOP | DF_GROUP | DF_DEFAULT, "Load", 'L', { 0 }, 639, HT_MODULE_LOAD },
	{ DI_BUTTON, { 19, 4 }, { 0, 0 }, DF_STOP | DF_GROUP | DF_CANCEL, cancelText, 0, { 0 }, 34, HT_CANCEL },
	{ DI_BUTTON, { 19, 6 }, { 6, 0 }, DF_STOP | DF_GROUP | DF_HELP, helpTitle, 0, { 0 }, 640, HT_HELP },
	{ DI_LIST, { 31, 1 }, { 15, 10 }, DF_STOP | DF_GROUP, "DLLs & programs", 'p', { 0 }, 630, HT_DLL_PICK },
	{ DI_INPUT, { 31, 13 }, { 15, 1 }, DF_STOP | DF_GROUP, "DLL name", 'a', { &dllHistory }, 635, HT_DLL_NAME },
	{ DI_TEXT, { 49, 5 }, { 15, 2 }, DF_STOP | DF_GROUP | DF_HIDDEN, "Load symbols", 0 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "No", 'N', { 0 }, 637, HT_DLL_SYMBOLS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Yes", 'Y', { 0 }, 637, HT_DLL_SYMBOLS },
	{ DI_TEXT, { 49, 9 }, { 15, 2 }, DF_STOP | DF_GROUP | DF_HIDDEN, "Debug startup", 0 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "No", 'o', { 0 }, 634, HT_DLL_STARTUP },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Yes", 'e', { 0 }, 634, HT_DLL_STARTUP },
	{ DI_BUTTON, { 50, 2 }, { 13, 0 }, DF_STOP | DF_GROUP | DF_DEFAULT, "Symbol load", 'm', { 0 }, 631, HT_DLL_LOAD },
	{ DI_BUTTON, { 50, 14 }, { 13, 0 }, DF_STOP | DF_GROUP, "Add DLL", 'd', { 0 }, 636, HT_DLL_ADD },
	{ DI_END }
};
char symbolsMark[] = "\7", startupMark[] = "\x13";	/* behind the name of a DLL: it has symbols; it stops in the start-up code */

/* the button that Enter presses follows the current item: the modules, the list of DLLs, or the name of a new one.
   bug: the text of the name, a new block, is never given back */
int far moduleDialogHandler(register dialog *d, int item, int event, void *context, int key)
{
	register moduleChoice *c = context;

	switch (event) {
	case DE_PREPARE: {
		dialogItem *i;

		i = &d->items[DLL_LIST];
		i->of.choice.flags = 2;
		i->of.choice.source = &c->dlls;
		i = &d->items[MODULE_LIST];
		i->of.choice.flags = 1;
		i->of.choice.source = &c->modules;
		FLAGS(SYMBOL_BUTTON) &= ~DF_AT_START;
		FLAGS(SYMBOL_BUTTON) |= DF_CHANGED | DF_DEFAULT;
		FLAGS(ADD_BUTTON) &= ~DF_AT_START;
		FLAGS(ADD_BUTTON) |= DF_CHANGED;
		FLAGS(LOAD_BUTTON) |= DF_CHANGED | DF_DEFAULT | DF_AT_START;
		selectRadioButton(d, SYMBOLS_NO, 0);
		selectRadioButton(d, STARTUP_NO, 0);
		setInputString(d, DLL_NAME, noText, 0);
		dialogNew = 1;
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

		if (dialogNew) {
			dialogNew = 0;
			for (n = 1; windowsModules() >= n && moduleHandle(n) != symbolsModuleHandle; n++)
				;
			if (windowsModules() < n)
				n = 1;
			markOneLine(LINES(DLL_LIST), n);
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
						setInputString(d, DLL_NAME, 0, KEEP_TEXT);
						showMessage(&errors[CANNOT_ADD]);
						return DLL_NAME + 1;
					}
					markOneLine(LINES(DLL_LIST), 1);
					setHasSymbols(1, 1);
					setStopsAtStart(1, 1);
					FLAGS(DLL_LIST) |= DF_CHANGED;
					return DLL_LIST + 1;
				}
				showMessage(&messages[FILE_NOT_FOUND]);
				return DLL_NAME + 1;
			}
			return DLL_NAME + 1;
		}
		c->dll = 0;
		c->module = 0;
		if (item == LOAD_BUTTON)
			c->module = chosenNumber(d, MODULE_LIST);
		else if (item == SYMBOL_BUTTON) {
			c->dll = chosenNumber(d, DLL_LIST);
			if (!moduleHandle(c->dll)) {
				showMessage(&errors[NOT_LOADED]);
				return SYMBOL_BUTTON + 1;
			}
		}
		break;
	}
	return 0;
}

/* bug: the name is the format of sprintf(), so a % in it does harm */
char * far dllListLine(register int n)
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
		choice.modules.context = 0;
		choice.modules.key = 0;
		choice.dlls.text = (lineText)dllListLine;
		choice.dlls.count = (lineCounter)windowsModules;
		choice.dlls.context = 0;
		choice.dlls.key = 0;
		if (runDialogBox(&moduleDialog, moduleDialogHandler, &choice)) {
			if (choice.dll)
				loadNewTable(dllName(choice.dll), 1);
			viewPicked(choice.module);
			return 1;
		}
	} else
		return viewModuleNumber(askModule());
	return 0;
}

/* ---- after another symbol table was loaded: one Module window stays, and shows the program's place or the first module
   with source; the others are closed. Without a table all are, for *CLOSE is not 0 from the start */
int far updateModule(register window *w, char *close)
{
	int n;
	int module;
	sourcePlace at;
	moduleData *d;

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
			if (placeOf(&programAt, &at))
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
