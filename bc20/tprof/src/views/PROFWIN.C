/* tprof: ovr079 ovr080 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr088 ovr089 */
/* tprofw bc30: seg011_0000 */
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
#ifdef BC30
#include "MSGCOUNT.H"
#endif
#include "PRINT.H"
#define IN_PROFWIN		/* match: the functions get their stubs in the order of the first declarations */
#include "PROFWIN.H"
#include "PROGRAM.H"
#include "RUNNING.H"
#include "SCREEN.H"
#include "SRCWIN.H"
#include "SYMBOLS.H"
#include "SYMLOAD.H"
#include "TEXTS.H"
#include "TIMES.H"
#include "TOOLS.H"

#define HEADING_PANE	1
#define AREAS_PANE	2
#define DATA(w)		((profileData *)(w)->data)
#define LEAST_NAME	16		/* SHOW_BOTH: columns for the names, at least */

/* the texts by SHOW_, SORT_ and FILTER_ */
char *barTexts[] = { "Time", "Counts", "Both" };	/* nothing uses it */
char *displayTexts[] = { "Time", "Counts", "Time and counts", "Time per call", "Longest call", "Module summary" };
#ifdef BC30
char *messageTexts[] = { "Message time", "Message counts", "Message time & counts", "Time per message", "Longest message" };
#endif
char *filterTexts[] = { allText, "Partial", moduleTitle };
char *sortTexts[] = { "Name", "Address", "Frequency" };

#ifndef BC30
int far selectedFilter(window *w);
#endif
#ifdef BC30
int far pascal compareModule(unsigned far *a, unsigned far *b);		/* SYMLOAD.C: the order of the names of two modules */
#endif
int far showAllFilter(window *w);
int far pickOneModule(window *w);
int far hideSelectedArea(window *w);
int far chooseProfileDisplay(window *w);
int far showTheFilterMenu(window *w);
char * far filterName(void);
void far pascal collectAreas(window *w);	/* makes the list anew */
#ifdef BC30
char * far pascal displayName(profileData *d);
#endif

int far gotoSelected(window *w);
int far removeTheLine(window *w);
#ifdef BC30
int far positionAtSelected(window *w);
#endif
void far disposeProfile(window *w);
void far drawProfileTotals(window *w);
void far showTheAreas(window *w, int what);
#ifdef BC30
area far * far selectedArea(window *w);		/* 0 when no area is selected */
#endif
int far profileKeyPressed(window *w, int key);
int far markArea(window *w, int what);
void far placeThePanes(window *w);
unsigned long far averagePerCall(counter far *c);	/* in modes with a sampling timer, in hundredths of a tick */
#ifdef BC30
void far nameTheCounter(char *to, counter far *c);
#endif
char * far profileLine(int line, window *w);
int far countLines(window *w);
void far pascal drawProfilePane(window *w);

extern menuItem MENU_FAR filterItems[], MENU_FAR profileItems[];
menu MENU_FAR filterMenu = { filterItems, BY_VERSION(selectedFilter, 0), 0, 0, 0, 0 };
menuItem MENU_FAR filterItems[] = {
	{ allText, 'A', showAllFilter, 0, 0, BY_VERSION(117, 121), 0, 0, MI_CLOSES, HT_PROFILE_ALL },
	{ moduleTitle, 'M', pickOneModule, 0, MF_ASKS, BY_VERSION(118, 122), 0, 0, MI_CLOSES, HT_PROFILE_ONE_MODULE },
	{ "Current", 'C', hideSelectedArea, 0, 0, BY_VERSION(119, 123), 0, 0, MI_CLOSES, HT_PROFILE_CURRENT },
	{ 0 }
};
menu MENU_FAR profileMenu = { profileItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR profileItems[] = {
	{ "Display", 'D', chooseProfileDisplay, 0, MF_ASKS, BY_VERSION(113, 117), 0, 0, MI_CLOSES, HT_PROFILE_DISPLAY },
	{ "Filter          ", 'F', showTheFilterMenu, filterName, MF_ARROW, BY_VERSION(116, 120), 0, 1, MI_SETTING, HT_PROFILE_FILTER },
	{ moduleTitle, 'M', gotoSelected, 0, 0, BY_VERSION(213, 220), 0, 0, MI_CLOSES, HT_PROFILE_MODULE },
#ifdef BC30
	{ "Position", 'P', positionAtSelected, 0, 0, 426, 0, 0, MI_CLOSES, HT_COVERAGE_MODULE },
#endif
	{ removeText, 'R', removeTheLine, 0, 0, BY_VERSION(115, 119), 0, 0, MI_CLOSES, HT_PROFILE_REMOVE },
	{ 0 }
};
place filterPlace = { 0, 1 }, runPlace = { 0, 2 }, sortPlace = { 31, 2 };
paneType areasPane = { showTheAreas, profileKeyPressed, 0, markArea, &profileMenu, CLICK_AND_HELP(0, BY_VERSION(120, 124)) };
paneType totalsPane = { drawProfileTotals };
place leastProfile = { 40, 7 }, usualProfile = { 60, 9 };
windowType profileWindow = { &leastProfile, SET_DATA, WB_SINGLE, placeThePanes, disposeProfile, W_PROFILE, sizeof(profileData) };

char staleProfile;			/* the list has to be made anew */
char secondLine;			/* SHOW_BOTH: the line with the time, which has no name */
char printsBoth;			/* SHOW_BOTH is printed: printOneArea() is called twice for each area */
char lastModeUsed;			/* profileMode of the run whose counts there are (MODE_) */

#ifndef TDW
#pragma codeseg
#endif

#ifdef BC30
char * far pascal displayName(profileData *d)
{
	return (d->messages == 0 ? displayTexts : messageTexts)[d->shownAs];
}
#endif

#ifndef TDW
#pragma codeseg PROFPANE_TEXT
#endif

/* ---- the panes */

void far disposeProfile(window *w)
{
	profileData *d = w->data;

	if (w && d) {
		dispose(d->lines);
		disposeListAndItems(d->unused);
		disposeList(d->shown);
	}
}

void far drawProfileTotals(window *w)
{
	char line[82];
	profileData *d = w->data;

	if (staleProfile)
		collectAreas(w);
	selectPane(w, HEADING_PANE);
	w->attribute = w->colours->text | w->colours->background;
	fillLine(w, 0, ' ');
	fillLine(w, 1, ' ');
	fillLine(w, 2, ' ');
#ifdef BC30
	if (lastModeUsed)
		sprintf(line, " Total time: %-10s     Display: %-21s  Total Ticks: %lu", timeText(totalTime), displayName(d), totalTime);
	else
		sprintf(line, " Total time: %-10s     Display: %-21s", timeText(totalTime), displayName(d));
#else
	if (lastModeUsed)
		sprintf(line, " Total time: %-10s     Display: %-15s  Total Ticks: %lu", timeText(totalTime), displayTexts[d->shownAs],
			totalTime);
	else
		sprintf(line, " Total time: %-10s     Display: %-15s", timeText(totalTime), displayTexts[d->shownAs]);
#endif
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

void far showTheAreas(window *w, int what)
{
	if (staleProfile)
		collectAreas(w);
	selectPane(w, AREAS_PANE);
	showList(w, DATA(w)->lines, what);
}

#ifdef BC30
area far * far selectedArea(window *w)
{
	profileData *d = w->data;
	int number;

	if (listCount(d->shown) && d->shownAs != SHOW_MODULES) {
		number = (int)listItem(d->shown, d->shownAs == SHOW_BOTH ? (d->lines->line + 1) / 2 : d->lines->line) - 1;
		if (number >= areaTotal)		/* the counter of a message */
			number = AREA_OF_MESSAGE(&runCounters[number]);
		return areaAtPlace(number);
	}
	return 0;
}

/* "Module": shows the source of the area */
int far gotoSelected(window *w)
{
	area far *a;

	a = selectedArea(w);
	if (a)
		inspectAreaCode(a);
	else
		shortBeep();
	return 0;
}

/* "Position": the same in the Module window, if there is one, but this window stays in front */
int far positionAtSelected(window *w)
{
	area far *a;
	window *module;
	window *before;

	a = selectedArea(w);
	if (a) {
		before = frontWindow;
		if ((module = findKind(W_MODULE)) != 0) {
			inspectAreaCode(a);
			bringToFront(before);
		}
	} else
		shortBeep();
	return 0;
}

int far removeTheLine(window *w)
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
#endif

int far profileKeyPressed(window *w, int key)
{
	int answer = 1;

	if (key == K_ENTER)
		gotoSelected(w);
#ifdef BC30
	else if (key == K_SPACE)
		positionAtSelected(w);
#endif
	else if (isDeleteKey(key))
		removeTheLine(w);
	else
		answer = listKey(w, DATA(w)->lines, key);
	return answer;
}

int far markArea(window *w, int what)
{
	if (what == PM_SHOW)
		what |= BA_DRAW_VERTICAL;	/* the list pane sees only the vertical bar */
	else if (what & PM_SIDEWAYS)
		return 0;
	return markCurrentItem(w, DATA(w)->lines, what, 0);
}

void far placeThePanes(window *w)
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

#ifdef BC30
/* the name of the counter of a message: that of its window procedure, and the message in brackets instead of the blanks after it */
void far nameTheCounter(char *to, counter far *c)
{
	area far *a;
	char *end;

	a = areaAtPlace(AREA_OF_MESSAGE(c));
	paddedAreaName(to, a);
	if ((end = strchr(to, ' ')) != 0) {
		nameTheMessage(end, MESSAGE_OF(c));
		end = to + strlen(to);
		while (to + nameWidth > end)
			*end++ = ' ';
	}
}

#endif
/* the line of an area: its name, and one kind of number with a bar */
#ifdef BC30
static void near pascal areaLine(char *to, window *w, int number, int shownAs, int scaled)
#else
static void near pascal areaLine(char *to, window *w, area far *a, int shownAs, int scaled)
#endif
{
#ifdef BC30
	profileData *d = w->data;
	int room;
	unsigned long most;
	counter far *c;
	char *end;

	room = insideWidth(w) - 1;
	if (d->messages == 0) {
		area far *a;

		c = COUNTER_OF(a = areaAtPlace(number));
		if (!secondLine)
			paddedAreaName(to, a);
	} else {
		c = &runCounters[number];
		if (!secondLine)
			nameTheCounter(to, c);
	}
#else
	int room;
	unsigned long most;
	counter far *c;
	unsigned long average;
	char *end;
	profileData *d = w->data;

	room = insideWidth(w) - 1;
	c = COUNTER_OF(a);
	if (!secondLine)
		paddedAreaName(to, a);
#endif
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
#ifdef BC30
		unsigned long average;

#endif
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
#ifdef BC30
	int width;
	int module;
	unsigned long time;
	int room;
#else
	area far *a;
	int width;
	int module;
	unsigned long time;
	int room;
#endif
	profileData *d = w->data;

	secondLine = 0;
	switch (d->shownAs) {
	case SHOW_TIME:
	case SHOW_COUNTS:
	case SHOW_PER_CALL:
	case SHOW_LONGEST:
#ifdef BC30
		areaLine(scratch, w, (int)listItem(d->shown, line) - 1, d->shownAs, 0);
#else
		a = areaAtPlace((int)listItem(d->shown, line) - 1);
		areaLine(scratch, w, a, d->shownAs, 0);
#endif
		break;
	case SHOW_BOTH:
		width = nameWidth;
		nameWidth = larger(nameWidth, LEAST_NAME);
		if ((secondLine = 1 - line % 2) != 0)
			setmem(scratch, nameWidth, ' ');
#ifdef BC30
		areaLine(scratch, w, (int)listItem(d->shown, (line + 1) / 2) - 1, 1 - secondLine, 1);
#else
		a = areaAtPlace((int)listItem(d->shown, (line + 1) / 2) - 1);
		areaLine(scratch, w, a, 1 - secondLine, 1);
#endif
		nameWidth = width;
		break;
	case SHOW_MODULES: {
		char *end;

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
		break;
	}
	}
	return scratch;
}

int far countLines(window *w)
{
	profileData *d = w->data;
	int count;

	count = listCount(d->shown);
	return d->shownAs == SHOW_BOTH ? count * 2 : count;
}

void far pascal drawProfilePane(window *w)
{
	if (w == frontWindow && !dialogState && !menusOpen) {
		showTheAreas(w, PS_DRAW);
		showTheAreas(w, PS_ENTER);
	} else {
		redraw = 1;
		changeOfKind(w, W_PROFILE);
	}
}

void far pascal selectTheAreaNumber(window *w, int number)
{
	profileData *d = w->data;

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
	window *w;
	counter far *c;

	if (a) {
		c = COUNTER_OF(a);
		if (c->calls || c->time)
			if ((w = openWindowOfKind(W_PROFILE)) != 0)
				selectTheAreaNumber(w, areaNumber(a));
	}
}

#ifndef TDW
#pragma codeseg
#endif

/* ---- the window */

int far pascal newProfileWindow(place *size, int areaNumber, int height)
{
	rectangle frame;
	place *wanted;
	place half;
	int rows;
	window *w;
	profileData *d;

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
			d->lines = NEW_LINES(profileLine, countLines, w);
			d->filter = FILTER_ALL;
			d->sortedBy = SORT_FREQUENCY;
			d->shownAs = SHOW_TIME;
#ifdef BC30
			d->messages = 0;
#endif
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

int far openProfileWindow(place *size)
{
	return newProfileWindow(size, 0, 0);
}

/* ---- "Filter" */

#ifdef BC30
static void far showHiddenAreas(void)
{
	unsigned i;

	for (i = 0; i < areaTotal; i++)
		HIDDEN(areaAtPlace(i)) = 0;
}

#endif
int far showAllFilter(window *w)
{
	profileData *d = w->data;		/* match: with `register' the two get each other's register */

	d->filter = FILTER_ALL;
#ifdef BC30
	showHiddenAreas();
#endif
	refreshWholeProfile(w);
	return 1;
}

int far pickOneModule(window *w)
{
	int module;
	profileData *d = w->data;

	if ((module = pickModuleToUse()) > 0) {
#ifdef BC30
		if (d->filter == FILTER_MODULE)
			showHiddenAreas();		/* those of the module before */
#endif
		d->filter = FILTER_MODULE;
		d->module = module;
		assignString(&d->moduleName, moduleNameAt(module));
		refreshWholeProfile(w);
		return 1;
	}
	return 0;
}

/* SHOW_BOTH: the kind of bar that would be shorter gets a scale, so that both can be compared */
static void near pascal findScales(profileData *d)
{
	int time;
	int calls;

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

int far keepMaxima(int number, window *w)
{
	area far *a;
	counter far *c;
	profileData *d = w->data;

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

#ifndef BC30
static area far * far selectedArea(window *w)
{
	profileData *d = w->data;

	if (listCount(d->shown) && d->shownAs != SHOW_MODULES) {
		if (d->shownAs == SHOW_BOTH)
			return areaAtPlace((int)listItem(d->shown, (d->lines->line + 1) / 2) - 1);
		return areaAtPlace((int)listItem(d->shown, d->lines->line) - 1);
	}
	return 0;
}
#endif

/* "Current": takes the selected area out of the list.
   bug (seen by running): with SHOW_BOTH there are two lines for each area, but the line's number is used as that of the
   item, so another area goes.
   bugs (read, not run): it can also be none; and mostPerCall and longest stay as they were */
int far hideSelectedArea(window *w)
{
	area far *a;
	counter far *c;
	void *item;
	profileData *d = w->data;

	if ((a = selectedArea(w)) != 0) {
		c = COUNTER_OF(a);
		item = listItem(d->shown, d->lines->line);
		HIDDEN(a) = 1;
		if (d->filter == FILTER_ALL)
			d->filter = FILTER_PARTIAL;
		removeItem(d->shown, item);
		d->time -= c->time;
		d->calls -= c->calls;
		d->mostTime = 0;
		d->mostCalls = 0;
#ifdef BC30
		d->percentShown = totalTime == 0 ? 100 : 100 * d->time / totalTime;
#endif
		forEach(d->shown, (visitor)keepMaxima, w);
		findScales(d);
#ifdef BC30
		drawProfileTotals(w);
#endif
		drawProfilePane(w);
	}
	return 1;
}

/* runs a menu that belongs to an item of the local menu */
int far doLocalMenu(menu MENU_FAR *m)
{
	menuCommand command;
	window *before = menuWindow;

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

#ifndef BC30
int far removeTheLine(window *w)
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
#endif

int far pascal selectedAreaAddress(window *w, address *to)
{
	area far *a;

	a = selectedArea(w);
	if (a) {
		*to = a->at;
		return 1;
	}
	return 0;
}

#ifndef BC30
/* "Module": shows the source of the area */
int far gotoSelected(window *w)
{
	area far *a;

	a = selectedArea(w);
	if (a)
		inspectAreaCode(a);
	else
		shortBeep();
	return 0;
}
#endif

/* ---- the order of the lines. A and B point to numbers from 1 */
typedef int (far *comparer)(int *a, int *b);
#define AREA(n)		areaAtPlace(*(n) - 1)
#define GREATEST_FIRST(a, b)	((a) == (b) ? 0 : (a) > (b) ? -1 : 1)

#ifdef BC30
/* with `messages' A and B point to numbers of counters from 1 */
#define COUNTER(n)	runCounters[*(n) - 1]

/* bug (read, not run): SORT_NAME gives the order of the counters, the last first */
int far compareMessages(int *a, int *b)
{
	return GREATEST_FIRST(*a, *b);
}

int far compareMessagePlaces(int *a, int *b)
{
	return compareFarAddresses((address far *)&COUNTER(a), (address far *)&COUNTER(b));
}

int far orderMessageTimes(int *a, int *b)
{
	unsigned long timeA, timeB;

	timeA = COUNTER(a).time;
	timeB = COUNTER(b).time;
	return GREATEST_FIRST(timeA, timeB);
}

int far compareLongestMessages(int *a, int *b)
{
	unsigned long timeA, timeB;

	timeA = COUNTER(a).longest;
	timeB = COUNTER(b).longest;
	return GREATEST_FIRST(timeA, timeB);
}

int far compareAveragePerMessage(int *a, int *b)
{
	counter far *c;
	unsigned long timeA, timeB;

	timeA = timeB = 0;
	c = &COUNTER(a);
	if (c->calls) {
		timeA = c->time;
		if (lastModeUsed)
			timeA *= 100;
		timeA /= c->calls;
	}
	c = &COUNTER(b);
	if (c->calls) {
		timeB = c->time;
		if (lastModeUsed)
			timeB *= 100;
		timeB /= c->calls;
	}
	return GREATEST_FIRST(timeA, timeB);
}

int far orderByMessages(int *a, int *b)
{
	unsigned long callsA, callsB;

	callsA = COUNTER(a).calls;
	callsB = COUNTER(b).calls;
	return GREATEST_FIRST(callsA, callsB);
}

#endif
int far compareTheByName(int *a, int *b)
{
	return compareTwoNames(AREA(a), AREA(b));
}

int far compareThePlaces(int *a, int *b)
{
	return compareFarAddresses((address far *)AREA(a), (address far *)AREA(b));
}

int far orderTheTimes(int *a, int *b)
{
	unsigned long timeA, timeB;

	timeA = runCounters[AREA(a)->counter].time;
	timeB = runCounters[AREA(b)->counter].time;
	return GREATEST_FIRST(timeA, timeB);
}

int far compareLongestCalls(int *a, int *b)
{
	unsigned long timeA, timeB;

	timeA = runCounters[AREA(a)->counter].longest;
	timeB = runCounters[AREA(b)->counter].longest;
	return GREATEST_FIRST(timeA, timeB);
}

int far compareAveragePerCall(int *a, int *b)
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

int far orderByCalls(int *a, int *b)
{
	unsigned long callsA, callsB;

	callsA = runCounters[AREA(a)->counter].calls;
	callsB = runCounters[AREA(b)->counter].calls;
	return GREATEST_FIRST(callsA, callsB);
}

int far compareByName(int *a, int *b)
{
	return compareModule(a, b);
}

int far compareByNumber(int *a, int *b)
{
	return *a - *b;
}

int far sortModulesTimes(int *a, int *b)
{
	long difference;

	difference = ticksForAModule(*b) - ticksForAModule(*a);
	return difference == 0 ? 0 : difference < 0 ? -1 : 1;
}

#ifndef TDW
/* SORT_FREQUENCY */
comparer countOrder = orderByCalls, averageOrder = compareAveragePerCall,
	longestOrder = compareLongestCalls, timeOrder = orderTheTimes;
#endif

#ifdef BC30
/* a line for an area or, with 0 for A, for a message: whether there is one, and what it changes in the sums and greatest numbers */
static void near pascal countLine(profileData *d, area far *a, counter far *c, int number)
{
	unsigned long average;
	char wanted = 1;

	if (c->time > d->mostTime)
		d->mostTime = c->time;
	if (c->calls > d->mostCalls)
		d->mostCalls = c->calls;
	if (c->longest > d->longest)
		d->longest = c->longest;
	if ((average = averagePerCall(c)) != 0 && d->mostPerCall < average)
		d->mostPerCall = average;
	if (a)
		if (d->filter == FILTER_MODULE && a->module != d->module) {
			HIDDEN(a) = 1;
			wanted = 0;
		} else if (d->filter == FILTER_ALL)
			HIDDEN(a) = 0;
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
		break;
	}
	if (wanted) {
		d->time += c->time;
		d->calls += c->calls;
		addItem(d->shown, (void *)(number + 1));
	}
}

/* nothing calls it */
static void far countOneArea(int number, window *w)
{
	area far *a;

	a = areaAtPlace(number - 1);
	countLine(DATA(w), a, COUNTER_OF(a), number - 1);
}

void far emptyTheProfile(void)
{
	window *w;

	w = findKind(W_PROFILE);
	if (w)
		emptyList(DATA(w)->shown);
}

/* makes the list of what is shown, and the sums and greatest numbers of it.
   bug (read, not run): 100 * time is more than a long can hold when TIME is above 42,949,672 ticks, so percentShown is too small
   then; findScales() has the same fault */
void far pascal collectAreas(window *w)
{
	comparer compare;
	area far *selected;
	profileData *d = w->data;
	int i;

	compare = 0;
	selected = selectedArea(w);
	emptyList(d->shown);
	d->time = 0;
	d->calls = 0;
	d->mostTime = 0;
	d->mostCalls = 0;
	d->mostPerCall = 0;
	d->longest = 0;
	if (d->messages == 0) {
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

				a = areaAtPlace(i);
				if (!HIDDEN(a))
					countLine(d, a, COUNTER_OF(a), i);
			}
		}
	} else {
		firstMessage();
		while ((i = nextMessage()) != 0)
			countLine(d, 0, &runCounters[i], i);
	}
	d->percentShown = totalTime == 0 ? 100 : 100 * d->time / totalTime;
	findScales(d);
	if (d->messages == 0)
		if (d->shownAs == SHOW_MODULES)
			switch (d->sortedBy) {
			case SORT_NAME:
				compare = compareByName;
				break;
			case SORT_ADDRESS:
				compare = compareByNumber;
				break;
			case SORT_FREQUENCY:
				compare = sortModulesTimes;
				break;
			}
		else
			switch (d->sortedBy) {
			case SORT_NAME:
				compare = compareTheByName;
				break;
			case SORT_ADDRESS:
				compare = compareThePlaces;
				break;
			case SORT_FREQUENCY:
#ifdef TDW
				compare = d->shownAs == SHOW_COUNTS ? orderByCalls : d->shownAs == SHOW_PER_CALL ? compareAveragePerCall
					: d->shownAs == SHOW_LONGEST ? compareLongestCalls : orderTheTimes;
#else
				compare = d->shownAs == SHOW_COUNTS ? countOrder : d->shownAs == SHOW_PER_CALL ? averageOrder
					: d->shownAs == SHOW_LONGEST ? longestOrder : timeOrder;
#endif
				break;
			}
	else
		switch (d->sortedBy) {
		case SORT_NAME:
			compare = compareMessages;
			break;
		case SORT_ADDRESS:
			compare = compareMessagePlaces;
			break;
		case SORT_FREQUENCY:
			compare = d->shownAs == SHOW_COUNTS ? orderByMessages : d->shownAs == SHOW_PER_CALL ? compareAveragePerMessage
				: d->shownAs == SHOW_LONGEST ? compareLongestMessages : orderMessageTimes;
			break;
		}
	quickSort(d->shown->items, d->shown->count, sizeof(int), (int (far *)(void *, void *))compare);
	staleProfile = 0;
	if (selected)
		selectAreaInProfile(selected);
	else
		selectFirst(d->lines);
}
#else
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
	profileData *d = w->data;
	int i;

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
				HIDDEN(a) = 1;
				wanted = 0;
			} else if (d->filter == FILTER_ALL)
				HIDDEN(a) = 0;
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
			compare = compareByName;
			break;
		case SORT_ADDRESS:
			compare = compareByNumber;
			break;
		case SORT_FREQUENCY:
			compare = sortModulesTimes;
		}
	else
		switch (d->sortedBy) {
		case SORT_NAME:
			compare = compareTheByName;
			break;
		case SORT_ADDRESS:
			compare = compareThePlaces;
			break;
		case SORT_FREQUENCY:
			compare = d->shownAs == SHOW_COUNTS ? countOrder : d->shownAs == SHOW_PER_CALL ? averageOrder
				: d->shownAs == SHOW_LONGEST ? longestOrder : timeOrder;
		}
	quickSort(d->shown->items, d->shown->count, sizeof(int), (int (far *)(void *, void *))compare);
	staleProfile = 0;
	if (selected)
		selectAreaInProfile(selected);
	else
		selectFirst(d->lines);
}
#endif

void far refreshWholeProfile(window *w)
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

/* bug (read, not run), in 2.0: with SHOW_MODULES the list has numbers of modules, but the name of the area with that number is printed, or
   blanks, without a time */
int far printOneArea(int number, window *w)
{
#ifdef BC30
	profileData *d = w->data;
	area far *a;
	int module;
	int width;
	int room;
	unsigned long most;
	unsigned long average;
	counter far *c;
	char line[PRINTED_LINE];
	char *end;

	room = paperWide();
	if (d->shownAs != SHOW_MODULES) {
		int named = !printsBoth || d->shownAs == SHOW_COUNTS;

		a = areaAtPlace(number - 1);
		if (d->messages == 0) {
			c = COUNTER_OF(a);
			if (named)
				paddedAreaName(line, a);
		} else {
			c = &runCounters[number - 1];
			if (named)
				nameTheCounter(line, c);
		}
		if (!named) {
			int n;

			for (n = nameWidth + 1, end = line; n--; )
				*end++ = ' ';
		} else {
			end = line + nameWidth;
			*end++ = ' ';
		}
	}
#else
	area far *a;
	int width;
	int room;
	unsigned long most;
	unsigned long average;
	counter far *c;
	char line[PRINTED_LINE];
	char *end;
	profileData *d = w->data;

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
#endif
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
#ifdef BC30
	case SHOW_MODULES:		/* bug (read, not run): NUMBER is already what the list has, not a place in it */
		module = (int)listItem(d->shown, number);
		average = ticksForAModule(module);
		sprintf(scratch, "%-*.*s", nameWidth, nameWidth, moduleNameAt(module));
		end = line + nameWidth;
		*end++ = ' ';
		sprintf(end, "%10s %s %c", timeText(average), percentage(average, d->time), printedLines[printsGraphics]);
		if (d->mostTime) {
			end = end + strlen(end);
			room -= end - line;
			if (room > 0)
				fillText(end, printedTimeBars[printsGraphics], average * room / d->mostTime);
		}
		break;
#endif
	}
	putALine(line);
	return 1;
}

/* bug (read, not run): with FILTER_PARTIAL moduleName is printed, too, which is 0 or the name of a module chosen before */
void far printTheWindow(window *w)
{
	char timeBar, countBar;
	profileData *d = w->data;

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
#ifdef BC30
		printLine("      Show: %s", displayName(d));
#else
		printLine("      Show: %s", displayTexts[d->shownAs]);
#endif
		if (d->shownAs == SHOW_BOTH)
			printLine("      Sort: %s       Pass count: %c%c%c   Time: %c%c%c", sortTexts[d->sortedBy], countBar, countBar,
				countBar, timeBar, timeBar, timeBar);
		else
			printLine("      Sort: %s", sortTexts[d->sortedBy]);
		printLine("");
		forEach(d->shown, (visitor)printOneArea, w);
#ifdef BC30
		printLine("");
#endif
	}
}

#ifndef BC30
/* the item that the menu "Filter" begins with */
int far selectedFilter(window *w)
{
	return DATA(w)->filter;
}
#endif

/* ---- "Display options" */
#ifdef BC30
#define ITEM_KIND	1
#define ITEM_NORMAL	ITEM_KIND
#define ITEM_MESSAGES	2
#define ITEM_DISPLAY	4
#define ITEM_MODULES	9
#define ITEM_SORT	11
#define ITEM_OK		14
#else
#define ITEM_DISPLAY	1
#define ITEM_SORT	8
#define ITEM_OK		11
#endif

extern dialogItem profileOptionItems[];
dialog profileOptions = { { 0, 0 }, { BY_VERSION(48, 66), 8 }, 1, 0, 0, ITEM_DISPLAY, "Display options", profileOptionItems };
dialogItem profileOptionItems[] = {
#ifdef BC30
	{ DI_TEXT, { 1, 0 }, { 18, 2 }, BOX, "Profile" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Normal areas", 'o', { 0 }, 114, HT_PROFILE_MESSAGES },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Window procs", 'W', { 0 }, 114, HT_PROFILE_MESSAGES },
#endif
	{ DI_TEXT, { BY_VERSION(1, 21), 0 }, { BY_VERSION(15, 14), 6 }, BOX, "Display" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Time", 'T', { 0 }, BY_VERSION(111, 115), HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Counts", 'C', { 0 }, BY_VERSION(111, 115), HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Both", 'B', { 0 }, BY_VERSION(111, 115), HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Per Call", 'P', { 0 }, BY_VERSION(111, 115), HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Longest", 'L', { 0 }, BY_VERSION(111, 115), HT_PROFILE_STATISTICS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Modules", 'M', { 0 }, BY_VERSION(111, 115), HT_PROFILE_STATISTICS },
	{ DI_TEXT, { BY_VERSION(19, 37), 0 }, { 15, 3 }, BOX, "Sort" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Name", 'N', { 0 }, BY_VERSION(112, 116), HT_PROFILE_SORT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Address", 'A', { 0 }, BY_VERSION(112, 116), HT_PROFILE_SORT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Frequency", 'F', { 0 }, BY_VERSION(112, 116), HT_PROFILE_SORT },
	{ DI_BUTTON, { BY_VERSION(38, 56), 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { BY_VERSION(38, 56), 3 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { BY_VERSION(38, 56), 5 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(121, 125), HT_HELP },
	{ DI_END }
};

int far displayOrderEvent(dialog *d, int item, int event)
{
	int which;
	int changed;
	profileData *p = DATA(frontWindow);

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_DISPLAY, p->shownAs);
		selectRadioButton(d, ITEM_SORT, p->sortedBy);
#ifdef BC30
		selectRadioButton(d, ITEM_KIND, p->messages);
		if (p->messages == 1 || !profileMode)
			setItemOff(d, ITEM_MODULES);
		else
			refreshItem(d, ITEM_MODULES);
#endif
		d->first = p->shownAs + ITEM_DISPLAY;
#ifdef BC30
#ifndef TDW
		if (!isWindows())
			setItemOff(d, ITEM_MESSAGES);
		else
			refreshItem(d, ITEM_MESSAGES);
#endif
		break;
	case DE_CHANGED:
		switch (item) {
		case ITEM_NORMAL:
			if (profileMode)
				refreshItem(d, ITEM_MODULES);
			break;
		case ITEM_MESSAGES:
			setItemOff(d, ITEM_MODULES);
			if (whichIsOn(d, ITEM_DISPLAY) == SHOW_MODULES)
				selectRadioButton(d, ITEM_DISPLAY, SHOW_TIME);
			break;
		}
		break;
#else
		break;
#endif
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
#ifdef BC30
			if ((which = whichIsOn(d, ITEM_KIND)) != p->messages) {
				p->messages = which;
				changed = 1;
			}
#endif
			if (changed) {
				staleProfile = 1;
				redraw = 1;
				changeOfKind(frontWindow, W_PROFILE);
			}
		}
		break;
	}
	return 0;
}

int far chooseProfileDisplay(window *w)
{
	return runDialogBox(&profileOptions, (dialogHandler)displayOrderEvent, 0);
}
