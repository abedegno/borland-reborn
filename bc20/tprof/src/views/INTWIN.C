/* tprof: ovr082 */
/* opts: -mm -O -d -Y -Z */
/* INTWIN.C: the Interrupts window. The first pane has the interrupts that are watched, the second what was counted for the
   subfunctions, or the last calls, and the third the settings and the sums of the selected interrupt. INTCOUNT.C does the
   counting */
#include "ACTIVITY.H"
#include "ADDRTEXT.H"
#include "ASK.H"
#include "COLLECT.H"
#include "COMMANDS.H"
#include "CONFIG.H"
#include "DIALOG.H"
#include "HINTTEXT.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "PRINT.H"
#include "PROGRAM.H"
#include "STRINGS.H"
#include "TEXTS.H"
#include "TIMES.H"

#define INTERRUPTS_PANE	1
#define COUNTS_PANE	2
#define SETTINGS_PANE	3

/* numbers in errors[] and headings[] */
#define TOO_MANY_INTERRUPTS	9	/* "Maximum number of interrupts being monitored" */
#define BAD_INTERRUPT		10	/* "Bad interrupt number entered" */
#define ENTER_INTERRUPT		3	/* "Enter interrupt number" */
#define PICK_INTERRUPT		4	/* "Pick interrupt" */

/* what the window keeps */
typedef struct {
	listPane *interrupts;
	listPane *counts;
	unsigned long time;		/* sums of the subfunctions */
	unsigned long calls;
	unsigned long mostTime;		/* the greatest of a subfunction: its bar has the whole width */
	unsigned long mostCalls;
	int shows;			/* SHOW_: what the second pane has */
} interruptsData;
#define DATA(w)		((interruptsData *)(w)->data)
#define SHOW_TIME	0
#define SHOW_CALLS	1
#define SHOW_BOTH	2		/* two lines for each: the calls and the time */
#define SHOW_EVENTS	3

#define SELECTED(w)	(DATA(w)->interrupts->line - 1)		/* the slot of the selected interrupt */

list *typedNumbers;
char staleSums;
char collectionToggled;			/* a setting was changed. Nothing looks at it */

#define INT_VIDEO	0x10
#define INT_KEYS	0x16
numberName commonInterrupts[] = {
	{ "10H Video", INT_VIDEO }, { "13H Disk", 0x13 }, { "16H Keyboard", INT_KEYS }, { "21H DOS", INT_DOS },
	{ "33H Mouse", 0x33 }, { 0 }
};
#define COMMON_INTERRUPTS	5

char *shownTexts[] = { "Time", "Calls", "Time\xFF" "and\xFF" "calls", "Events" };	/* by SHOW_ */

int far toggleInterruptCollection(window *w);
int far changeSubfunctions(window *w);
int far enterInterruptToAdd(window *w);
int far selectCommonInterrupts(window *w);
int far removeSelected(window *w);
int far deleteAll(window *w);
int far displayTime(window *w);
int far chooseCallCounts(window *w);
int far showTimesAndCalls(window *w);
int far displayRecentCalls(window *w);
int far whatIsSelected(window *w);
int far selectDisplayMenu(window *w);
char * far shownKindText(void);
void far explainSettings(window *w);
void far showCountList(window *w, int what);
int far lowerKeyPressed(window *w, int key);
int far selectCount(window *w, int what);
void far drawWatchedInterrupts(window *w, int what);
int far interruptKeyPressed(window *w, int key);
int far allowClicks(window *w, int row, int line);
int far markSelected(window *w, int what);
void far arrangeInterruptsPanes(window *w);
void far closeInterruptLists(window *w);

extern menuItem interruptItems[], shownItems[], countsItems[];
menu interruptMenu = { interruptItems, 0, 0, 0, ML_FIRST, 0 };
menuItem interruptItems[] = {
	{ "Collection", 'C', toggleInterruptCollection, 0, 0, 290, 0, 0, MI_ASKS, HT_INTERRUPTS_COLLECTION },
	{ "Subfunctions", 'S', changeSubfunctions, 0, 0, 294, 0, 1, MI_ASKS, HT_INTERRUPTS_SUBFUNCTIONS },
	{ "Add", 'A', enterInterruptToAdd, 0, MF_ASKS, 289, 0, 0, MI_CLOSES, HT_INTERRUPTS_ADD },
	{ "Pick", 'P', selectCommonInterrupts, 0, MF_ASKS, 291, 0, 0, MI_CLOSES, HT_INTERRUPTS_PICK },
	{ removeText, 'R', removeSelected, 0, 0, 292, 0, 0, MI_ASKS, HT_INTERRUPTS_REMOVE },
	{ deleteAllText, 'D', deleteAll, 0, 0, 293, 0, 0, MI_CLOSES, HT_INTERRUPTS_DELETE_ALL },
	{ 0 }
};
menu shownMenu = { shownItems, whatIsSelected, 0, 0, ML_FIRST, 0 };
menuItem shownItems[] = {
	{ "Time", 'T', displayTime, 0, 0, 285, 0, 0, MI_CLOSES, HT_INTERRUPTS_TIME },
	{ "Calls", 'C', chooseCallCounts, 0, 0, 286, 0, 0, MI_CLOSES, HT_INTERRUPTS_CALLS },
	{ "Both time and calls", 'B', showTimesAndCalls, 0, 0, 287, 0, 1, MI_CLOSES, HT_INTERRUPTS_BOTH },
	{ "Events", 'E', displayRecentCalls, 0, 0, 288, 0, 0, MI_CLOSES, HT_INTERRUPTS_EVENTS },
	{ 0 }
};
menu countsMenu = { countsItems, 0, 0, 0, ML_FIRST, 0 };
menuItem countsItems[] = {
	{ "Display                ", 'D', selectDisplayMenu, shownKindText, MF_ARROW, 284, 0, 0, MI_SETTING, HT_INTERRUPTS_DISPLAY },
	{ 0 }
};
char *enabledTexts[] = { "disabled", "enabled" };
paneType settingsPane = { explainSettings };
paneType countsPane = { showCountList, lowerKeyPressed, 0, selectCount, &countsMenu, 283 };
paneType interruptsPane = { drawWatchedInterrupts, interruptKeyPressed, allowClicks, markSelected, &interruptMenu, 282 };
place leastInterruptWindow = { 40, 7 }, interruptWindowSize = { 65, 10 };
windowType interruptWindowType = { &leastInterruptWindow, SET_DATA, WB_SINGLE, arrangeInterruptsPanes, closeInterruptLists, W_INTERRUPTS,
	sizeof(interruptsData) };

/* interrupts that cannot be watched: those of the processor and the timer (used by the profiler) */
#define TABLE_END	0x100
int forbiddenNumbers[] = { 0, 1, 2, 3, 4, 5, 6, 7, 8, TABLE_END };

static void near pascal findSums(window *w);

/* ---- the panes */

void far drawWatchedInterrupts(register window *w, int what)
{
	register interruptsData *d = w->data;

	if (what == PS_LEAVE)
		d->interrupts->marked = d->interrupts->line;
	else if (what == PS_ENTER)
		d->interrupts->marked = 0;
	selectPane(w, INTERRUPTS_PANE);
	showList(w, d->interrupts, what);
}

void far showCountList(register window *w, register int what)
{
	if (staleSums)
		findSums(w);
	selectPane(w, COUNTS_PANE);
	showList(w, DATA(w)->counts, what);
}

void far explainSettings(register window *w)
{
	interruptsData *d = w->data;
	place at;
	register int slot;

	at = origin;
	slot = d->interrupts->line - 1;
	selectPane(w, SETTINGS_PANE);
	w->attribute = w->colours->text | w->colours->background;
	clearInside(w);
	if (interruptsWatched()) {
		sprintf(scratch, "Collection %s", enabledTexts[interrupts[slot].collects]);
		putText(w, &at, scratch);
		at.row++;
		sprintf(scratch, "Subfunctions %s", enabledTexts[interrupts[slot].bySubfunction]);
		putText(w, &at, scratch);
		at.row++;
		sprintf(scratch, "Display: %s", shownTexts[d->shows]);
		putText(w, &at, scratch);
		at.row++;
		sprintf(scratch, "%ld calls, %s", interrupts[slot].calls, timeText(interrupts[slot].time));
		putText(w, &at, scratch);
	} else
		putText(w, &at, "No interrupts selected");
	showLines(w);
}

static void near pascal showSelected(register window *w)
{
	showCountList(w, PS_DRAW);
	explainSettings(w);
	selectPane(w, INTERRUPTS_PANE);
}

int far markSelected(window *w, int what)
{
	int before;
	int answer;
	register interruptsData *d = w->data;

	before = d->interrupts->line;
	answer = markCurrentItem(w, d->interrupts, what, 0);
	if (d->interrupts->line != before)
		showSelected(w);
	return answer;
}

int far selectCount(register window *w, register int what)
{
	return markCurrentItem(w, DATA(w)->counts, what, 0);
}

int far interruptKeyPressed(register window *w, int key)
{
	int answer;
	interruptsData *d = w->data;

	answer = 1;
	if (isDeleteKey(key))
		removeSelected(w);
	else
		answer = listKey(w, d->interrupts, key);
	showSelected(w);
	listKey(w, d->interrupts, K_INS);		/* this key does nothing in a list; what the call is for is not known */
	return answer;
}

int far lowerKeyPressed(register window *w, register int key)
{
	return listKey(w, DATA(w)->counts, key);
}

int far allowClicks(window *w, int row, int line)
{
	return 1;
}

/* the counts have all but the upper four lines; the interrupts have the left half of those */
void far arrangeInterruptsPanes(register window *w)
{
	int size;

	size = 4 << 8;
	addPane(w, 1, (place *)&size, &countsPane);
	size = insideWidth(w) / 2;
	addPane(w, 1, (place *)&size, &settingsPane);
	addPane(w, 0, 0, &interruptsPane);
}

void far closeInterruptLists(register window *w)
{
	register interruptsData *d = w->data;

	if (w && d) {
		dispose(d->interrupts);
		dispose(d->counts);
	}
}

/* ---- the lines of the two lists */

char * far watchedLine(register int n)
{
	interruptName(scratch, n);
	return scratch;
}

/* TO has the name of a subfunction: adds its time or its calls, the percentage of all, and a bar */
static void near pascal addCount(char *to, window *w, unsigned long time, unsigned long calls, int kind)
{
	int room;
	register char *end;
	register interruptsData *d = w->data;

	room = insideWidth(w) - 1;
	end = to + strlen(to);
	*end++ = ' ';
	if (kind == SHOW_TIME) {
		sprintf(end, "%10s %s \xB3", timeText(time), percentage(time, d->time));
		if (d->mostTime) {
			end += strlen(end);
			room -= end - to;
			if (room > 0)
				fillText(end, TIME_BAR, time * room / d->mostTime);
		}
	} else {
		sprintf(end, "%10ld %s \xB3", calls, percentage(calls, d->calls));
		if (d->mostCalls) {
			end += strlen(end);
			room -= end - to;
			if (room > 0)
				fillText(end, COUNT_BAR, calls * room / d->mostCalls);
		}
	}
}

char * far subfunctionLineText(unsigned n, window far *w)
{
	unsigned long time, calls;
	register interruptEvent *e;
	register interruptsData *d = ((window *)w)->data;

	switch (d->shows) {
	case SHOW_EVENTS:
		e = &recentEvents[eventIndex(n)];
		setmem(scratch, e->level, ' ');
		callName(scratch + e->level, e->number, e->function);
		sprintf(scratch + strlen(scratch), " at %s for ", timeText(e->at));
		strcat(scratch, timeText(e->took));
		break;
	case SHOW_TIME:
	case SHOW_CALLS:
		subfunctionLine(scratch, n, &time, &calls);
		addCount(scratch, (window *)w, time, calls, d->shows);
		break;
	case SHOW_BOTH:
		subfunctionLine(scratch, (n + 1) / 2, &time, &calls);
		addCount(scratch, (window *)w, time, calls, n & 1);
	}
	return scratch;
}

/* how many lines the second pane has */
int far secondSize(window *w)
{
	register interruptsData *d = w->data;
	register int count;

	if (d->shows == SHOW_EVENTS)
		return eventCount;
	count = subfunctionsSeen();
	return d->shows == SHOW_BOTH ? count * 2 : count;
}

/* no interrupt is counted any more, but all stay in the list. Nothing calls it */
void far suspendAllInterrupts(void)
{
	register int i;

	for (i = 0; i < SLOTS; i++)
		interrupts[i].collects = 0;
	changedKind(W_INTERRUPTS);
}

/* ---- the window */

int far pascal openInterruptWindow(place *size)
{
	rectangle frame;
	place *wanted;
	register window *w;
	register interruptsData *d;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (!showKind(W_INTERRUPTS)) {
		if (size)
			wanted = size;
		else
			wanted = &interruptWindowSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &interruptWindowType)) != 0) {
			d = w->data;
			d->shows = SHOW_CALLS;
			selectPane(w, INTERRUPTS_PANE);
			if ((d->interrupts = newFunctionPane((lineText)watchedLine, 0, (lineCounter)interruptsWatched, w)) == 0
			|| (d->counts = newFunctionPane((lineText)subfunctionLineText, 0, (lineCounter)secondSize, w)) == 0)
				return noRoomForWindow(w);
			redraw = 1;
			setCurrentTitle(w, interruptsTitle);
			addWindow(w);
			renewInterruptCounts(w);
			drawWatchedInterrupts(w, PS_ENTER);
		} else
			return 0;
	}
	return 1;
}

void far toggleCollects(register window *w)
{
	register int slot = SELECTED(w);

	interrupts[slot].collects = 1 - interrupts[slot].collects;
	collectionToggled = 1;
}

static void near pascal showChanges(register window *w)
{
	if (w == frontWindow && !menusOpen && !dialogState) {
		drawWatchedInterrupts(w, PS_DRAW);
		showSelected(w);
	} else {
		redraw = 1;
		changeOfKind(w, W_INTERRUPTS);
	}
}

static void near pascal findSums(window *w)
{
	unsigned long time, calls;
	register interruptsData *d = w->data;
	register int n;

	if (getSizeOfList(d->counts) < d->counts->line)
		selectFirst(d->counts);
	d->time = 0;
	d->calls = 0;
	d->mostTime = 0;
	d->mostCalls = 0;
	if (d->shows != SHOW_EVENTS)
		for (n = 1; n <= secondSize(w); n++) {
			subfunctionLine(scratch, n, &time, &calls);
			if (scratch[0]) {
				if (d->mostTime < time)
					d->mostTime = time;
				if (d->mostCalls < calls)
					d->mostCalls = calls;
				d->time += time;
				d->calls += calls;
			}
		}
	staleSums = 0;
}

void far pascal renewInterruptCounts(register window *w)
{
	findSums(w);
	showChanges(w);
}

/* ---- the menu of the interrupts */

int far toggleInterruptCollection(register window *w)
{
	toggleCollects(w);
	changeOfKind(w, W_INTERRUPTS);
	updateScreen(0);
	return 0;
}

int far removeSelected(register window *w)
{
	removeInterrupt(SELECTED(w));
	renewInterruptCounts(w);
	drawWatchedInterrupts(frontWindow, PS_ENTER);
	updateScreen(0);
	return 0;
}

int far deleteAll(register window *w)
{
	removeAllInterrupts();
	explainSettings(w);
	showCountList(w, PS_DRAW);
	drawWatchedInterrupts(w, PS_DRAW);
	drawWatchedInterrupts(w, PS_ENTER);
	return 0;
}

static int far canBeWatched(register int number)
{
	register int *p = forbiddenNumbers;

	do {
		if (*p == number)
			return 0;
	} while (*p++ != TABLE_END);
	return 1;
}

/* 0 when the number is wrong.
   bug (seen by running): four hexadecimal digits from 8000 on are a negative number, which is taken; its low byte is watched
   then */
static int near pascal watchNumber(int number, register window *w)
{
	register interruptsData *d;

	if (number <= 0xFF && canBeWatched(number)) {
		d = w->data;
		wantedKinds.interrupts = 1;
		addInterrupt(number);
		highlightALine(d->interrupts, getSizeOfList(d->interrupts));
		showChanges(w);
		drawWatchedInterrupts(w, PS_ENTER);
		updateScreen(0);
		return 1;
	}
	return 0;
}

int far enterInterruptToAdd(register window *w)
{
	register char *text;

	if (interruptsWatched() == SLOTS)
		showMessage(&errors[TOO_MANY_INTERRUPTS]);
	else if ((text = askText(&headings[ENTER_INTERRUPT], &typedNumbers)) != 0) {
		if (!watchNumber(getHex(text), w))
			showMessage(&errors[BAD_INTERRUPT]);
		dispose(text);
	}
	return 0;
}

char * far offeredInterrupt(register int n, void far *context)
{
	return commonInterrupts[n - 1].name;
}

int far countUsualOnes(void far *context)
{
	return COMMON_INTERRUPTS;
}

void far watchUsualInterrupts(void)
{
	register window *w;

	if (!interruptsWatched()) {
		addInterrupt(INT_VIDEO);
		addInterrupt(INT_KEYS);
		addInterrupt(INT_DOS);
		if ((w = findKind(W_INTERRUPTS)) != 0) {
			showChanges(w);
			updateScreen(0);
		}
	}
}

/* one after the other, until Esc is pressed or there are five */
int far selectCommonInterrupts(register window *w)
{
	register int n;

	for (;;) {
		if (interruptsWatched() == SLOTS) {
			showMessage(&errors[TOO_MANY_INTERRUPTS]);
			break;
		}
		if ((n = pickFromList(&headings[PICK_INTERRUPT], offeredInterrupt, 0, countUsualOnes, 0, 0, FIND_NOTHING)) == 0)
			break;
		watchNumber(commonInterrupts[n - 1].number, w);
	}
	return 0;
}

/* ---- the menu of the counts: what they show */

static void near pascal showOther(register window *w)
{
	renewInterruptCounts(w);
	showCountList(w, PS_ENTER);
	updateScreen(0);
}

int far displayTime(window *w)
{
	DATA(frontWindow)->shows = SHOW_TIME;
	showOther(frontWindow);
	return 1;
}

int far chooseCallCounts(window *w)
{
	DATA(frontWindow)->shows = SHOW_CALLS;
	showOther(frontWindow);
	return 1;
}

int far showTimesAndCalls(window *w)
{
	DATA(frontWindow)->shows = SHOW_BOTH;
	showOther(frontWindow);
	return 1;
}

int far displayRecentCalls(window *w)
{
	DATA(frontWindow)->shows = SHOW_EVENTS;
	showOther(frontWindow);
	return 1;
}

int far whatIsSelected(register window *w)
{
	return DATA(w)->shows;
}

int far selectDisplayMenu(register window *w)
{
	menuCommand command;
	register window *before = menuWindow;

	if ((command = pickItem(&shownMenu, 0)) != 0) {
		menuWindow = before;
		command(w);
	}
	return 1;
}

char * far shownKindText(void)
{
	return shownTexts[DATA(frontWindow)->shows];
}

int far changeSubfunctions(register window *w)
{
	interruptsData *d = w->data;
	int slot = d->interrupts->line - 1;

	interrupts[slot].bySubfunction = 1 - interrupts[slot].bySubfunction;
	showSelected(w);
	drawWatchedInterrupts(w, PS_ENTER);
	updateScreen(0);
	return 0;
}

/* ---- printing */

/* bug (seen by running): in the line of an event the time that it took stands behind "at", and the time when it was behind "for" */
static int far printCount(int n, window *w)
{
	unsigned long time, calls;
	interruptEvent *e;
	int room;
	register char *end;
	register interruptsData *d = w->data;

	room = paperWide();
	switch (d->shows) {
	case SHOW_EVENTS:
		e = &recentEvents[eventIndex(n)];
		setmem(scratch, e->level, ' ');
		sprintf(scratch + e->level, "Int %XH/%XH at %s for ", e->number, e->function, timeText(e->took));
		strcat(scratch, timeText(e->at));
		break;
	case SHOW_TIME:
		subfunctionLine(scratch, n, &time, &calls);
		end = scratch + strlen(scratch);
		sprintf(end, "%10s %s %c", timeText(time), percentage(time, d->time), printedLines[printsGraphics]);
		if (d->mostTime) {
			end += strlen(end);
			room -= end - scratch;
			if (room > 0)
				fillText(end, printedTimeBars[printsGraphics], time * room / d->mostTime);
		}
		break;
	case SHOW_CALLS:
		subfunctionLine(scratch, n, &time, &calls);
		end = scratch + strlen(scratch);
		sprintf(end, "%10ld %s %c", calls, percentage(calls, d->calls), printedLines[printsGraphics]);
		if (d->mostCalls) {
			end += strlen(end);
			room -= end - scratch;
			if (room > 0)
				fillText(end, printedBars[printsGraphics], calls * room / d->mostCalls);
		}
		break;
	case SHOW_BOTH:
		d->shows = SHOW_CALLS;
		printCount(n, w);
		d->shows = SHOW_TIME;
		printCount(n, w);
		d->shows = SHOW_BOTH;
		return 1;
	}
	putALine(scratch);
	return 1;
}

/* bug (seen by running): with SHOW_BOTH the list has two lines for each subfunction, and printCount() prints both for each
   line: behind the last one as many pairs follow, without a name, whose numbers are left over from other work */
void far printInterrupts(window *w)
{
	int count;
	int numbers;
	register int i;
	register interruptsData *d = w->data;

	count = getSizeOfList(d->counts);
	numbers = getSizeOfList(d->interrupts);
	if (numbers || count) {
		printLine("Interrupt call statistics");
		for (i = 1; i <= numbers; i++)
			printLine(watchedLine(i));
		for (i = 1; i <= count; i++)
			printCount(i, w);
		printLine("");
	}
}
