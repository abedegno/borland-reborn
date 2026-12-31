/* tprof: ovr075 ovr076 ovr077 ovr078 */
/* tprof bc30: ovr084 ovr085 ovr086 ovr087 */
/* opts: -mm -O -d -Y -Z */
/* tprofw bc30: seg010_0000 */
/* AREAWIN.C: the Areas window, the changes of areas that the user asks for, and the files that keep them.

   This one source fills four overlays: the commands of the window, its pane, the changes, and the files .tfa.

   The profiler does not only change the areas: it keeps a list of what the user has asked for, areasRequests. When a program is
   loaded again its addresses can be others, so the areas are thrown away and all changes are carried out once more. The same
   list goes into the file .tfa. */
#ifdef BC30
#define OLD_ADDRESSTEXT		/* ROUTINES.H */
#endif
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "ACTIVITY.H"
#include "ADDRTEXT.H"
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "ASK.H"
#include "CODEWIN.H"
#include "COLLECT.H"
#ifdef BC30
#include "COVERAGE.H"
#include "MSGCOUNT.H"
#include "SYMLOAD.H"
#include "LOADPROG.H"
#include "WINPROG.H"
#endif
#include "COMMANDS.H"
#include "CONFIG.H"
#include "DIALOG.H"
#include "FILES.H"
#include "HINTTEXT.H"
#include "MAINCMDS.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "PRINT.H"
#include "PROFWIN.H"
#include "PROGRAM.H"
#include "ROUTINES.H"
#include "ROUTWIN.H"
#include "RUNNING.H"
#include "SRCWIN.H"
#include "SYMBOLS.H"
#include "TEXTS.H"
#include "VALUETXT.H"

/* numbers in errors[] and headings[] */
#define NOT_A_ROUTINE		1	/* "Symbol not a routine name" */
#define ENTER_ROUTINE		0	/* "Enter routine name to add" */

/* what the window keeps */
typedef struct {
	listPane *lines;
	int sorting;			/* BY_, also the number of the item in sortMenu */
} areasData;
#define BY_NAME		0
#define BY_ADDRESS	1
#define DATA(w)		((areasData *)(w)->data)

#define LINE_WIDTH	81
#define FEW		100		/* chooseFirstAreas(): with fewer lines or routines all of them become areas */

#ifdef BC30
char readingForTable = 0;
char savedOptions[sizeof(countedKinds)];	/* wantedKinds as they were before a file was read */
char readingAreas;
#else
char savedOptions[sizeof(countedKinds)];	/* wantedKinds, from a file. match: at an odd address, where the compiler puts
					   no structure */
#endif
char areasTooMany;
char changeToDo;
list *areasRequests;
char menuAdds;
char newValue;
char newOption;
list *areaHistory;			/* of what was typed in askARoutine() */

#ifdef BC30
extern menuItem MENU_FAR addItems[], MENU_FAR removeItems[], MENU_FAR areaItems[];
menu MENU_FAR addAreasMenu = { addItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR addItems[] = {
	{ "All routines", 'A', DO(doAll), 138, 0, 0, MI_CLOSES, HT_AREAS_ALL },
	{ "Module", 'M', DO_ASKS(useAModule), 139, 0, 0, MI_CLOSES, HT_AREAS_MODULE },
	{ "Routine...", 'R', DO(askARoutine), 140, 0, 0, MI_CLOSES, HT_AREAS_ROUTINE },
	{ 0 }
};
menu MENU_FAR removeAreasMenu = { removeItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR removeItems[] = {
	{ "All areas", 'A', DO(doAll), 141, 0, 0, MI_CLOSES, HT_AREAS_DELETE_ALL },
	{ "Module", 'M', DO_ASKS(useAModule), 142, 0, 0, MI_CLOSES, HT_AREAS_DELETE_MODULE },
	{ "This area", 'T', DO(askARoutine), 143, 0, 0, MI_CLOSES, HT_AREAS_DELETE_ONE },
	{ 0 }
};
#else
extern menuItem MENU_FAR sortItems[], MENU_FAR whatItems[], MENU_FAR areaItems[];
menu MENU_FAR sortMenu = { sortItems, currentSort, 0, 0, ML_LOCAL, 0 };
menuItem MENU_FAR sortItems[] = {
	{ "Name sort", 'N', orderByName, 0, 0, 128, 0, 0, MI_CLOSES, HT_AREAS_BY_NAME },
	{ "Address sort", 'A', arrangeByPlace, 0, 0, 129, 0, 0, MI_CLOSES, HT_AREAS_BY_ADDRESS },
	{ 0 }
};
/* runAreasMenu() and removeAreaMenu() fill in the texts and the letter that are missing */
#define ITEM_ALL	0
#define ITEM_ROUTINE	2
menu MENU_FAR whatMenu = { whatItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR whatItems[] = {
	{ 0, 'A', doAll, 0, 0, 134, 0, 0, MI_CLOSES, HT_AREAS_ALL },
	{ "Module", 'M', useAModule, 0, MF_ASKS, 135, 0, 0, MI_CLOSES, HT_AREAS_MODULE },
	{ 0, 'R', askARoutine, 0, 0, 136, 0, 0, MI_CLOSES, HT_AREAS_ROUTINE },
	{ 0 }
};
#endif
menu MENU_FAR areaMenu = { areaItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR areaItems[] = {
	{ "Add areas", 'A', runAreasMenu, 0, MF_ARROW, BY_VERSION(132, 136), 0, 0, MI_CLOSES, HT_AREAS_ADD },
	{ "Remove areas", 'R', removeAreaMenu, 0, MF_ARROW, BY_VERSION(133, 137), 0, 0, MI_CLOSES, HT_AREAS_REMOVE },
	{ inspectText, 'I', inspectAreaText, 0, 0, BY_VERSION(127, 131), 0, 1, MI_CLOSES, HT_AREAS_INSPECT },
	{ "Options", 'O', setOptions, 0, MF_ASKS, BY_VERSION(126, 130), 0, 0, MI_CLOSES, HT_AREAS_OPTIONS },
#ifdef BC30
	{ "Sort            ", 'S', changeSorting, sortingOrderText, 0, 118, 0, 0, MI_SETTING, HT_AREAS_SORT },
#else
	{ "Sort            ", 'S', pickSortMenu, sortingOrderText, MF_ARROW, 114, 0, 0, MI_SETTING, HT_AREAS_SORT },
#endif
	{ 0 }
};
#define AREAS_HELP	BY_VERSION(137, 144)		/* topic in the help file */
paneType areaListPane = { showAreas, areasWindowKey, 0, markAreaLine, &areaMenu, CLICK_AND_HELP(0, AREAS_HELP) };
char *actionTexts[] = { normalText, stopText, enableText, disableText };

#ifndef TDW
#pragma codeseg AREAPANE_TEXT
#endif

/* ---- the pane */

void far showAreas(window *w, int what)
{
	areasData *d = w->data;

	selectPane(w, 1);
	if (d->sorting == BY_ADDRESS)
		showList(w, d->lines, what);
	else
		showListAndCursor(w, d->lines, what);
#ifdef BC30
	writeHeading();
#endif
}

#ifdef BC30
area far * far currentArea(window *w)
{
	areasData *d;
	int n;

	if (countAreas()) {
		d = w->data;
		n = d->lines->line - 1;
		return d->sorting == BY_NAME ? areaByName(n) : areaAtPlace(n);
	}
	return 0;
}

int far removeThisArea(window *w)
{
	area far *a;
	address at;

	if ((a = currentArea(w)) != 0) {
		at = a->at;
		doTheChanges(setArea(&at, -1, SA_REMOVE));
	}
	return 0;
}

int far inspectAreaText(window *w)
{
	area far *a;

	if ((a = currentArea(w)) != 0)
		inspectAreaCode(a);
	else
		shortBeep();
}
#endif

int far areasWindowKey(window *w, int key)
{
	int answer;
	areasData *d = w->data;
#ifdef BC30
	int shift;
#endif

	answer = 1;
#ifdef BC30
	shift = d->lines->shift;
#endif
	if (isDeleteKey(key))
		removeThisArea(w);
	else if (key == K_ENTER)
		inspectAreaText(w);
	else
		answer = d->sorting == BY_ADDRESS ? listKey(w, d->lines, key) : findAnyLine(w, d->lines, key);
#ifdef BC30
	if (d->lines->shift != shift) {
		writeHeading();
		showLine(w, -1);
	}
#endif
	return answer;
}

int far markAreaLine(window *w, int what)
{
	areasData *d = w->data;

	return markCurrentItem(w, d->lines, what, d->sorting != BY_ADDRESS);
}

void far disposeAreaList(window *w)
{
	areasData *d = w->data;

	if (w && d)
		dispose(d->lines);
}

/* the names of the columns, in the line above the pane */
void far writeHeading(void)
{
	place at;
	window *w;
#ifdef BC30
	listPane *l;
#endif

	if ((w = openWindowOfKind(W_AREAS)) != 0) {
#ifdef BC30
		l = DATA(w)->lines;
#endif
		at.column = 0;
		at.row = -1;
		sprintf(scratch, "  Name%*c", nameWidth - 6, ' ');
		strncat(scratch, BY_VERSION("   Start  Length  Clock    Action  Callers",
			"   Start  Length  Clock    Action  Callers  Winproc"), LINE_WIDTH - nameWidth - 7);
		fillLine(w, -1, ' ');
#ifdef BC30				/* they move with the lines, and stand as far to the right as the cursor drives them */
		putText(w, &at, scratch + l->shift + larger(0, l->typed - (insideWidth(w) - 1)));
#else
		putText(w, &at, scratch);
#endif
	}
}

void far arrangeAreasWindow(window *w)
{
	addPane(w, 0, 0, &areaListPane);
	((pane *)listItem(w->panes, 1))->area.top++;
	selectPane(w, 1);
	writeHeading();
}

char *callerTexts[] = { "", "Caller", "Stack" };

char * far describeAreaLine(int n, void *data)
{
	area far *a;

	n--;
	a = ((areasData *)data)->sorting == BY_NAME ? areaByName(n) : areaAtPlace(n);
	paddedAreaName(scratch, a);
	sprintf(spelledName, BY_VERSION(" %4.4x:%4.4x %4.4x  %-10s%-9s%-8s", " %4.4x:%4.4x %4.4x  %-10s%-9s%-8s%-9s"), a->at.segment, a->at.offset, a->length,
		timingTexts[a->options.timing], actionTexts[a->options.action], callerTexts[a->options.callers]
#ifdef BC30
		, a->options.isWindowProcedure ? "Yes" : noText
#endif
		);
	strncat(scratch, spelledName, LINE_WIDTH - strlen(scratch) - 1);
	return scratch;
}

#ifndef TDW
#pragma codeseg AREASET_TEXT
#endif

/* ---- the changes and the window */

place leastAreasWindow = { 40, 7 }, areasWindowSize = { 60, 8 };
windowType areasWindowType = { &leastAreasWindow, SET_DATA, WB_SINGLE, arrangeAreasWindow, disposeAreaList, W_AREAS, sizeof(areasData),
	AREAS_HELP };

int far applyOne(areaChange *c)
{
	address at;

	at = c->at;
	switch (c->what) {
	case CH_ADD:
		if (!areasTooMany)
			areasTooMany = !createAreas(c->which, &at, 0, 0);
		break;
	case CH_OPTION:
		setAreaOptions(c->which, &at, c->option, c->value);
		break;
	case CH_REMOVE:
		discardTheAreas(c->which, &at);
		break;
	}
	return 1;
}

void far pascal carryOutChanges(int all)
{
	window *w;

	areasTooMany = 0;
	setState(STATE_WAIT);
	if (all) {
		emptyAreas();
		forEach(areasRequests, (visitor)applyOne, 0);
	} else if (areasRequests->count > 0)
		applyOne(areasRequests->items[areasRequests->count - 1]);
	if (areaTotal == maxAreas && !programShown) {
		redrawOrShow();
		showMessage(&errors[TOO_MANY_AREAS]);
	}
	sortAreas();
	assignCounters();
	redrawAreas();
	followProgram(1);
#ifdef BC30
	renewMessageAreas();
#endif
	if ((w = openWindowOfKind(W_PROFILE)) != 0)
		refreshWholeProfile(w);
}

void far renewAreaWindow(window *w)
{
	if (w == frontWindow && !menusOpen && !dialogState) {
		showAreas(w, PS_DRAW);
		showAreas(w, PS_ENTER);
	} else {
		changeOfKind(w, W_AREAS);
		if (!dialogState)
			updateScreen(0);
	}
	if (w == frontWindow)
		changePane(w, 1);
}

/* puts the next change at the end of the list. What it is, and an option with its value, are in changeToDo, newOption and
   newValue */
void far pascal newAreaChange(address *at, char which, char *text)
{
	list *l;
	areaChange *c;
	int size;

	if (haveMemory()) {
		size = sizeof(areaChange);
		if (which != AREAS_ALL)
			size += strlen(text);
		c = newZeroed(size);
		l = newList(1);
		if (which != AREAS_ALL)
			strcpy(c->text, text);
		if (at)
			c->at = *at;
		else {
			c->at.offset = c->at.segment = 0;
			if (which == AREAS_MODULE || which == AREAS_LINES)
				if ((c->at.offset = moduleNamed(c->text)) == 0) {
					dispose(c);
					disposeList(l);
					return;
				}
		}
		c->which = which;
		c->what = changeToDo;
		c->option = newOption;
		c->value = newValue;
		addItem(l, c);
		insertList(areasRequests, l, listCount(areasRequests));
	}
}

int far countAreas(void)
{
	return areaTotal;
}

int far pascal makeAreasWindow(place *size)
{
	rectangle frame;
	place *wanted;
	window *w;
	areasData *d;

	if (!hasProgramName()) {
		showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
	if (!showKind(W_AREAS)) {
		wanted = size ? size : &areasWindowSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &areasWindowType)) != 0) {
			d = w->data;
			d->lines = NEW_LINES(describeAreaLine, countAreas, d);
			redraw = 1;
			setCurrentTitle(w, areasTitle);
			addWindow(w);
			writeHeading();
			renewAreaWindow(w);
		} else
			return 0;
	}
	return 1;
}

#ifndef TDW
#pragma codeseg AREAFILE_TEXT
#endif

/* ---- the files .tfa. A file .tfa is made when the profiler leaves a program, and read when the program is loaded. It
   begins with areasFileText, whose last character is a Ctrl-Z, then the mark of a configuration file, and two bytes 1;
   putStart() writes them. findMark() passes any text up to the Ctrl-Z, and wants the mark and the first byte 1 behind it,
   which is all there is of a version. Then come records as in a configuration file (CONFIG.H): a word with the id, a word
   with the length, and so many bytes. A block that is longer than expected is skipped at its end, a shorter one fills only
   the beginning, and a record that is not known is skipped.

   The first part has the areas. They can only be used with the program that they were made for: */
#define AF_BEGIN	0x4000		/* empty */
#define AF_PROGRAM	0x4001		/* text without a 0 at its end: the program, with its directory. Only the name is compared. When
					   no program is loaded, this one is */
#define AF_MOST_AREAS	0x4002		/* a word: maxAreas. It comes before the first AF_CHANGE */
#define AF_CHANGE	0x4003		/* an areaChange with its text, but without the 0: for each change, in their order.
					   The address is found again by the text; but for a module its old number is used */
#define AF_AREAS_END	0x4004		/* empty */
#define AF_END		0x4005		/* empty: behind the interrupts, the last record of a file .tfa */
#define AF_OPTIONS	0x4006		/* wantedKinds, four bytes */
#define AF_TICKS	0x4007		/* a word: ticksPerSecond */
#define AF_MODE		0x4008		/* a byte: profileMode */
#ifdef BC30				/* these three are new */
#define AF_MOST_PROCEDURES 0x4009	/* a word: mostWindowProcedures */
#define AF_PROCEDURE	0x400A		/* text without a 0 at its end: a window procedure, as addressText() names it ... */
#define AF_MESSAGES	0x400B		/* ... and words: the messages that are counted for it */
#endif
/* AF_OPTIONS to AF_MODE stand between AF_MOST_AREAS and the changes. The second part, the interrupts that are
   watched, is INTCOUNT.C's and begins with WATCHED_BEGIN. From 3.0 on the Coverage window has a part, too: AR_COVERAGE */
/* A file .tfs, with statistics, has all this behind its own first text, and then the counters: see MAINCMDS.C */

/* what is profiled in a program that has just been loaded: what its file .tfa says. When there is no file: all lines of the main
   module, if the program has few; all routines, if they are few; or else the routines of the main module */
#ifdef BC30
void far chooseUsualAreas(void)
{
	window *w;
	address at;
	int module;

	at = programAt;
	changeToDo = CH_ADD;
	programStartPlace(&at);
	if ((module = moduleNumber(&at)) == 0)
		module = sourceModule(1);
	if (profileMode == MODE_COVERAGE)
		coverModule((unsigned)routineCount < FEW ? 0 : module);
	else {
		if (lineCount() < FEW) {
			if (module)
				newAreaChange(0, AREAS_LINES, moduleNameAt(module));
		} else if ((unsigned)routineCount < FEW)
			addAreasOfModules(CH_ADD);
		else if (module)
			newAreaChange(0, AREAS_MODULE, moduleNameAt(module));
		carryOutChanges(1);
		if ((w = openWindowOfKind(W_AREAS)) != 0)
			renewAreaWindow(w);
	}
	wantedKinds.callers = 0;
	wantedKinds.files = profileMode == MODE_COVERAGE || windowsProgram ? 0 : 1;
	wantedKinds.interrupts = 0;
	wantedKinds.overlays = withOverlays ? 1 : 0;
}

void far chooseFirstAreas(void)
{
	if (hasProgramName() && !loadAreas())
		chooseUsualAreas();
}
#else
void far chooseFirstAreas(void)
{
	address at;
	int module;
	window *w;

	if (hasProgramName() && !loadAreas()) {
		at = programAt;
		changeToDo = CH_ADD;
		programStartPlace(&at);
		if ((module = moduleNumber(&at)) == 0)
			module = sourceModule(1);
		if (lineCount() < FEW) {
			if (module)
				newAreaChange(0, AREAS_LINES, moduleNameAt(module));
		} else if ((unsigned)routineCount < FEW)
			addAreasOfModules(CH_ADD);
		else if (module)
			newAreaChange(0, AREAS_MODULE, moduleNameAt(module));
		carryOutChanges(1);
		if ((w = openWindowOfKind(W_AREAS)) != 0)
			renewAreaWindow(w);
		wantedKinds.callers = 0;
		wantedKinds.files = 1;
		wantedKinds.interrupts = 0;
		wantedKinds.overlays = withOverlays ? 1 : 0;
	}
}
#endif

#ifndef TDW
#pragma codeseg AREASET_TEXT
#endif

void far pascal addAreasOfModules(int what)
{
	int count;
	int n;
	int module;

	count = sourceModules();
	for (n = 1; n <= count; n++) {
		module = sourceModule(n);
		if (what == CH_REMOVE)
			dropRequestsForModule(module);
		requestAreasChange(moduleNameAt(module), 0, AREAS_MODULE, what);
	}
}

/* bug (read, not run): placeByName() counts from 0, but areaNumber() from 1: in the order of addresses the line below the
   area is selected */
void far pascal selectArea(window *w, area far *a)
{
	int n;
	areasData *d = w->data;

	if (d->sorting == BY_ADDRESS)
		n = areaNumber(a);
	else
		n = placeByName(lookUpByName(a));
	d->lines->top = d->lines->line = n + 1;
	renewAreaWindow(w);
}

int far pascal showInAreas(address *at)
{
	area far *a;
	window *w;

	a = areaAround(at);
	if (a) {
		makeAreasWindow(0);
		if ((w = openWindowOfKind(W_AREAS)) != 0)
			selectArea(w, a);
		return 1;
	}
	return 0;
}

#ifndef TDW
#pragma codeseg
#endif

/* ---- the commands */

char *orderNames[] = { "Name", "Address" };

#ifdef BC30
int far changeSorting(void)
{
	areasData *d = frontWindow->data;

	d->sorting = 1 - d->sorting;
	renewAreaWindow(frontWindow);
}
#else
int far orderByName(void)
{
	areasData *d = frontWindow->data;

	d->sorting = BY_NAME;
	renewAreaWindow(frontWindow);
	return 0;
}

int far arrangeByPlace(void)
{
	areasData *d = frontWindow->data;

	d->sorting = BY_ADDRESS;
	renewAreaWindow(frontWindow);
	return 0;
}

int far currentSort(window *w)
{
	return DATA(w)->sorting;
}

int far pickSortMenu(void)
{
	menuCommand command;

	if ((command = pickItem(&sortMenu, 0)) != 0) {
		command(frontWindow);
		return 1;
	}
	return 0;
}
#endif

char * far sortingOrderText(void)
{
	return orderNames[DATA(frontWindow)->sorting];
}

#ifndef TDW
#pragma codeseg AREASET_TEXT
#endif

void far wantNoStack(void)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_CALLERS;
	newValue = CALLERS_NONE;
}

void far setCaller(void)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_CALLERS;
	newValue = CALLERS_ONE;
	setProfileMode(MODE_ACTIVE);
}

void far noteWholeStack(void)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_CALLERS;
	newValue = CALLERS_ALL;
	setProfileMode(MODE_ACTIVE);
}

#ifndef TDW
#pragma codeseg
#endif

int far useSeparate(void)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_TIMING;
	newValue = TIMING_SEPARATE;
	return 1;
}

int far useCombined(void)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_TIMING;
	newValue = TIMING_COMBINED;
	return 1;
}

int far chooseEnable(void)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_ACTION;
	newValue = ACTION_ENABLE;
	return 1;
}

int far chooseDisable(void)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_ACTION;
	newValue = ACTION_DISABLE;
	return 1;
}

int far setStop(void)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_ACTION;
	newValue = ACTION_STOP;
	return 1;
}

int far setNormal(void)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_ACTION;
	newValue = ACTION_NORMAL;
	return 1;
}

/* bug (seen by running) before 3.0: the last area is not printed */
void far pascal printAreaList(window *w)
{
	char line[PRINTED_LINE];
	areasData *d;
	int n;

	if (areaTotal) {
		d = w->data;
		printLine("Areas sorted by %s:", d->sorting ? "address" : "name");
		printLine("");
		sprintf(line, "Name%*c", nameWidth - 4, ' ');
		strncat(line, "   Start  Length  Clock    Action  Callers", PRINTED_LINE - 2 - nameWidth - 5);
		printLine(line);
		printLine("");
#ifdef BC30
		for (n = 1; n <= areaTotal; n++)
#else
		for (n = 1; n < areaTotal; n++)
#endif
			printLine(describeAreaLine(n, d));
	}
}

int far pascal compareTwoPlaces(address *a, address *b)
{
	int difference;

	if ((difference = a->segment - b->segment) != 0)
		return difference;
	return a->offset - b->offset;
}

#ifndef TDW
#pragma codeseg AREASET_TEXT
#endif

/* takes an earlier change of the area out of the list: the last one that is WHAT, and for CH_OPTION that sets newOption to
   newValue; or with CH_ANY all of them that are for this address alone. The answer is the place of the change, counted from the
   end, or 0. The search ends at a change for more than one area, except with CH_ANY: such a change is taken out then when it is
   WHICH */
int far pascal cancelChangeOfArea(address *at, char which, char what)
{
	int count;
	int place;
	int n;
	areaChange *c;

	count = listCount(areasRequests);
	place = 0;
	for (n = count; n > 0; n--) {
		c = listItem(areasRequests, n);
		if (c)
			if (c->which == AREAS_ROUTINE || c->which == AREAS_LINE || c->which == AREAS_ADDRESS) {
				if (what != CH_ANY) {
					if (what != CH_OPTION || c->option == newOption && c->value == newValue)
						if (c->what == what && !compareTwoPlaces(&c->at, at)) {
							removeRange(areasRequests, n, 1, 1);
							return count - n + 1;
						}
				} else if (!compareTwoPlaces(&c->at, at))
					removeRange(areasRequests, n, 1, 1);
			} else {
				if (what != CH_ANY)
					break;
				if (c->which == which && !compareTwoPlaces(&c->at, at)) {
					removeRange(areasRequests, n, 1, 1);
					place = count - n + 1;
				}
			}
	}
	return place;
}

int far pascal dropRequestsForModule(int module)
{
	int count;
	int found;
	int n;
	areaChange *c;

	count = listCount(areasRequests);
	found = 0;
	for (n = count; n > 0; n--) {
		c = listItem(areasRequests, n);
		if (c && (c->which == AREAS_MODULE || c->which == AREAS_LINES)
		&& c->at.offset == module) {
			removeRange(areasRequests, n, 1, 1);
			found = 1;
		}
	}
	return found;
}

void far pascal requestAreasChange(char *text, address *at, char which, char what)
{
	if (which == AREAS_ALL && what == CH_REMOVE)
		disposeOfAllAreas();
	else {
		changeToDo = what;
		newAreaChange(at, which, text);
	}
}

void far doTheChanges(int all)
{
	window *w;

#ifdef BC30
	if (profileMode != MODE_COVERAGE) {
#endif
	carryOutChanges(all);
	if ((w = openWindowOfKind(W_AREAS)) != 0)
		renewAreaWindow(w);
#ifdef BC30
	}
#endif
}

/* the areas and their counters are allocated anew, which needs the program loaded again */
#ifdef BC30
int far useAreaLimit(int most, int windowProcedures, int always)
{
	int done = 1;
	int before = maxAreas;
	int proceduresBefore = mostWindowProcedures;

	if (always || setMostAreas(most) | setMostWindowProcedures(windowProcedures))
		if (hasProgramName()) {
			if ((done = reloadTheProgram()) == 0) {
				setMostAreas(before);
				setMostWindowProcedures(proceduresBefore);
				reloadTheProgram();
			}
			saveProfile();
		} else {
			disposeFarBlocks();
			if (newAreas()) {
				disposeFarBlocks();
				done = 0;
			}
		}
	return done;
}
#else
int far useAreaLimit(int most)
{
	int done = 1;
	int before = maxAreas;

	if (setMostAreas(most))
		if (hasProgramName()) {
			if ((done = reloadTheProgram()) == 0) {
				setMostAreas(before);
				reloadTheProgram();
			}
		} else {
			disposeFarBlocks();
			if (newAreas()) {
				disposeFarBlocks();
				done = 0;
			}
		}
	return done;
}
#endif

#ifndef TDW
#pragma codeseg AREAFILE_TEXT
#endif

#ifdef BC30
/* bug (read, not run): the copy with the segment counted from where the program was loaded is made for nothing: C itself is written. So the
   address of an area that has no name is wrong when the program is loaded elsewhere the next time, for readAreaPart() adds loadSegment */
int far writeChange(areaChange *c, int file)
{
	char length;
	areaChange copy;

	length = strlen(c->text) + sizeof(areaChange) - 1;
	copy = *c;
	if (c->which == 0)
		return 1;
	if (c->which == AREAS_ADDRESS && !isWindows())
		copy.at.segment -= loadSegment;
	return writeRecordToFile(file, AF_CHANGE, length, c);
}

/* for forEachMessageList() */
void far writeMessageList(area far *a, list *messages, int file)
{
	char text[82];

	addressText(&a->at, text, a->kind);
	writeRecordToFile(file, AF_PROCEDURE, strlen(text), text);
	writeRecordToFile(file, AF_MESSAGES, listCount(messages) * sizeof(int), messages->items);
}

static int near pascal writeAreaPart(int file)
{
	int most;
	int done;
	char *name;

	name = programPath();
	most = maxAreas;
	writeRecordToFile(file, AF_BEGIN, 0, 0);
	writeRecordToFile(file, AF_MODE, sizeof(char), &profileMode);
	writeRecordToFile(file, AF_PROGRAM, strlen(name), name);
	writeRecordToFile(file, AF_MOST_AREAS, sizeof(int), &most);
	most = mostWindowProcedures;
	writeRecordToFile(file, AF_MOST_PROCEDURES, sizeof(int), &most);
	writeRecordToFile(file, AF_TICKS, sizeof(int), &ticksPerSecond);
	writeRecordToFile(file, AF_OPTIONS, sizeof(countedKinds), &wantedKinds);
	done = forEach(areasRequests, (visitor)writeChange, (void *)file);
	forEachMessageList((messageListVisitor)writeMessageList, file);
	writeRecordToFile(file, AF_AREAS_END, 0, 0);
	return done;
}

int far pascal writeAreaRecords(int file)
{
	int done = 1;

	if ((done = writeAreaPart(file)) != 0 && (done = saveCoverageSpecs(file)) != 0)
#ifdef TDW
		;				/* no interrupts are watched here */
#else
		done = writeInterrupts(file);
#endif
	writeRecordToFile(file, AF_END, 0, 0);
	return done;
}

/* for searchTables(): a Windows program and each of its libraries have a file, in the current directory */
int far saveAreasOfTable(void)
{
	int file;

	strcpy(scratch, nameIn(currentTable->program));
	changeExt(scratch, areasExtension);
	file = open(scratch, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE);
	if (file != -1) {
		if (putStart(file, areasFileText))
			writeAreaRecords(file);
		close(file);
	}
	return 1;
}

/* bug (read, not run), not in the program for Windows: interruptsWatched is meant to be called, but only its address is tested,
   which is never 0. So a file is written even when there is nothing to keep */
#ifdef TDW
#define SPECS_WANTED	specCount()
#else
#define SPECS_WANTED	(specCount() || interruptsWatched)
#endif
void far saveAreasNow(void)
{
	int file;
	char *name;

	if (readingAreas == 0 && (listCount(areasRequests) > 0 || SPECS_WANTED) && hasProgramName())
		if (isWindows())
			searchTables((int (far *)(void *))saveAreasOfTable, 1, 0);
		else if ((name = newNameWith(areasExtension)) != 0) {
			file = open(name, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE);
			dispose(name);
			if (file != -1) {
				if (putStart(file, areasFileText))
					writeAreaRecords(file);
				close(file);
			}
		}
}

/* 1 when something was wrong. When the place of a change cannot be found in the program, the rest of the part is not read,
   and that counts as going well */
static int near pascal readAreaPart(int file, int forTable)
{
	window *w;
	int failed;
	int length;
	int ended;
	int most;
	int procedures;
	int changed;			/* there is a new number of areas or window procedures, or another mode */
	int modeBefore;
	char *savedName, *ourName;
	areaChange c;
	char *record;
	char *text;
	int found;
	char name[300];
	int used;

	failed = 0;
	ended = 0;
	most = 0;
	procedures = 0;
	changed = 0;
	modeBefore = profileMode;
	while (!failed && !ended) {
		used = 0;
		switch (readHeader(file, &length)) {
		case AF_PROGRAM:
			readRecordFromFile(file, used = smaller(length, 127), name);
			name[used] = 0;
			if (hasProgramName() || readingForTable) {
				savedName = nameIn(name);
				ourName = nameIn(programPath());
				if (strncmp(savedName, ourName, strlen(ourName)) != 0)
					failed = 1;
			} else {
				loadProgramNamed(copyText(name));
				if (!hasProgramName())
					failed = 1;
			}
			break;
		case AF_MOST_AREAS:
			readRecordFromFile(file, used = smaller(length, sizeof(int)), &most);
			changed = 1;
			disposeOfAllAreas();
			break;
		case AF_MOST_PROCEDURES:
			readRecordFromFile(file, used = smaller(length, sizeof(int)), &procedures);
			changed = 1;
			disposeOfAllAreas();
			break;
		case AF_OPTIONS:
			readRecordFromFile(file, used = smaller(length, sizeof(countedKinds)), &wantedKinds);
			if (!withOverlays)
				wantedKinds.overlays = 0;
			break;
		case AF_TICKS:
			readRecordFromFile(file, used = smaller(length, sizeof(int)), &ticksPerSecond);
			break;
		case AF_MODE:
			readRecordFromFile(file, used = smaller(length, sizeof(char)), &profileMode);
#ifdef TDW
			avoidPassiveMode();
#endif
			if ((changed = profileMode != modeBefore) != 0 && !forTable && (profileMode == MODE_COVERAGE || modeBefore == MODE_COVERAGE)) {
				profileMode = modeBefore;
				failed = 1;
			}
			offerForMode();
			break;
		case AF_CHANGE:
			if (profileMode == MODE_COVERAGE)
				break;
			if (most == 0)
				failed = 1;
			else if ((record = newZeroed(length + 1)) != 0) {
				found = 0;
				readRecordFromFile(file, used = length, record);
				movmem(record, &c, sizeof(areaChange) - 1);
				text = record + sizeof(areaChange) - 1;
				changeToDo = c.what;
				newOption = c.option;
				newValue = c.value;
				if (c.which == AREAS_ALL || c.which == AREAS_MODULE || c.which == AREAS_LINES)
					found = 1;
				else if (c.which == AREAS_LINE)
					found = evaluateLineOnly(&c.at, text) != 0;
				else if (c.which != AREAS_ADDRESS)
					found = evaluateRoutine(&c.at, text, 0) != 0;
				else {
					if (!isWindows())
						c.at.segment += loadSegment;
					found = 1;
				}
				if (found)
					newAreaChange(&c.at, c.which, text);
				else
					ended = 1;
				dispose(record);
			} else
				failed = 1;
			break;
		case AF_PROCEDURE:
			if (profileMode != MODE_COVERAGE) {
				readRecordFromFile(file, used = smaller(length, sizeof(name) - 1), name);
				name[used] = 0;
				if (!evaluateRoutine(&c.at, name, 0))
					ended = 1;
			}
			break;
		case AF_MESSAGES:
			if (profileMode != MODE_COVERAGE) {
				readRecordFromFile(file, used = smaller(length, sizeof(name) - 1), name);
				addMessageArea(&c.at, (int *)name, used / (int)sizeof(int));
			}
			break;
		case AF_AREAS_END:
			ended = 1;
			break;
		default:
			break;
		}
		if (!skipRecord(file, length - used))
			failed = 1;
	}
	if (changed)
		failed = !useAreaLimit(profileMode == MODE_COVERAGE ? 0 : most ? most : maxAreas,
			profileMode == MODE_COVERAGE ? 0 : procedures ? procedures : mostWindowProcedures, 0);
	skipRecord(file, 0);
	if (profileMode != MODE_COVERAGE) {
		carryOutChanges(1);
		if ((w = openWindowOfKind(W_AREAS)) != 0)
			renewAreaWindow(w);
	}
	changedKind(W_MODULE);
	return failed;
}

int far pascal readAreasAndSettings(int file, int forTable)
{
	int first;
	int length;
	int id;
	int failed;

	failed = 0;
	first = 1;
	if (!readingAreas) {
		readingAreas = 1;
		for (;;) {
			id = readHeader(file, &length);
			if (id == AF_BEGIN) {
				movmem(&wantedKinds, savedOptions, sizeof(savedOptions));
				if ((failed = readAreaPart(file, forTable)) != 0)
					movmem(savedOptions, &wantedKinds, sizeof(savedOptions));
			} else if (id == AR_COVERAGE)
				failed = readCoverageSpecs(file);
#ifndef TDW
			else if (id == WATCHED_BEGIN)
				failed = readInterrupts(file);
#endif
			else {
				if (first)
					failed = 1;
				break;
			}
			first = 0;
		}
		readingAreas = 0;
	}
	return failed;
}

int far loadAreas(void)
{
	char *name;
	int file;
	int found;

	found = 0;
	if ((name = newNameWith(areasExtension)) != 0) {
		file = open(name, O_RDONLY | O_BINARY);
		dispose(name);
		if (file != -1) {
			if ((found = findMark(file)) != 0)
				readAreasAndSettings(file, 1);
			close(file);
		}
	}
	return found;
}
#else
/* an area at a mere address cannot be found again, and is left out */
int far writeChange(areaChange *c, int file)
{
	char length;

	/* match: without the comma the two constants become one, and 8 is added; Borland's form is not known */
	length = ((void)0, strlen(c->text) + sizeof(areaChange)) - 1;
	if (c->which == 0 || c->which == AREAS_ADDRESS)
		return 1;
	return writeRecordToFile(file, AF_CHANGE, length, c);
}

static int near pascal writeAreaPart(int file)
{
	int most;
	int done;
	char *name;

	name = programPath();
	most = maxAreas;
	writeRecordToFile(file, AF_BEGIN, 0, 0);
	writeRecordToFile(file, AF_PROGRAM, strlen(name), name);
	writeRecordToFile(file, AF_MOST_AREAS, sizeof(int), &most);
	writeRecordToFile(file, AF_OPTIONS, sizeof(savedOptions), &wantedKinds);
	writeRecordToFile(file, AF_TICKS, sizeof(int), &ticksPerSecond);
	writeRecordToFile(file, AF_MODE, sizeof(char), &profileMode);
	done = forEach(areasRequests, (visitor)writeChange, (void *)file);
	writeRecordToFile(file, AF_AREAS_END, 0, 0);
	return done;
}

int far pascal writeAreaRecords(int file)
{
	int done = 1;

	if ((done = writeAreaPart(file)) != 0)
		done = writeInterrupts(file);
	writeRecordToFile(file, AF_END, 0, 0);
	return done;
}

/* bug (read, not run): interruptsWatched is meant to be called, but only its address is tested, which is never 0. So a file
   is written even when there is nothing to keep */
void far saveAreasNow(void)
{
	int file;
	char *name;

	if ((listCount(areasRequests) > 0 || interruptsWatched) && hasProgramName() && (name = newNameWith(areasExtension)) != 0) {
		file = open(name, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE);
		dispose(name);
		if (file != -1) {
			if (putStart(file, areasFileText))
				writeAreaRecords(file);
			close(file);
		}
	}
}

/* 1 when something was wrong. When the place of a change cannot be found in the program, the rest of the part is not read,
   and that counts as going well */
static int near pascal readAreaPart(int file)
{
	window *w;
	int length;
	int ended;
	int most;
	char *savedName, *ourName;
	areaChange c;
	char *record;
	char *text;
	int found;
	char name[128];
	int used;
	int failed;

	failed = 0;
	ended = 0;
	most = 0;
	while (!failed && !ended) {
		used = 0;
		switch (readHeader(file, &length)) {
		case AF_PROGRAM:
			readRecordFromFile(file, used = smaller(length, sizeof(name) - 1), name);
			name[used] = 0;
			if (hasProgramName()) {
				savedName = nameIn(name);
				ourName = nameIn(programPath());
				if (strncmp(savedName, ourName, strlen(ourName)) != 0)
					failed = 1;
			} else {
				loadProgramNamed(copyText(name));
				if (!hasProgramName())
					failed = 1;
			}
			break;
		case AF_MOST_AREAS:
			readRecordFromFile(file, used = smaller(length, sizeof(int)), &most);
			if (!useAreaLimit(most))
				failed = 1;
			disposeOfAllAreas();
			break;
		case AF_OPTIONS:
			readRecordFromFile(file, used = smaller(length, sizeof(savedOptions)), savedOptions);
			if (!withOverlays)
				wantedKinds.overlays = 0;	/* bug (read, not run): readAreasAndSettings() sets it to the byte in savedOptions[] at the end */
			break;
		case AF_TICKS:
			readRecordFromFile(file, used = smaller(length, sizeof(int)), &ticksPerSecond);
			break;
		case AF_MODE:
			readRecordFromFile(file, used = smaller(length, sizeof(char)), &profileMode);
			break;
		case AF_CHANGE:
			if (most == 0)
				failed = 1;
			else if ((record = newZeroed(length + 1)) != 0) {
				found = 0;
				readRecordFromFile(file, used = length, record);
				movmem(record, &c, sizeof(areaChange) - 1);
				text = record + sizeof(areaChange) - 1;
				changeToDo = c.what;
				newOption = c.option;
				newValue = c.value;
				if (c.which == AREAS_ALL || c.which == AREAS_MODULE || c.which == AREAS_LINES)
					found = 1;
				else if (c.which == AREAS_LINE)
					found = evaluateLineOnly(&c.at, text) != 0;
				else
					found = evaluateRoutine(&c.at, text, 0) != 0;
				if (found)
					newAreaChange(&c.at, c.which, text);
				else
					ended = 1;
				dispose(record);
			} else
				failed = 1;
			break;
		case AF_AREAS_END:
			ended = 1;
			break;
		}
		if (!skipRecord(file, length - used))
			failed = 1;
	}
	carryOutChanges(1);
	if ((w = openWindowOfKind(W_AREAS)) != 0)
		renewAreaWindow(w);
	changedKind(W_MODULE);
	return failed;
}

int far pascal readAreasAndSettings(int file)
{
	int first;
	int length;
	int id;
	int failed;

	failed = 0;
	first = 1;
	for (;;) {
		if ((id = readHeader(file, &length)) == AF_BEGIN) {
			if ((failed = readAreaPart(file)) == 0)
				movmem(savedOptions, &wantedKinds, sizeof(savedOptions));
		} else if (id == WATCHED_BEGIN)
			failed = readInterrupts(file);
		else {
			if (first)
				failed = 1;
			break;
		}
		first = 0;
	}
	return failed;
}

int far loadAreas(void)
{
	char *name;
	int file;
	int found;

	found = 0;
	if ((name = newNameWith(areasExtension)) != 0) {
		file = open(name, O_RDONLY | O_BINARY);
		dispose(name);
		if (file != -1) {
			if ((found = findMark(file)) != 0)
				readAreasAndSettings(file);
			close(file);
		}
	}
	return found;
}
#endif

#ifndef TDW
#pragma codeseg AREASET_TEXT
#endif

/* before newOption of the area is set to another value: when it is not the usual one now, the change that
   made it so is taken out of the list. The answer is that of cancelChangeOfArea() */
static int near pascal cancelOldOption(area far *a)
{
	address at;
	char value;
	int isSet;
	int place;

	at = a->at;
	value = newValue;
	isSet = 0;
	place = 0;
	switch (newOption) {
	case OPTION_TIMING:
		isSet = (newValue = a->options.timing) != TIMING_SEPARATE;
		break;
	case OPTION_ACTION:
		isSet = (newValue = a->options.action) != ACTION_NORMAL;
		break;
#ifdef BC30				/* match */
	default:
		break;
#endif
	}
	if (isSet)
		place = cancelChangeOfArea(&at, 0, CH_OPTION);
	newValue = value;
	return place;
}

/* newOption of the area A is set to newValue. What the callers give for ALL is not used */
void far pascal setNewOption(area far *a, int all)
{
	address at;

	at = a->at;
	redraw = 1;
	all = setArea(&at, -1, SA_ALWAYS);
	doTheChanges(all);
	if (!dialogState)
		updateScreen(0);
}

void far pascal areaNormalAction(area far *a)
{
	setNormal();
	setNewOption(a, cancelOldOption(a));
}

/* this and the next ones are the commands: the action that the area has already goes back to the normal one */
void far pascal toggleStops(area far *a)
{
	int place;
	int action;

	if (a) {
		place = 0;
		if ((action = a->options.action) != ACTION_NORMAL) {
			setNormal();
			place = cancelOldOption(a);
		}
		if (action != ACTION_STOP)
			setStop();
		setNewOption(a, place);
	}
}

void far pascal toggleTimingOfArea(area far *a)
{
	int place;

	if (a) {
		place = 0;
		if (a->options.timing) {
			useSeparate();
			place = cancelOldOption(a);
		} else
			useCombined();
		setNewOption(a, place);
	}
}

#ifdef BC30
void far pascal makeUsualArea(area far *a)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_WINDOW_PROCEDURE;
	newValue = 0;
	setNewOption(a, cancelOldOption(a));
}

void far pascal makeWindowProcedure(area far *a)
{
	changeToDo = CH_OPTION;
	newOption = OPTION_WINDOW_PROCEDURE;
	newValue = 1;
	setNewOption(a, 0);
}
#endif

void far pascal setSeparate(area far *a)
{
	useSeparate();
	setNewOption(a, cancelOldOption(a));
}

void far pascal makeCombined(area far *a)
{
	useCombined();
	setNewOption(a, 0);
}

void far pascal toggleAreaEnable(area far *a)
{
	int place;
	int action;

	if (a) {
		place = 0;
		if ((action = a->options.action) != ACTION_NORMAL) {
			setNormal();
			place = cancelOldOption(a);
		}
		if (action != ACTION_ENABLE)
			chooseEnable();
		setNewOption(a, place);
	}
}

void far pascal toggleDisableAtArea(area far *a)
{
	int place;
	int action;

	if (a) {
		place = 0;
		if ((action = a->options.action) != ACTION_NORMAL) {
			setNormal();
			place = cancelOldOption(a);
		}
		if (action != ACTION_DISABLE)
			chooseDisable();
		setNewOption(a, place);
	}
}

int far pascal findSelected(window *w, address *to)
{
	area far *a;

	if ((a = currentArea(w)) != 0) {
		*to = a->at;
		return 1;
	}
	return 0;
}

void far disposeOfAllAreas(void)
{
	disposeItems(areasRequests);
	forgetAreas();
}

void far startChanges(void)
{
	areasRequests = newList(5);
}

#ifndef TDW
#pragma codeseg
#endif

#ifndef BC30				/* there they are in the overlay of the pane, above */
area far * far currentArea(window *w)
{
	areasData *d;
	int n;

	if (countAreas()) {
		d = w->data;
		n = d->lines->line - 1;
		return d->sorting == BY_NAME ? areaByName(n) : areaAtPlace(n);
	}
	return 0;
}

int far removeThisArea(window *w)
{
	area far *a;
	address at;

	if ((a = currentArea(w)) != 0) {
		at = a->at;
		doTheChanges(setArea(&at, -1, SA_REMOVE));
	}
	return 0;
}

int far inspectAreaText(window *w)
{
	area far *a;

	if ((a = currentArea(w)) != 0)
		inspectAreaCode(a);
	else
		shortBeep();
}
#endif

int far doAll(void)
{
	requestAreasChange(0, 0, AREAS_ALL, menuAdds);
	doTheChanges(0);
	return 1;
}

int far useAModule(void)
{
	int module;
	int all;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else {
#ifdef BC30
		module = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber, (lineCounter)sourceModules, 0, 0, FIND_SORTED);
		if (module && (module = sourceModule(module)) != 0) {
#else
		if ((module = pickFromList(&headings[PICK_MODULE], (lineText)moduleNameNumber, WITHOUT_VALUE (lineCounter)sourceModules, 0, 0, FIND_SORTED)) != 0
		&& (module = sourceModule(module)) != 0) {
#endif
			all = 0;
			if (menuAdds == CH_REMOVE)
				all = dropRequestsForModule(module);
			requestAreasChange(moduleNameAt(module), 0, AREAS_MODULE, menuAdds);
			doTheChanges(all);
		}
	}
	return 1;
}

#ifdef BC30
int far askForRoutine(list **history, int title, int message, address *at)
{
	char *name;
	int answer;
	window *w;

	answer = 0;
	if ((name = askText(&headings[title], history)) != 0) {
		w = findKind(W_MODULE);
		addressOfThisWindow(w ? w : frontWindow, at);
		if (evaluateRoutine(at, name, 0)) {
			answer = setArea(at, 1, menuAdds);
			if (answer != -1) {
				doTheChanges(answer);
				answer = 1;
			}
		} else
			showMessage(&errors[message]);
		dispose(name);
	}
	return answer;
}

int far askARoutine(void)
{
	address at;

	if (menuAdds == CH_ADD)
		return askForRoutine(&areaHistory, ENTER_ROUTINE, NOT_A_ROUTINE, &at) > 0;
	return removeThisArea(frontWindow);
}

int far runAreasMenu(void)
{
	int answer;

	menuAdds = CH_ADD;
	if ((answer = runMenu(&addAreasMenu)) != 0)
		redraw = 1;
	return answer;
}

int far removeAreaMenu(void)
{
	int answer;

	menuAdds = CH_REMOVE;
	if ((answer = runMenu(&removeAreasMenu)) != 0)
		redraw = 1;
	return answer;
}
#else
int far askARoutine(void)
{
	char *name;
	address at;
	register int answer;	/* match: register */
	register window *w;	/* match: register */

	if (menuAdds == CH_ADD) {
		answer = 0;
		if ((name = askText(&headings[ENTER_ROUTINE], &areaHistory)) != 0) {
			addressOfThisWindow((w = findKind(W_MODULE)) != 0 ? w : frontWindow, &at);
			if (evaluateRoutine(&at, name, 0)) {
				if ((answer = setArea(&at, 1, menuAdds)) != -1) {
					doTheChanges(answer);
					answer = 1;
				} else
					answer = 0;
			} else
				showMessage(&errors[NOT_A_ROUTINE]);
			dispose(name);
		}
		return answer;
	}
	return removeThisArea(frontWindow);
}

static int near runWhatMenu(void)
{
	int answer;

	if ((answer = runMenu(&whatMenu)) != 0)
		redraw = 1;
	return answer;
}

int far runAreasMenu(void)
{
	menuAdds = CH_ADD;
	whatMenu.items[ITEM_ALL].text = "All routines";
	whatMenu.items[ITEM_ROUTINE].text = "Routine...";
	whatMenu.items[ITEM_ROUTINE].key = 'R';
	return runWhatMenu();
}

int far removeAreaMenu(void)
{
	menuAdds = CH_REMOVE;
	whatMenu.items[ITEM_ALL].text = "All areas";
	whatMenu.items[ITEM_ROUTINE].text = "This area";
	whatMenu.items[ITEM_ROUTINE].key = 'T';
	return runWhatMenu();
}
#endif

/* items of the dialog "Area options" */
#define FIRST_ACTION	1
#define FIRST_CALLERS	6
#define FIRST_TIMING	10
#ifdef BC30
#define WINDOW_PROCEDURE 12
#define MESSAGES_BUTTON	13
#endif
#define OK_BUTTON	BY_VERSION(12, 14)
extern dialogItem areaOptionItems[];
dialog optionsDialog = { { 0, 0 }, { BY_VERSION(56, 62), 9 }, 1, 0, 0, OK_BUTTON, "Area options", areaOptionItems };
dialogItem areaOptionItems[] = {
	{ DI_TEXT, { 1, 1 }, { 13, 4 }, BOX, "Operation" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Normal", 'N', { 0 }, BY_VERSION(125, 129), HT_AREA_OPERATION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Stop", 'S', { 0 }, BY_VERSION(125, 129), HT_AREA_OPERATION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Enable", 'E', { 0 }, BY_VERSION(125, 129), HT_AREA_OPERATION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Disable", 'D', { 0 }, BY_VERSION(125, 129), HT_AREA_OPERATION },
	{ DI_TEXT, { 18, 1 }, { 17, 3 }, BOX, "Callers" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "None", 'o', { 0 }, BY_VERSION(124, 128), HT_AREA_CALLERS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Immediate", 'I', { 0 }, BY_VERSION(124, 128), HT_AREA_CALLERS },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "All callers", 'A', { 0 }, BY_VERSION(124, 128), HT_AREA_CALLERS },
	{ DI_TEXT, { 39, 1 }, { 14, 2 }, BOX, "Timing" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Separate", 'p', { 0 }, BY_VERSION(123, 127), HT_AREA_TIMING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Combined", 'C', { 0 }, BY_VERSION(123, 127), HT_AREA_TIMING },
#ifdef BC30
	{ DI_CHECK, { 40, 5 }, { 0, 0 }, DF_STOP | DF_GROUP, "Window procedure", 'W', { 0 }, 400, HT_AREA_WINDOW_PROCEDURE },
	{ DI_BUTTON, { 40, 7 }, { 0, 0 }, DF_STOP | DF_GROUP, "Messages...", 'M', { 0 }, 399, HT_AREA_IS_WINDOW_PROCEDURE },
#endif
	{ DI_BUTTON, { 2, 7 }, { 0, 0 }, DF_AT_START | DF_STOP | DF_GROUP | DF_DEFAULT, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 12, 7 }, { 0, 0 }, DF_STOP | DF_GROUP | DF_CANCEL, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 26, 7 }, { 0, 0 }, DF_STOP | DF_GROUP | DF_HELP, helpTitle, 0, { 0 }, BY_VERSION(126, 130), HT_HELP },
	{ DI_END }
};
#define AREA		(*(area far **)context)

int far optionsBoxEvent(dialog *d, int item, int event, void *context, int key)
{
	int chosen;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, FIRST_ACTION, AREA->options.action);
		selectRadioButton(d, FIRST_CALLERS, AREA->options.callers);
		selectRadioButton(d, FIRST_TIMING, AREA->options.timing);
#ifdef BC30
		if (isWindows())
			switchBoxOn(d, WINDOW_PROCEDURE, AREA->options.isWindowProcedure);
		else
			setItemOff(d, WINDOW_PROCEDURE);
		if (isChecked(d, WINDOW_PROCEDURE))
			refreshItem(d, MESSAGES_BUTTON);
		else
			setItemOff(d, MESSAGES_BUTTON);
#endif
		return 1;
#ifdef BC30
	case DE_PRESSED:
		if (item == MESSAGES_BUTTON)
			chooseMessages(AREA);
		break;
	case DE_CHANGED:
		if (item == WINDOW_PROCEDURE)
			if (isChecked(d, WINDOW_PROCEDURE))
				refreshItem(d, MESSAGES_BUTTON);
			else
				setItemOff(d, MESSAGES_BUTTON);
		break;
#endif
	case DE_DONE:
		if (item == OK_BUTTON) {
			if ((chosen = whichIsOn(d, FIRST_ACTION)) != AREA->options.action)
				switch (chosen) {
				case ACTION_NORMAL:
					areaNormalAction(AREA);
					break;
				case ACTION_STOP:
					toggleStops(AREA);
					break;
				case ACTION_ENABLE:
					toggleAreaEnable(AREA);
					break;
				case ACTION_DISABLE:
					toggleDisableAtArea(AREA);
					break;
				}
			if ((chosen = whichIsOn(d, FIRST_CALLERS)) != AREA->options.callers) {
				switch (chosen) {
				case CALLERS_NONE:
					wantNoStack();
					break;
				case CALLERS_ONE:
					setCaller();
					break;
				case CALLERS_ALL:
					noteWholeStack();
					break;
				}
				setNewOption(AREA, 0);
			}
			if ((chosen = whichIsOn(d, FIRST_TIMING)) != AREA->options.timing)
				switch (chosen) {
				case TIMING_SEPARATE:
					setSeparate(AREA);
					break;
				case TIMING_COMBINED:
					makeCombined(AREA);
					break;
				}
#ifdef BC30
			if ((chosen = isChecked(d, WINDOW_PROCEDURE)) != AREA->options.isWindowProcedure) {
				switch (chosen) {
				case 0:
					makeUsualArea(AREA);
					break;
				case 1:
					makeWindowProcedure(AREA);
					break;
				}
				renewMessageAreas();
			}
#endif
		}
#ifndef BC30				/* match */
		break;
#endif
	}
	return 0;
}

int far setOptions(window *w)
{
	struct {
		area far *of;
		areaOptions before;		/* nothing looks at it */
	} edited;

	if ((edited.of = currentArea(w)) != 0) {
		edited.before = edited.of->options;
		runDialogBox(&optionsDialog, optionsBoxEvent, &edited);
	}
	return 0;
}

#ifdef BC30
void far setMenuAdds(char what)
{
	menuAdds = what;
}
#endif
