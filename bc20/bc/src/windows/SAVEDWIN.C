/* target: ovr146 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 22 at 05BE */
/* SAVEDWIN.C: the saved windows: for each of the lists one block, in which the records of the windows stand one after
   another.  List 0 has the windows that were closed one by one, so that each opens again at its place; list 1 has all
   windows, while another project or program needs the screen.  A block can move: a pointer to a record has the handle for
   its segment, and farAddress() gives the address */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "SCREEN.H"
#include "EDITOR.H"
#include "IDEWIN.H"
#include "IDEMAIN.H"
#include "MENUCMDS.H"
#include "PROJECT.H"
#include "INSPECT.H"
#include "SAVEDWIN.H"
#include "EDBUFFER.H"
#include "FILENAME.H"
#include "VERSION.H"

#define EDITORS_KEPT	15		/* so many records of closed files, at most */
/* what stands behind the record at P */
#ifdef BC30
#define BEHIND(p)	((char far *)((p) + 1))
#else
#define BEHIND(p)	ADDRESS(FP_SEG(p), (unsigned)((p) + 1))
#endif
#define LINES_AROUND	3		/* rows of the screen that are not for windows: the menus, the last line and one more */

extern int helpPlace(char far **at, int *size);		/* HELPCMD.C: what the help window needs to show the same again; 0 is nothing */
extern void reopenHelp(char far *at, int size);

char restoring = 0;
int savedList = 0;

int sizeOfLists[2];			/* bytes of the two blocks */
char forgetClosed;
char openingAgain;
char far *editorState;
struct savedView savedView;
char specialText;
unsigned savedHandle[2];		/* the two blocks; 0: the list is empty */

/* room for one more record at the end of the list */
static struct saved far *newRecord(int size)
{
	int at = 0;

	if (!savedHandle[savedList]) {
		unlockHandle(savedHandle[savedList] = allocHandle(size));
		sizeOfLists[savedList] = size;
	} else {
		at = sizeOfLists[savedList];
		sizeOfLists[savedList] += size;
		resizeHandle(savedHandle[savedList], sizeOfLists[savedList]);
	}
	return (struct saved far *)(handleAddress(savedHandle[savedList]) + at);
}

/* takes the record P out of the list in use; 0: nothing to do */
void forgetRecord(struct saved far *p)
{
	int size;

	if (!p) return;
	p = (struct saved far *)farAddress(p);
	size = p->size;
	RTL_MEMMOVE(p, (char far *)p + size, sizeOfLists[savedList] - ((unsigned)p + size));
	sizeOfLists[savedList] -= size;
	resizeHandle(savedHandle[savedList], sizeOfLists[savedList]);
}

/* record N of this kind and state, from 1 on, or 0. The segment of the pointer is the handle of the block */
struct saved far *getRecord(int n, int kind, int state)
{
	int at = 0;
	struct saved far *p;

	for (;;) {
		if (sizeOfLists[savedList] <= at) return 0;
		p = (struct saved far *)(handleAddress(savedHandle[savedList]) + at);
		if (p->kind == kind && p->state == state) n--;
		if (n == 0) return MK_FP(savedHandle[savedList], at);
		at += p->size;
	}
}

/* the same, of the state SAVED_FILE */
struct saved far *usualRecord(int n, int kind)
{
	return getRecord(n, kind, 0);
}

/* how many records of this kind and of the state SAVED_FILE the list in use has */
int recordCount(int kind)
{
	int at, n;
	struct saved far *p;

	if (!savedHandle[savedList]) return 0;
	n = at = 0;
	while (sizeOfLists[savedList] > at) {
#ifdef BC30
		p = MK_FP(FP_SEG(handleAddress(savedHandle[savedList])), at);
#else
		/* match: MK_FP(FP_SEG(handleAddress(...)), at) puts at into the pointer without AX */
		handleAddress(savedHandle[savedList]);
		_AX = at;
		p = MK_FP(_DX, _AX);
#endif
		if (p->kind == kind && p->state == 0) n++;
		at += p->size;
	}
	return n;
}

/* Writes the place of a window into a record of its kind: a new one with ANOTHER, else the one that is there. Returns its address, for
   the rest */
static struct saved far *addRecord(struct window near *w, int kind, int size, int another)
{
	struct saved far *p;
	char state = 0;

	if (another || (p = usualRecord(1, kind)) == 0) p = newRecord(size);
	else p = (struct saved far *)farAddress(p);
	p->view.lines = screenSize;
	p->view.zoomed = OF(w, zoomed);
	RTL_MEMMOVE(&p->view.place, (void _seg *)windowSegment + &w->place, sizeof(struct place));
	RTL_MEMMOVE(&p->view.unzoomed, (void _seg *)windowSegment + &w->unzoomed, sizeof(struct place));
	p->size = size;
	p->kind = kind;
	p->state = state;
	return p;
}

/* for a kind that has one window: its record gets the new place */
static struct saved far *saveRecord(struct window near *w, int kind, int size)
{
	return addRecord(w, kind, size, 0);
}

/* a window goes away: keeps its place, and what it shows */
void keepWindow(register struct window near *w)
{
	struct saved far *p;
	int kind, nameSize;
	char *name;
	unsigned char state;
	char far *helpAt;
	unsigned helpSize;
	register int size;

	if (forgetClosed) return;
	if ((kind = ((unsigned)OF(w, kind) - (unsigned)windowKinds) / sizeof(struct windowKind)) < 0 || kind > WINDOW_KINDS) return;
	state = SAVED_FILE;
	name = whichFile(OF(w, editor));
	nameSize = STRING_LENGTH(name) + 1;
	if (OF(w, editor)) {
		size = sizeof(struct saved) + sizeof(struct windowState);
		/* the segment is the same in all of them, editRecords */
		if (programOutputWindow && (unsigned)OF(w, editor) == (unsigned)programOutputWindow || (unsigned)OF(w, editor) == (unsigned)clipboardEditor || (unsigned)OF(w, editor) == (unsigned)projectNotes) {
			if (OF(w, editor) == programOutputWindow) state = SAVED_OUTPUT;
			else if (OF(w, editor) == clipboardEditor) state = SAVED_CLIPBOARD;
			else if (OF(w, editor) == projectNotes) state = SAVED_NOTES;
			forgetRecord(getRecord(1, EDITOR_WINDOW, state));
		} else {
			size += nameSize;
			if (!closingAll && recordCount(EDITOR_WINDOW) >= EDITORS_KEPT) forgetRecord(usualRecord(1, EDITOR_WINDOW));
		}
		p = newRecord(size);
		p->view.lines = screenSize;
		p->view.zoomed = OF(w, zoomed);
		RTL_MEMMOVE(&p->view.place, (void _seg *)windowSegment + &w->place, sizeof(struct place));
		RTL_MEMMOVE(&p->view.unzoomed, (void _seg *)windowSegment + &w->unzoomed, sizeof(struct place));
		p->size = size;
		p->kind = kind;
		p->state = state;
		p->flags = EDITOR_RECORD(OF(w, editor))->flags & BLOCK_HIDDEN;
		if (!(unsigned)state) {		/* match: SAVED_FILE; the cast makes the test a word */
			++p;
			RTL_MEMMOVE(p, name, nameSize);
			copyStateOfWindow(OF(w, editor), ADDRESS(savedHandle[savedList], (unsigned)p + nameSize));
		} else copyStateOfWindow(OF(w, editor), ADDRESS(savedHandle[savedList], (unsigned)(p + 1)));
	} else {
		size = sizeof(struct saved);
		if (kind == HELP_WINDOW) {
			if (!helpPlace(&helpAt, &helpSize)) helpSize = 0;
			size += helpSize;
			p = saveRecord(w, kind, size);
			++p;
			RTL_MEMMOVE(p, helpAt, helpSize);
		} else if (OF(w, inspector)) {
			if (savedList > 0) {
				unsigned inspector, value, valueSize;
				char far *from;
				char far *to;

				inspector = OF(w, inspector);
				valueSize = 0;
				size += sizeof(struct inspector);
				if ((value = ((struct inspector far *)handleAddress(inspector))->value) != 0) {
					size += valueSize = blockSize(value);
				}
				p = addRecord(w, kind, size, 1);
				to = ADDRESS(savedHandle[savedList], sizeOfLists[savedList] - valueSize - sizeof(struct inspector));
				forbidSwap(FP_SEG(to));
				from = handleAddress(inspector);
				RTL_MEMMOVE(farAddress(to), from, sizeof(struct inspector));
				from = handleAddress(value);
				RTL_MEMMOVE(farAddress(to + sizeof(struct inspector)), from, valueSize);
				unlockHandle(FP_SEG(to));
			}
		} else p = saveRecord(w, kind, size);
	}
}

/* from here on keepWindow() fills list 1 */
void beginSavedList(void)
{
	savedList = 1;
	savedHandle[savedList] = sizeOfLists[savedList] = 0;
}

/* frees the list in use; list 0 is in use again */
void forgetSaving(void)
{
	if (savedHandle[savedList]) freeHandle(savedHandle[savedList]);
	savedHandle[savedList] = 0;
	savedList = 0;
}

/* opens the windows of the list from P on, the last one first: they were kept from the front to the back.
   NAME: room for a file's name */
void reopenNext(struct saved far *p, char *name)
{
	struct saved far *r;
	register int kind;

	r = farAddress(p);
	if (sizeOfLists[savedList] > (unsigned)r + r->size) reopenNext(ADDRESS(FP_SEG(p), (unsigned)r + r->size), name);
	openingAgain = 1;
	r = farAddress(p);
	RTL_MEMMOVE(&savedView, &r->view, sizeof(savedView));
	if ((kind = r->kind) == EDITOR_WINDOW) {
		int flags;

		flags = textFlags;
		textFlags |= r->flags;
		if (r->state == SAVED_FILE) {
			++r;
			editorState = ADDRESS(FP_SEG(p), (unsigned)r + STRING_LENGTH((char far *)r) + 1);
			STRING_COPY(name, (char far *)r);
			openEditor(name, 1);
			editorState = 0;
			paintEditor(EDITED_WINDOW);
		} else if (r->state == SAVED_CLIPBOARD) {
			editorState = BEHIND(p);
			clipboardWindowCommand();
			editorState = 0;
		} else if (r->state == SAVED_NOTES) {
			editorState = ADDRESS(FP_SEG(p), (unsigned)(r + 1));
			commandNotes();
			editorState = 0;
		}
		textFlags = flags;
	} else if (kind == PROJECT_WINDOW) commandProjectItems();
	else if (kind == INSPECTOR_WINDOW) {
		unsigned value;
		int valueSize;
		register unsigned inspector;

		valueSize = r->size - sizeof(struct saved) - sizeof(struct inspector);
		if ((inspector = allocHandle(sizeof(struct inspector))) != NO_HANDLE) {
			if ((value = allocHandle(valueSize)) == NO_HANDLE) freeHandle(inspector);
			else {
				{
					char far *from;

					from = (char far *)farAddress(p) + sizeof(struct saved);
					RTL_MEMMOVE(handleAddress(inspector), from, sizeof(struct inspector));
					from = (char far *)farAddress(p) + sizeof(struct saved) + sizeof(struct inspector);
					RTL_MEMMOVE(handleAddress(value), from, valueSize);
				}
				quietInspectors++;
				windowKinds[INSPECTOR_WINDOW].height = inspectorHeight(((struct inspector far *)handleAddress(inspector))->kind);
				makeNewWindow(kind);
				quietInspectors--;
				OF(activeWindow, inspector) = inspector;
				((struct inspector far *)handleAddress(inspector))->page = PAGE_OF(activeWindow);
				((struct inspector far *)handleAddress(inspector))->value = value;
				shownInspector = inspector;
				{
					unsigned page;

					page = currentPage();
					adjustInspectorWindow(activeWindow);
					renewInspectorValue(activeWindow);
					usePage(page);
				}
			}
		}
	} else {
		makeNewWindow(kind);
		if (kind == HELP_WINDOW) reopenHelp((char far *)(p + 1), ((struct saved far *)farAddress(p))->size - sizeof(struct saved));
	}
	openingAgain = 0;
}

/* opens all windows of list 1; returns the part of the main loop (PART_) of the one in front, as a menu command does; -1 when
   no window is open then, DONE when list 1 is empty and list 0 is not */
int reopenAllKept(void)
{
	char name[PATH_SIZE];
	register int part;

#ifdef BC30
	part = DONE;
#else
	part = -1;
#endif
	if (!savedHandle[1] || !sizeOfLists[1]) {
		if (!savedHandle[0]) return -1;
		return DONE;
	}
	savedList = 1;
	restoring = 1;
	reopenNext(ADDRESS(savedHandle[savedList], 0), name);
	restoring = 0;
	if (activeWindow != NO_WINDOW) part = OF(activeWindow, kind)->part;
	forgetSaving();
	return part;
}

/* a row for a screen with NEWLINES lines */
static void scaleRow(unsigned char far *row, int oldLines, int newLines)
{
	*row = (*row - 1) * (newLines - LINES_AROUND) / (oldLines - LINES_AROUND) + 1;
}

/* gives the window the place of its record, which can be from a screen with another number of lines */
void takeSavedPlaces(register struct window near *w, struct saved far *p)
{
	struct saved far *r;

	if (!p) return;
	r = farAddress(p);
	if (r->view.lines != screenSize) {
		if (OF(w, flags) & HAS_CORNER) {
			scaleRow(&r->view.place.top, r->view.lines, screenSize);
			r = farAddress(p);
			scaleRow(&r->view.place.bottom, r->view.lines, screenSize);
			r = farAddress(p);
			scaleRow(&r->view.unzoomed.top, r->view.lines, screenSize);
			r = farAddress(p);
			scaleRow(&r->view.unzoomed.bottom, r->view.lines, screenSize);
		} else {
			if (r->view.place.bottom >= screenSize) {
				r->view.place.top -= r->view.place.bottom;
				scaleRow(&r->view.place.bottom, r->view.lines, screenSize);
				r = farAddress(p);
				r->view.place.top += r->view.place.bottom;
				if (r->view.place.top <= 0) r->view.place.top = 1;
			}
			if (r->view.place.bottom >= screenSize) {		/* bug (read, not run): unzoomed.bottom is meant */
				r->view.unzoomed.top -= r->view.unzoomed.bottom;
				scaleRow(&r->view.unzoomed.bottom, r->view.lines, screenSize);
				r = farAddress(p);
				r->view.unzoomed.top += r->view.unzoomed.bottom;
				if (r->view.unzoomed.top <= 0) r->view.unzoomed.top = 1;
			}
		}
	}
	r = farAddress(p);
	RTL_MEMMOVE((void _seg *)windowSegment + &w->place, &r->view.place, sizeof(struct place));
	RTL_MEMMOVE((void _seg *)windowSegment + &w->unzoomed, &r->view.unzoomed, sizeof(struct place));
	OF(w, zoomed) = r->view.zoomed;
}

/* makes a place as high as the kind of window needs, and moves it up when it goes below the screen */
static void leastHeight(REGISTER_20 struct window near *w, struct place far *p)
{
	int least;
	int over;

	least = OF(w, kind)->height + 2;
	if (p->bottom - p->top + 1 < least) {
		p->bottom = p->top + least - 1;
		if ((over = p->bottom - screenSize + 2) > 0) {
			p->bottom -= over;
			p->top -= over;
		}
	}
}

/* a new window: gives it the place where a window of its kind was the last time */
void takeOldPlace(register struct window near *w)
{
	struct saved far *p;
	register int kind;

	if ((kind = ((unsigned)OF(w, kind) - (unsigned)windowKinds) / sizeof(struct windowKind)) < 0 || kind > WINDOW_KINDS) return;
	if (openingAgain) {
		if (savedView.lines && savedView.lines != screenSize) {
			if (OF(w, flags) & HAS_CORNER) {
				scaleRow(&savedView.place.top, savedView.lines, screenSize);
				scaleRow(&savedView.place.bottom, savedView.lines, screenSize);
				scaleRow(&savedView.unzoomed.top, savedView.lines, screenSize);
				scaleRow(&savedView.unzoomed.bottom, savedView.lines, screenSize);
			} else {
				if (savedView.place.bottom >= screenSize) {
					savedView.place.top -= savedView.place.bottom;
					scaleRow(&savedView.place.bottom, savedView.lines, screenSize);
					savedView.place.top += savedView.place.bottom;
					if (savedView.place.top <= 0) savedView.place.top = 1;
				}
				if (savedView.unzoomed.bottom >= screenSize) {
					savedView.unzoomed.top -= savedView.unzoomed.bottom;
					scaleRow(&savedView.unzoomed.bottom, savedView.lines, screenSize);
					savedView.unzoomed.top += savedView.unzoomed.bottom;
					if (savedView.unzoomed.top <= 0) savedView.unzoomed.top = 1;
				}
			}
		}
		leastHeight(w, &savedView.place);
		leastHeight(w, &savedView.unzoomed);
		RTL_MEMMOVE((void _seg *)windowSegment + &w->place, &savedView.place, sizeof(struct place));
		RTL_MEMMOVE((void _seg *)windowSegment + &w->unzoomed, &savedView.unzoomed, sizeof(struct place));
		OF(w, zoomed) = savedView.zoomed;
	} else if (kind != INSPECTOR_WINDOW && kind != EDITOR_WINDOW) takeSavedPlaces(w, usualRecord(1, kind));
	else if (kind == EDITOR_WINDOW && specialText) {
		takeSavedPlaces(w, p = getRecord(1, kind, specialText));
		if (p) editorState = BEHIND(p);
	} else if (kind == EDITOR_WINDOW) editorState = 0;
}

/* CLOSE is 0: keeps all windows in list 1, and leaves them open; else closes them, and each is kept as it goes */
void keepAll(int close)
{
	register struct window near *w;
	register unsigned count;

	w = activeWindow;
	beginSavedList();
	if (!close) {
		for (count = windowCount; count; --count, --w) {
			if (OF(w, editor)) saveWindow(OF(w, editor));
			keepWindow(w);
		}
	} else while (windowCount) endOneWindow(activeWindow);
}

/* opens a file again that was closed: the window list shows them behind the open windows */
void reopenRecord(int n, int kind)
{
	struct saved far *r;
	struct saved far *p;
	int flags;
	char name[PATH_SIZE];

	if ((p = usualRecord(n, kind)) != 0) {
		flags = textFlags;
		editorState = (char far *)p;
		r = farAddress(p);
		textFlags |= r->flags;
		RTL_MEMMOVE(&savedView, &r->view, sizeof(savedView));
		openingAgain = 1;
		++r;
		editorState += STRING_LENGTH((char far *)r) + sizeof(struct saved) + 1;
		STRING_COPY(name, (char far *)r);
		openEditor(name, 1);
		textFlags = flags;
		editorState = 0;
		forgetRecord(p);
		openingAgain = 0;
	}
}

/* frees the lists from FROM on: 0 both, 1 only the one of all windows */
void dropLists(register int from)
{
	for (; from <= 1; ++from) {
		if (savedHandle[from]) {
			freeHandle(savedHandle[from]);
			savedHandle[from] = 0;
			sizeOfLists[from] = 0;
		}
	}
	savedList = 0;
}

/* the place in the text for the editor window that opens now; without one TO stays as it is */
void takeState(struct windowState *to)
{
	if (editorState) {
		RTL_MEMMOVE(to, farAddress(editorState), sizeof(struct windowState));
		editorState = 0;
	}
}
