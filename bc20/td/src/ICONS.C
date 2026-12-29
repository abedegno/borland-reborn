/* target: ovr088 */
/* tprof: ovr135 */
/* opts: -mm -O -d -Y -Z */
/* ICONS.C: windows as icons, their names, and choosing one from the Window menu or a list. A window's number here
   goes on after 9, for the windows that have none of their own */
#include "COMMANDS.H"
#include "ASK.H"
#include "FILEWIN.H"
#include "CPUWIN.H"
#include "MODWIN.H"
#include "TEXTS.H"
#ifdef PROFILER
#include "ACTIVITY.H"

#define W_COVERAGE	0x5D		/* no recovered source opens such a window */
extern char routinesTitle[];		/* DS:196C: "Routines" */
extern char disassemblyTitle[];		/* DS:19AB: "Disassembly" */
extern char profileWord[];		/* DS:19C9: "Profile"; a provisional name, as the next */
extern char coverageTitle[];		/* DS:1B0E: "Coverage" */
#endif

/* variables that the headers declare */
char openingIcon;
window *closedWindow;

struct kind {
	char kind;
	char *name;
} kinds[] = {
#ifdef PROFILER
	W_MODULE, moduleTitle,
	W_VARIABLES, routinesTitle,
	W_OVERLAYS, overlaysTitle,
	W_PROFILE, profileWord,
	W_AREAS, areasTitle,
	W_CALLERS, callersTitle,
	W_INTERRUPTS, interruptsTitle,
	W_FILES, filesTitle,
	W_CPU, disassemblyTitle,
	W_FILE, "Disk file",
	W_COVERAGE, coverageTitle,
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
	W_MESSAGES, messagesTitle,
#endif
	0, 0
};

char drawnLine[81];

/* what to do when there is no memory for a new window's data; the result is for the caller to pass on */
int far pascal noRoomForWindow(register void *block)
{
	dispose(block);
	outOfMemory();
	return 0;
}

#ifdef PROFILER
#define KIND_REGISTER			/* K gets the register, as less is done with W */
#else
#define KIND_REGISTER	register
#endif

/* the name of an icon: the kind, and which module, file or address it shows; 0 for a window without kind */
int far kindName(KIND_REGISTER window *w, register char *to)
{
	struct kind *k;
	sourcePlace at;

	for (k = kinds; k->name && k->kind != w->kind; k++)
		;
	if (k->name) {
		strcpy(to, k->name);
		to += strlen(to);
		if (w->kind == W_MODULE) {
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
	register char *p = drawnLine;
	register window *w;

	if (n <= 9) {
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

#define OPENWINDOWS	(listCount(windows) - (closedWindow ? 1 : 0))

int far countOpen(void)
{
	return OPENWINDOWS;
}

window * far pascal findNumber(register int n)
{
	return n <= 9 ? nthNumberSlot(n - 1) : nthBeyondNine(n);
}

/* a key in the list of windows: a digit goes to the window, Del closes it */
int far windowPickKey(register listPane *l, int key)
{
	window *w;

	if ((key & 0xFF00) != 0x100 && isDigit(key & 0xFF)) {
		if ((w = numberedWindow((key & 0xFF) - '1')) != 0) {
			register int n;

			for (n = 0; nthNumberSlot(n) != w; n++)
				;
			l->line = n + 1;
			return -1;
		}
	} else if (isDeleteKey(key)) {
		register window *chosen;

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
	register int n;

	if (listCount(windows) > (closedWindow ? 1 : 0)
	&& (n = pickFromList(&listTitles[PICK_A_WINDOW], (char * (far *)(int, void far *))numberedName, 0L, (int (far *)(void far *))countOpen, windowPickKey, 0L, 0)) != 0)
		return findNumber(n);
	return 0;
}

#define ICON_WIDTH	15
#define ICON_HEIGHT	3

/* make W an icon, at the first free place from the right end of the last line up; or make it a window again */
void far toggleIcon(register window *w)
{
	rectangle frame, screen;
	window *old;
	int column;
	char *title;
	window *other;
	register int n;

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
				frame.left = screen.right - (n / column + 1) * ICON_WIDTH;
				frame.top = screen.bottom - (n % column + 1) * ICON_HEIGHT;
				frame.right = frame.left + larger(12, strlen(title) + 1);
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
			} while ((w = windowAt(windows->count)) != old && (w->flags & (WF_CLOSED | WF_ICON)));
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

/* W is never to be zoomed */
void far noZoom(register window *w)
{
	if (w)
		w->flags |= WF_NOZOOM;
}

#ifdef PROFILER
#define FIXED_ITEMS	8
#else
#define FIXED_ITEMS	9		/* the commands before the windows in the menu */
#endif

/* put the first nine windows into the Window menu, and "Window pick..." when there are more */
void far addWindows(register menuItem *items)
{
	int count;
	register int n;

	count = OPENWINDOWS;
	items += FIXED_ITEMS;
	if (windowMenu->selected > count + FIXED_ITEMS)
		windowMenu->selected = count + FIXED_ITEMS;
	for (n = 1; n <= 9; n++, items++) {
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
	if (count > 9)
		items->text = "Window pick...";
	else
		items->text = 0;
}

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
