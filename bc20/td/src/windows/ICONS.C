/* target: ovr088 */
/* tprof: ovr135 */
/* tdw: seg002_0356 */
/* td286: seg010 */
/* td286 bc30: seg010 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr142 */
/* tdw bc30: seg003_0250 */
/* tprofw bc30: seg004_0EBC */
/* td bc30: ovr090 */
/* ICONS.C: makes windows icons and icons windows again, names the windows, and lets the user choose one from the Window menu or, when
   there are more than nine, from the list "Window pick". There the numbers go on after 9, for the windows that have none */
#if defined(BC30) && defined(TDW) && !defined(PROFILER)		/* match: behind the variables of WINDOWS.H, for the order in memory */
#define SCRATCH_LATER
#include "WINDOWS.H"
extern char scratch[];
#endif
#include "PRIVATE.H"
#include "COMMANDS.H"
#include "ASK.H"
#include "FILEWIN.H"
#include "CPUWIN.H"
#include "MODWIN.H"
#include "TEXTS.H"

#if defined(TDW) || defined(TD286)
#include "UNDOCLOS.C"		/* one source there: windowPickKey() calls closeCurrent() as a function that it has already seen */
#endif

/* variables that the headers declare */
char openingIcon;
PRIVATE window *closedWindow;

/* what a window is called as an icon and in the lists */
struct kind {
	char kind;
	char *name;
} kinds[] = {
#ifdef PROFILER
	W_MODULE, moduleTitle,
	W_VARIABLES, routinesTitle,
	W_OVERLAYS, overlaysTitle,
	W_PROFILE, profileText,
	W_AREAS, areasTitle,
	W_CALLERS, callersTitle,
	W_INTERRUPTS, interruptsTitle,
	W_FILES, filesTitle,
	W_CPU, disassemblyTitle,
#ifdef BC30
	W_FILE, fileTitle,
#else
	W_FILE, "Disk file",
#endif
	W_COVERAGE, coverageText,
#ifdef BC30
	W_MESSAGES, messagesTitle,
#endif
#else
	W_CPU, cpuTitle,
	W_FILE, fileTitle,
	W_MODULE, moduleTitle,
	W_VARIABLES, variablesTitle,
	W_LOG, logTitle,
	W_INSPECTOR, "Inspector",
	W_WATCHES, watchesTitle,
	W_COPROCESSOR, "NCP",
	W_STACK, stackTitle,
	W_BREAKPOINTS, breakpointsTitle,
	W_DUMP, dumpTitle,
	W_REGISTERS, registersTitle,
	W_HISTORY, historyTitle,
	W_HIERARCHY, hierarchyTitle,
	W_CLASS, "Type inspector",
#ifdef BC30
	W_CLIPBOARD, clipboardText,
#endif
#ifndef TD286
	W_MESSAGES, messagesTitle,
#endif
#endif
	0, 0
};

static char drawnLine[81];			/* what numberedName() has made */

/* what to do when there is no memory for a new window's data; the result is for the caller to pass on */
int far pascal noRoomForWindow(void *block)
{
	dispose(block);
	outOfMemory();
	return 0;
}

/* put the name of W into TO: the kind, and which module, file or address it shows; 0 for a window without kind */
int far kindName(window *w, char *to)
{
	struct kind *k;

	for (k = kinds; k->name && k->kind != w->kind; k++)
		;
	if (k->name) {
		strcpy(to, k->name);
		to += strlen(to);
		if (w->kind == W_MODULE) {
			sourcePlace at;

			shownPlace(w, &at);
			*to++ = ' ';
			strcpy(to, moduleNameAt(at.module));
		} else if (w->kind == W_FILE) {
			*to++ = ' ';
			strcpy(to, nameIn(shownFile(w)));
#ifndef PROFILER
		} else if (w->kind == W_DUMP) {
			*to++ = ' ';
			dumpAddressAsText(w, to);
#endif
		}
		return 1;
	}
	return 0;
}

/* line N of the list of windows */
char * far numberedName(int n)
{
	char *p = drawnLine;
	window *w;

	if (n <= ALT_WINDOWS) {
		n = windowNumber(w = nthNumberSlot(n - 1));
		*p++ = n + '0';
		*p++ = ' ';
	} else
		w = nthBeyondNine(n);
	*p = 0;
	if (w && kindName(w, p))
		return drawnLine;
	return 0;
}

/* the one that is kept for "undo close" is in the list, too */
#define OPEN_WINDOWS	(listCount(windows) - (closedWindow ? 1 : 0))

int far countOpen(void)
{
	return OPEN_WINDOWS;
}

/* the window in line N of the list or of the menu */
window * far pascal findNumber(int n)
{
	return n <= ALT_WINDOWS ? nthNumberSlot(n - 1) : nthBeyondNine(n);
}

/* the keys that the list of windows does not know: a digit chooses the window with that number, Del closes the selected one */
int far windowPickKey(listPane *l, int key)
{
	if (HAS_CHARACTER(key) && isDigit(key & 0xFF)) {
		window *w;

		if ((w = numberedWindow((key & 0xFF) - '1')) != 0) {
			int n;

			for (n = 0; nthNumberSlot(n) != w; n++)
				;
			l->line = n + 1;
			return -1;
		}
	} else if (isDeleteKey(key)) {
		window *chosen;

		if ((chosen = findNumber(l->line)) != 0) {
			bringToFront(chosen);
			closeCurrent();
			updateScreen(1);
			return 1;
		}
	}
	return 0;
}

/* "Window pick": 0 when none was chosen */
window * far pickWindow(void)
{
	int n;

	if (listCount(windows) > (closedWindow ? 1 : 0)
	&& (n = pickFromList(&listTitles[PICK_A_WINDOW], (lineText)numberedName,
#ifndef BC30
			0L,
#endif
			(lineCounter)countOpen, windowPickKey, 0L,
			FIND_NOTHING)) != 0)
		return findNumber(n);
	return 0;
}

/* the places of the icons; a long name makes one wider than its place */
#define ICON_WIDTH	15
#define ICON_HEIGHT	3
#define LEAST_NAME	12

/* make W an icon, or an icon a window again. The places for icons begin at the lower right corner and go up; the next column is to the
   left. An icon goes to the first place where none is, and behind all windows */
void far toggleIcon(window *w)
{
	rectangle frame, screen;
	window *old;
	int column;
	char *title;
	int n;

	if (w) {
		if (w->flags & WF_ZOOMED)
			restoreWindow(w);
		if (!(w->flags & WF_ICON)) {
			leaveTiling(w);
			if (kindName(w, scratch))
				title = scratch;
			else
				title = w->title;
			windowsArea(&screen);
			column = (heightOf(&screen) - 2) / ICON_HEIGHT;
			for (n = 0; ; n++) {
				window *other;

				frame.left = screen.right - (n / column + 1) * ICON_WIDTH;
				frame.top = screen.bottom - (n % column + 1) * ICON_HEIGHT;
				frame.right = frame.left + larger(LEAST_NAME, strlen(title) + 1);
				frame.bottom = frame.top + 2;
				if ((other = windowAtPlace((place *)&frame)) == 0 || !(other->flags & WF_ICON))
					break;
			}
			keepInside(&frame);
			w->restored = w->frame;
			w->flags |= WF_ICON;
			changeRectangle(w, &frame);
			w->type->last = w->restored;
			w = old = frontWindow;
			do {
				removeRange(windows, windows->count, 1, 0);
				pushAndDispose(windows, w, windows->count + 1);
				w = windowAt(windows->count);
			} while (w != old && (w->flags & (WF_CLOSED | WF_ICON)));
			bringToFront(w);
			if (frontWindow->flags & WF_ICON) {
				placeCursor((place *)&frame);
				hideCursor();
			}
		} else {
			w->flags &= ~WF_ICON;
			openingIcon++;
			changeRectangle(w, &w->restored);
			openingIcon = 0;
		}
	}
}

/* W is never to be zoomed: its frame gets no symbol for it, and F5 does nothing */
void far noZoom(window *w)
{
	if (w)
		w->flags |= WF_NOZOOM;
}

#if defined(PROFILER) || defined(BC30)
#define FIXED_ITEMS	8
#else
#define FIXED_ITEMS	9		/* the commands before the windows in the menu */
#endif

/* put the first nine windows into the Window menu, behind its commands, and "Window pick..." when there are more */
void far addWindows(menuItem MENU_FAR *items)
{
	int n;
	int count;

	count = OPEN_WINDOWS;
	items += FIXED_ITEMS;
	if (windowMenu->selected > count + FIXED_ITEMS)
		windowMenu->selected = count + FIXED_ITEMS;
	for (n = 1; n <= ALT_WINDOWS; n++, items++) {
		if (items->text) {
			dispose(items->text);
			items->text = 0;
			items->key = 0;
		}
		if (n <= count) {
			items->text = copyText(numberedName(n));
			items->key = *items->text;
		}
	}
	if (count > ALT_WINDOWS)
		items->text = "Window pick...";
	else
		items->text = 0;
}

/* the commands of the windows in the menu */
void far bringWindow1(void)
{
	bringToFront(findNumber(1));
}

void far bringWindow2(void)
{
	bringToFront(findNumber(2));
}

void far bringWindow3(void)
{
	bringToFront(findNumber(3));
}

void far bringWindow4(void)
{
	bringToFront(findNumber(4));
}

void far bringWindow5(void)
{
	bringToFront(findNumber(5));
}

void far bringWindow6(void)
{
	bringToFront(findNumber(6));
}

void far bringWindow7(void)
{
	bringToFront(findNumber(7));
}

void far bringWindow8(void)
{
	bringToFront(findNumber(8));
}

void far bringWindow9(void)
{
	bringToFront(findNumber(9));
}
