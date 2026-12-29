/* tprof: ovr081 */
/* opts: -mm -O -d -Y -Z */
/* OVERWIN.C: the Overlays window, and the count of how often each overlay of the program is loaded. The first pane is a line with
   the settings, the second has the overlays with their counts, or the last times that one came into memory */
#include "COLLECT.H"
#include "COMMANDS.H"
#include "CONFIG.H"
#include "HINTTEXT.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "MODWIN.H"
#include "OVERLAYS.H"
#include "OVERWIN.H"
#include "PRINT.H"
#include "ROUTINES.H"
#include "STRINGS.H"
#include "TEXTS.H"
#include "TIMER.H"
#include "TIMES.H"
#include "VALUETXT.H"

#define TOTALS_PANE	1
#define OVERLAYS_PANE	2
#define NAME_COLUMNS	16

/* an overlay in the list: a segment of the program that has a stub */
typedef struct {
	int module;
	int segment;			/* its number */
} overlay;

/* what the window keeps */
typedef struct {
	listPane *lines;
	overlay *overlays;		/* in the order of the names */
	unsigned long loads;		/* the sum. Nothing uses it */
	unsigned long mostLoads;	/* the greatest: its bar has the whole width */
	int shows;			/* SHOW_ */
} overlaysData;
#define DATA(w)		((overlaysData *)(w)->data)
#define SHOW_COUNTS	0
#define SHOW_HISTORY	1

typedef struct {
	int module;
	unsigned long at;		/* when it came into memory */
} overlayLoad;
#define MOST_LOADS	100
overlayLoad overlayLog[MOST_LOADS];	/* a ring: see loadIndex() */
char endWhenFull;			/* nothing sets it */
int *overlayLoads;			/* by the number of the module, from 1 */
char staleOverlays;
int numberFound;			/* of overlays in the program; found when the window is opened */
unsigned char filledSize;		/* in overlayLog[] */
unsigned char freePlace;

int far alternateOverlayDisplay(window *w);
char * far shownText(void);
int far inspectTheSource(window *w);
void far displayLoadedOverlays(window *w, int what);
int far overlaysListKeys(window *w, int key);
int far markOverlay(window *w, int what);
void far showTotals(window *w);
void far arrangeOverlayPanes(window *w);
void far closeTheOverlays(window *w);

char *loadTexts[] = { "Count", "History" };	/* by SHOW_ */
extern menuItem overlayItems[];
menu overlayMenu = { overlayItems, 0, 0, 0, ML_FIRST, 0 };
menuItem overlayItems[] = {
	{ "Display            ", 'D', alternateOverlayDisplay, shownText, 0, 281, 0, 0, MI_SETTING, HT_OVERLAYS_DISPLAY },
	{ inspectText, 'I', inspectTheSource, 0, 0, 280, 0, 0, MI_CLOSES, HT_OVERLAYS_INSPECT },
	{ 0 }
};
paneType overlaysPane = { displayLoadedOverlays, overlaysListKeys, 0, markOverlay, &overlayMenu, 262 };
paneType overlayTotalsPane = { (void (far *)(window *, int))showTotals };
place leastOverlayWindow = { 45, 2 }, overlayWindowSize = { 60, 6 };
windowType overlayWindowType = { &leastOverlayWindow, SET_DATA, WB_SINGLE, arrangeOverlayPanes, closeTheOverlays, W_OVERLAYS,
	sizeof(overlaysData) };

static void near pascal listOverlays(window *w);

/* ---- the panes */

void far showTotals(register window *w)
{
	char line[81];
	register overlaysData *d = w->data;

	selectPane(w, TOTALS_PANE);
	w->attribute = w->colours->text | w->colours->background;
	fillLine(w, 0, ' ');
	sprintf(line, " Total Time: %-10s  Display: %s", timeText(totalTime), loadTexts[d->shows]);
	putText(w, &origin, line);
	showLines(w);
}

void far displayLoadedOverlays(register window *w, register int what)
{
	if (staleOverlays)
		listOverlays(w);
	selectPane(w, OVERLAYS_PANE);
	showList(w, DATA(w)->lines, what);
}

int far overlaysListKeys(register window *w, register int key)
{
	return listKey(w, DATA(w)->lines, key);
}

int far markOverlay(register window *w, register int what)
{
	return markCurrentItem(w, DATA(w)->lines, what, 0);
}

/* the first line is for the totals */
void far arrangeOverlayPanes(register window *w)
{
	int size;

	size = 1 << 8;
	addPane(w, 1, (place *)&size, &overlaysPane);
	addPane(w, 0, 0, &overlayTotalsPane);
}

void far closeTheOverlays(register window *w)
{
	register overlaysData *d = w->data;

	if (w && d) {
		dispose(d->overlays);
		dispose(d->lines);
	}
}

/* ---- the lines */

/* of the Nth load, from 1, in overlayLog[] */
static int near pascal loadIndex(register int n)
{
	register int index;

	return (index = freePlace - filledSize + n - 1) < 0 ? index + MOST_LOADS : index;
}

/* bugs (read, not run): the size is that of the segment whose number is the module's; it is right only when the two are the
   same. And the bar is counted with 16 bits: with more than some hundred loads, depending on the width, the product does not
   fit, and the length of the bar is wrong */
char * far textOfLine(int n, window far *w)
{
	int size;
	int segment;
	char *name;
	int length;
	int room;
	register overlaysData *d = ((window *)w)->data;

	if (d->shows == SHOW_COUNTS) {
		register char *end;

		segment = (d->overlays + n - 1)->segment;
		n = (d->overlays + n - 1)->module;
		name = moduleNameAt(n);
		room = insideWidth((window *)w) - 1;
		if (segmentInMemory(segment))
			strcat(name, "*");
		length = smaller(strlen(name), NAME_COLUMNS);
		size = lengthOfSegmentNumber(n);
		end = name + length;
		while (length++ < NAME_COLUMNS)
			*end++ = ' ';
		sprintf(end, "(%5d bytes) %5d \xB3", size, *(overlayLoads + n - 1));
		if (d->mostLoads) {
			end = name + strlen(name);
			room -= end - name;
			fillText(end, COUNT_BAR, (long)(*(overlayLoads + n - 1) * room) / d->mostLoads);
		}
		return name;
	} else {
		register overlayLoad *l = &overlayLog[loadIndex(n)];

		sprintf(scratch, "Overlay %s at %s", moduleNameAt(l->module), timeText(l->at));
		return scratch;
	}
}

int far alternateOverlayDisplay(window *w)
{
	register overlaysData *d = DATA(frontWindow);

	d->shows = 1 - d->shows;
	refreshTheOverlays(frontWindow);
	updateScreen(0);
	return 0;
}

char * far shownText(void)
{
	return loadTexts[DATA(frontWindow)->shows];
}

/* shows the source of the overlay */
int far inspectTheSource(register window *w)
{
	sourcePlace at;
	register overlaysData *d = w->data;

	at.file = 0;
	at.line = 1;
	if (d->shows == SHOW_COUNTS)
		at.module = (d->overlays + d->lines->line - 1)->module;
	else
		at.module = overlayLog[loadIndex(d->lines->line)].module;
	if (at.module)
		showSourceAt(&at, 0);
	return 1;
}

int far countOfLines(register window *w)
{
	register overlaysData *d = w->data;

	return d->shows == SHOW_COUNTS ? numberFound : filledSize;
}

/* ---- the window */

int far pascal openOverlayWindow(place *size)
{
	rectangle frame;
	place *wanted;
	register window *w;
	register overlaysData *d;

	if ((numberFound = numberOfOverlays()) == 0) {
		showMessage(&errors[NO_OVERLAYS]);
		return 0;
	}
	if (!showKind(W_OVERLAYS)) {
		if (size)
			wanted = size;
		else
			wanted = &overlayWindowSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &overlayWindowType)) != 0) {
			d = w->data;
			d->shows = SHOW_COUNTS;
			selectPane(w, OVERLAYS_PANE);
			if ((d->overlays = newZeroed(numberFound * sizeof(overlay))) != 0
			&& (d->lines = newFunctionPane((lineText)textOfLine, 0, (lineCounter)countOfLines, w)) != 0) {
				redraw = 1;
				setCurrentTitle(w, overlaysTitle);
				addWindow(w);
				listOverlays(w);
				refreshTheOverlays(w);
				changePane(w, OVERLAYS_PANE);
			} else
				return noRoomForWindow(w);
		} else
			return 0;
	}
	return 1;
}

/* ---- the counts */

static void near pascal noteLoad(register int module)
{
	long since;
	register overlayLoad *l = &overlayLog[freePlace++];

	if (filledSize < MOST_LOADS)
		filledSize++;
	else if (endWhenFull)
		return;
	if (freePlace == MOST_LOADS)
		freePlace = 0;
	l->module = module;
	l->at = totalTime;
	if (!profileMode) {
		since = endTicks - startTicks;
		if (readingCost >= since)
			since = 1;
		else
			since -= readingCost;
		l->at += since;
	}
}

void far pascal noteTheOverlay(register unsigned segment)
{
	register int module = whichModuleHoldingSegment(segment);

	if (wantedKinds.overlays && module) {
		(*(overlayLoads + module - 1))++;
		noteLoad(module);
	}
}

void far zeroTheOverlayCounts(void)
{
	dispose(overlayLoads);
	overlayLoads = 0;
	filledSize = freePlace = 0;
	if (withOverlays)
		overlayLoads = newZeroed(headerOfSymbols.modules * sizeof(int));
}

void far resetOverlays(void)
{
	register window *w;

	zeroTheOverlayCounts();
	if ((w = findKind(W_OVERLAYS)) != 0)
		disposeWindow(w);
}

int far compareOverlay(register overlay *a, register overlay *b)
{
	strcpy(scratch, moduleNameAt(a->module));
	return strcmp(scratch, moduleNameAt(b->module));
}

/* bug (read, not run): takes the counts by the place among the overlays, but noteLoad() and textOfLine() have them by
   module. With modules that are not overlaid before or between them, mostLoads is wrong, and with it the length of the bars */
static void near pascal listOverlays(window *w)
{
	int n, i;
	segmentRecord far *s;
	register overlaysData *d = w->data;
	register overlay *o = d->overlays;

	s = codeSegmentNumber(1);
	n = d->loads = d->mostLoads = 0;
	for (i = 1; i <= (int)headerOfSymbols.segments; i++, s = tablesInFile ? codeSegmentNumber(i) : s + 1)
		if (inStub(s->segment)) {
			register int count = overlayLoads[n];

			if (count > d->mostLoads)
				d->mostLoads = count;
			d->loads += count;
			o->module = s->module;
			o->segment = i;
			o++;
			n++;
		}
	quickSort(d->overlays, numberFound, sizeof(overlay), (int (far *)(void *, void *))compareOverlay);
	staleOverlays = 0;
}

void far pascal refreshTheOverlays(register window *w)
{
	if (w == frontWindow && !menusOpen) {
		showTotals(w);
		displayLoadedOverlays(w, PS_DRAW);
		displayLoadedOverlays(w, PS_ENTER);
	} else
		changeOfKind(w, W_OVERLAYS);
}

/* ---- records in a file .tfs, as in the configuration file (CONFFILE.C): an id, a length and the data */
/* the first is LOADS_BEGIN */
#define OR_COUNT	0x6001		/* numberFound */
#define OR_LOADS	0x6002		/* of one overlay, in their order */
#define OR_END		0x6003

/* bugs (read, not run): numberFound is 0 when the window was not opened yet: nothing is saved then. And the counts are taken
   by the place among the overlays, as in listOverlays(): those of the later modules are lost */
void far pascal writeOverlayLoads(register int file)
{
	register int i;

	writeRecordToFile(file, LOADS_BEGIN, 0, 0);
	writeRecordToFile(file, OR_COUNT, sizeof(int), &numberFound);
	for (i = 0; i < numberFound; i++)
		writeRecordToFile(file, OR_LOADS, sizeof(int), &overlayLoads[i]);
	writeRecordToFile(file, OR_END, 0, 0);
}

int far pascal readTheOverlayCounts(register int file)
{
	int length;
	int n;
	int value;
	int *to = overlayLoads;
	int id;
	register int failed;

	id = readHeader(file, &length);
	failed = 0;
	if (id == OR_COUNT) {
		readRecordFromFile(file, n = smaller(length, sizeof(int)), &value);
		if (value != numberFound || !skipRecord(file, length - n))
			failed = 1;
		while (!failed && (id = readHeader(file, &length)) != OR_END)
			if (id == OR_LOADS) {
				readRecordFromFile(file, n = smaller(length, sizeof(int)), &value);
				*to++ = value;
				if (!skipRecord(file, length - n))
					failed = 1;
			} else
				failed = 1;
	} else
		failed = 1;
	return failed;
}

/* ---- printing: the same lines as in the window, with the same errors */

static void near pascal printOverlay(int n, window *w)
{
	int size;
	int segment;
	char *name;
	int length;
	int room;
	char line[PRINTED_LINE];
	register overlaysData *d = w->data;
	register char *end;

	segment = (d->overlays + n - 1)->segment;
	n = (d->overlays + n - 1)->module;
	name = moduleNameAt(n);
	room = paperWide();
	if (segmentInMemory(segment))
		strcat(name, "*");
	length = smaller(strlen(name), NAME_COLUMNS);
	size = lengthOfSegmentNumber(n);
	strcpy(line, name);
	end = line + length;
	while (length++ < NAME_COLUMNS)
		*end++ = ' ';
	sprintf(end, "(%5d bytes) %5d %c", size, *(overlayLoads + n - 1), printedLines[printsGraphics]);
	if (d->mostLoads) {
		end = line + strlen(line);
		room -= end - line;
		fillText(end, printedBars[printsGraphics], (long)(*(overlayLoads + n - 1) * room) / d->mostLoads);
	}
	putALine(line);
}

static void near pascal printLoad(register int n)
{
	register overlayLoad *l = &overlayLog[loadIndex(n)];

	sprintf(scratch, "Overlay %s at %s", moduleNameAt(l->module), timeText(l->at));
	putALine(scratch);
}

void far pascal printOverlays(register window *w)
{
	register int i;

	if (numberFound) {
		printLine("Overlay load statistics");
		for (i = 1; i <= numberFound && !printFailed; i++)
			printOverlay(i, w);
		printLine("");
		for (i = 1; i <= filledSize && !printFailed; i++)
			printLoad(i);
		printLine("");
	}
}
