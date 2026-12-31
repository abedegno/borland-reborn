/* target: seg020 */
/* tprof: seg042 */
/* tdw: seg003_0000 */
/* tdw bc30: seg004_0000 */
/* tdw bc30 opts: -mm -2 -WS -O -d -v -Fc */
/* opts: -mm -O -d -Y -Z */
/* installer: -mm -O -d */
/* td286: seg016 */
/* td286 bc30: seg017 */
/* td286 opts: -Z- */
/* td bc30: seg020 */
/* td bc30 opts: -mm -O -d -Y */
/* tprof bc30: seg049 */
/* tprof bc30 opts: -mm -O -d -Y */
/* tprofw bc30: seg005_0000 */
/* WINDOWS.C: the list of windows, their panes, frames, titles, shadows and scroll bars. A window is drawn in memory
   first ("image"), and what shows of it is brought to the screen */
#if defined(BC30) && defined(TDW) && !defined(PROFILER)		/* match: behind the other variables of WINDOWS.H and MENUS.H, for the order in memory */
#define DRAGGING_LATER
#include "MENUS.H"
extern char dragging;
extern window *moduleWhenTiled;
extern char staleStack;
#endif
#include "PRIVATE.H"
#include "MENUS.H"
#include "DIALOG.H"
#include "INSPECT.H"
#include "CPUWIN.H"
#if defined(INSTALLER) || defined(TDW) || defined(TD286)
#include "MESSAGES.H"
#include "LOGWIN.H"
#endif

/* variables that the headers declare */
char windowsDrawn, rectanglesGiven;
window *frontWindow;
PRIVATE char framesDrawn;
char redraw;
PRIVATE window *altWindows[ALT_WINDOWS];
list *windows;

#define TITLE_ROOM	80
#define SHADOW_ROOM	80			/* cells for a side of a shadow */

/* characters in the frame */
#define ZOOM_SIGN	0x18			/* arrows up, down and both ways */
#define ICON_SIGN	0x19
#define RESTORE_SIGN	0x12
#define CLOSE_SIGN	0xFE
#define DOUBLE_LINE	0xCD
#define SINGLE_LINE	0xC4
#define LAST_CORNER	0xD9
#define NOTE_MARK	0xFF			/* in a title, before the note; it looks like a blank */

/* the shadow of a button is half as high as a line */
#define LOWER_HALF	0xDC
#define WHOLE_CELL	0xDB
#define UPPER_HALF	0xDF

/* characters of scroll bars */
#define TO_TOP		0x1E
#define TO_BOTTOM	0x1F
#define THUMB		0xFE
#define BAR		0xB1

/* the functions of a paneType */
typedef void (far *paneShow)(window *w, int what);
typedef int (far *paneKeys)(window *w, int key);
typedef int (far *paneClick)(window *w, int row, int line);
typedef int (far *paneMark)(window *w, int what);
#ifdef BC30
typedef void (far *paneClip)(window *w, int what);
#endif

paneType emptyPane = { 0 };

static void near pascal leavePane(window *w);
static void near pascal enterPane(window *w);

pane * far pascal currentPane(window *w)
{
	return listItem(w->panes, w->pane);
}

window * far pascal numberedWindow(int n)
{
	return between(n, 0, ALT_WINDOWS - 1) ? altWindows[n] : 0;
}

int far pascal windowNumber(window *w)
{
	int n;

	for (n = 0; n < ALT_WINDOWS; n++)
		if (altWindows[n] == w)
			return n + 1;
	return 0;
}

/* In the installers, TDW and TD286, which have no overlays, the functions of WINOPEN.C stand between those
   of this file, so its five parts are taken in where they were.
   match: in TDW of 2.0 they have no -Z, unlike the rest; in 3.0 nothing here has it */
#if defined(INSTALLER) || defined(TDW) || defined(TD286)
#if defined(TDW) && !defined(BC30)
#pragma option -Z-
#endif
#define FRAME_PART	1
#include "WINOPEN.C"
#undef FRAME_PART
#if defined(TDW) && !defined(BC30)
#pragma option -Z
#endif
#endif

/* of the frame of W, when it is the current window (CURRENT 1) or not */
int far pascal frameColour(window *w, int current)
{
	return current ? w->colours->frame | w->colours->background : w->colours->text | w->colours->background;
}

/* put the symbol that closes a window, a small square in brackets, into the frame. Its middle has the colour of what the mouse can press */
void far pascal addCloseBox(window *w)
{
	int far *cell;
	int symbol;
	int colour;

	cell = (int far *)areaAt(w->image) + 2;
	colour = frameColour(w, 1);
	symbol = w->colours->symbol | w->colours->background;
	*cell++ = CELL(colour, '[');
	*cell++ = CELL(symbol, CLOSE_SIGN);
	*cell++ = CELL(colour, ']');
	w->flags |= WF_CLOSEBOX;
}

/* the symbols and the number in the frame, and the corner that the mouse can pull */
static void near pascal drawSymbols(window *w)
{
	int n;
	int current;
	unsigned char line;
	int far *cell;
	int symbol;
	int colour;

	current = w == frontWindow;
	line = current ? DOUBLE_LINE : SINGLE_LINE;
	cell = (int far *)areaAt(w->image) + 2;
	colour = frameColour(w, current);
	symbol = w->colours->symbol | w->colours->background;
	if (current) {
		*cell++ = CELL(colour, '[');
		*cell++ = CELL(symbol, CLOSE_SIGN);
		*cell++ = CELL(colour, ']');
		*cell++ = CELL(colour, DOUBLE_LINE);
	} else {
		n = 4;
		while (n--)
			*cell++ = CELL(colour, SINGLE_LINE);
	}
	/* what follows ends at the right corner: one symbol for zooming or two, and the number before them */
	cell += widthOf(&w->frame) - (w->flags & (WF_ICON | WF_NOZOOM) ? 13 : 16);
	if ((n = windowNumber(w)) != 0)
		*cell++ = CELLOF(colour, (unsigned char)(n + '0'));
	else
		*cell++ = CELLOF(colour, line);
	*cell++ = CELLOF(colour, line);
	if (current) {
		if (w->flags & WF_ZOOMED) {
			n = 3;
			while (n--)
				*cell++ = CELL(colour, DOUBLE_LINE);
		}
		*cell++ = CELL(colour, '[');
		*cell++ = CELLOF(symbol, (unsigned char)(w->flags & WF_ZOOMED ? RESTORE_SIGN
			: (w->flags & WF_NOZOOM) && !(w->flags & WF_ICON) ? ICON_SIGN : ZOOM_SIGN));
		if (!(w->flags & (WF_ZOOMED | WF_ICON | WF_NOZOOM))) {
			*cell++ = CELL(colour, ']');
			*cell++ = CELL(colour, '[');
			*cell++ = CELL(symbol, ICON_SIGN);
		}
		*cell++ = CELL(colour, ']');
	} else {
		n = w->flags & (WF_ICON | WF_NOZOOM) ? 3 : 6;
		while (n--)
			*cell++ = CELL(colour, SINGLE_LINE);
	}
	if (!(w->flags & WF_ICON)) {
		cell = (int far *)areaAt(w->image) + cellsOf(&w->frame) - 2;
		*cell++ = CELL(current ? symbol : colour, SINGLE_LINE);
		*cell++ = CELL(current ? symbol : colour, LAST_CORNER);
	}
}

/* "inside" becomes all that is within the frame */
void far pascal setInside(window *w)
{
	w->inside = w->frame;
	if (w->border) {
		FIRST(&w->inside) += FRAME_EDGE;
		LAST(&w->inside) -= FRAME_EDGE;
	}
}

/* make one pane of all */
void far pascal joinPanes(window *w)
{
	if (w->panes && w->panes->count > 1) {
		setInside(w);
		removeRange(w->panes, 2, w->panes->count - 1, 1);
		subtractPlace(listItem(w->panes, 1), &w->inside, (place *)&w->frame);
		frameWindow(w);
	}
}

/* now there is no current window */
static void near leaveCurrent(void)
{
	window *w;

	if ((w = frontWindow) != 0) {
		frontWindow = 0;
		joinPanes(w);
		drawTitle(w, 0);
		leavePane(w);
	}
}

int far pascal isWithin(window *w, place *at)
{
	rectangle r;

	r = w->frame;
	if (w->border) {
		FIRST(&r) += FRAME_EDGE;
		LAST(&r) -= FRAME_EDGE;
	}
	return isInside(&r, at);
}

/* for findWindow */
int far coversPlace(window *w, place *at)
{
	return !(w->flags & WF_CLOSED) && isInside(&w->frame, at);
}

window * far pascal windowAtPlace(place *at)
{
	return findWindow((windowTest)coversPlace, at);
}

/* the first window from the front for which TEST says yes */
window * far pascal findWindow(windowTest test, void *context)
{
	int n;

	for (n = listCount(windows); n > 0; n--) {
		window *w;

		w = listItem(windows, n);
		if (!(w->flags & WF_CLOSED) && test(w, context))
			return w;
	}
	return 0;
}

/* make W the current window */
void far pascal bringToFront(window *w)
{
	redraw = 1;
	if (w) {
		if (frontWindow != w) {
			leaveCurrent();
			removeItem(windows, w);
			addItem(windows, frontWindow = w);
		}
		joinPanes(w);
		drawTitle(w, 1);
		enterPane(w);
	}
}

window * far pascal windowAt(int number)
{
	return listItem(windows, number);
}

int far drawOnePane(pane *p, window *w);	/* TDW needs the declaration: without it the address below is taken with cs */

int far drawOnePane(pane *p, window *w)
{
	drawPane(w, findItem(w->panes, p));
	return 1;
}

static void near pascal drawPanes(window *w)
{
	int n;

	if (!(w->flags & WF_CLOSED)) {
		if (!(w->flags & WF_ICON)) {
			n = w->pane;
			w->flags = (w->flags | WF_CLOSED) & ~WF_CHANGED;
			forEach(w->panes, (visitor)drawOnePane, w);
			w->flags &= ~WF_CLOSED;
			w->pane = n;
			if (w == frontWindow)
				enterPane(w);
		}
		drawSymbols(w);
	} else
		w->flags |= WF_CHANGED;
}

/* put W into the list, if it is not there yet, and in front */
void far pascal addWindow(window *w)
{
	redraw = 1;
	if (!findItem(windows, w)) {
		w->flags |= WF_CLOSEBOX;
		leaveCurrent();
		addItem(windows, w);
		takeNumber(w);
		frontWindow = w;
	}
	w->type->last = w->flags & WF_ZOOMED ? w->restored : w->frame;
	w->flags |= WF_CHANGED;
	bringToFront(w);
}

/* take W out of the list; the next window behind it that is not closed becomes the current one */
static void near pascal forgetWindow(window *w)
{
	int n;

	removeItem(windows, w);
	yieldNumber(w);
	if (windows->count == 0)
		frontWindow = 0;
	else if (w == frontWindow) {
		n = 0;
		frontWindow = 0;
		do
			w = windowAt(windows->count - n);
		while ((w->flags & WF_CLOSED) && n++ < windows->count);
		if (!(w->flags & WF_CLOSED))
			frontWindow = w;
	}
}

/* bring the last window to the front */
void far bringSomeToFront(void)
{
	int n = 1;
	window *w;

	do
		w = windowAt(n);
	while ((w->flags & WF_CLOSED) && n++ < windows->count);
	if (w->flags & WF_CLOSED)
		frontWindow = 0;
	else
		bringToFront(w);
}

#if defined(INSTALLER) || defined(TDW) || defined(TD286)
#if defined(TDW) && !defined(BC30)
#pragma option -Z-
#endif
#define FRAME_PART	2
#include "WINOPEN.C"
#undef FRAME_PART
#if defined(TDW) && !defined(BC30)
#pragma option -Z
#endif
#endif

/* only a window without a kind has one: a dialog, a message, a menu */
int far pascal hasShadow(window *w)
{
	return w->type->kind == W_NONE && w->border && !w->colours->flat;
}

/* the shadow darkens the two columns to the right of W and the line below it: SAVE the colours of those cells,
   or put them back */
static void near pascal swapShadow(window *w, int save)
{
	rectangle r;
	int width, height;
	int i, j;
	int cells[SHADOW_ROOM];
	int *cell;
	char *saved;

	if (hasShadow(w)) {
		width = widthOf(&w->frame);
		height = heightOf(&w->frame);
		saved = w->shadowed;
		cell = cells;
		r.left = w->frame.left + width;
		r.top = w->frame.top + 1;
		LAST(&r) = FIRST(&r);
		r.right += 1;
		r.bottom += height - 1;
		fromScreen(cells, &r);
		for (j = 0; j < height; j++)
			for (i = 0; i < 2; i++)
				if (save) {
					*saved = *cell >> 8;
					cell++;
					saved++;
				} else {
					*cell = *cell & 0xFF | *saved << 8 & 0xFF00;
					saved++;
					cell++;
				}
		if (!save)
			toScreen(cells, &r);
		r.left = w->frame.left + 2;
		r.top = w->frame.top + height;
		LAST(&r) = FIRST(&r);
		r.right += width - 3;
		fromScreen(cells, &r);
		cell = cells;
		for (i = 0; width - 2 > i; i++)
			if (save) {
				*saved = *cell >> 8;
				cell++;
				saved++;
			} else {
				*cell = *cell & 0xFF | *saved << 8 & 0xFF00;
				saved++;
				cell++;
			}
		if (!save)
			toScreen(cells, &r);
	}
}

/* put back what a window without kind covers */
void far pascal uncover(window *w)
{
	toScreen(w->covered, &w->frame);
	swapShadow(w, 0);
}

void far pascal cover(window *w)
{
	fromScreen(w->covered, &w->frame);
	swapShadow(w, 1);
}

#if defined(INSTALLER) || defined(TDW) || defined(TD286)
#if defined(TDW) && !defined(BC30)
#pragma option -Z-
#endif
#define FRAME_PART	3
#include "WINOPEN.C"
#undef FRAME_PART
#if defined(TDW) && !defined(BC30)
#pragma option -Z
#endif
#endif

static void near pascal changeTitle(window *w, char *title)
{
	int old = 0;

	if (w->title) {
		old = strlen(w->title);
		dispose(w->title);
	}
	w->title = copyText(title);
	if (strlen(title) < old) {		/* draw the frame anew */
		setInside(w);
		if (w->panes && w->panes->count > 1)
			removeRange(w->panes, 2, w->panes->count - 1, 1);
		subtractPlace(listItem(w->panes, 1), &w->inside, (place *)&w->frame);
		frameWindow(w);
	}
}

void far pascal setTitle(window *w, char *title)
{
	if (!(w->flags & WF_ICON)) {
		if (w == frontWindow)
			setCurrentTitle(w, title);
		else
			setOtherTitle(w, title);
	}
}

/* keep the title but for its last part, which becomes NOTE; 0 takes that away.
   bug (read, not run): with 0 it measures the string at address 0 */
void far pascal setTitleNote(window *w, char *note)
{
	char text[TITLE_ROOM];
	int n;
	rectangle inside;
	char *end;

	inside = w->inside;
	strncpy(text, w->title, n = TITLE_ROOM - strlen(note) - 5);
	text[n] = 0;
	if ((end = strrchr(text, NOTE_MARK)) == 0)
		end = text + strlen(text);
	*end = 0;
	if (note) {
		*end++ = NOTE_MARK;
		strcpy(end, note);
	}
	setTitle(w, text);
	setInside(w);
	drawSymbols(w);
	showLine(w, -1);			/* the line of the frame */
	w->inside = inside;
}

void far pascal setCurrentTitle(window *w, char *title)
{
	changeTitle(w, title);
	drawTitle(w, 1);
}

void far pascal setOtherTitle(window *w, char *title)
{
	changeTitle(w, title);
	drawTitle(w, 0);
}

/* a line character at AT gets COLOUR, and becomes double if it was single, or the reverse. Other characters stay as they are */
static void near pascal changeLine(int far *cells, window *w, place *at, int colour)
{
	int cell;

	cell = getCell(cells, &w->frame, at);
	if ((cell & 0xFF) - FIRST_LINE >= 0) {
		cell = CELLOF(colour, otherLines[(cell & 0xFF) - FIRST_LINE]);
		putCell(cells, &w->frame, at, cell);
	}
}

/* draw the title, and the frame if CURRENT has changed since the last time */
void far pascal drawTitle(window *w, int current)
{
	int far *cells;
	char *title;
	place at;
	int last;
	int colour;

	title = w->title;
	colour = frameColour(w, current);
#ifndef INSTALLER
	if ((w->flags & WF_ICON) && kindName(w, scratch))
		title = scratch;
#endif
	cells = areaAt(w->image);
	WHOLE(at) = w->flags & (WF_CENTRED | WF_ICON) ? (insideWidth(w) - strlen(title)) / 2 + 1
		: w->kind == W_NONE ? 1 : 6;
	if ((w->flags & (WF_CLOSEBOX | WF_ICON)) == WF_CLOSEBOX && at.column < 6)
		at.column = 6;
	if (current ^ *(unsigned char far *)cells == doubleTopLeft) {	/* the frame of the current window is double */
		int width, height;
		place edge;

		width = widthOf(&w->frame) - 1;
		height = heightOf(&w->frame) - 1;
		for (WHOLE(edge) = 0; edge.column < width; edge.column++)
			changeLine(cells, w, &edge, colour);
		for (; edge.row < height; edge.row++)
			changeLine(cells, w, &edge, colour);
		for (; edge.column > 0; edge.column--)
			changeLine(cells, w, &edge, colour);
		for (; edge.row > 0; edge.row--)
			changeLine(cells, w, &edge, colour);
	}
	last = widthOf(&w->frame);
	if (w->flags & WF_ICON)
		cells += last;			/* the text of an icon is in its only line */
	last -= w->kind == W_NONE || (w->flags & WF_ICON) ? 1 : w->flags & WF_NOZOOM ? 8 : 11;
	for (; at.column < last && *title; at.column++)
		putCell(cells, &w->frame, &at, CELLOF(colour, (unsigned char)*title++));
}

/* close W and give back all that belongs to it. A window that is not in the list is taken off the screen at once; after one that
   is, all has to be drawn */
void far pascal disposeWindow(window *w)
{
	if (w) {
		if (!findItem(windows, w)) {
			if (w->covered) {
				uncover(w);
				dispose(w->covered);
				dispose(w->shadowed);
			} else
				redraw = 1;
		}
		if (w->closed)
			w->closed(w);
		forgetWindow(w);
		freeArea(w->image, cellsOf(&w->frame));
		dispose(w->title);
		disposeListAndItems(w->panes);
		dispose(w->data);
		dispose(w);
	}
}

/* bring all lines of the current pane to the screen */
void far pascal showLines(window *w)
{
	int height;
	int line;

	height = insideHeight(w);
	for (line = 0; line < height; line++)
		showLine(w, line);
}

void far pascal showLine(window *w, int line)
{
	rectangle r;

	r = w->inside;
	r.bottom = r.top += line;
	if (!(w->flags & (WF_CLOSED | WF_ICON)) && (!redraw || w->kind == W_NONE))
		toScreen((int far *)areaAt(w->image) + (r.top - w->frame.top) * widthOf(&w->frame)
			+ (r.left - w->frame.left), &r);
}

#define SHADOW_COLOUR	8			/* dark grey on black */

/* swapShadow() has saved the colours before */
static void near pascal drawShadow(window *w)
{
	if (hasShadow(w)) {
		rectangle r;
		int width, height;
		int i, j;
		int cells[SHADOW_ROOM];
		char *cell;
		width = widthOf(&w->frame);
		height = heightOf(&w->frame);
		cell = (char *)cells;
		r.left = w->frame.left + width;
		r.top = w->frame.top + 1;
		LAST(&r) = FIRST(&r);
		r.right += 1;
		r.bottom += height - 1;
		fromScreen(cells, &r);
		for (j = 0; j < height; j++)
			for (i = 0; i < 2; i++) {
				cell[1] = SHADOW_COLOUR;
				cell += 2;
			}
		toScreen(cells, &r);
		r.left = w->frame.left + 2;
		r.top = w->frame.top + height;
		LAST(&r) = FIRST(&r);
		r.right += width - 3;
		fromScreen(cells, &r);
		cell = (char *)cells;
		for (i = 0; width - 2 > i; i++) {
			cell[1] = SHADOW_COLOUR;
			cell += 2;
		}
		toScreen(cells, &r);
	}
}

/* bring W to the screen; if others may cover it, only note that all has to be drawn */
int far pascal showWindow(window *w)
{
	if (!(w->flags & WF_CLOSED)) {
		if (findItem(windows, w) && (w != frontWindow || redraw))
			redraw = 1;
		else {
			toScreen(areaAt(w->image), &w->frame);
			drawShadow(w);
			markLine(w, PM_SHOW);
		}
	}
	return 1;
}

void far pascal showTitle(window *w)
{
	drawTitle(w, w == frontWindow);
}

#if defined(INSTALLER) || defined(TDW) || defined(TD286)
#if defined(TDW) && !defined(BC30)
#pragma option -Z-
#endif
#define FRAME_PART	4
#include "WINOPEN.C"
#undef FRAME_PART
#if defined(TDW) && !defined(BC30)
#pragma option -Z
#endif
#endif

int far pascal insideWidth(window *w)
{
	return widthOf(&w->inside);
}

int far pascal insideHeight(window *w)
{
#ifdef BC30
	if (w->flags & WF_ICON)
		return 0;
#endif
	return heightOf(&w->inside);
}

/* match: declared in the old style, so callers push ints and the function uses bytes */
void far pascal fillLine(w, line, c)
window *w;
char line;
unsigned char c;
{
	int width;
	rectangle r;

	width = insideWidth(w);
	r.right = (r.left = w->inside.left) + width - 1;
	r.bottom = r.top = line + w->inside.top;
	fillPart(areaAt(w->image), &w->frame, &r, CELLOF(w->attribute, c));
}

/* write TEXT at a place in the current pane, up to the pane's edge */
void far pascal putText(window *w, place *at, char *text)
{
	int far *cell;
	int n;

	n = smaller(insideWidth(w) - at->column, strlen(text));
	cell = (int far *)areaAt(w->image) + widthOf(&w->frame) * (at->row + w->inside.top - w->frame.top)
		+ at->column + w->inside.left - w->frame.left;
	while (n--)
		*cell++ = CELLOF(w->attribute, (unsigned char)*text++);
}

/* do the frames of A and B have a cell in common? */
static int near pascal overlap(window *a, window *b)
{
	return a->frame.left <= b->frame.right && a->frame.top <= b->frame.bottom
		&& a->frame.right >= b->frame.left && a->frame.bottom >= b->frame.top;
}

/* is there a window in front of W? */
int far pascal isCovered(window *w)
{
	int n;
	window *other;

	n = findItem(windows, w) + 1;
	if (menusOpen > 1)
		return 1;
	while ((other = listItem(windows, n++)) != 0)
		if (overlap(other, w))
			return 1;
	return 0;
}

/* for forEach(): draw W anew if it is of KIND. It is done now when W can be seen whole, else with all other windows later */
int far changeOfKind(window *w, int kind)
{
	place cursor;
	int shown;

	if ((w->kind == kind || kind == W_EVERY) && !(w->flags & WF_CHANGED)) {
		w->flags |= WF_CHANGED;
		if (!redraw) {
			if (!isCovered(w) && !programShown) {
				shown = cursorIsShown();
				getPlace(&cursor);
				drawPanes(w);
				showWindow(w);
				placeCursor(&cursor);
				setCursorShown(shown);
			} else
				redraw = 1;
		}
	}
	return 1;
}

void far pascal changedKind(int kind)
{
	forEach(windows, (visitor)changeOfKind, (void *)kind);
}

/* go to the next pane that takes keys, or with STEP -1 the one before */
static void near pascal stepPane(window *w, int step)
{
	int n;

	if (w && !(w->flags & WF_ICON)) {
		n = w->pane;
		do {
			if (step > 0 && listCount(w->panes) == n)
				n = 1;
			else if (step < 0 && n == 1)
				n = listCount(w->panes);
			else
				n += step;
		} while (((pane *)listItem(w->panes, n))->type.key == 0);
		changePane(w, n);
		if (lastMouseEvent()->buttons)
			mouseToCursor();
	}
}

void far nextPane(window *w)
{
	stepPane(w, 1);
}

/* a key that goes to another pane: 0 when it is none */
int far pascal paneKey(window *w, int key)
{
	if (key == K_TAB)
		stepPane(w, 1);
	else if (key == K_SHIFT_TAB)
		stepPane(w, -1);
	else
		return 0;
	return 1;
}

int far pascal keyToPane(window *w, int key)
{
#ifdef BC30
	pane *p;
	paneKeys f;
#else
	paneKeys f;
	pane *p;
#endif

	p = currentPane(w);
	if (p && (f = p->type.key) != 0 && key != K_NONE)
		return f(w, key);
	return 0;
}

/* give KEY to the current window; 0 when it had no use for it */
int far pascal keyToWindow(int key)
{
	if (frontWindow) {
		if (!paneKey(frontWindow, key))
			return keyToPane(frontWindow, key);
		return 1;
	}
	return 0;
}

/* move the lines of the current pane by one, in the image */
void far pascal scrollLines(window *w, int up)
{
	int i;
	int lines, width;
	int far *cell;
	int line;

	lines = insideHeight(w) - 1;
	line = widthOf(&w->frame);
	width = widthOf(&w->inside);
	cell = (int far *)areaAt(w->image) + line * (w->inside.top - w->frame.top)
		+ w->inside.left - w->frame.left;
	if (up < 0) {
		cell += lines * line;
		line = -line;
	}
	for (i = 0; i < lines; i++) {
		farMemmove(cell, cell + line, width * sizeof(int));
		cell += line;
	}
}

/* the local menu of the current pane; an icon has none */
int far runLocalMenu(void)
{
	return !(frontWindow->flags & WF_ICON) ? runMenu(currentPane(frontWindow)->type.localMenu) : 0;
}

int far pascal takesClick(window *w)
{
#ifdef BC30
	return currentPane(w)->type.takesClick;
#else
	return currentPane(w)->type.click != 0;
#endif
}

#ifndef BC30
int far pascal clickPane(window *w, int row, int line)
{
	paneClick f;

	if ((f = currentPane(w)->type.click) == 0)
		return 0;
	return f(w, row, line);
}
#endif

void far pascal clearInside(window *w)
{
	fillPart(areaAt(w->image), &w->frame, &w->inside, CELL(w->attribute, ' '));
}

void far pascal colourLine(window *w, int line, int colour)
{
	rectangle r;

	r = w->inside;
	r.bottom = r.top += line;
	colourPart(areaAt(w->image), &w->frame, &r, colour);
}

/* put the cursor into the current pane: with ACROSS on its first line, DISTANCE columns from the left; otherwise into its
   first column, DISTANCE lines down. Gives the place as one word */
int far pascal putCursor(window *w, int distance, char across)
{
	place at;

	at = *(place *)&w->inside;
	if (across)
		at.column += distance;
	else
		at.row += distance;
	placeCursor(&at);
	return WHOLE(at);
}

/* the place in the pane at a place of the screen: the line, and the column in the high byte. -1 when there is no pane.
   With CHANGE that pane becomes the current one, else it has to be the current one already */
int far pascal paneAt(window *w, place *at, int change)
{
	int n;
	place p;

	WHOLE(p) = WHOLE(*at) - FIRST(&w->frame);
	for (n = 1; listCount(w->panes) >= n; n++) {
		pane *q;

		q = listItem(w->panes, n);
		if (isInside(&q->area, &p) && (change || w->pane == n)) {
			if (change && w->pane != n) {
				if (q->type.key)
					changePane(w, n);
				else
					return -1;
			}
			return p.row - q->area.top + (p.column - q->area.left << 8);
		}
	}
	return -1;
}

void far pascal changePane(window *w, int n)
{
	if (w && n && !(w->flags & WF_ICON)) {
		if (w->pane != n && w != dialogWindow)
			markLine(w, PM_HIDE);
		leavePane(w);
		w->pane = n;
		enterPane(w);
		markLine(w, PM_SHOW);
	}
}

static void near pascal leavePane(window *w)
{
	paneShow f;

	if (w->entered && !(w->flags & WF_ICON)) {
		f = ((pane *)listItem(w->panes, w->entered))->type.show;
		if (f) {
			w->entered = 0;
			f(w, PS_LEAVE);
		}
	}
}

static void near pascal enterPane(window *w)
{
	paneShow f;

	if (w->pane) {
		if (!(w->flags & WF_ICON)) {
			f = currentPane(w)->type.show;
			if (!dialogState)
				selectPane(w, w->pane);
			w->entered = w->pane;
			if (f)
				f(w, PS_ENTER);
			helpId = currentPane(w)->type.help;
		} else
			hideCursor();
	}
}

#ifdef BC30
void far pascal copyFromPane(window *w)
{
	paneClip f;

	if (w && w->entered && !(w->flags & WF_ICON)) {
		f = ((pane *)listItem(w->panes, w->entered))->type.clip;
		if (f)
			f(w, PC_COPY);
	}
}

void far pascal pasteIntoPane(window *w)
{
	paneClip f;

	if (w && w->entered && !(w->flags & WF_ICON)) {
		f = ((pane *)listItem(w->panes, w->entered))->type.clip;
		if (f)
			f(w, PC_PASTE);
	}
}
#endif

/* AREA, which is counted from the window's corner, becomes "inside" */
void far placePane(window *w, rectangle *area)
{
	addPlace(&w->inside, area, (place *)&w->frame);
}

/* "inside" becomes pane N. With -1 the current pane becomes as large as the window, and takes no keys; so a dialog draws between its
   lists and input lines */
void far pascal selectPane(window *w, int n)
{
	pane *p;

	if (n > 0) {
		w->pane = n;
		addPlace(&w->inside, &currentPane(w)->area, (place *)&w->frame);
	} else if (n == -1) {
		p = currentPane(w);
		FIRST(&p->area) = FRAME_EDGE;
		p->area.right = widthOf(&w->frame) - 2;
		p->area.bottom = heightOf(&w->frame) - 2;
		addPlace(&w->inside, &currentPane(w)->area, (place *)&w->frame);
		addPane(w, 0, 0, &emptyPane);
	}
}

int far pascal drawPane(window *w, int n)
{
	paneShow f;

	if (n && !(w->flags & WF_ICON)) {
		f = ((pane *)listItem(w->panes, n))->type.show;
		if (f) {
			f(w, PS_DRAW);
			return 1;
		}
	}
	return 0;
}

/* call "show" of the current pane */
void far pascal tellPane(int what)
{
	paneShow f;

	if (frontWindow) {
		if (frontWindow->flags & WF_ICON)
			hideCursor();
		else if ((f = ((pane *)listItem(frontWindow->panes, frontWindow->pane))->type.show) != 0)
			f(frontWindow, what);
	}
}

int far drawWindow(window *w)
{
	if (!(w->flags & WF_CLOSED)) {
		if ((w->flags & WF_CHANGED) && !dragging)
			drawPanes(w);
		else
			drawSymbols(w);
		drawPart(areaAt(w->image), &w->frame);
	}
	return 1;
}

/* draw all windows if that is wanted; 0 when it was done */
int far redrawAll(void)
{
#ifndef INSTALLER
	place cursor;

#endif
	if (redraw && !windowsDrawn && menusOpen <= 1) {
#ifndef INSTALLER
		windowsDrawn = 1;
		getPlace(&cursor);
		clearDesktop();
		forEach(windows, (visitor)drawWindow, 0);
		placeCursor(&cursor);
		drawHintLine();
		drawState();
		if (frontWindow)
			markLine(frontWindow, PM_SHOW);
		windowsDrawn = 0;
#endif
		return redraw = 0;
	}
	return 1;
}

void far redrawOrShow(void)
{
	if (redrawAll() == 0)
		showScreen();
}

/* CURSOR gets the place of the cursor, and R one cell, the one below it. Nothing calls it */
void far pascal lineBelowCursor(place *cursor, rectangle *r)
{
	getPlace(cursor);
	FIRST(r) = WHOLE(*cursor);
	r->top++;
	LAST(r) = FIRST(r);
}

/* the window that gets the keys */
window * far activeWindow(void)
{
	if (dialogWindow)
		return dialogWindow;
	if (menuWindow && menuWindow->border)
		return menuWindow;
	return frontWindow;
}

#if defined(INSTALLER) || defined(TDW) || defined(TD286)
#if defined(TDW) && !defined(BC30)
#pragma option -Z-
#endif
#define FRAME_PART	5
#include "WINOPEN.C"
#undef FRAME_PART
#if defined(TDW) && !defined(BC30)
#pragma option -Z
#endif
#endif

/* memory or registers of the program have changed: draw all windows that show them */
void far programChanged(void)
{
	redraw = 1;
#if !defined(PROFILER) && !defined(INSTALLER)
	if (!windowsDrawn) {
		redrawCpu();
		redrawDumps();
		forEach(windows, (visitor)refreshInspectorValue, 0);
		changedKind(W_COPROCESSOR);
		changedKind(W_REGISTERS);
		changedKind(W_WATCHES);
		changedKind(W_VARIABLES);
		staleStack++;
		changedKind(W_STACK);
#ifdef BC30
		changedKind(W_CLIPBOARD);
#endif
	}
#endif
}

int far markLine(window *w, int what)
{
	paneMark f;

	if (!(w->flags & WF_ICON) && (f = currentPane(w)->type.mark) != 0)
		return f(w, what);
	return 0;
}

/* where the scroll bars of the current pane are: in the frame, to the right of it and below */
void far barAreas(window *w, rectangle *vertical, rectangle *horizontal)
{
	int height, width;

	height = insideHeight(w);
	width = insideWidth(w);
	FIRST(horizontal) = LAST(horizontal) = FIRST(&w->inside) + (height << 8);
	horizontal->right += width;
	if (width > 1) {
		if (LAST(horizontal) == LAST(&w->frame))
			horizontal->right--;
		horizontal->right--;
	}
	FIRST(vertical) = LAST(vertical) = FIRST(&w->inside) + width;
	vertical->bottom += height;
	if (height > 1)
		vertical->bottom--;
}

static void near pascal showCell(place *at, int far *cell)
{
	rectangle r;

	FIRST(&r) = LAST(&r) = WHOLE(*at);
	if (!redraw && !programShown)
		toScreen(cell, &r);
	else
		drawPart(cell, &r);
}

/* bring a scroll bar from the image to the screen */
static void near pascal showBar(window *w, rectangle *bar, int horizontal)
{
	int width, length, step, i;
	place at;
	char *moving;
	int far *cell;

	WHOLE(at) = FIRST(bar);
	cell = (int far *)areaAt(w->image) + (width = widthOf(&w->frame)) * (bar->top - w->frame.top)
		+ (bar->left - w->frame.left);
	if (horizontal) {
		length = widthOf(bar);
		step = 1;
		moving = &at.column;
	} else {
		length = heightOf(bar);
		step = width;
		moving = &at.row;
	}
	for (i = 0; i < length; i++, (*moving)++) {
		showCell(&at, cell);
		cell += step;
	}
}

/* COLOUR with foreground and background exchanged, but the bits for bright and blinking stay. If both would be the same colour, the
   background becomes black; if nothing has changed then, light grey */
static int near pascal reversed(int colour)
{
	int old = colour;

	colour = colour & 0x88 | colour << 4 & 0x70 | colour >> 4 & 7;
	if ((colour = (colour & 0x70) >> 4 == (colour & 7) ? colour & 0xF : colour) == old)
		colour |= 0x70;
	return colour;
}

static void near pascal putSymbol(place *at, unsigned char c, int colour)
{
	rectangle r;
	int cell;

	cell = CELLOF(colour, c);
	FIRST(&r) = LAST(&r) = WHOLE(*at);
	if (!redraw && !programShown)
		toScreen(&cell, &r);
	else
		drawPart(&cell, &r);
}

static int near pascal barColour(window *w)
{
	return dialogState && w != frontWindow ? w->colours->bar | w->colours->barBackground
		: w->colours->bar | w->colours->background;
}

/* draw a scroll bar on the screen; THUMB is the place of the sliding part from 1 on, and -1 draws nothing */
static void near pascal drawBar(window *w, rectangle *bar, int thumb, int horizontal)
{
	if (thumb != -1 && !(w->flags & WF_CLOSED)) {
		int width;
		int i;
		int far *cell;			/* it is moved along, but nothing is written there */
		place at;
		int length, step;
		int colour;
		char *moving;

		cell = (int far *)areaAt(w->image) + (width = widthOf(&w->frame)) * (bar->top - w->frame.top)
			+ (bar->left - w->frame.left);
		WHOLE(at) = FIRST(bar);
		colour = barColour(w);
		putSymbol((place *)bar, horizontal ? TO_LEFT : TO_TOP, reversed(colour));
		putSymbol((place *)&bar->right, horizontal ? TO_RIGHT : TO_BOTTOM, reversed(colour));
		thumb--;
		if (horizontal) {
			length = widthOf(bar) - 2;
			step = 1;
			moving = &at.column;
		} else {
			length = heightOf(bar) - 2;
			step = width;
			moving = &at.row;
		}
		cell += step;
		(*moving)++;
		for (i = 0; i < length; i++, (*moving)++) {
			if (i == thumb)
				putSymbol(&at, horizontal ? THUMB : THUMB, reversed(colour));
			else
				putSymbol(&at, horizontal ? BAR : BAR, colour);
			cell += step;
		}
	}
}

#define NEAR_ENOUGH	2		/* the mouse may leave the bar by so many cells while it pulls the thumb */

/* the mouse was pressed at AT on a scroll bar: the key that does the same. When it pulls the thumb, the pane goes to
   the new place at the end. AT becomes the place in the bar */
static int near pascal barKey(window *w, rectangle *bar, place *at, int action, int thumb)
{
	if (WHOLE(*at) == FIRST(bar)) {
		switch (action) {
		case BA_PRESSED:
			return K_UP;
		case BA_PRESSED_HORIZONTAL:
			return K_LEFT;
#ifdef BC30
		default:
			break;
#endif
		}
	} else if (WHOLE(*at) == LAST(bar)) {
		switch (action) {
		case BA_PRESSED:
			return K_DOWN;
		case BA_PRESSED_HORIZONTAL:
			return K_RIGHT;
#ifdef BC30
		default:
			break;
#endif
		}
	} else if (thumb > 0) {
		place p;
		int colour;
		int horizontal;

		colour = barColour(w);
		horizontal = action & PM_SIDEWAYS;
		WHOLE(*at) -= FIRST(bar);
		if ((horizontal ? at->column : at->row) == thumb) {
			int length, first;

			length = (horizontal ? widthOf(bar) : heightOf(bar)) - 2;
			first = horizontal ? at->column : at->row;
			for (;;) {
				int position;
				mouseEvent *e;

#ifdef BC30
				do
					;
				while ((e = nextMouseEvent()) == 0);
#else
				while ((e = nextMouseEvent()) == 0)
					;
#endif
				p = *at = e->at;
				p.column -= bar->left;
				p.row -= bar->top;
				position = horizontal ? p.column : p.row;
				if (horizontal && !between(at->row, bar->top - NEAR_ENOUGH, bar->top + NEAR_ENOUGH)
				|| !horizontal && !between(at->column, bar->left - NEAR_ENOUGH, bar->left + NEAR_ENOUGH)
				|| !between(position, 1, length))
					position = first;
				if ((e->changed & ME_MOVED) && position != thumb) {
					if (between(thumb, 1, length)) {
						WHOLE(p) = FIRST(bar) + (horizontal ? thumb : thumb << 8);
						putSymbol(&p, horizontal ? BAR : BAR, colour);
					}
					thumb = position;
					WHOLE(p) = FIRST(bar) + (horizontal ? thumb : thumb << 8);
					putSymbol(&p, horizontal ? THUMB : THUMB, reversed(colour));
				}
#ifdef BC30
				if (!e->buttons) {
#else
				if (!e->buttons)
					break;
			}
#endif
			if (horizontal && between(at->row, bar->top - NEAR_ENOUGH, bar->top + NEAR_ENOUGH)
			|| !horizontal && between(at->column, bar->left - NEAR_ENOUGH, bar->left + NEAR_ENOUGH)) {
				markLine(w, thumb + PM_LINE | action & PM_SIDEWAYS);
				enterPane(w);
				markLine(w, PM_SHOW);
			} else {
				WHOLE(p) = FIRST(bar) + (horizontal ? thumb : thumb << 8);
				putSymbol(&p, horizontal ? BAR : BAR, colour);
				WHOLE(p) = FIRST(bar) + (horizontal ? first : first << 8);
				putSymbol(&p, horizontal ? THUMB : THUMB, reversed(colour));
			}
#ifdef BC30
				break;
				}
			}
#endif
			return K_NONE;
		}
		if (!(action & PM_SIDEWAYS)) {
			if (at->column == 0) {
				WHOLE(p) = FIRST(bar) + (thumb << 8);
				putSymbol(&p, BAR, colour);
				if (at->row < thumb)
					return K_PGUP;
				return K_PGDN;
			}
		} else {
			if (at->row == 0) {
				WHOLE(p) = FIRST(bar) + thumb;
				putSymbol(&p, BAR, colour);
				if (at->column < thumb)
					return K_PAGE_LEFT;
				return K_PAGE_RIGHT;
			}
			return K_NONE;
		}
	}
	return 0;
}

/* ACTION is BA_. AT gets the place of the mouse, for the pane's own use; LINE and COLUMN are the places of the thumbs, or -1 */
int far pascal useBars(window *w, int action, place *at, rectangle *vertical, rectangle *horizontal,
	int line, int column)
{
	int key = 0;

	*at = lastMouseEvent()->at;
	switch (action) {
	case BA_DRAW:
		drawBar(w, horizontal, column, 1);
	case BA_DRAW_VERTICAL:
		drawBar(w, vertical, line, 0);
		break;
	case BA_BRING:
		showBar(w, horizontal, 1);
	case BA_BRING_VERTICAL:
		showBar(w, vertical, 0);
		break;
	case BA_PRESSED:
	case BA_HELD:
		key = barKey(w, vertical, at, action, line);
		break;
	case BA_PRESSED_HORIZONTAL:
	case BA_HELD_HORIZONTAL:
		key = barKey(w, horizontal, at, action, column);
		break;
	}
	return key;
}

/* draw a box of the kind BORDER, a WB_, in the image; R is counted from the window's corner */
void far pascal drawInnerBox(window *w, rectangle *r, int border, int colour)
{
	boxCells box;
	int *to;
	int far *cells;
	unsigned char *from;
	int width, height;
	place at;

	cells = areaAt(w->image);
	at = *(place *)r;
	from = borders[border - 1];
	for (to = (int *)&box; (int *)(&box + 1) > to; to++, from++)
		*to = CELLOF(colour, *from);
	width = widthOf(r);
	height = heightOf(r);
	at = *(place *)r;
	putCell(cells, &w->frame, &at, box.topLeft);
	at.column++;
	putRow(cells, &w->frame, &at, box.top, width - 2);
	at.column = r->left + width - 1;
	putCell(cells, &w->frame, &at, box.topRight);
	at.row++;
	if (height > 2)
		putColumn(cells, &w->frame, &at, box.right, height - 2);
	at.row = r->top + height - 1;
	putCell(cells, &w->frame, &at, box.bottomRight);
	at.column = r->left + 1;
	putRow(cells, &w->frame, &at, box.bottom, width - 2);
	at.column = r->left;
	putCell(cells, &w->frame, &at, box.bottomLeft);
	at.row = r->top + 1;
	if (height > 2)
		putColumn(cells, &w->frame, &at, box.left, height - 2);
}

/* show a window without kind */
void far pascal showNewWindow(window *w)
{
	if (w) {
		cover(w);
		showWindow(w);
	}
}

/* the shadow of a button at R in the current pane, half a line below it and one column to the right */
void far pascal shadowButton(window *w, rectangle *r)
{
	int far *cell;
	int width, frameWidth, height;
	int colour;

	if (!w->colours->flat) {
		width = widthOf(r);
		frameWidth = widthOf(&w->frame);
		height = heightOf(r);
		colour = w->colours->shadow | w->colours->background;
		cell = (int far *)areaAt(w->image) + frameWidth * (r->top + w->inside.top - w->frame.top)
			+ r->left + w->inside.left - w->frame.left + width;
		*cell = CELL(colour, LOWER_HALF);
		cell += frameWidth;
		height--;
		while (height--) {
			*cell = CELL(colour, WHOLE_CELL);
			cell += frameWidth;
		}
		while (width--)
			*cell-- = CELL(colour, UPPER_HALF);
	}
}

void far pascal putCharacter(window *w, place *at, unsigned char c)
{
	int far *cell;

	cell = (int far *)areaAt(w->image) + widthOf(&w->frame) * (at->row + w->inside.top - w->frame.top)
		+ at->column + w->inside.left - w->frame.left;
	*cell++ = CELLOF(w->attribute, c);
}
