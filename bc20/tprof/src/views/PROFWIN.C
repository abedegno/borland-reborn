/* tprof: ovr079 ovr080 */
/* opts: -mm -O -d -Y -Z */
/* PROFWIN.C: the Execution Profile window. The upper pane has the totals, the lower one a line for each area with its time or its
   calls as a number, in per cent and as a bar. The functions of the panes are in an overlay of their own */
#include "AREALIST.H"
#include "AREAS.H"
#include "COLLECT.H"
#include "COMMANDS.H"
#include "CONFIG.H"
#include "DIALOG.H"
#include "HINTTEXT.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "PRINT.H"
#include "PROFWIN.H"
#include "PROGRAM.H"
#include "RUNNING.H"
#include "SCREEN.H"
#include "SRCWIN.H"
#include "SYMBOLS.H"
#include "SYMLOAD.H"
#include "TEXTS.H"
#include "TIMES.H"

#define HEADING_PANE	1
#define AREAS_PANE	2
#define DATA(w)		((profileData *)(w)->data)
#define LEAST_NAME	16		/* SHOW_BOTH: columns for the names, at least */

/* the texts by SHOW_, SORT_ and FILTER_ */
char *barTexts[] = { "Time", "Counts", "Both" };	/* nothing uses it */
char *displayTexts[] = { "Time", "Counts", "Time and counts", "Time per call", "Longest call", "Module summary" };
char *filterTexts[] = { allText, "Partial", moduleTitle };
char *sortTexts[] = { "Name", "Address", "Frequency" };

int far selectedFilter(window *w);
int far showAllFilter(window *w);
int far pickOneModule(window *w);
int far hideSelectedArea(window *w);
int far chooseProfileDisplay(window *w);
int far showTheFilterMenu(window *w);
char * far filterName(void);
int far gotoSelected(window *w);
int far removeTheLine(window *w);
void far drawProfileTotals(window *w);
void far showTheAreas(window *w, int what);
int far profileKeyPressed(window *w, int key);
int far markArea(window *w, int what);
void far placeThePanes(window *w);
void far disposeProfile(window *w);

extern menuItem filterItems[], profileItems[];
menu filterMenu = { filterItems, selectedFilter, 0, 0, 0, 0 };
menuItem filterItems[] = {
	{ allText, 'A', showAllFilter, 0, 0, 117, 0, 0, MI_CLOSES, HT_PROFILE_ALL },
	{ moduleTitle, 'M', pickOneModule, 0, MF_ASKS, 118, 0, 0, MI_CLOSES, HT_PROFILE_ONE_MODULE },
	{ "Current", 'C', hideSelectedArea, 0, 0, 119, 0, 0, MI_CLOSES, HT_PROFILE_CURRENT },
	{ 0 }
};
menu profileMenu = { profileItems, 0, 0, 0, ML_FIRST, 0 };
menuItem profileItems[] = {
	{ "Display", 'D', chooseProfileDisplay, 0, MF_ASKS, 113, 0, 0, MI_CLOSES, HT_PROFILE_DISPLAY },
	{ "Filter          ", 'F', showTheFilterMenu, filterName, MF_ARROW, 116, 0, 1, MI_SETTING, HT_PROFILE_FILTER },
	{ moduleTitle, 'M', gotoSelected, 0, 0, 213, 0, 0, MI_CLOSES, HT_PROFILE_MODULE },
	{ removeText, 'R', removeTheLine, 0, 0, 115, 0, 0, MI_CLOSES, HT_PROFILE_REMOVE },
	{ 0 }
};
place filterPlace = { 0, 1 }, runPlace = { 0, 2 }, sortPlace = { 31, 2 };
paneType areasPane = { showTheAreas, profileKeyPressed, 0, markArea, &profileMenu, 120 };
paneType totalsPane = { drawProfileTotals };
place leastProfile = { 40, 7 }, usualProfile = { 60, 9 };
windowType profileWindow = { &leastProfile, SET_DATA, WB_SINGLE, placeThePanes, disposeProfile, W_PROFILE, sizeof(profileData) };

char printsBoth;			/* SHOW_BOTH is printed: printOneArea() is called twice for each area */
char staleProfile;			/* the list has to be made anew */
char secondLine;			/* SHOW_BOTH: the line with the time, which has no name */
char lastModeUsed;			/* profileMode of the run whose counts there are (MODE_) */

/* ---- the panes */
#pragma codeseg PROFPANE_TEXT

void far disposeProfile(register window *w)
{
	register profileData *d = w->data;

	if (w && d) {
		dispose(d->lines);
		disposeListAndItems(d->unused);
		disposeList(d->shown);
	}
}

void far drawProfileTotals(register window *w)
{
	char line[82];
	register profileData *d = w->data;

	if (staleProfile)
		collectAreas(w);
	selectPane(w, HEADING_PANE);
	w->attribute = w->colours->text | w->colours->background;
	fillLine(w, 0, ' ');
	fillLine(w, 1, ' ');
	fillLine(w, 2, ' ');
	if (lastModeUsed)
		sprintf(line, " Total time: %-10s     Display: %-15s  Total Ticks: %lu", timeText(totalTime), displayTexts[d->shownAs],
			totalTime);
	else
		sprintf(line, " Total time: %-10s     Display: %-15s", timeText(totalTime), displayTexts[d->shownAs]);
	putText(w, &origin, line);
	sprintf(line, " %% of total: %-3d%%            Filter: %s %s", d->percentShown, filterTexts[d->filter],
		d->filter == FILTER_MODULE ? d->moduleName : noText);
	putText(w, &filterPlace, line);
	sprintf(line, "       Runs: %d of %d", runNumber(), runsWanted);
	putText(w, &runPlace, line);
	sprintf(line, "Sort: %s", sortTexts[d->sortedBy]);
	putText(w, &sortPlace, line);
	showLines(w);
}

void far showTheAreas(register window *w, register int what)
{
	if (staleProfile)
		collectAreas(w);
	selectPane(w, AREAS_PANE);
	showList(w, DATA(w)->lines, what);
}

int far profileKeyPressed(register window *w, register int key)
{
	int answer = 1;

	if (key == K_ENTER)
		gotoSelected(w);
	else if (isDeleteKey(key))
		removeTheLine(w);
	else
		answer = listKey(w, DATA(w)->lines, key);
	return answer;
}

int far markArea(register window *w, register int what)
{
	if (what == PM_SHOW)
		what |= BA_DRAW_VERTICAL;	/* the list pane sees only the vertical bar */
	else if (what & PM_SIDEWAYS)
		return 0;
	return markCurrentItem(w, DATA(w)->lines, what, 0);
}

void far placeThePanes(register window *w)
{
	place size;

	size.column = 0;
	size.row = 3;
	addPane(w, 1, &size, &areasPane);
	addPane(w, 0, 0, &totalsPane);
}

unsigned long far averagePerCall(counter far *c)
{
	if (c->calls) {
		if (lastModeUsed)
			return 100 * c->time / c->calls;
		return c->time / c->calls;
	}
	return 0;
}

/* the line of an area: its name, and one kind of number with a bar */
static void near pascal areaLine(char *to, window *w, area far *a, int shownAs, int scaled)
{
	int room;
	unsigned long most;
	counter far *c;
	unsigned long average;
	register char *end;
	register profileData *d = w->data;

	room = insideWidth(w) - 1;
	c = COUNTER_OF(a);
	if (!secondLine)
		paddedAreaName(to, a);
	end = to + nameWidth;
	*end++ = ' ';
	if (shownAs == SHOW_TIME) {
		sprintf(end, "%10s %s \xB3", timeText(c->time), percentage(c->time, d->time));
		if ((most = scaled ? d->mostTime * d->timeScale / 100 : d->mostTime) != 0) {
			end += strlen(end);
			room -= end - to;
			if (room > 0)
				fillText(end, TIME_BAR, room * c->time / most);
		}
	} else if (shownAs == SHOW_PER_CALL) {
		average = averagePerCall(c);
		sprintf(end, "%10s/call \xB3", lastModeUsed ? longTimeText(average, 2) : timeText(average));
		if ((most = d->mostPerCall) != 0) {
			end += strlen(end);
			room -= end - to;
			if (room > 0)
				fillText(end, TIME_BAR, average * room / most);
		}
	} else if (shownAs == SHOW_LONGEST) {
		sprintf(end, "Hit %-7ld %10s \xB3", c->longestCall, timeText(c->longest));
		if (d->longest) {
			end += strlen(end);
			room -= end - to;
			if (room > 0)
				fillText(end, TIME_BAR, room * c->longest / d->longest);
		}
	} else {
		sprintf(end, "%10ld %s \xB3", c->calls, percentage(c->calls, d->calls));
		if ((most = scaled ? d->mostCalls * d->callScale / 100 : d->mostCalls) != 0) {
			end += strlen(end);
			room -= end - to;
			if (room > 0)
				fillText(end, COUNT_BAR, room * c->calls / most);
		}
	}
}

/* the text of a line of the list, from 1 */
char * far profileLine(int line, window *w)
{
	area far *a;
	int width;
	int module;
	unsigned long time;
	int room;
	register profileData *d = w->data;

	secondLine = 0;
	switch (d->shownAs) {
	case SHOW_TIME:
	case SHOW_COUNTS:
	case SHOW_PER_CALL:
	case SHOW_LONGEST:
		a = areaAtPlace((int)listItem(d->shown, line) - 1);
		areaLine(scratch, w, a, d->shownAs, 0);
		break;
	case SHOW_BOTH:
		width = nameWidth;
		nameWidth = larger(nameWidth, LEAST_NAME);
		if ((secondLine = 1 - line % 2) != 0)
			setmem(scratch, nameWidth, ' ');
		a = areaAtPlace((int)listItem(d->shown, (line + 1) / 2) - 1);
		areaLine(scratch, w, a, 1 - secondLine, 1);
		nameWidth = width;
		break;
	case SHOW_MODULES: {
		register char *end;

		module = (int)listItem(d->shown, line);
		time = ticksForAModule(module);
		room = insideWidth(w) - 1;
		sprintf(scratch, "%-*.*s", nameWidth, nameWidth, moduleNameAt(module));
		end = scratch + nameWidth;
		*end++ = ' ';
		sprintf(end, "%10s %s \xB3", timeText(time), percentage(time, d->time));
		if (d->mostTime) {
			end = end + strlen(end);
			room -= end - scratch;
			if (room > 0)
				fillText(end, TIME_BAR, time * room / d->mostTime);
		}
	}
	}
	return scratch;
}

int far countLines(window *w)
{
	register profileData *d = w->data;
	register int count;

	count = listCount(d->shown);
	return d->shownAs == SHOW_BOTH ? count * 2 : count;
}

void far pascal drawProfilePane(register window *w)
{
	if (w == frontWindow && !dialogState && !menusOpen) {
		showTheAreas(w, PS_DRAW);
		showTheAreas(w, PS_ENTER);
	} else {
		redraw = 1;
		changeOfKind(w, W_PROFILE);
	}
}

void far pascal selectTheAreaNumber(window *w, register int number)
{
	register profileData *d = w->data;

	if (number && d->shownAs != SHOW_MODULES) {
		if (staleProfile)
			collectAreas(w);
		if ((number = findItem(d->shown, (void *)number)) != 0) {
			if (d->shownAs == SHOW_BOTH)
				number = (number - 1) * 2 + 1;
			if (d->lines->line != number) {
				d->lines->top = d->lines->line = number;
				drawProfilePane(w);
			}
		}
	}
}

void far pascal selectAreaInProfile(area far *a)
{
	counter far *c;
	register window *w;

	if (a) {
		c = COUNTER_OF(a);
		if (c->calls || c->time)
			if ((w = openWindowOfKind(W_PROFILE)) != 0)
				selectTheAreaNumber(w, areaNumber(a));
	}
}

#pragma codeseg

/* ---- the window */

int far pascal newProfileWindow(place *size, int areaNumber, int height)
{
	rectangle frame;
	place *wanted;
	place half;
	int rows;
	register window *w;
	register profileData *d;

	if (!hasProgramName()) {
		showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
	if (!showKind(W_PROFILE)) {
		wanted = size ? size : &usualProfile;
		if (height < 0) {
			rows = heightOf(&ownScreen);
			half.column = 79;
			half.row = rows / 2 - (rows % 2 ? 3 : 4);
			wanted = &half;
		}
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &profileWindow)) != 0) {
			d = w->data;
			d->shown = newList(0);
			d->lines = newFunctionPane((lineText)profileLine, 0, (lineCounter)countLines, w);
			d->filter = FILTER_ALL;
			d->sortedBy = SORT_FREQUENCY;
			d->shownAs = SHOW_TIME;
			redraw = 1;
			setCurrentTitle(w, profileWindowTitle);
			addWindow(w);
			changePane(w, AREAS_PANE);
		} else
			return 0;
	}
	refreshWholeProfile(frontWindow);
	selectTheAreaNumber(frontWindow, areaNumber);
	return 1;
}

int far openProfileWindow(register place *size)
{
	return newProfileWindow(size, 0, 0);
}

/* ---- "Filter" */

int far showAllFilter(register window *w)
{
	profileData *d = w->data;		/* match: with `register' the two get each other's register */

	d->filter = FILTER_ALL;
	refreshWholeProfile(w);
	return 1;
}

int far pickOneModule(register window *w)
{
	int module;
	register profileData *d = w->data;

	if ((module = pickModuleToUse()) > 0) {
		d->filter = FILTER_MODULE;
		d->module = module;
		assignString(&d->moduleName, moduleNameAt(module));
		refreshWholeProfile(w);
		return 1;
	}
	return 0;
}

/* SHOW_BOTH: the kind of bar that would be shorter gets a scale, so that both can be compared */
static void near pascal findScales(register profileData *d)
{
	int time;
	register int calls;

	d->timeScale = 100;
	d->callScale = 100;
	if (d->mostTime && d->mostCalls) {
		time = d->time ? 100 * d->mostTime / d->time : 100;
		calls = d->calls ? 100 * d->mostCalls / d->calls : 100;
		if (time > calls) {
			if (calls)
				d->callScale = time * 100 / calls;
		} else if (time)
			d->timeScale = calls * 100 / time;
	}
}

int far keepMaxima(int number, register window *w)
{
	area far *a;
	counter far *c;
	register profileData *d = w->data;

	a = areaAtPlace(number - 1);
	if (a) {
		c = COUNTER_OF(a);
		if (c->time > d->mostTime)
			d->mostTime = c->time;
		if (c->calls > d->mostCalls)
			d->mostCalls = c->calls;
	}
	return 1;
}

static area far * far selectedArea(register window *w)
{
	register profileData *d = w->data;

	if (listCount(d->shown) && d->shownAs != SHOW_MODULES) {
		if (d->shownAs == SHOW_BOTH)
			return areaAtPlace((int)listItem(d->shown, (d->lines->line + 1) / 2) - 1);
		return areaAtPlace((int)listItem(d->shown, d->lines->line) - 1);
	}
	return 0;
}

/* "Current": takes the selected area out of the list.
   bug (seen by running): with SHOW_BOTH there are two lines for each area, but the line's number is used as that of the
   item, so another area goes.
   bugs (read, not run): it can also be none; and mostPerCall and longest stay as they were */
int far hideSelectedArea(register window *w)
{
	area far *a;
	counter far *c;
	void *item;
	register profileData *d = w->data;

	if ((a = selectedArea(w)) != 0) {
		c = COUNTER_OF(a);
		item = listItem(d->shown, d->lines->line);
		a->hidden = 1;
		if (d->filter == FILTER_ALL)
			d->filter = FILTER_PARTIAL;
		removeItem(d->shown, item);
		d->time -= c->time;
		d->calls -= c->calls;
		d->mostTime = 0;
		d->mostCalls = 0;
		forEach(d->shown, (visitor)keepMaxima, w);
		findScales(d);
		drawProfilePane(w);
	}
	return 1;
}

/* runs a menu that belongs to an item of the local menu */
int far doLocalMenu(register menu *m)
{
	menuCommand command;
	register window *before = menuWindow;

	if ((command = pickItem(m, 0)) != 0) {
		menuWindow = before;
		command(frontWindow);
		return 1;
	}
	return 0;
}

int far showTheFilterMenu(window *w)
{
	return doLocalMenu(&filterMenu);
}

char * far filterName(void)
{
	return filterTexts[DATA(frontWindow)->filter];
}

/* ---- the selected area */

int far removeTheLine(register window *w)
{
	area far *a;
	address at;

	if ((a = selectedArea(w)) != 0) {
		at = a->at;
		redraw = 1;
		staleProfile = 1;
		setArea(&at, -1, SA_REMOVE);
		dropArea(a);
		redrawAreas();
		updateScreen(0);
	}
	return 0;
}

int far pascal selectedAreaAddress(register window *w, register address *to)
{
	area far *a;

	a = selectedArea(w);
	if (a) {
		*to = a->at;
		return 1;
	}
	return 0;
}

/* "Module": shows the source of the area */
int far gotoSelected(register window *w)
{
	area far *a;

	a = selectedArea(w);
	if (a)
		inspectAreaCode(a);
	else
		shortBeep();
	return 0;
}

/* ---- the order of the lines. A and B point to numbers from 1 */
typedef int (far *comparer)(void *a, void *b);
#define AREA(n)		areaAtPlace(*(n) - 1)
#define GREATEST_FIRST(a, b)	((a) == (b) ? 0 : (a) > (b) ? -1 : 1)

int far compareTheByName(register int *a, register int *b)
{
	return compareTwoNames(AREA(a), AREA(b));
}

int far compareThePlaces(register int *a, register int *b)
{
	return compareFarAddresses((address far *)AREA(a), (address far *)AREA(b));
}

int far orderTheTimes(register int *a, register int *b)
{
	unsigned long timeA, timeB;

	timeA = runCounters[AREA(a)->counter].time;
	timeB = runCounters[AREA(b)->counter].time;
	return GREATEST_FIRST(timeA, timeB);
}

int far compareLongestCalls(register int *a, register int *b)
{
	unsigned long timeA, timeB;

	timeA = runCounters[AREA(a)->counter].longest;
	timeB = runCounters[AREA(b)->counter].longest;
	return GREATEST_FIRST(timeA, timeB);
}

int far compareAveragePerCall(register int *a, register int *b)
{
	area far *x;
	unsigned long timeA, timeB;
	counter far *c;

	x = AREA(a);
	timeA = timeB = 0;
	if (x) {
		c = COUNTER_OF(x);
		if (c->calls) {
			timeA = c->time;
			if (lastModeUsed)
				timeA *= 100;
			timeA /= c->calls;
		}
	}
	x = AREA(b);
	if (x) {
		c = COUNTER_OF(x);
		if (c->calls) {
			timeB = c->time;
			if (lastModeUsed)
				timeB *= 100;
			timeB /= c->calls;
		}
	}
	return GREATEST_FIRST(timeA, timeB);
}

int far orderByCalls(register int *a, register int *b)
{
	unsigned long callsA, callsB;

	callsA = runCounters[AREA(a)->counter].calls;
	callsB = runCounters[AREA(b)->counter].calls;
	return GREATEST_FIRST(callsA, callsB);
}

int far compareByName(register int *a, register int *b)
{
	return compareModule(a, b);
}

int far compareByNumber(register int *a, register int *b)
{
	return *a - *b;
}

int far sortModulesTimes(register int *a, register int *b)
{
	long difference;

	difference = ticksForAModule(*b) - ticksForAModule(*a);
	return difference == 0 ? 0 : difference < 0 ? -1 : 1;
}

/* SORT_FREQUENCY */
comparer countOrder = (comparer)orderByCalls, averageOrder = (comparer)compareAveragePerCall,
	longestOrder = (comparer)compareLongestCalls, timeOrder = (comparer)orderTheTimes;

/* makes the list of what is shown, and the sums and greatest numbers of it.
   bugs (seen by running): the last module is left out of the module summary; and the areas that "Current" has hidden come back with
   FILTER_PARTIAL, because nothing looks at `hidden'; and 100 * time is more than a long can hold when TIME is above
   42,949,672 ticks, which in active mode are 36 seconds: percentShown is too small then, 19 instead of 99 after 45 seconds.
   bug (read, not run): findScales() has the same fault */
void far pascal collectAreas(window *w)
{
	unsigned long allTime = 0;		/* nothing uses it */
	comparer compare;
	area far *selected;
	register profileData *d = w->data;
	register int i;

	compare = 0;
	selected = selectedArea(w);
	d->shown->room = d->shown->count = 0;
	dispose(d->shown->items);
	d->shown->items = 0;
	d->time = 0;
	d->calls = 0;
	d->mostTime = 0;
	d->mostCalls = 0;
	d->mostPerCall = 0;
	d->longest = 0;
	if (d->shownAs == SHOW_MODULES) {
		for (i = 1; i < headerOfSymbols.modules; i++) {
			unsigned long time;

			time = ticksForAModule(i);
			d->time += time;
			addItem(d->shown, (void *)i);
			if (d->mostTime < time)
				d->mostTime = time;
		}
	} else {
		for (i = 0; i < areaTotal; i++) {
			area far *a;
			unsigned long average;
			char wanted;
			counter far *c;

			a = areaAtPlace(i);
			wanted = 1;
			c = COUNTER_OF(a);
			allTime += c->time;
			if (c->time > d->mostTime)
				d->mostTime = c->time;
			if (c->calls > d->mostCalls)
				d->mostCalls = c->calls;
			if (c->longest > d->longest)
				d->longest = c->longest;
			if ((average = averagePerCall(c)) != 0 && d->mostPerCall < average)
				d->mostPerCall = average;
			if (d->filter == FILTER_MODULE && a->module != d->module) {
				a->hidden = 1;
				wanted = 0;
			} else if (d->filter == FILTER_ALL)
				a->hidden = 0;
			switch (d->shownAs) {
			case SHOW_TIME:
			case SHOW_PER_CALL:
			case SHOW_LONGEST:
				if (!c->time)
					wanted = 0;
				break;
			case SHOW_COUNTS:
				if (!c->calls)
					wanted = 0;
				break;
			case SHOW_BOTH:
				if (!c->time && !c->calls)
					wanted = 0;
			}
			if (wanted) {
				d->time += c->time;
				d->calls += c->calls;
				addItem(d->shown, (void *)(i + 1));
			}
		}
	}
	d->percentShown = totalTime == 0 ? 100 : 100 * d->time / totalTime;
	findScales(d);
	if (d->shownAs == SHOW_MODULES)
		switch (d->sortedBy) {
		case SORT_NAME:
			compare = (comparer)compareByName;
			break;
		case SORT_ADDRESS:
			compare = (comparer)compareByNumber;
			break;
		case SORT_FREQUENCY:
			compare = (comparer)sortModulesTimes;
		}
	else
		switch (d->sortedBy) {
		case SORT_NAME:
			compare = (comparer)compareTheByName;
			break;
		case SORT_ADDRESS:
			compare = (comparer)compareThePlaces;
			break;
		case SORT_FREQUENCY:
			compare = d->shownAs == SHOW_COUNTS ? countOrder : d->shownAs == SHOW_PER_CALL ? averageOrder
				: d->shownAs == SHOW_LONGEST ? longestOrder : timeOrder;
		}
	quickSort(d->shown->items, d->shown->count, sizeof(int), compare);
	staleProfile = 0;
	if (selected)
		selectAreaInProfile(selected);
	else
		selectFirst(d->lines);
}

void far refreshWholeProfile(register window *w)
{
	collectAreas(w);
	if (w == frontWindow && !dialogState && !menusOpen)
		drawProfileTotals(w);
	else
		redraw = 1;
	drawProfilePane(w);
}

/* ---- printing */

/* the bars, in areaLine() and here.
   bug (seen by running): with 40 columns of room, time * room is more than a long can hold above 107,374,182 ticks, 90
   seconds in active mode, and the bar is too short then. That was seen in the window; what is printed here was only read */

/* bug (read, not run): with SHOW_MODULES the list has numbers of modules, but the name of the area with that number is printed, or
   blanks, without a time */
int far printOneArea(int number, window *w)
{
	area far *a;
	int width;
	int room;
	unsigned long most;
	unsigned long average;
	counter far *c;
	char line[PRINTED_LINE];
	register char *end;
	register profileData *d = w->data;

	room = paperWide();
	a = areaAtPlace(number - 1);
	c = COUNTER_OF(a);
	if (!printsBoth || d->shownAs == SHOW_COUNTS) {
		paddedAreaName(line, a);
		end = line + strlen(line);
		*end++ = ' ';
	} else {
		int n;

		for (n = nameWidth + 1, end = line; n--; )
			*end++ = ' ';
	}
	switch (d->shownAs) {
	case SHOW_TIME:
		sprintf(end, "%10s %s %c", timeText(c->time), percentage(c->time, d->time), printedLines[printsGraphics]);
		if ((most = printsBoth ? d->mostTime * d->timeScale / 100 : d->mostTime) != 0) {
			end += strlen(end);
			room -= end - line;
			if (room > 0)
				fillText(end, printedTimeBars[printsGraphics], room * c->time / most);
		}
		break;
	case SHOW_COUNTS:
		sprintf(end, "%10ld %s %c", c->calls, percentage(c->calls, d->calls), printedLines[printsGraphics]);
		if ((most = printsBoth ? d->mostCalls * d->callScale / 100 : d->mostCalls) != 0) {
			end += strlen(end);
			room -= end - line;
			if (room > 0)
				fillText(end, printedBars[printsGraphics], room * c->calls / most);
		}
		break;
	case SHOW_LONGEST:
		sprintf(end, "Hit %-7ld %10s %c", c->longestCall, timeText(c->longest), printedLines[printsGraphics]);
		if (d->longest) {
			end += strlen(end);
			room -= end - line;
			if (room > 0)
				fillText(end, printedTimeBars[printsGraphics], room * c->longest / d->longest);
		}
		break;
	case SHOW_PER_CALL:
		average = averagePerCall(c);
		sprintf(end, "%10s/call %c", lastModeUsed ? longTimeText(average, 2) : timeText(average), printedLines[printsGraphics]);
		if ((most = d->mostPerCall) != 0) {
			end += strlen(end);
			room -= end - line;
			if (room > 0)
				fillText(end, printedTimeBars[printsGraphics], average * room / most);
		}
		break;
	case SHOW_BOTH:
		width = nameWidth;
		nameWidth = larger(nameWidth, LEAST_NAME);
		printsBoth = 1;
		d->shownAs = SHOW_COUNTS;
		printOneArea(number, w);
		d->shownAs = SHOW_TIME;
		printOneArea(number, w);
		printsBoth = 0;
		nameWidth = width;
		d->shownAs = SHOW_BOTH;
		return 1;
	}
	putALine(line);
	return 1;
}

/* bug (read, not run): with FILTER_PARTIAL moduleName is printed, too, which is 0 or the name of a module chosen before */
void far printTheWindow(register window *w)
{
	char timeBar, countBar;
	register profileData *d = w->data;

	timeBar = printedTimeBars[printsGraphics];
	countBar = printedBars[printsGraphics];
	if (listCount(d->shown)) {
		printLine(profileWindowTitle);
		if (profileMode)
			printLine("Total time: %-10s  Total Ticks: %ld", timeText(totalTime), totalTime);
		else
			printLine("Total time: %-10s", timeText(totalTime));
		printLine("%% of total: %-3d%%", d->percentShown);
		printLine("       Run: %d of %d", runNumber(), runsWanted);
		printLine("");
		printLine("    Filter: %s %s", filterTexts[d->filter], d->filter == FILTER_ALL ? "" : d->moduleName);
		printLine("      Show: %s", displayTexts[d->shownAs]);
		if (d->shownAs == SHOW_BOTH)
			printLine("      Sort: %s       Pass count: %c%c%c   Time: %c%c%c", sortTexts[d->sortedBy], countBar, countBar,
				countBar, timeBar, timeBar, timeBar);
		else
			printLine("      Sort: %s", sortTexts[d->sortedBy]);
		printLine("");
		forEach(d->shown, (visitor)printOneArea, w);
	}
}

/* the item that the menu "Filter" begins with */
int far selectedFilter(register window *w)
{
	return DATA(w)->filter;
}

/* ---- "Display options" */
#define ITEM_DISPLAY	1
#define ITEM_SORT	8
#define ITEM_OK		11

extern dialogItem profileOptionItems[];
dialog profileOptions = { { 0, 0 }, { 48, 8 }, 1, 0, 0, ITEM_DISPLAY, "Display options", profileOptionItems };
dialogItem profileOptionItems[] = {
	{ DI_TEXT, { 1, 0 }, { 15, 6 }, BOX, "Display" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Time", 'T', { 0 }, 111, HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Counts", 'C', { 0 }, 111, HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Both", 'B', { 0 }, 111, HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Per Call", 'P', { 0 }, 111, HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Longest", 'L', { 0 }, 111, HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Modules", 'M', { 0 }, 111, HT_PROFILE_STATISTICS },
	{ DI_TEXT, { 19, 0 }, { 15, 3 }, BOX, "Sort" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Name", 'N', { 0 }, 112, HT_PROFILE_SORT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Address", 'A', { 0 }, 112, HT_PROFILE_SORT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Frequency", 'F', { 0 }, 112, HT_PROFILE_SORT },
	{ DI_BUTTON, { 38, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 38, 3 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 38, 5 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 121, HT_HELP },
	{ DI_END }
};

int far displayOrderEvent(register dialog *d, int item, int event)
{
	int which;
	int changed;
	register profileData *p = DATA(frontWindow);

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_DISPLAY, p->shownAs);
		selectRadioButton(d, ITEM_SORT, p->sortedBy);
		d->first = p->shownAs + ITEM_DISPLAY;
		break;
	case DE_DONE:
		if (item == ITEM_OK) {
			changed = 0;
			if ((which = whichIsOn(d, ITEM_DISPLAY)) != p->shownAs) {
				p->shownAs = which;
				changed = 1;
			}
			if ((which = whichIsOn(d, ITEM_SORT)) != p->sortedBy) {
				p->sortedBy = which;
				changed = 1;
			}
			if (changed) {
				staleProfile = 1;
				redraw = 1;
				changeOfKind(frontWindow, W_PROFILE);
			}
		}
	}
	return 0;
}

int far chooseProfileDisplay(window *w)
{
	return runDialogBox(&profileOptions, (dialogHandler)displayOrderEvent, 0);
}
