/* target: ovr067 */
/* tdw: seg021_0000 */
/* td286: seg067 */
/* td286 bc30: seg071 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr068 */
/* tdw bc30: seg025_-0CD */
/* td bc30: ovr068 ovr069 */
/* WATCHES.C: the Watches window. The functions of the window's pane are in an overlay of their own */
#include "ASK.H"
#include "EXPR.H"
#include "WATCHES.H"
#include "INSPECT.H"
#include "MODWIN.H"
#include "TEXTS.H"
#include "HINTTEXT.H"
#ifdef BC30
#include "CLIPBRD.H"
#endif

#define ASK_WATCH	29		/* headings: "Enter expression to watch" */
#define EDIT_WATCH	30		/* "Edit watch expression" */
#define K_REDRAW	BY_VERSION(K_INS, K_COPY)	/* a key that only draws the selected line anew. It was Ins, which selects lines
							   since 3.0; so Ins no longer asks for a watch (read, not run) */
#define FREE_FOR_WATCH	2048		/* bytes of memory that must be there for another line */

static list *typedWatches;
static window *painted;			/* the window that is being drawn, for buildWatch() */
list *watches;
static char oldLanguage;

int far dropCurrentWatch(window *w);
int far dropAllWatchLines(window *w);
int far inspectWatchedVariable(window *w);
int far changeWatched(window *w);
int far editWatch(window *w);
int far addWatch(void);
#ifdef BC30
void far buildWatch(char *to, char *watch, int width);
#endif
void far showWatchList(window *w, int what);
int far doWatchesKey(window *w, int key);
int far markWatches(window *w, int what);
#ifdef BC30
int far copyWatch(int n);
void far clipWatches(window *w, int what);
#else
int far clickWatches(void);
#endif
void far arrangeWatches(window *w);
void far disposeWatches(window *w);
#ifdef BC30
#define makeWatchText copyWithLanguage
#else
char * far pascal makeWatchText(char *text);
#endif
void far useWatchLanguage(char *watch);
void far resetLanguage(void);
#ifdef BC30
void far watchLine(char *to, char *watch);
#endif
int far mostLinesOfWatches(void);

extern menuItem MENU_FAR watchItems[];
menu MENU_FAR watchMenu = { watchItems, 0, 0, 0, ML_FIRST, 'W' - '@' };
menuItem MENU_FAR watchItems[] = {
	{ watchText, 'W', (menuCommand)addWatch, 0, MF_ASKS, BY_VERSION(245, 247), 0, 0, MI_CLOSES, HT_WATCH_WATCH },
	{ editText, 'E', editWatch, 0, MF_ASKS, BY_VERSION(246, 248), 0, 0, MI_CLOSES, HT_WATCH_EDIT },
	{ removeText, 'R', dropCurrentWatch, 0, 0, BY_VERSION(247, 249), 0, 0, MI_CLOSES, HT_WATCH_REMOVE },
	{ deleteAllText, 'D', dropAllWatchLines, 0, 0, BY_VERSION(248, 250), 0, 1, MI_CLOSES, HT_WATCH_DELETE_ALL },
	{ inspectText, 'I', inspectWatchedVariable, 0, 0, BY_VERSION(249, 251), 0, 0, MI_CLOSES, HT_WATCH_INSPECT },
	{ changeText, 'C', changeWatched, 0, MF_ASKS, BY_VERSION(250, 252), 0, 0, MI_CLOSES, HT_WATCH_CHANGE },
	{ 0 }
};
#define WATCHES_HELP	BY_VERSION(163, 165)
paneType watchesPane = { showWatchList, doWatchesKey, BY_VERSION(clickWatches, clipWatches), markWatches, &watchMenu, CLICK_AND_HELP(1, WATCHES_HELP) };
place leastWatches = { 35, 2 }, watchesSize = { 50, 6 };
windowType watchesWindow = { &leastWatches, SET_DATA, WB_SINGLE, arrangeWatches, disposeWatches, W_WATCHES, sizeof(listPane *) };

/* ---- the window's pane: a list pane (LISTPANE.C) */
#ifndef TDW
#pragma codeseg WATCHPAN_TEXT
#endif
void far showWatchList(window *w, int what)
{
	listPane **l = w->data;

	painted = w;
	if (what == PS_LEAVE)
		(*l)->marked = (*l)->line;
	else if (what == PS_ENTER)
		(*l)->marked = 0;
	selectPane(w, 1);
	showList(w, *l, what);
}

int far doWatchesKey(window *w, int key)
{
	int result = 1;
	listPane **l = w->data;

	if (key == K_REDRAW || key == K_ENTER && getSizeOfList(*l) == (*l)->line) {
		char *text;

		if ((text = askForWatch()) != 0)
			storeWatchLine(text);
	} else if (isDeleteKey(key))
		dropCurrentWatch(w);
	else if (key == K_ENTER)
		editWatch(w);
	else
		result = listKey(w, *l, key);
	listKey(w, *l, K_REDRAW);
	return result;
}

#ifndef BC30
int far clickWatches(void)
{
	return 1;
}
#endif

int far markWatches(window *w, int what)
{
	listPane **l = w->data;

	if (getSizeOfList(*l) == 1)
		return 0;
	return markCurrentItem(w, *(listPane **)w->data, what, 0);
}

#ifdef BC30
/* watch N goes to the clipboard. The empty line at the end does not */
int far copyWatch(int n)
{
	clip *c;
	char *watch;

	if (listCount(watches) > n && (c = newZeroed(sizeof(clip))) != 0) {
		if ((watch = listItem(watches, n)) != 0) {
			c->kind = CK_EXPRESSION;
			c->of.text = cloneBlock(watch, strlen(watch) + 2);	/* with its language */
			addToClipboard(c);
			return 1;
		}
		dispose(c);
	}
	return 0;
}

/* the pane's function for the clipboard: what is pasted becomes a watch */
void far clipWatches(window *w, int what)
{
#ifndef TD286
	listPane **l = w->data;
	char *text;
#else
	char *text;
	listPane **l = w->data;
#endif

	if (what == PC_COPY)
		forSelectedLines(w, *l, (int (far *)(int n, void *context))copyWatch, 0);
	else if (what == PC_PASTE)
		if ((text = anyClipToPaste(0, 0)) != 0)
			storeWatchLine(text);
}

#endif
void far arrangeWatches(window *w)
{
	addPane(w, 0, 0, &watchesPane);
}

void far disposeWatches(window *w)
{
	listPane **l = w->data;

	if (w && l)
		dispose(*l);
}

/* a watch is worked out in the language that was the current one when it was typed */
void far useWatchLanguage(char *watch)
{
	oldLanguage = language;
	language = watch[strlen(watch) + 1];
}

void far resetLanguage(void)
{
	language = oldLanguage;
}

#ifndef BC30
/* bug (read, not run): there is room for 80 characters */
char * far pascal makeWatchText(char *text)
{
	char line[82];
	char *watch;
	int last;

	strcpy(line, text);
	strcat(line, blankText);	/* room for the language */
	watch = copyText(line);
	watch[last = strlen(watch)] = language;
	watch[last - 1] = 0;
	return watch;
}
#endif

/* the expression at the left and its value at the right */
#ifdef BC30
void far buildWatch(char *to, char *watch, int width)
#else
void far buildWatch(char *to, char *watch)
#endif
{
	char value[81];
	char drawn = windowsDrawn;

	windowsDrawn = 1;
	mayShowList = 0;
	useWatchLanguage(watch);
	evaluateAs(watch, value, 0);
	resetLanguage();
	mayShowList = 1;
#ifdef BC30
	strcpy(to, twoColumnsHere(width, watch, value));
#else
	strcpy(to, paneText(painted, watch, value));
#endif
	windowsDrawn = drawn;
}

#ifdef BC30
/* the same for the window */
void far watchLine(char *to, char *watch)
{
	buildWatch(to, watch, insideWidth(painted));
}
#endif

/* a tiled window does not get higher than this */
int far mostLinesOfWatches(void)
{
	return smaller(watchLines, heightOf(&ownScreen) - 7);
}

/* ---- the window */
#ifndef TDW
#pragma codeseg
#endif
/* tiled, it lies below the Module window over the whole width of the screen, which gives up the lines */
int far pascal openWatchesWindow(place *size)
{
	int lines;
	rectangle frame;
	place *wanted;
	place at;
	window *w;

	if (!showKind(W_WATCHES)) {
		lines = listCount(watches) - 1;
		if (size)
			wanted = size;
		else if (!tiled)
			wanted = &watchesSize;
		else {
			char rows;

			rows = larger(1, smaller(lines, mostLinesOfWatches()));
			at.column = 0;
			at.row = heightOf(&ownScreen) - rows - 3;
			placeCursor(&at);
			at.column = 79;
			at.row = rows + 1;
			wanted = &at;
		}
		placeAtCursor(&frame, wanted);
		if ((painted = w = buildWindow(&frame, &watchesWindow)) != 0) {
			listPane **l;

			if (tiled)
				shrinkModuleLines(smaller(mostLinesOfWatches(), lines ? lines : 1) + 2);
			l = w->data;
			if ((*l = buildListPane((lineFormatter)BY_VERSION(buildWatch, watchLine), watches, LP_LIST)) == 0)
				return noRoomForWindow(w);
			redraw = 1;
			setCurrentTitle(w, watchesTitle);
			addWindow(w);
			changePane(w, 1);
		} else
			return 0;
	}
	return 1;
}

/* after a change of the list */
static void near pascal refreshWatches(window *w)
{
	if (!(w->flags & WF_ICON)) {
		listPane *l;

		l = *(listPane **)w->data;
		if (w != frontWindow) {
			l->marked = l->line;
			listKey(w, l, K_REDRAW);
		}
		redraw = 1;
		changeOfKind(w, W_WATCHES);
	}
}

/* a tiled window gets so many lines more, which the Module window loses */
static void near pascal growWatches(window *w, int lines)
{
	rectangle frame;

	if (!(w->flags & WF_ZOOMED)) {
		frame = w->frame;
		frame.top -= lines;
		useRectangle(w, &frame);
		showTitle(w);
	} else
		w->restored.top -= lines;
	shrinkModuleLines(lines);
}

/* a watch that is there already is only selected */
int far storeWatchLine(char *text)
{
	window *w;
	int count;
	listPane **l;
	int n;

	if (text) {
		if (enoughMemory(FREE_FOR_WATCH)) {
			if ((w = findKind(W_WATCHES)) == 0)
				if (openWatchesWindow(0))
					w = frontWindow;
				else
					return 0;
			l = w->data;
			for (n = 1; listCount(watches) > n; n++)
				if ((nameCase ? stricmp : strcmp)(text, listItem(watches, n)) == 0)
					break;
			if (listCount(watches) == n) {
				if (insertItem(watches, makeWatchText(text), (*l)->line - 1)) {
					count = listCount(watches);
					if (tiled && count > 2 && mostLinesOfWatches() + 1 >= count && insideHeight(w) < count - 1)
						growWatches(w, 1);
				} else
					goto failed;
			} else {
				(*l)->line = n;
				if ((*l)->top > n)
					(*l)->top = n;
			}
			refreshWatches(w);
			dispose(text);
			return 1;
		}
failed:		dispose(text);
		outOfMemory();
	}
	return 0;
}

char * far pascal askExpressionAt(window *w, message TEXT_FAR *title, list **history)
{
	char *proposal;
	char *text;

	proposal = wordAtCursor(w, 0);
	text = editWithHistory(title, history, proposal
#ifdef BC30
		, PASTE_ANY
#endif
		);
	dispose(proposal);
	return text;
}

char * far askForWatch(void)
{
	char *text;

	text = askExpressionAt(frontWindow, &headings[ASK_WATCH], &typedWatches);
	if (text) {
		if (evaluateText(text, 0))
			return text;
		dispose(text);
	}
	return 0;
}

/* the selected watch as the user has changed it, or 0 */
static char * far askChangedWatch(window *w)
{
	char *text;
	char *old;

	old = listItem(watches, (*(listPane **)w->data)->line);
	if (old) {
		if ((text = editWithHistory(&headings[EDIT_WATCH], &typedWatches, old
#ifdef BC30
				, PASTE_ANY
#endif
				)) != 0) {
			if (evaluateText(text, 0))
				return text;
			dispose(text);
		}
	} else
		shortBeep();
	return 0;
}

int far addWatch(void)
{
	char *text;

	text = askForWatch();
	if (text)
		storeWatchLine(text);
	return 0;
}

int far dropCurrentWatch(window *w)
{
	listPane **l = w->data;

	if (listCount(watches) > (*l)->line) {
		removeRange(watches, (*l)->line, 1, 1);
		if (tiled && listCount(watches) > 1 && listCount(watches) <= mostLinesOfWatches()) {
			growWatches(w, -1);
			bringToFront(w);
		}
		refreshWatches(w);
	}
	return 1;
}

int far editWatch(window *w)
{
	char *text;

	if ((text = askChangedWatch(w)) != 0) {
		listPane **l;
		char *old;

		l = w->data;
		if ((old = listItem(watches, (*l)->line)) != 0) {
			if (*old) {
				useWatchLanguage(old);
				watches->items[(*l)->line - 1] = makeWatchText(text);
				resetLanguage();
				dispose(old);
				refreshWatches(w);
			} else
				storeWatchLine(copyText(text));
		}
		dispose(text);
	}
	return 0;
}

void far emptyWatchList(void)
{
	disposeItems(watches);
	addItem(watches, newZeroed(1));
}

int far dropAllWatchLines(window *w)
{
	int lines;

	if (listCount(watches)) {
		lines = smaller(listCount(watches), mostLinesOfWatches());
		emptyWatchList();
		if (tiled)
			if (tiled && lines > 2) {
				growWatches(w, 2 - lines);
				bringToFront(w);
			}
		refreshWatches(w);
	}
	return 1;
}

int far pascal valueOfSelectedWatch(window *w, address *at, int *type, char **text, unsigned *mask)
{
	char *watch;

	if (listCount(watches) > 1 && *(watch = listItem(watches, (*(listPane **)w->data)->line))) {
		int where;

		if (text)
			*text = watch;
		useWatchLanguage(watch);
		where = valueAtPlace(watch, &programCounter, at, type, mask, text ? 1 : 0);
		resetLanguage();
		return where;
	}
	return AT_NOWHERE;
}

void far createWatches(void)
{
	addItem(watches = newList(5), newZeroed(1));
}

int far inspectWatchedVariable(window *w)
{
	int where;
	address at;
	int type;
	unsigned mask;
	char *text;

	if ((where = valueOfSelectedWatch(w, &at, &type, &text, &mask)) != AT_NOWHERE)
		return showInspectorWindow(&at, type, text, where, 1, mask);
	return 1;
}

int far changeWatched(window *w)
{
	address at;
	int type;
	unsigned mask;
	char *text;
	int where;

	if ((where = valueOfSelectedWatch(w, &at, &type, &text, &mask)) == AT_MEMORY || where == AT_REGISTER || where == AT_BITS) {
		assignValueAt(&at, type, text, where == AT_REGISTER, mask);
		refreshWatches(w);
	} else if (where == AT_CONSTANT)
		showMessage(&errors[NOT_CHANGED]);
	else
		shortBeep();
	return 1;
}
