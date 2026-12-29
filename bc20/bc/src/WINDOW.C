/* target: ovr186 */
/* opts: -mm -p -Y -O -Z -d -y */
/* WINDOW.C: the windows of the IDE: opening, closing, moving to the front, zooming, tiling and cascading them,
   their frames with the scroll bars, and what a click on a frame means.

   The segment windowSeg has a record for each open window, in the order in which they lie on one another: the last
   one is the active window.  A window is known by the offset of its record there, which changes whenever another
   window comes to the front or is closed. */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "EDITOR.H"
#include "MESSAGE.H"
#include "IDEWIN.H"

extern void listLines(struct window near *w);		/* 117C:0080 */

/* the commands that a click on a frame gives */
#define TILED		0xFFA4
#define ZOOM		0xFF8B
#define CLOSE		0xFF8D
#define DRAG_LEFT_TOP	0xFFB1
#define DRAG_RIGHT_TOP	0xFFB2
#define DRAG_LEFT_BOTTOM 0xFFB3
#define DRAG_CORNER	0xFFB4
#define MOVE		0xFFB5
#define SLIDER_MOVED	0xF100		/* lastKey->at has the new place of the slider */
#define LINE_UP		0x13
#define LINE_DOWN	0x14
#define COLUMN_LEFT	0x15
#define COLUMN_RIGHT	0x16
#define PAGE_UP		0x26
#define PAGE_DOWN	0x28
#define PAGE_LEFT	0x2A
#define PAGE_RIGHT	0x2B
#define DOWN_SLIDER_MOVED	0x49
#define ACROSS_SLIDER_MOVED 0x4A

#define WHOLE		10000		/* the lower or right end of a scroll bar */
#define RECORD_SIZE	27		/* sizeof(struct window) */
#define LAST_COLUMN	79
#define LEAST_WIDTH	26
#define EDITOR_INDENT	16		/* the scroll bar leaves room for line and column */

/* the address of a record or a member of it */
#define AT(p)		((void _seg *)windowSeg + (p))

extern void endIde(int kind);				/* 02EE:04F2 */
extern void keepWindow(struct window near *w);			/* 11C6:02A3 */
extern void takeKept(struct window near *w);			/* 11C6:0BFC */
extern void askToSave(windowHandle window);			/* 1219:0123 */
extern void frameInspector(struct window near *w, int active);	/* 123E:14E3 */
extern void dropInspector(unsigned inspector);			/* 123E:267C */
extern void closeMenus(int item);					/* 124A:1912 */
extern void showFatal(char far *text, long more);		/* 1254:005B */
extern void copyWatch(char far *to, int number);		/* 12BF:012B */
extern void paintWatch(int line, int colour);			/* 12BF:01C0 */

extern char far *listColours;			/* DS:14F6 */
extern unsigned currentInspector;		/* DS:9B64 */
extern unsigned char numberUsed[9];		/* DS:A59E */
extern char screenColours[];			/* DS:131C */
extern int wordFromEditor;			/* DS:95A8 */
extern int currentWatch;			/* DS:A58A */
extern char wordLetters[];			/* DS:0F2D */
extern char arrowUp[], arrowDown[], barSlider[], arrowLeft[], arrowRight[], corner[];	/* DS:1224, 1226, 1228, 122A, 122C, 122E */

extern char editorColours[], outputColours[], messageColours[], watchColours[], helpColours[], clipboardColours[];	/* DS:1407, 1416, 1425, 1434, 1451, 1443 */
extern char inspectorColours[], projectColours[];	/* DS:149D, 148E */
extern char boxColours[], listBoxColours[];		/* DS:1461, 14E3 */
extern char far outputTitle[], far messageTitle[], far watchTitle[], far helpTitle[], far cpuTitle[], far compilingTitle[];	/* 12A6:04C0, 04B6, 04AE, 04C9, 04D0, 04EA */
extern char far blankLine[], far tooManyToTile[];		/* 12A6:0258, 095B */
extern char projectTitle[];				/* DS:9F50 */
extern void drawEditor(struct window near *w);		/* 11F4 */
extern void drawOutput(struct window near *w);		/* 1190 */
extern void drawWatches(struct window near *w);		/* 12BF */
extern void drawHelp(struct window near *w);		/* 12D8 */
extern void drawRegisters(struct window near *w);	/* 129E */
extern void drawInspector(struct window near *w);	/* 123E */
extern void drawProject(struct window near *w);		/* 125F */

struct box boxes[3] = {
	{ boxColours, 0, -1, 0, 24, 79, 24, 0, ' ', 0 },
	{ listBoxColours, 0, -1, 59, 24, 0, 0, 1, ' ', 1 },
	{ listBoxColours, compilingTitle, -1, 19, 7, 59, 19, 5, ' ', 1 }
};
struct windowKind windowKinds[] = {
	{ editorColours, 0, 1, 0, 25, 1, { 0, 1, 79, 20 }, USUAL_FLAGS, 1, 5, ' ', drawEditor },
	{ outputColours, outputTitle, 5, 0, 25, 1, { 0, 1, 79, 15 }, USUAL_FLAGS, 1, 5, ' ', drawOutput },
	{ messageColours, messageTitle, 4, 0, 25, 1, { 0, 17, 79, 23 }, USUAL_FLAGS, 1, 5, ' ', listLines },
	{ watchColours, watchTitle, 6, 0, 25, 1, { 0, 17, 79, 23 }, USUAL_FLAGS, 1, 5, ' ', drawWatches },
	{ helpColours, helpTitle, 8, 0, 25, 1, { 15, 5, 64, 21 }, USUAL_FLAGS, 1, 5, 0, drawHelp },
	{ clipboardColours, 0, -1, 0, 48, 16, { 0, 0, 0, 0 }, 0, 1, 1, 0, 0 },
	{ messageColours, cpuTitle, 16, 0, 11, 9, { 61, 1, 79, 11 }, CAN_MOVE | 0x200 | HAS_CLOSE_BOX, 1, 5, ' ', drawRegisters },
	{ inspectorColours, 0, 17, 0, 32, 2, { 39, 1, 79, 11 }, CAN_MOVE | 0x200 | HAS_ZOOM_BOX | HAS_CORNER | HAS_CLOSE_BOX, 1, 5, ' ', drawInspector },
	{ projectColours, projectTitle, 18, 0, 25, 1, { 0, 17, 79, 23 }, USUAL_FLAGS, 1, 5, ' ', drawProject }
};
int stripOrder[] = { 0, 3, 2, 1 };
char icon[] = { '[', ' ', 0x0F, ' ', ']', ' ' };	/* characters and colours of a box in the frame */
char barShade[] = "\xB1";		/* the scroll bars are filled with it */

/* tells the user when the last work on the screen has failed for want of memory */
void checkDisplay(void)
{
	if (screenShort()) endIde(0);
}

/* opens one of the three small windows of boxes[]; returns its page */
int openSimpleWindow(int number)
{
	char far *colours;
	register struct box near *box;

	box = &boxes[number];
	colours = box->colours;
	checkDisplay();
	box->page = openPage(box->left + 1, box->top + 1, box->right + 1, box->bottom + 1, box->border,
		colours[BORDER_COLOUR], colours[TEXT_COLOUR], 0, 1, 1);
	if (box->shadow) addShadow(8);
	if (box->title) setTitle(box->title, colours[TITLE_COLOUR]);
	fillPage(box->fill);
	showPage(1);
	checkDisplay();
	return box->page;
}

/* The frame of a window is drawn behind four strips, one for each side of WHICH (bit 0 the top, 1 the bottom,
   2 the left, 3 the right side), that show what was there; so the user sees one change and no flicker */
void hideSides(struct window near *w, unsigned which, unsigned near *strips)
{
	unsigned old;
	struct place at;
	int left, top, right, bottom;
	char cells[160];
	register unsigned i;

	old = currentPage();
	RTL_MEMMOVE(&at, AT(&w->place), 4);
	for (i = 0; i <= 3; ++i) {
		switch (i) {
		case 0:
			left = 2;
			right = at.right - at.left;
			top = bottom = 1;
			break;
		case 1:
			top = bottom = at.bottom - at.top + 1;
			break;
		case 2:
			top = left = right = 1;
			break;
		case 3:
			left = right = at.right - at.left + 1;
		}
		if (which & 1) {
			strips[i] = openPage(at.left + left, at.top + top, at.left + right, at.top + bottom, 0, 0, 0, 0, 1, 1);
			if (strips[i]) {
				readCells(at.left + left, at.top + top, at.left + right, at.top + bottom, cells, 0);
				usePage(strips[i]);
				writeCells(1, 1, right - left + 1, bottom - top + 1, cells, 0);
				showPage(1);
			}
		} else strips[i] = 0;
		which >>= 1;
	}
	usePage(old);
}

void uncoverSides(unsigned near *strips)
{
	unsigned old, page;
	register unsigned i;

	old = currentPage();
	for (i = 0; i <= 3; ++i) {
		if ((page = strips[stripOrder[i]]) != 0) {
			usePage(page);
			closePage();
		}
	}
	usePage(old);
}

/* draws the frame of the active window; QUIET leaves the window's border and its place on the screen */
static void near activate(int quiet)
{
	char far *colours;
	unsigned strips[4];
	register struct windowKind near *kind;

	kind = OF(activeWindow, kind);
	checkDisplay();
	if (activeWindow == NO_WINDOW) return;
	colours = kind->colours;
	usePage(OF(activeWindow, page));
	if (kind->flags & HAS_SHADOW) addShadow(8);
	if (!OF(activeWindow, inspector)) {
		hideSides(activeWindow, 15, strips);
		if (!quiet) setBorder(kind->activeBorder, colours[ACTIVE_BORDER]);
		if (OF(activeWindow, editor)) {
			editorTitle(OF(activeWindow, editor), colours[ACTIVE_TITLE]);
			frameEditor(OF(activeWindow, editor), 1);
		} else if (kind->title) setTitle(kind->title, colours[ACTIVE_TITLE]);
		drawFrameIcons();
		uncoverSides(strips);
	}
	if (!quiet) raisePage(1);
	showPage(1);
	checkDisplay();
}

void showLastWindow(void)
{
	activate(0);
}

void showActive(void)
{
	activate(1);
}

/* another window becomes active: draws W's frame in the colours of the others */
void makeInactive(register struct window near *w)
{
	char far *colours;
	register struct windowKind near *kind;

	checkDisplay();
	if (w == NO_WINDOW) return;
	kind = OF(w, kind);
	colours = kind->colours;
	usePage(OF(w, page));
	if (OF(w, inspector)) {
		frameInspector(w, 0);
		return;
	}
	if (OF(w, editor)) {
		selectEditor(OF(w, editor));
		editorTitle(OF(w, editor), colours[TITLE_COLOUR]);
	} else if (kind->title) setTitle(kind->title, colours[TITLE_COLOUR]);
	setBorder(kind->border, colours[BORDER_COLOUR]);
	if (OF(w, editor)) frameEditor(OF(w, editor), 0);
	writeNumber(w);
	checkDisplay();
}

static struct window near *near findActive(void)
{
	return activeWindow = windowCount ? (struct window near *)0 + windowCount - 1 : NO_WINDOW;
}

struct window near *makeWindowRecord(void)
{
	RESIZE_POOL_BLOCK((unsigned far *)&windowSeg, ++windowCount * RECORD_SIZE);
	return findActive();
}

/* W is closed: removes its record, and what the editor or the inspector still has of it */
static void near dropWindow(register struct window near *w, int quiet)
{
	struct window near *last;
	windowHandle editor;
	unsigned inspector;
	register int left;

	if (windowCount) {
		--windowCount;
		last = (struct window near *)0 + windowCount;
	} else last = 0;
	editor = OF(w, editor);
	inspector = OF(w, inspector);
	--OF(w, kind)->count;
	if (OF(w, number)) numberUsed[OF(w, number) - 1] = 0;
	if (w != last) RTL_MEMMOVE(AT(w), AT(w) + 1, (char near *)last - (char near *)w);
	if (w == activeWindow) {
		findActive();
		if (windowCount) activate(quiet);
	} else findActive();
	RESIZE_POOL_BLOCK((unsigned far *)&windowSeg, windowCount * RECORD_SIZE);
	if (editor) {
		if (editor == outputEditor || editor == helpEditor) EDITOR_RECORD(editor)->page = -2;
		else {
			askToSave(editor);
			dropEditor(editor);
		}
		EDITED_WINDOW = 0;
		for (w = 0, left = windowCount; left; ++w, --left) {
			if (OF(w, editor)) EDITED_WINDOW = OF(w, editor) = editorOfPage(OF(w, page));
		}
	}
	if (inspector) {
		dropInspector(inspector);
		currentInspector = 0;
		for (w = 0, left = windowCount; left; ++w, --left) {
			if (OF(w, inspector)) currentInspector = OF(w, inspector);
		}
	}
}

void clearRecord(struct window near *w)
{
	dropWindow(w, 0);
}

void removeRecordQuiet(struct window near *w)
{
	dropWindow(w, 1);
}

/* the lowest number from 1 to 9 that no window has, or 0 */
static int near freeNumber(void)
{
	register unsigned i;

	for (i = 0; i < 9; ++i) if (!numberUsed[i]) break;
	if (i < 9) {
		numberUsed[i] = 1;
		++i;
	} else i = 0;
	return i;
}

/* fills the new record W.  An editor window opens a little to the right of and below the last one */
struct window near *fillNew(register struct window near *w, register struct windowKind near *kind)
{
	int i;
	struct window near *other;

	i = 0;
	other = (struct window near *)0 + windowCount - 1;
	if (kind == &windowKinds[EDITOR_WINDOW]) {
		for (i = windowCount; i; --other, --i) if (w != other && OF(other, editor)) break;
	}
	if (i) {
		RTL_MEMMOVE(AT(&w->place), AT(&other->place), 4);
		if (OF(w, place.right) - OF(w, place.left) - 1 > kind->width) OF(w, place.left)++;
		if (OF(w, place.bottom) - OF(w, place.top) - 1 > kind->height) OF(w, place.top)++;
	} else RTL_MEMMOVE(AT(&w->place), &kind->place, 4);
	RTL_MEMMOVE(AT(w), &kind->place, 4);
	OF(w, zoomed) = 0;
	OF(w, flags) = kind->flags;
	OF(w, kind) = kind;
	OF(w, editor) = 0;
	OF(w, inspector) = 0;
	takeKept(w);
	if (!(OF(w, flags) & NO_NUMBER)) OF(w, number) = freeNumber();
	else OF(w, number) = 0;
	++kind->count;
	return w;
}

struct window near *addWindow(int number)
{
	struct windowKind near *kind;

	kind = &windowKinds[number];
	return fillNew(makeWindowRecord(), kind);
}

unsigned putOnScreen(register struct window near *w)
{
	char far *colours;
	register struct windowKind near *kind;

	kind = OF(w, kind);
	colours = kind->colours;
	checkDisplay();
	OF(w, page) = openPage(OF(w, place.left) + 1, OF(w, place.top) + 1, OF(w, place.right) + 1, OF(w, place.bottom) + 1,
		kind->border, colours[BORDER_COLOUR], colours[TEXT_COLOUR], 0, 1, 1);
	if (kind->flags & HAS_SHADOW) addShadow(8);
	if (kind->title) setTitle(kind->title, colours[TITLE_COLOUR]);
	fillPage(kind->fill);
	if (kind->open) kind->open(w);
	checkDisplay();
	return OF(w, page);
}

/* returns the page of the new window */
unsigned makeNewWindow(int kind)
{
	unsigned page;

	if (windowCount) makeInactive(activeWindow);
	page = putOnScreen(addWindow(kind));
	showLastWindow();
	return page;
}

void dropOpenBox(int number)
{
	register struct box near *box;

	box = &boxes[number];
	checkDisplay();
	if (box->page != -1) {
		usePage(box->page);
		closePage();
		checkDisplay();
		box->page = -1;
	}
}

/* closes a window; QUIET as for activate(), which then draws the one that becomes active */
void closeAndQuiet(register struct window near *w, int quiet)
{
	usePage(OF(w, page));
	closePage();
	checkDisplay();
	dropWindow(w, quiet);
}

/* keeps the window's place for the next time and closes it */
void closeKeeping(register struct window near *w, int quiet)
{
	checkDisplay();
	keepWindow(w);
	closeAndQuiet(w, quiet);
}

void endOneWindow(struct window near *w)
{
	closeKeeping(w, 0);
}

void quietClose(struct window near *w)
{
	closeKeeping(w, 1);
}

void beginScreen(void)
{
	screenState = startPages(screenColours, 8);
}

void endAll(void)
{
	register int i;

	for (i = 0; i < 3; ++i) dropOpenBox(i);
	while (windowCount) endOneWindow(0);
	endPages();
	screenState = 0;
}

static void near bringToFront(register struct window near *w)
{
	struct window copy;

	RTL_MEMMOVE(&copy, AT(w), RECORD_SIZE);
	RTL_MEMMOVE(AT(w), AT(w) + 1, (char near *)activeWindow - (char near *)w);
	RTL_MEMMOVE(AT(activeWindow), &copy, RECORD_SIZE);
}

void raiseNewWindow(register struct window near *w)
{
	if (w != activeWindow) {
		makeInactive(activeWindow);
		bringToFront(w);
		showLastWindow();
	} else {
		usePage(OF(w, page));
		raisePage(1);
	}
}

struct window near *findPage(int kind)
{
	struct window near *w;

	usePage(OF(w = topOfKind(kind), page));
	return w;
}

void closeAndOpen(register struct window near *w)
{
	usePage(OF(w, page));
	closePage();
	putOnScreen(w);
}

/* the window at the bottom comes to the front; returns the number of its help page */
int goToBottomWindow(void)
{
	if (!windowCount) return -1;
	if (windowCount == 1) (void)0;	/* match: nothing to do, but the original has a jump for this case */
	else {
		raiseNewWindow(0);
		if (OF(activeWindow, editor)) EDITED_WINDOW = OF(activeWindow, editor);
		if (OF(activeWindow, inspector)) currentInspector = OF(activeWindow, inspector);
	}
	return OF(activeWindow, kind)->help;
}

/* makes the active window as large as the screen, or as it was before */
void toggleZoom(void)
{
	unsigned char zoomed;

	zoomed = OF(activeWindow, zoomed);
	if (OF(activeWindow, flags) & HAS_CORNER) {
		if (zoomed) RTL_MEMMOVE(AT(&activeWindow->place), AT(activeWindow), 4);
		else {
			RTL_MEMMOVE(AT(activeWindow), AT(&activeWindow->place), 4);
			OF(activeWindow, place.left) = 0;
			OF(activeWindow, place.top) = 1;
			OF(activeWindow, place.right) = screenColumns - 1;
			OF(activeWindow, place.bottom) = screenRows - 2;
		}
		OF(activeWindow, zoomed) = !zoomed;
		closeAndOpen(activeWindow);
		showLastWindow();
	}
}

int drawWindows(void)
{
	register struct window near *w;
	register unsigned i;

	for (w = 0, i = 0; i < windowCount; ++i, ++w) closeAndOpen(w);
	return OF(w, kind)->help;
}

int kindIsOpen(int kind)
{
	return windowKinds[kind].count;
}

/* the rest of the line */
void clearTail(void)
{
	paintMark(0, 0, blankLine, 34);
}

/* the topmost window of a kind */
struct window near *topOfKind(int number)
{
	struct windowKind near *kind;
	register struct window near *w;
	register int left;

	w = activeWindow;
	kind = &windowKinds[number];
	for (left = windowCount; left; --left, --w) if (OF(w, kind) == kind) return w;
	return NO_WINDOW;
}

/* draws the lines of the Message window (MESSAGES is 1) or the Watch window, and scrolls it so that the CURRENT one
   of the COUNT lines is in it */
void redrawLines(int kind, int count, int current, int active, register int *first, register int *height, int *width, int *column, int messages)
{
	struct window near *w;
	int line, i;

	if (!kindIsOpen(kind)) return;
	w = topOfKind(kind);
	usePage(OF(w, page));
	*column = 0;
	*height = windowLines(w);
	*width = windowWidth(w);
	if (count == 0) {
		setColour(windowKinds[kind].colours[TEXT_COLOUR], 0);
		clearPage();
		return;
	}
	if (current > count) current = count;
	else if (current < 1) current = 1;
	if (*first > current) *first = current;
	else if (*first < 1) *first = 1;
	if (*first < (line = current - *height + 1)) *first = line;
	if (*height >= count) *first = 1;
	else if (*first > (line = count - *height + 1)) *first = line;
	line = *first;
	for (i = 1; i <= *height; ++i) {
		if (messages == 1) paintLine(line, line == current ? active ? 2 : 1 : 0);
		else paintWatch(line, line == current ? active ? 2 : 1 : 0);
		++line;
	}
}

void paintEntryLine(register char *text, int row, int colour, int width, register int *column)
{
	/* match: the original has the number of columns left out in CX and then the colour in CL, where the compiler puts no
	   variable of a function that calls others */
	width -= 2;
	_CX = textLength(text);
	_CX = _CX > width ? _CX - width : 0;
	if (*column > _CX) *column = _CX;
	text += *column;
	if (colour == 2) _CL = lineColours[SELECTED_COLOUR];
	else _CL = lineColours[TEXT_COLOUR];
	setColour(_CL, 0);
	writeAt(1, row, colour ? "\x07" : " ");
	typeText(text);
	if ((int)textLength(text) <= width) clearTail();
}

/* the word at the cursor of the active window, for a dialog's first input */
void takeWordAtCursor(register char *to, int size)
{
	*to = 0;
	if (activeWindow != NO_WINDOW) {
		if (OF(activeWindow, kind) == &windowKinds[EDITOR_WINDOW]) {
			wordInEditor(EDITED_WINDOW, to, wordLetters, size);
			wordFromEditor = 1;
		} else if (OF(activeWindow, kind) == &windowKinds[WATCH_WINDOW]) copyWatch(to, currentWatch);
	}
}

/* AT, when it is inside PAGE, or 0 */
unsigned insideOf(unsigned at, unsigned page)
{
	unsigned result, old;
	struct region far *region;
	register unsigned row, column;

	result = 0;
	old = usePage(page);
	region = pageRegion();
	row = (unsigned char)(at >> 8);
	column = (unsigned char)at;
	if (region->left <= --column && region->right >= column && region->top <= --row && region->bottom >= row) result = at;
	usePage(old);
	return result;
}

unsigned isInWindow(unsigned at)
{
	return insideOf(at, currentPage());
}

int windowWidth(register struct window near *w)
{
	return OF(w, place.right) - OF(w, place.left) - 1;
}

int windowLines(register struct window near *w)
{
	return OF(w, place.bottom) - OF(w, place.top) - 1;
}

/* writes TEXT into a part of the frame */
void drawFrameText(int left, int top, int right, int bottom, register char *text, char colour)
{
	char cells[160];
	register char *cell;

	cell = cells;
	while (*text) {
		*cell = *text;
		++text;
		++cell;
		*cell = colour;
		++cell;
	}
	writeCells(left, top, right, bottom, cells, 0);
}

static void near drawIcon(int column, int row, char sign, char colour, char signColour)
{
	icon[1] = icon[5] = colour;
	icon[2] = sign;
	icon[3] = signColour;
	writeCells(column - 1, row, column + 1, row, icon, 0);
}

/* the user drags the slider of the scroll bar in column BARCOLUMN, which goes from TOP to BOTTOM; returns its new place */
static int near dragDown(struct window near *w, unsigned top, unsigned bottom, unsigned barColumn)
{
	unsigned column, row, first;
	int key;
	register unsigned part;

	part = first = partAt(top, bottom, sliderAt(top, bottom, OF(w, down)));
	watchMoves(1);
	for (;;) {
		if ((key = keyOf(nextEvent())) == MOUSE_UP) {
			pushKey(command(DOWN_SLIDER_MOVED));
			break;
		}
		if (key != MOUSE_MOVED) continue;
		if ((column = (unsigned char)lastKey->at - 1) < barColumn - 2 || barColumn + 2 < column) {
			if (part != first) changeSliderDown(w, part = first);
		} else if ((row = (unsigned char)(lastKey->at >> 8) - 1) < top) {
			if (part) changeSliderDown(w, part = 0);
		} else if (bottom < row) {
			if (part != WHOLE) changeSliderDown(w, part = WHOLE);
		} else changeSliderDown(w, part = partAt(top, bottom, row));
	}
	watchMoves(0);
	return part;
}

static int near dragAcross(struct window near *w, unsigned left, unsigned right, unsigned barRow)
{
	unsigned column, row, first;
	int key;
	register unsigned part;

	part = first = partAt(left, right, sliderAt(left, right, OF(w, across)));
	watchMoves(1);
	for (;;) {
		if ((key = keyOf(nextEvent())) == MOUSE_UP) {
			pushKey(command(ACROSS_SLIDER_MOVED));
			break;
		}
		if (key != MOUSE_MOVED) continue;
		if ((row = (unsigned char)(lastKey->at >> 8) - 1) < barRow - 2 || barRow + 2 < row) {
			if (part != first) changeAcrossSlider(w, part = first);
		} else if ((column = (unsigned char)lastKey->at - 1) < left) {
			if (part) changeAcrossSlider(w, part = 0);
		} else if (right < column) {
			if (part != WHOLE) changeAcrossSlider(w, part = WHOLE);
		} else changeAcrossSlider(w, part = partAt(left, right, column));
	}
	watchMoves(0);
	return part;
}

/* the command that a click on the frame of the window under the mouse means, or 0 */
int keyForClick(int key)
{
	struct region far *region;
	unsigned row, hit, page, i, top, bottom, left, right, indent, downSlider, acrossSlider;
	int flags, isInspector;
	register struct window near *w;
	register unsigned column;

	w = 0;
	raisePage(1);
	if ((page = pageAt(lastKey->at, &hit)) != currentPage()) return 0;
	for (w = 0, i = 0; i < windowCount; ++i, ++w) if (OF(w, page) == page) break;
	if (i >= windowCount || !(flags = OF(w, flags)) || isInWindow(lastKey->at)) return 0;
	isInspector = OF(w, inspector) ? 1 : 0;
	if (OF(w, editor)) indent = EDITOR_INDENT;
	else indent = 0;
	top = (region = pageRegion())->frameTop;
	left = region->frameLeft;
	bottom = top + OF(w, place.bottom) - OF(w, place.top);
	right = left + OF(w, place.right) - OF(w, place.left);
	downSlider = sliderAt(top + 2, bottom - 2, OF(w, down));
	acrossSlider = sliderAt(left + indent + 3, right - 2 - 1, OF(w, across));
	row = (unsigned char)(lastKey->at >> 8) - 1;
	column = (unsigned char)lastKey->at - 1;
	if (right == column) {
		if (flags & HAS_CORNER) {
			if (bottom == row) return command(DRAG_CORNER);
			if (top == row && !isInspector) return command(DRAG_RIGHT_TOP);
		}
		if (flags & HAS_DOWN_BAR && bottom > 2) {
			if (top + 1 == row) return mouseKey(LINE_UP);
			if (bottom - 1 == row) return mouseKey(LINE_DOWN);
			if (downSlider == row) {
				if (bottom < 4) return 0;
				lastKey->at = dragDown(w, top + 2, bottom - 2, column);
				return SLIDER_MOVED;
			}
			if (top + 2 <= row && row < downSlider) return mouseKey(PAGE_UP);
			if (downSlider < row && bottom - 2 >= row) return mouseKey(PAGE_DOWN);
		}
	} else if (bottom == row) {
		if (flags & HAS_CORNER) {
			if (right - 1 == column) return command(DRAG_CORNER);
			if (left == column && !isInspector) return command(DRAG_LEFT_BOTTOM);
		}
		if (flags & HAS_ACROSS_BAR) {
			if (left + indent + 2 == column) return mouseKey(COLUMN_LEFT);
			if (right - 2 == column) return mouseKey(COLUMN_RIGHT);
			if (acrossSlider == column) {
				lastKey->at = dragAcross(w, left + indent + 3, right - 2 - 1, row);
				return SLIDER_MOVED;
			}
			if (left + indent + 3 <= column && column < acrossSlider) return mouseKey(PAGE_LEFT);
			if (acrossSlider < column && right - 2 - 1 >= column) return mouseKey(PAGE_RIGHT);
		}
	} else if (row == top) {
		if (flags & HAS_ZOOM_BOX && (key == MOUSE_TWICE || right - 4 <= column && right - 4 + 3 > column)) return command(ZOOM);
		if (left == column && flags & HAS_CORNER && !isInspector) return command(DRAG_LEFT_TOP);
		if (left + 2 <= column && left + 5 > column && flags & HAS_CLOSE_BOX) return command(CLOSE);
		if (flags & CAN_MOVE) return command(MOVE);
	}
	return 0;
}

static int near limitPart(register unsigned part)
{
	return part > WHOLE ? WHOLE : part;
}

static void near moveSlider(struct window near *w, register unsigned oldColumn, register unsigned oldRow, unsigned column, unsigned row)
{
	char far *colours;

	colours = OF(w, kind)->colours;
	drawFrameText(column, row, column, row, barSlider, colours[SLIDER_COLOUR]);
	if (oldColumn != column || oldRow != row) drawFrameText(oldColumn, oldRow, oldColumn, oldRow, barShade, colours[BAR_COLOUR]);
}

/* the size of the window for the scroll bar on its right; 0 when it has none or is too small */
static int near downBar(register struct window near *w, register unsigned *bottom, unsigned *right, unsigned *top)
{
	*top = 0;
	*right = OF(w, place.right) - OF(w, place.left);
	*bottom = OF(w, place.bottom) - OF(w, place.top);
	return OF(w, flags) & HAS_DOWN_BAR && *bottom >= 3;
}

/* moves the slider of the scroll bar on the right to PART ten thousandths */
void changeSliderDown(register struct window near *w, register unsigned part)
{
	unsigned bottom, right, top, old, new, oldAt;

	if (downBar(w, &bottom, &right, &top) && bottom >= 4) {
		old = limitPart(OF(w, down));
		OF(w, down) = part = limitPart(part);
		new = sliderAt(top + 2, bottom - 2, part);
		oldAt = sliderAt(top + 2, bottom - 2, old);
		moveSlider(w, right, oldAt, right, new);
	}
}

void writeDownScrollBar(register struct window near *w)
{
	char far *colours;
	unsigned bottom, right, top;
	char colour;
	char bar[80];
	register int length;

	colours = OF(w, kind)->colours;
	if (!downBar(w, &bottom, &right, &top)) return;
	drawFrameText(right, top + 1, right, top + 1, arrowUp, colour = colours[ARROW_COLOUR]);
	drawFrameText(right, bottom - 1, right, bottom - 1, arrowDown, colour);
	RTL_MEMSET(bar, '\xB1', length = bottom - 2 - (top + 2) + 1);
	if (length) {
		bar[length] = 0;
		drawFrameText(right, top + 2, right, bottom - 2, bar, colours[BAR_COLOUR]);
		changeSliderDown(w, OF(w, down));
	}
}

/* likewise for the scroll bar at the bottom */
static int near acrossBar(register struct window near *w, register unsigned *indent, unsigned *bottom, register unsigned *left, unsigned *right)
{
	*indent = OF(w, editor) ? EDITOR_INDENT : 0;
	*left = 0;
	*right = OF(w, place.right) - OF(w, place.left);
	*bottom = OF(w, place.bottom) - OF(w, place.top);
	return OF(w, flags) & HAS_ACROSS_BAR && *left + *indent + 8 <= *right;
}

void changeAcrossSlider(register struct window near *w, register unsigned part)
{
	unsigned bottom, left, right, indent, old, new, oldAt;

	if (acrossBar(w, &indent, &bottom, &left, &right)) {
		old = limitPart(OF(w, across));
		OF(w, across) = part = limitPart(part);
		new = sliderAt(left + indent + 3, right - 2 - 1, part);
		oldAt = sliderAt(left + indent + 3, right - 2 - 1, old);
		moveSlider(w, oldAt, bottom, new, bottom);
	}
}

void drawLowerScrollBar(register struct window near *w)
{
	char far *colours;
	unsigned bottom, left, right, indent;
	char colour;
	char bar[80];
	register int length;

	colours = OF(w, kind)->colours;
	if (!acrossBar(w, &indent, &bottom, &left, &right)) return;
	drawFrameText(left + indent + 2, bottom, left + indent + 2, bottom, arrowLeft, colour = colours[ARROW_COLOUR]);
	drawFrameText(right - 2, bottom, right - 2, bottom, arrowRight, colour);
	RTL_MEMSET(bar, '\xB1', length = right - 2 - 1 - (left + indent + 3) + 1);
	bar[length] = 0;
	drawFrameText(left + indent + 3, bottom, right - 2 - 1, bottom, bar, colours[BAR_COLOUR]);
	changeAcrossSlider(w, OF(w, across));
}

void drawScrollBars(register struct window near *w)
{
	drawLowerScrollBar(w);
	writeDownScrollBar(w);
}

/* the window's number at the right of its upper edge */
void writeNumber(register struct window near *w)
{
	int digit, row, column;
	register unsigned width;

	if (!OF(w, number)) return;
	row = 0;
	width = OF(w, place.right) - OF(w, place.left);
	column = (OF(w, flags) & HAS_ZOOM_BOX ? width - 4 : width) - 2;
	digit = OF(w, number) + '0';
	writeCells(column, row, column, row, &digit, 1);
}

/* draws what the frame of the active window has besides the lines and the title */
void drawFrameIcons(void)
{
	int top, height, left;
	unsigned flag;
	register struct windowKind near *kind;
	register unsigned width;

	kind = OF(activeWindow, kind);
	if (currentPage() != OF(activeWindow, page)) return;
	writeNumber(activeWindow);
	if (!OF(activeWindow, flags)) return;
	top = left = 0;
	height = OF(activeWindow, place.bottom) - OF(activeWindow, place.top);
	width = OF(activeWindow, place.right) - OF(activeWindow, place.left);
	for (flag = 1; flag; flag <<= 1) {
		switch (flag & OF(activeWindow, flags)) {
		case HAS_CORNER:
			drawFrameText(width - 1, height, width, height, corner, kind->colours[ICON_COLOUR]);
			break;
		case HAS_CLOSE_BOX:
			drawIcon(left + 3, top, 0xFE, kind->colours[ACTIVE_BORDER], kind->colours[ICON_COLOUR]);
			break;
		case HAS_ZOOM_BOX:
			drawIcon(width - 4 + 1, top, OF(activeWindow, zoomed) ? 0x12 : 0x18, kind->colours[ACTIVE_BORDER], kind->colours[ICON_COLOUR]);
			break;
		case HAS_DOWN_BAR:
			writeDownScrollBar(activeWindow);
			break;
		case HAS_ACROSS_BAR:
			drawLowerScrollBar(activeWindow);
		}
	}
}

/* the row or column of the slider, PART ten thousandths of the way from FROM to TO */
unsigned sliderAt(register unsigned from, register unsigned to, unsigned part)
{
	unsigned long size, share;

	size = (unsigned long)to - from;
	share = part;
	if (part >= WHOLE) return to;
	return from + (unsigned)((size * share + WHOLE / 2) / WHOLE);
}

/* the way from FROM to TO that is done at AT, in ten thousandths */
unsigned partAt(register unsigned from, register unsigned to, unsigned at)
{
	unsigned long size, share;

	if (!to || from >= to) return 0;
	if (at >= to) return WHOLE;
	size = (unsigned long)to - from;
	share = (unsigned long)WHOLE * (at - from);
	return share / size;
}

static int near countEditors(void)
{
	register struct window near *w;
	register int count, left;

	count = 0;
	w = 0;
	for (left = windowCount; left; ++w, --left) if (OF(w, editor)) ++count;
	return count;
}

/* windows that have a corner: all but editor windows, inspectors and the Register window */
static int near countOthers(void)
{
	register struct window near *w;
	register int count, left;

	count = 0;
	w = 0;
	for (left = windowCount; left; ++w, --left) if (!OF(w, editor) && OF(w, flags) & HAS_CORNER && !OF(w, inspector)) ++count;
	return count;
}

static void near placeWindow(register struct window near *w, int left, int right, int top, int bottom)
{
	char far *colours;
	register struct windowKind near *kind;

	kind = OF(w, kind);
	colours = kind->colours;
	OF(w, zoomed) = 0;
	OF(w, place.left) = left;
	OF(w, place.top) = top;
	OF(w, place.right) = right;
	OF(w, place.bottom) = bottom;
	usePage(OF(w, page));
	closePage();
	OF(w, page) = openPage(OF(w, place.left) + 1, OF(w, place.top) + 1, OF(w, place.right) + 1, OF(w, place.bottom) + 1,
		kind->border, colours[BORDER_COLOUR], colours[TEXT_COLOUR], 0, 1, 1);
	if (kind->flags & HAS_SHADOW) addShadow(8);
	if (kind->title) setTitle(kind->title, colours[TITLE_COLOUR]);
	else if (OF(w, editor)) EDITOR_RECORD(OF(w, editor))->page = OF(w, page);
	fillPage(kind->fill);
	if (kind->open) kind->open(w);
	usePage(OF(w, page));
	showPage(1);
	if (OF(w, editor)) {
		editorTitle(OF(w, editor), colours[TITLE_COLOUR]);
		usePage(OF(w, page));
		frameEditor(OF(w, editor), 0);
	}
	writeNumber(w);
}

/* the rows for the editor windows; the others get the rest of the screen, 6 rows, or 9 with 43 rows and more */
#define EDITOR_ROWS	(screenRows - 10 - (screenRows >= 43) * 3)

/* the place of window I of the COUNT others, side by side; 0 after the last one */
static int near tileOther(register int count, register int *i, int *left, int *right, int *top, int *bottom)
{
	int width;
	register int step;

	if (*i >= count) return 0;
	if ((step = width = 79 / count) <= LEAST_WIDTH - 1) width = LEAST_WIDTH;
	step -= (count + (width - step) - 1) / count;
	*left = *i * step;
	*right = *left + width;
	*top = EDITOR_ROWS + 2;
	*bottom = *top + (screenRows - 4 - EDITOR_ROWS);
	++*i;
	if (*i == count) *right = LAST_COLUMN;
	return 1;
}

/* likewise for the editor windows, which are laid out in rows and columns */
static int near tileEditor(register int count, register int *i, int *left, int *right, int *top, int *bottom)
{
	int rows;
	register int columns;

	if (*i >= count) return 0;
	rows = (count > 2) + (count >= 5) + (count >= 10 && screenRows != 50) * 2 + (count >= 10 && screenRows == 50)
		+ (count > 12 && screenRows == 50) * 2 + (count >= 18 && screenRows == 50) * 3 + (count >= 27 && screenRows == 50) * 3
		+ (screenRows == 43) * (count >= 15) * 5 + (screenRows == 43) * (count >= 30) * 5
		+ (screenRows == 25) * (count > 15) * 3 + (screenRows == 25) * (count > 24) * 6 + 1;
	columns = (count + rows - 1) / rows;
	*left = ((columns == 2) + (columns == 4) + 79 / columns) * (*i % columns);
	*right = *left + ((columns - 1) * (columns == 3) + 79) / columns;
	*top = ((screenRows != 43 && rows == 2 || rows == 8) + EDITOR_ROWS / rows) * (*i / columns) + 1;
	*bottom = *top + (EDITOR_ROWS + (rows - 1) * (rows > 2)) / rows;
	if (count - count / columns * columns) {
		if (count / columns * columns <= *i) {
			if (EDITOR_ROWS + 1 > *bottom) *bottom = EDITOR_ROWS + 1;
		}
	} else if (*i >= count - columns) {
		if (EDITOR_ROWS + 1 > *bottom) *bottom = EDITOR_ROWS + 1;
	}
	++*i;
	if (*i == count) *right = LAST_COLUMN;
	return 1;
}

int shareOut(void)
{
	int i, left, x1, x2, y1, y2;
	unsigned old;
	register struct window near *w;
	register int count;

	w = 0;
	i = 0;
	count = countEditors();
	closeMenus(-1);
	if (count > 36) showFatal(tooManyToTile, 0);
	else {
		while (tileEditor(count, &i, &x1, &x2, &y1, &y2)) {
			while (!OF(w, editor)) ++w;
			placeWindow(w++, x1, x2, y1, y2);
		}
		w = 0;
		count = countOthers();
		i = 0;
		while (tileOther(count, &i, &x1, &x2, &y1, &y2)) {
			while (OF(w, editor) || !(OF(w, flags) & HAS_CORNER) || OF(w, inspector)) ++w;
			placeWindow(w++, x1, x2, y1, y2);
		}
		for (w = 0, left = windowCount; left; ++w, --left) {
			if (!(OF(w, flags) & HAS_CORNER) || OF(w, inspector)) {
				old = usePage(OF(w, page));
				raisePage(1);
				usePage(old);
			}
		}
		showLastWindow();
	}
	return TILED;
}

int staggerAll(void)
{
	int left, right, top, bottom;
	unsigned old;
	register struct window near *w;
	register int i;

	w = 0;
	closeMenus(-1);
	left = 0;
	top = 1;
	right = LAST_COLUMN;
	bottom = EDITOR_ROWS + 1;
	for (w = 0, i = windowCount; i; ++w, --i) {
		if (OF(w, editor)) {
			placeWindow(w, left, right, top, bottom);
			if (right - left > LEAST_WIDTH) ++left;
			if (bottom - top > 2) ++top;
		}
	}
	left = 0;
	top = EDITOR_ROWS + 2;
	right = LAST_COLUMN;
	bottom = top + (screenRows - 4 - EDITOR_ROWS);
	for (w = 0, i = windowCount; i; ++w, --i) {
		if (!OF(w, editor) && !OF(w, inspector) && OF(w, flags) & HAS_CORNER) {
			placeWindow(w, left, right, top, bottom);
			if (right - left > LEAST_WIDTH) ++left;
			if (bottom - top > 2) ++top;
		}
	}
	for (w = 0, i = windowCount; i; ++w, --i) {
		if (!(OF(w, flags) & HAS_CORNER) || OF(w, inspector)) {
			old = usePage(OF(w, page));
			raisePage(1);
			usePage(old);
		}
	}
	showLastWindow();
	return TILED;
}

/* shows the current page, or with MOVE window W, behind the window OTHER */
void sendWindowBehind(register struct window near *w, register struct window near *other, int move)
{
	unsigned page, old;
	struct window copy;

	page = other != NO_WINDOW ? OF(other, page) : 0;
	if (move) {
		old = usePage(OF(w, page));
		hidePage(1);
		putBehind(page);
		if (page) {
			RTL_MEMMOVE(&copy, AT(w), RECORD_SIZE);
			RTL_MEMMOVE(AT(w), AT(w + 1), (char near *)(other + 1) - (char near *)w);
			RTL_MEMMOVE(AT(other), &copy, RECORD_SIZE);
		}
		showPage(1);
		usePage(old);
	} else {
		putBehind(page);
		showPage(1);
	}
}

/* opens a box for a list of HEIGHT lines at LEFT and TOP, or where it fits; returns the page that was current */
unsigned fitListWindow(int number, int left, int top, int *width, int height, char far *title)
{
	int right, bottom;
	unsigned old;
	register struct box near *box;
	register int n;

	box = &boxes[number];
	if (title) box->title = title;
	if ((n = STRING_LENGTH(farAddress(box->title))) > *width) *width = n;
	bottom = top + height + 1;
	right = left + *width + 3;
	if (right >= 80) {
		n = right - 79;
		right -= n;
		if ((left -= n) < 0) {
			left = 0;
			++bottom;
		}
	}
	if (screenRows - 1 <= bottom) {
		n = bottom - (screenRows - 2);
		top -= n;
		bottom -= n;
	}
	box->left = left;
	box->top = top;
	box->right = right;
	box->bottom = bottom;
	old = currentPage();
	openSimpleWindow(number);
	hideCursor(2, 1);
	listColours = box->colours;
	return old;
}
