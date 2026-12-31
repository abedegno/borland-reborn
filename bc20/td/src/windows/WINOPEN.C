/* target: ovr106 */
/* tprof: ovr136 */
/* opts: -mm -O -d -Y */
/* tprof bc30: ovr143 */
/* td bc30: ovr110 */
/* WINOPEN.C: opens windows with their panes, moves them, changes their size, zooms them (F5), and gives them their numbers.
   match: without -Z, which most other files have. With it moveOrResize() would not load menuWindow again */
/* In the installers and in the two other debuggers, TDW and TD286, this file is not overlaid. WINDOWS.C takes it in there, in parts, at the
   places where its functions stood in the original: FRAME_PART is the number of the part */
#ifndef FRAME_PART
#include "MESSAGES.H"
#include "MENUS.H"
#include "DIALOG.H"
#include "LOGWIN.H"
#if defined(BC30) && !defined(TD286)
extern window *moduleWhenTiled;
#endif
#endif

#if !defined(FRAME_PART) || FRAME_PART == 1
#if defined(BC30) && defined(TDW)
extern window *moduleWhenTiled;		/* WINDOWS.H does not show it from 3.0 on */
#endif

/* ---- the numbers 1 to 9, with which Alt goes to a window */

/* the Nth of the windows that have a number, from 0 on; 0 when there are not so many */
window * far pascal nthNumberSlot(int n)
{
	int k;

	for (k = 0; k < ALT_WINDOWS; k++)
		if (altWindows[k] && n-- == 0)
			return altWindows[k];
	return 0;
}

/* the number of W, which gets the first free one if it has none; 0 when all are taken */
int far pascal takeNumber(window *w)
{
	int k;

	for (k = 0; k < ALT_WINDOWS; k++) {
		if (altWindows[k] == 0) {
			altWindows[k] = w;
			return k + 1;
		}
		if (altWindows[k] == w)
			return k + 1;
	}
	return 0;
}

/* for findWindow: is W the last of so many windows without a number? */
int far lacksNumber(window *w, int *left)
{
	if (windowNumber(w) == 0)
		return --*left == 0;
	return 0;
}

/* the windows without a number, the first of them as number 10 */
window * far pascal nthBeyondNine(int n)
{
	n -= ALT_WINDOWS;
	if (n > 0)
		return findWindow((windowTest)lacksNumber, &n);
	return 0;
}

/* take the number from W, and give it to the first window that has none.
   bug (read, not run): the last of the nine is drawn anew then, and not the window that got the number */
void far pascal yieldNumber(window *w)
{
	int n;

	if ((n = windowNumber(w)) != 0 && (altWindows[n - 1] = nthBeyondNine(ALT_WINDOWS + 1)) != 0)
		changeOfKind(altWindows[ALT_WINDOWS - 1], W_EVERY);
}

#endif

#if !defined(FRAME_PART) || FRAME_PART == 2
/* put the current window behind all others; the next one that is not closed comes to the front */
void far rotateWindows(void)
{
	window *w;

	if (frontWindow) {
		w = frontWindow;
		do {
			removeRange(windows, windows->count, 1, 0);
			pushAndDispose(windows, w, windows->count + 1);
			w = windowAt(windows->count);
		} while (w->flags & WF_CLOSED);
		bringToFront(w);
	}
}

/* draw the frame of W in its image, and make the panes; 0 when there was no memory for all */
int far pascal frameWindow(window *w)
{
	int colour;
	unsigned char *from;

	framesDrawn = 1;
	if (w->border) {
		boxCells cells;
		int *to;

		colour = frameColour(w, w == frontWindow);
		from = borders[w->border - 1];
		for (to = (int *)&cells; (int *)(&cells + 1) > to; to++, from++)
			*to = CELLOF(colour, *from);
		if (w->border)
			drawBox(areaAt(w->image), &w->frame, &cells);
	}
	if (w->arrange && !(w->flags & WF_ICON))
		w->arrange(w);
	return framesDrawn;
}

/* all 0: an empty pane */
static pane * near newPane(void)
{
	return newZeroed(sizeof(pane));
}

#endif

#if !defined(FRAME_PART) || FRAME_PART == 3
/* get memory for the picture of W in its present size, with one empty pane or what "arrange" makes */
static int far pascal makeImage(window *w, int help)
{
	pane *p;
	int cells;

	cells = cellsOf(&w->frame);
	if (!w->image && (w->image = takeArea(cells)) == 0)
		return 0;
	setInside(w);
	if (!findItem(windows, w)) {
		if (w->kind == W_NONE) {
			if ((w->covered = newZeroed(cells * sizeof(int))) == 0)
				return 0;
			cover(w);
		}
#if defined(TDW) && !defined(BC30)
		w->kind = w->kind & ~0x8000;		/* match: written out, this version loads and stores it */
#else
		w->kind &= ~0x8000;
#endif
	}
	disposeListAndItems(w->panes);
	if ((w->panes = newList(0)) != 0 && (p = newPane()) != 0) {
		addItem(w->panes, p);
		subtractPlace(&p->area, &w->inside, (place *)&w->frame);
		emptyPane.help = help;
		addPane(w, 0, 0, &emptyPane);
		clearInside(w);
		return frameWindow(w);
	}
	return 0;
}

/* open a window; it does not show before addWindow() or showNewWindow(). 0, after a message, without memory.
   bug (read, not run): when memory runs out after "covered" is there (for the panes or the data), "shadowed" is disposed of here,
   and then disposeWindow() uses it and disposes of it again */
window * far pascal buildWindow(rectangle *frame, windowType *type)
{
	int flat;
	window *w;

	w = newZeroed(sizeof(window));
	if (w) {
		if (type->border) {
			flat = colourSets[type->colours].flat;
			if (type->kind == W_NONE && !flat) {	/* room for the shadow */
				frame->bottom++;
				frame->right += 2;
			}
			keepInside(frame);
			if (type->kind == W_NONE && flat == 0) {
				frame->bottom--;
				frame->right -= 2;
			}
		}
		w->type = type;
		w->frame = *frame;
		if (type->last.top && !rectanglesGiven)
			w->frame = type->last;
		w->border = type->border;
		w->colours = &colourSets[type->colours];
		w->attribute = w->colours->text | w->colours->background;
		w->kind = type->kind;
		w->pane = 1;
		w->least = *type->least;
		w->arrange = type->arrange;
		w->closed = type->closed;
		if (hasShadow(w))
			w->shadowed = newZeroed(widthOf(frame) + heightOf(frame) * 2 - 2);
		if (enoughMemory(cellsOf(frame)) && makeImage(w, type->help)
		&& (type->dataSize == 0 || (w->data = newZeroed(type->dataSize)) != 0))
			return w;
		if (hasShadow(w))
			dispose(w->shadowed);
		disposeWindow(w);
	}
	outOfMemory();
	return 0;
}

/* let the line at AT also go the way WAY, unless the frame is blank */
static void near pascal joinLine(window *w, place *at, int way, int colour)
{
	int far *cells;

	if (w->border != WB_BLANK) {
		cells = areaAt(w->image);
		putCell(cells, &w->frame, at, CELLOF(colour,
			lineOfWays[lineWays[(unsigned char)getCell(cells, &w->frame, at) - FIRST_LINE] | way]));
	}
}

/* make a pane of TYPE. With SPLIT 0 it is the first, which is there already, and the result means nothing. Else it is
   cut off from pane number SPLIT, which keeps SIZE columns or, when that is 0, rows. The new pane's number, or 0 */
int far pascal addPane(window *w, int split, place *size, paneType *type)
{
	int n;
	pane *p;

	p = listItem(w->panes, 1);
	if (split && (p = newPane()) != 0) {
		int far *cells;
		pane *old;
		int colour;

		cells = areaAt(w->image);
		old = listItem(w->panes, split);
		colour = frameColour(w, w == frontWindow);
		n = addItem(w->panes, p);
		p->area = old->area;
		if (size->column) {
			place at;

			p->area.left += size->column + 2 - old->area.left;
			old->area.right = size->column;
			at = *(place *)&p->area;
			at.column--;
			putColumn(cells, &w->frame, &at, CELLOF(colour, verticalLine), heightOf(&p->area));
			at.row--;
			joinLine(w, &at, GOES_DOWN, colour);
			at.row = p->area.bottom + 1;
			joinLine(w, &at, GOES_UP, colour);
		} else {
			place at;

			p->area.top += size->row + 2 - old->area.top;
			old->area.bottom = size->row;
			at = *(place *)&p->area;
			at.row--;
			putRow(cells, &w->frame, &at, CELLOF(colour, horizontalLine), widthOf(&p->area));
			at.column--;
			joinLine(w, &at, GOES_RIGHT, colour);
			at.column = p->area.right + 1;
			joinLine(w, &at, GOES_LEFT, colour);
		}
	}
	if (p) {
		p->type = *type;
		return n;
	}
	return framesDrawn = 0;
}

#endif

#if !defined(FRAME_PART) || FRAME_PART == 4
/* give W the frame TO. Without memory it keeps the old one, and the result is 0 */
int far pascal useRectangle(window *w, rectangle *to)
{
	int more;
	rectangle old;

	more = cellsOf(to) - cellsOf(&w->frame);
	if (enoughMemory(w->kind != W_MODULE && w->kind != W_FILE || more < 0 ? 0 : more)) {
		old = w->frame;
		redraw = 1;
		freeArea(w->image, cellsOf(&w->frame));
		w->image = 0;
		w->frame = *to;
		w->attribute = w->colours->text | w->colours->background;
#if defined(BC30) && !defined(INSTALLER)
		if (makeImage(w, 0)) {
			if (!(w->flags & WF_ICON)) {	/* their titles are shortened to the new width */
				if (w->kind == W_MODULE)
					showModuleTitle(w);
				else if (w->kind == W_FILE)
					showFileTitle(w);
			}
			return 1;
		}
#else
		if (makeImage(w, 0))
			return 1;
#endif
#ifndef INSTALLER
		if (openingIcon)
			w->flags |= WF_ICON;
#endif
		useRectangle(w, &old);
	}
	outOfMemory();
	return 0;
}

/* the same, but the window also comes to the front with the same pane as before, and is not zoomed */
int far pascal changeRectangle(window *w, rectangle *to)
{
	int n;
	int done;

	n = w->pane;
	done = useRectangle(w, to);
	w->flags &= ~WF_ZOOMED;
	addWindow(w);
	changePane(w, n);
	return done;
}

/* move W without a change of its size */
void far pascal moveTo(window *w, place *to)
{
	place by;

	WHOLE(by) = WHOLE(*to) - FIRST(&w->frame);
	FIRST(&w->inside) += WHOLE(by);
	LAST(&w->inside) += WHOLE(by);
	moveRectangle(&w->frame, to);
	changePane(w, w->pane);
	redraw = 1;
}

#endif

#if !defined(FRAME_PART) || FRAME_PART == 5
/* make W as large again as it was before it was zoomed */
void far pascal restoreWindow(window *w)
{
	if (w->flags & WF_ZOOMED)
		changeRectangle(w, &w->restored);
}

/* the command of F5: make the current window as large as the screen, or as it was before */
void far fullOrNormal(void)
{
	rectangle area;
	window *w;

	if ((w = frontWindow) != 0 && !(w->flags & WF_NOZOOM)) {
#ifndef INSTALLER
		if (w->flags & WF_ICON)
			toggleIcon(w);
#endif
		if (w->flags & WF_ZOOMED)
			restoreWindow(w);
		else {
			w->restored = w->frame;
			windowsArea(&area);
			if (changeRectangle(w, &area))
				w->flags |= WF_ZOOMED;
			w->type->last = w->restored;
		}
	}
}

/* close them all, and the one that is kept for "undo close" */
void far eraseAllWindows(void)
{
	forgetClosed();
	while (frontWindow)
		disposeWindow(frontWindow);
	redraw = 1;
	tiled = 0;
	moduleWhenTiled = 0;
}

/* after a change of the screen's size: bring W into AREA */
static void near pascal fitWindow(window *w, rectangle *area)
{
	rectangle old, new;

	old = w->flags & WF_ZOOMED ? w->restored : w->frame;
	FIRST(&new) = FIRST(&old);
	if (new.top < 1)
		new.top = 1;
	new.bottom = new.top + smaller(heightOf(&old), heightOf(area)) - 1;
	new.right = old.right;
	if (area->bottom < new.bottom) {
		int over;

		new.top -= over = new.bottom - area->bottom;
		new.bottom -= over;
	}
	if (old.top != new.top || old.bottom != new.bottom) {
		if (w->flags & WF_ZOOMED)
			w->restored = new;
		else
			changeRectangle(w, &new);
	}
#ifdef BC30
	if ((w->flags & (WF_ZOOMED | WF_CLOSED)) == WF_ZOOMED)
#else
	if (w->flags & WF_ZOOMED)
#endif
		if (changeRectangle(w, area))
			w->flags |= WF_ZOOMED;
}

void far fitAllWindows(void)
{
#ifdef BC30
	window *front = frontWindow;
	rectangle area;
#else
	rectangle area;
	window *front = frontWindow;
#endif
	int n;

	windowsArea(&area);
	for (n = listCount(windows); n > 0; n--)
		fitWindow(listItem(windows, n), &area);
	bringToFront(front);
}

#ifndef PROFILER
/* write the title and the lines of the current pane into the Log window, but no empty lines */
int far logContents(window *w)
{
	int row, height, width, frameWidth;
	int far *from;
	pane *p;

	if (w) {
		height = insideHeight(w);
		p = currentPane(w);
		frameWidth = widthOf(&w->frame);
		from = (int far *)areaAt(w->image) + frameWidth * p->area.top + p->area.left;
		width = widthOf(&p->area);
		recordLine(w->title);
		for (row = 0; row < height; row++) {
			char far *cell;
			char *to;
			int left;
			int hasText;
			char line[82];

			to = line;
			left = width;
			hasText = 0;
			cell = (char far *)from;
			while (left--) {
				if ((*to++ = *cell) != ' ')
					hasText = 1;
				cell += 2;
			}
			*to = 0;
			from += frameWidth;
			if (hasText)
				recordLine(line);
		}
	}
	return 1;
}
#endif

/* the size of W is changed by hand: the Module window and the Watches window no longer share the screen */
void far pascal leaveTiling(window *w)
{
	if (tiled && (w == moduleWhenTiled || w->kind == W_WATCHES)) {
		tiled = 0;
		moduleWhenTiled = 0;
	}
}

#define HELP_MOVE	23		/* number of a help text */

/* move the active window with the keys or the mouse, and with SIZE let its size be changed too; 0 when there is none.
   bug (read, not run): without a window it still reads the colours of one, at address 0.
   bug (read, not run): when there is one, background2 of the first colour set is not put back; only this file and DRAG.C use it */
int far moveOrResize(int size)
{
	place cursor;
	int result;
	int background;
	window *w;

	w = activeWindow();
	background = colourSets->background2;
	colourSets->background2 = w->colours->background;
	if (w) {
		rectangle old, new;
		place least;
		int help;
		int done;

		old = w->frame;
		help = helpId;
		if (w == frontWindow)
			redrawOrShow();
		if (w->flags & WF_ICON) {
			size = 0;
			least = origin;
		} else
			least = w->least;
		if (w == frontWindow && size)
			dragging = DR_KEYS;
		else
			dragging = DR_MOUSE;
#ifdef BC30
		for (;;) {
#else
		do {
#endif
			done = dragWindow(&new, &w->frame, &least, HELP_MOVE, hasShadow(w));
			if (!done) {
				done = 1;
				new = old;
			}
			getPlace(&cursor);
			if (dragging == DR_KEYS || size == 0) {
				redraw = 1;
				if (done > 0)
					dragging = DR_NONE;
				leaveTiling(w);
				if (size)
					changeRectangle(w, &new);
				else
					moveTo(w, (place *)&new);
				if (done != -1)
					updateHints();
				redrawOrShow();
				if (menusOpen && w == frontWindow)
					placeCursor(&cursor);
			} else {
				rectangle inside;

				if (dialogState)
					subtractPlace(&inside, &w->inside, (place *)&w->frame);
				WHOLE(cursor) -= FIRST(&w->frame);
				uncover(w);
				w->frame = new;
				setInside(w);
				if (dialogState)
					placePane(w, &inside);
				else
					selectPane(w, w->pane);
				cover(w);
				showWindow(w);
				if (menuHasNext) {
					FIRST(&new) += 0x201;		/* within the frame, and one row lower */
					LAST(&new) -= FRAME_EDGE;
					menuWindow->frame = new;
					setInside(menuWindow);
					showWindow(menuWindow);
				}
				if (cursorIsShown() && !boxShows) {
					WHOLE(cursor) += FIRST(&w->frame);
					placeCursor(&cursor);
				}
			}
#ifdef BC30
			if (done > 0)
				break;
		}
#else
		} while (done <= 0);
#endif
		dragging = DR_NONE;
		helpId = help;
		result = 1;
		return 1;
	}
	shortBeep();
	result = 0;
	updateHints();
	colourSets->background2 = background;
	return result;
}
#endif
