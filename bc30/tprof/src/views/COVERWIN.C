/* tprof bc30: ovr147 ovr148 ovr149 ovr150 */
/* opts: -mm -O -d -Y -Z */
/* tprofw bc30: seg039_0000 */
/* COVERWIN.C: the Coverage window. Its upper pane has the modules that the user has chosen, the lower one what of them was reached: a line for
   each block, or only for those that were never reached, or for each routine or module. The panes, the printing and the counting have
   overlays of their own */
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "COMMANDS.H"
#include "CONFIG.H"
#include "COVERAGE.H"
#include "DIALOG.H"
#include "HINTTEXT.H"
#include "KEYS.H"
#include "LISTPANE.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "MODWIN.H"
#include "PRINT.H"
#include "PROGRAM.H"
#include "ROUTINES.H"
#include "SCREEN.H"
#include "SRCWIN.H"
#include "TEXTS.H"
#include "TIMES.H"

#define SPEC_PANE	1
#define COVERAGE_PANE	2
#define SPEC_COLUMNS	12
#define NO_COVERAGE	43		/* errors: "Coverage analysis not available" */

/* what the window keeps in window.data */
typedef struct {
	listPane *specs;
	listPane *lines;
} coverageData;
#define DATA(w)		((coverageData *)(w)->data)

/* a line of the upper pane. They are carried out one after the other: "All", and "-MODULE" behind it, for instance */
typedef struct {
	int module;
	char without;			/* 1: this one is not looked at */
} coverageSpec;
#define ALL_MODULES	(-1)

/* a module that is looked at */
typedef struct {
	int module;
	unsigned blocks;
	unsigned unreached;
} coveredModule;

/* for the items of a list of pointers to TYPE: P points to each of them, and N counts from 1 */
#define EACH_ITEM(type, l, p, n)	(p = (type **)(l)->items, n = 1; (l)->count >= n; n++, p++)

list *coverageSpecs;
list *coveredModules;
char staleCoverage;
char specsChanged;			/* coveredModules has to be made anew */
unsigned blocksShown;			/* in all of coveredModules */
unsigned unreachedShown;
int routinesShown;			/* without the global ones */
unsigned blocksToPass;			/* findShownBlock() and findUnreachedBlock() count this down */
unsigned lastPlace;			/* the block that they found last: which one of its module, ... */
int lastBlock;				/* ... its number ... */
int lastCovered;			/* ... and the module. A block behind it is looked for from there */
unsigned greatestCount;			/* the length of a bar is measured by it */

unsigned char countBits = 1;
unsigned mostCount = 1;
char onlyUnreached = 0;
char grouping = 0;			/* GROUP_ */
#define GROUP_BLOCKS	0
#define GROUP_ROUTINES	1
#define GROUP_MODULES	2
char lineOrder = 0;			/* BY_ */
#define BY_ADDRESS	0
#define BY_COUNT	1

int far addAllModules(window *w);
int far removeAllModules(window *w);
int far addOneModule(window *w);
int far removeOneModule(window *w);
int far deleteSpec(window *w);
int far showBlockSource(window *w);
int far chooseCoverageDisplay(window *w);
int far followBlockSource(window *w);
int far coverageDisplayEvent(dialog *d, int item, int event, window **w);

extern menuItem MENU_FAR specItems[], MENU_FAR coverageItems[];
menu MENU_FAR specMenu = { specItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR specItems[] = {
	{ "Add\377all modules", 'A', addAllModules, 0, 0, 388, 0, 0, MI_CLOSES, HT_COVERAGE_ALL },
	{ "Remove\377all modules", 'R', removeAllModules, 0, 0, 389, 0, 0, MI_CLOSES, HT_COVERAGE_CLEAR },
	{ "Add\377module", 'M', addOneModule, 0, 0, 390, 0, 0, MI_CLOSES, HT_COVERAGE_ADD },
	{ "Remove\377module", 'V', removeOneModule, 0, 0, 391, 0, 0, MI_CLOSES, HT_COVERAGE_REMOVE },
	{ "Delete this item", 'D', deleteSpec, 0, 0, 392, 0, 0, MI_CLOSES, HT_COVERAGE_DELETE_ITEM },
	{ 0 }
};
menu MENU_FAR coverageMenu = { coverageItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR coverageItems[] = {
	{ "Display", 'D', chooseCoverageDisplay, 0, MF_ASKS, 428, 0, 0, MI_CLOSES, HT_COVERAGE_DISPLAY },
	{ "Position", 'P', followBlockSource, 0, 0, 427, 0, 0, MI_CLOSES, HT_COVERAGE_POSITION },
	{ "Module", 'M', showBlockSource, 0, 0, 393, 0, 0, MI_CLOSES, HT_COVERAGE_INSPECT },
	{ 0 }
};
paneType coveragePane = { showCoverage, coverageKeyPressed, 0, markCoverageLine, &coverageMenu, 0, 386 };
paneType specPane = { showCoverageSpecs, specKeyPressed, 0, markSpec, &specMenu, 0, 387 };
place leastCoverage = { 30, 5 }, usualCoverage = { 50, 8 };
windowType coverageWindow = { &leastCoverage, SET_DATA, WB_SINGLE, placeCoveragePanes, disposeCoverage, W_COVERAGE, sizeof(coverageData), 387 };

/* ---- the panes */
#ifndef TDW
#pragma codeseg COVERPANE_TEXT
#endif

void far showCoverageSpecs(window *w, int what)
{
	selectPane(w, SPEC_PANE);
	showList(w, DATA(w)->specs, what);
}

void far showCoverage(window *w, int what)
{
	selectPane(w, COVERAGE_PANE);
	refreshCoverage();
	showList(w, DATA(w)->lines, what);
}

int far specKeyPressed(window *w, int key)
{
	int answer = 1;

	if (isDeleteKey(key))
		deleteSpec(w);
	else
		answer = listKey(w, DATA(w)->specs, key);
	return answer;
}

int far coverageKeyPressed(window *w, int key)
{
	int answer = 1;

	if (key == K_ENTER)
		showBlockSource(w);
	else if (key == K_SPACE)
		followBlockSource(w);
	else
		answer = listKey(w, DATA(w)->lines, key);
	return answer;
}

int far markSpec(window *w, int what)
{
	return markCurrentItem(w, DATA(w)->specs, what, 0);
}

int far markCoverageLine(window *w, int what)
{
	return markCurrentItem(w, DATA(w)->lines, what, 0);
}

void far disposeCoverage(window *w)
{
	coverageData *d = w->data;

	if (w && d) {
		dispose(d->specs);
		dispose(d->lines);
	}
}

void far placeCoveragePanes(window *w)
{
	place size;

	size.column = SPEC_COLUMNS;
	addPane(w, 1, &size, &coveragePane);
	addPane(w, 0, 0, &specPane);
}

/* the text of a line of the upper pane, from 1 */
char * far specLine(int n)
{
	coverageSpec *s;

	s = listItem(coverageSpecs, n);
	if (s->module == ALL_MODULES)
		return "All";
	strcpy(scratch + 1, moduleNameAt(s->module));
	scratch[0] = s->without ? '-' : '+';
	return scratch;
}

int far countSpecs(void)
{
	if (profileMode != MODE_COVERAGE)
		return 0;
	return listCount(coverageSpecs);
}

int far findUnreachedBlock(int block, address *at, address *to)
{
	if (!blockCount(block)) {
		if (--blocksToPass == 0) {
			lastBlock = block;
			*to = *at;
			return 0;
		}
	}
	return 1;
}

void far pascal unreachedAddress(unsigned number, address *to)
{
	unsigned before = 0;
	int i;
	unsigned here;
	int module;

	for (i = 1; listCount(coveredModules) >= i; i++) {
		here = ((coveredModule *)listItem(coveredModules, i))->unreached;
		if (here && before + here >= number) {
			module = ((coveredModule *)listItem(coveredModules, i))->module;
			blocksToPass = number - before;
			if (blocksToPass > lastPlace && lastCovered == module) {
				blocksToPass -= lastPlace;
				lastPlace += blocksToPass;
				visitBlocksFrom(module, lastBlock + 1, findUnreachedBlock, to);
			} else {
				lastPlace = blocksToPass;
				lastCovered = module;
				visitBlocksOfModule(module, findUnreachedBlock, to);
			}
			break;
		}
		before += here;
	}
}

char * far pascal unreachedLine(int n)
{
	address at;
	char name[82];

	unreachedAddress(n, &at);
	symbolicAddress(&at, name, NAME_ANY);
	strcpy(scratch, name);
	return scratch;
}

int far findShownBlock(int block, address *at, address *to)
{
	if (--blocksToPass == 0) {
		lastBlock = block;
		*to = *at;
		return 0;
	}
	return 1;
}

void far pascal shownBlockAddress(unsigned number, address *to)
{
	unsigned before = 0;
	int i;
	unsigned here;
	int module;

	for (i = 1; listCount(coveredModules) >= i; i++) {
		here = ((coveredModule *)listItem(coveredModules, i))->blocks;
		if (here && before + here >= number) {
			module = ((coveredModule *)listItem(coveredModules, i))->module;
			blocksToPass = number - before;
			if (blocksToPass > lastPlace && lastCovered == module) {
				blocksToPass -= lastPlace;
				lastPlace += blocksToPass;
				visitBlocksFrom(module, lastBlock + 1, findShownBlock, to);
			} else {
				lastPlace = blocksToPass;
				lastCovered = module;
				visitBlocksOfModule(module, findShownBlock, to);
			}
			break;
		}
		before += here;
	}
}

static char * near pascal blockLine(int n, int room)
{
	address at;
	unsigned count;
	char name[82];
	char *end;

	if (lineOrder == BY_COUNT)
		n = blockInOrder(n);
	shownBlockAddress(n, &at);
	count = blockCount(lastBlock);
	symbolicAddress(&at, name, NAME_ANY);
	sprintf(scratch, "%-*.*s", nameWidth, nameWidth, name);
	end = scratch + nameWidth;
	sprintf(end, " %5u \xB3", count);
	if (greatestCount) {
		end += strlen(end);
		room -= end - scratch;
		if (room > 0)
			fillText(end, COUNT_BAR, room * count / greatestCount);
	}
	return scratch;
}

static char * near routineLine(int n, int room)
{
	address at;
	int module;
	unsigned reached, blocks;
	int routine;
	int percent;
	char name[82];
	char *end;

	routine = shownRoutine(n, &module);
	addressOfNumbered(routine, &at);
	nameAddress(&at, name, module == 0 ? NAME_GLOBAL : NAME_IN_MODULE);
	countBlocksOfRoutine(&at, &blocks, &reached);
	sprintf(scratch, "%-*.*s", nameWidth, nameWidth, name);
	end = scratch + nameWidth;
	sprintf(end, " Hit %4d of %4d \xB3", reached, blocks);
	if (reached) {
		percent = 100L * reached / blocks;
		end += strlen(end);
		room -= end - scratch;
		if (room > 0)
			fillText(end, COUNT_BAR, room * percent / 100);
	}
	return scratch;
}

/* the text of a line of the lower pane, from 1 */
char * far coverageLine(int n, window *w)
{
	int room;

	room = insideWidth(w) - 1;
	if (grouping == GROUP_BLOCKS) {
		if (onlyUnreached == 1)
			return unreachedLine(n);
		else
			return blockLine(n, room);
	} else if (grouping == GROUP_MODULES) {
		coveredModule *m;
		unsigned reached;
		int percent;
		char *end;

		m = listItem(coveredModules, n);
		reached = m->blocks - m->unreached;
		sprintf(scratch, "Module %8s  Hit %4d of %4d \xB3", moduleNameAt(m->module), reached, m->blocks);
		if (reached) {
			percent = 100L * reached / m->blocks;
			end = scratch + strlen(scratch);
			room -= end - scratch;
			if (room > 0)
				fillText(end, COUNT_BAR, room * percent / 100);
		}
		return scratch;
	} else
		return routineLine(n, room);
}

int far countCoverageLines(void)
{
	if (grouping == GROUP_BLOCKS) {
		if (onlyUnreached == 1)
			return unreachedShown;
		else
			return blocksShown;
	} else if (grouping == GROUP_MODULES)
		return listCount(coveredModules);
	else
		return countShownGlobals() + routinesShown;
}

#ifndef TDW
#pragma codeseg
#endif

/* ---- the window */

int far pascal newCoverageWindow(place *size, int height)
{
	rectangle frame;
	place *wanted;
	place half;

	if (!hasProgramName()) {
		showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
	if (!showKind(W_COVERAGE)) {
		wanted = size ? size : &usualCoverage;
		if (height < 0) {
			int rows;

			rows = heightOf(&ownScreen);
			half.column = 79;
			half.row = rows / 2 - (rows % 2 ? 3 : 4);
			wanted = &half;
		}
		placeAtCursor(&frame, wanted);
		{			/* match: W and ROWS have the same register */
			window *w;
			coverageData *d;

			if ((w = buildWindow(&frame, &coverageWindow)) != 0) {
				if (!coverageSpecs)
					coverageSpecs = newList(0);
				d = w->data;
				d->specs = NEW_LINES(specLine, countSpecs, 0);
				d->lines = NEW_LINES(coverageLine, countCoverageLines, w);
				redraw = 1;
				setCurrentTitle(w, "Coverage");
				addWindow(w);
			} else
				return 0;
		}
	}
	return 1;
}

void far findMostHits(void)
{
	greatestCount = mostHits();
	staleCoverage = 1;
}

static void far drawCoverageWindow(window *w)
{
	int pane = w->pane;

	if (w == frontWindow && !menusOpen && !dialogState) {
		showCoverageSpecs(w, PS_DRAW);
		showCoverage(w, PS_DRAW);
	} else {
		changeOfKind(w, W_COVERAGE);
		if (!dialogState)
			updateScreen(0);
	}
	if (w == frontWindow)
		changePane(w, pane);
}

/* the number of a line that says the same, or 0 */
static int far findSpec(coverageSpec *s)
{
	coverageSpec **p;
	unsigned n;

	for EACH_ITEM(coverageSpec, coverageSpecs, p, n)
		if (s->module == (*p)->module && s->without == (*p)->without)
			return n;
	return 0;
}

int far addAllModules(window *w)
{
	coverageSpec *s;

	disposeItems(coverageSpecs);
	s = newZeroed(sizeof(coverageSpec));
	s->module = ALL_MODULES;
	addItem(coverageSpecs, s);
	specsChanged = 1;
	drawCoverageWindow(frontWindow);
	redrawAreas();
	return 1;
}

int far removeAllModules(window *w)
{
	disposeItems(coverageSpecs);
	specsChanged = 1;
	drawCoverageWindow(frontWindow);
	redrawAreas();
	return 1;
}

/* a line that takes the module out goes; a new one is only needed without "All" */
int far addOneModule(window *w)
{
	int module;
	coverageSpec *s;
	int opposite;
	char hasAll;
	char needed;

	if ((module = pickWithSource()) != 0) {
		s = newZeroed(sizeof(coverageSpec));
		s->without = 0;
		s->module = module;
		if (!findSpec(s)) {
			needed = 0;
			s->module = ALL_MODULES;
			hasAll = findSpec(s);
			s->module = module;
			s->without = 1;
			if ((opposite = findSpec(s)) != 0) {
				removeRange(coverageSpecs, opposite, 1, 1);
				specsChanged = 1;
				if (!hasAll)
					needed = 1;
			} else if (!hasAll)
				needed = 1;
			if (needed) {
				s->without = 0;
				addItem(coverageSpecs, s);
				s = 0;
				specsChanged = 1;
			}
		}
		drawCoverageWindow(frontWindow);
		redrawAreas();
		dispose(s);
	}
	return 1;
}

int far removeOneModule(window *w)
{
	int module;
	coverageSpec *s;
	int opposite;
	char hasAll;
	char needed;

	if ((module = pickLoadedModule()) != 0) {
		s = newZeroed(sizeof(coverageSpec));
		s->without = 1;
		s->module = module;
		if (!findSpec(s)) {
			needed = 0;
			s->without = 0;
			s->module = ALL_MODULES;
			hasAll = findSpec(s);
			s->module = module;
			if ((opposite = findSpec(s)) != 0) {
				removeRange(coverageSpecs, opposite, 1, 1);
				specsChanged = 1;
			}
			if (hasAll)
				needed = 1;
			if (needed) {
				s->without = 1;
				addItem(coverageSpecs, s);
				s = 0;
				specsChanged = 1;
			}
		}
		dispose(s);
		drawCoverageWindow(frontWindow);
		redrawAreas();
	}
	return 1;
}

int far deleteSpec(window *w)
{
	if (countSpecs()) {
		removeRange(coverageSpecs, DATA(w)->specs->line, 1, 1);
		specsChanged = 1;
		drawCoverageWindow(w);
		redrawAreas();
	}
	return 1;
}

/* shows the source of the selected line */
static int far showSourceOf(window *w, int leave)
{
	coverageData *d;
	int n;
	address at;

	if (countCoverageLines()) {
		d = w->data;
		n = d->lines->line;
		if (grouping == GROUP_BLOCKS) {
			if (onlyUnreached == 0) {
				if (lineOrder == BY_COUNT)
					n = blockInOrder(n);
				shownBlockAddress(n, &at);
			} else
				unreachedAddress(n, &at);
		} else if (grouping == GROUP_MODULES) {
			coveredModule *m;

			m = listItem(coveredModules, n);
			viewModuleNumber(m->module);
		} else {
			int module;
			int routine;

			routine = shownRoutine(n, &module);
			addressOfNumbered(routine, &at);
		}
		if (grouping != GROUP_MODULES)
			showSourceCode(&at);
		if (!leave)
			bringToFront(w);
	}
	return 1;
}

int far showBlockSource(window *w)
{
	return showSourceOf(w, 1);
}

/* the same, but the Coverage window stays the current one */
int far followBlockSource(window *w)
{
	return showSourceOf(w, 0);
}

/* ---- printing */
#ifndef TDW
#pragma codeseg COVERPRINT_TEXT
#endif

static void near pascal printBlockLine(int n, int room, char *line)
{
	address at;
	unsigned count;
	char *end;

	if (lineOrder == BY_COUNT)
		n = blockInOrder(n);
	shownBlockAddress(n, &at);
	count = blockCount(lastBlock);
	symbolicAddress(&at, scratch, NAME_ANY);
	sprintf(line, "%-*.*s", nameWidth, nameWidth, scratch);
	end = line + nameWidth;
	sprintf(end, " %5u %c", count, printedLines[printsGraphics]);
	if (greatestCount) {
		end += strlen(end);
		room -= end - line;
		if (room > 0)
			fillText(end, printedBars[printsGraphics], room * count / greatestCount);
	}
	putALine(line);
}

static void near printRoutineLine(int n, int room, char *line)
{
	address at;
	int module;
	unsigned reached, blocks;
	int routine;
	int percent;
	char *end;

	routine = shownRoutine(n, &module);
	addressOfNumbered(routine, &at);
	nameAddress(&at, scratch, module == 0 ? NAME_GLOBAL : NAME_IN_MODULE);
	countBlocksOfRoutine(&at, &blocks, &reached);
	sprintf(line, "%-*.*s", nameWidth, nameWidth, scratch);
	end = line + nameWidth;
	sprintf(end, " Hit %4d of %4d %c", reached, blocks, printedLines[printsGraphics]);
	if (reached) {
		percent = 100L * reached / blocks;
		end += strlen(end);
		room -= end - line;
		if (room > 0)
			fillText(end, printedBars[printsGraphics], room * percent / 100);
	}
	putALine(line);
}

static void far printCoverageLine(int n)
{
	int room;
	char line[PRINTED_LINE];

	room = paperWide();
	if (grouping == GROUP_BLOCKS) {
		if (onlyUnreached == 1)
			putALine(unreachedLine(n));
		else
			printBlockLine(n, room, line);
	} else if (grouping == GROUP_MODULES) {
		coveredModule *m;
		unsigned reached;
		int percent;
		char *end;

		m = listItem(coveredModules, n);
		reached = m->blocks - m->unreached;
		sprintf(line, "Module %8s  Hit %4d of %4d %c", moduleNameAt(m->module), reached, m->blocks, printedLines[printsGraphics]);
		if (reached) {
			percent = 100L * reached / m->blocks;
			end = line + strlen(line);
			room -= end - line;
			if (room > 0)
				fillText(end, printedBars[printsGraphics], room * percent / 100);
		}
		putALine(line);
	} else
		printRoutineLine(n, room, line);
}

void far pascal printCoverage(window *w)
{
	int count;
	int n;

	if ((count = countSpecs()) != 0) {
		putALine("Coverage Specification");
		printLine("");
		for (n = 1; n <= count; n++)
			printLine(specLine(n));
		if ((count = countCoverageLines()) != 0) {
			printLine("");
			printLine("Coverage Statistics");
			printLine("");
			for (n = 1; n <= count; n++)
				printCoverageLine(n);
		}
	}
}

#ifndef TDW
#pragma codeseg
#endif

/* ---- the modules that are covered */

int far hasBlocks(void)
{
	if (blockTotal == 0) {
		showMessage(&errors[NO_COVERAGE]);
		return 0;
	}
	return 1;
}

void far coverModule(int module)
{
	coverageSpec *s;

	s = newZeroed(sizeof(coverageSpec));
	if (!coverageSpecs)
		coverageSpecs = newList(0);
	else
		disposeItems(coverageSpecs);
	s->without = 0;
	s->module = module ? module : ALL_MODULES;
	addItem(coverageSpecs, s);
	specsChanged = 1;
	changedKind(W_COVERAGE);
	redrawAreas();
}

/* ---- the counts for the window */
#ifndef TDW
#pragma codeseg COVERCOUNT_TEXT
#endif

/* a blockVisitor */
int far countBlockOfModule(int block, address *at, coveredModule *m)
{
	m->blocks++;
	if (!blockCount(block))
		m->unreached++;
	return 1;
}

/* for forEach() */
int far countModuleBlocks(coveredModule *m)
{
	m->unreached = m->blocks = 0;
	visitBlocksOfModule(m->module, countBlockOfModule, m);
	unreachedShown += m->unreached;
	blocksShown += m->blocks;
	routinesShown += routinesCountedIn(m->module);
	return 1;
}

static void near pascal addCovered(int module)
{
	coveredModule *m;

	if (blocksInModule(module))
		if ((m = newZeroed(sizeof(coveredModule))) != 0) {
			m->module = module;
			addItem(coveredModules, m);
		}
}

static void near removeCovered(int module)
{
	int n;

	if ((n = placeOfModule(module)) != 0)
		removeRange(coveredModules, n, 1, 1);
}

void far refreshCoverage(void)
{
	coverageSpec **p;
	unsigned n;
	int module;

	if (specsChanged) {
		lastCovered = lastPlace = lastBlock = 0;
		staleCoverage = 1;
		disposeListAndItems(coveredModules);
		coveredModules = newList(0);
		if (listCount(coverageSpecs)) {
			for EACH_ITEM(coverageSpec, coverageSpecs, p, n)
				if ((*p)->module == ALL_MODULES)
					for (module = 1; module <= headerOfSymbols.modules; module++)
						addCovered(module);
				else if ((*p)->without)
					removeCovered((*p)->module);
				else
					addCovered((*p)->module);
			specsChanged = 0;
		}
		findShownGlobals();
	}
	if (staleCoverage) {
		routinesShown = blocksShown = unreachedShown = 0;
		forEach(coveredModules, (visitor)countModuleBlocks, 0);
		if (mostCount > 1) {
			int i;
			int before = 0;
			coveredModule *m;

			for (i = 1; listCount(coveredModules) >= i; i++) {
				m = listItem(coveredModules, i);
				numberBlocks(before, m->blocks);
				before += m->blocks;
			}
			sortBlocks(blocksShown);
		}
		staleCoverage = 0;
	}
}

void far pascal visitBlocks(blockVisitor visit, void *context)
{
	coveredModule **p;
	unsigned n;

	refreshCoverage();
	if (coveredModules)
		for EACH_ITEM(coveredModule, coveredModules, p, n)
			if (!visitBlocksOfModule((*p)->module, visit, context))
				break;
}

int far specCount(void)
{
	return listCount(coverageSpecs);
}

/* ---- in the files .tfa */
#ifndef TDW
#pragma codeseg COVERPRINT_TEXT
#endif

int far pascal readCoverageSpecs(int file)
{
	int id;
	int length;
	int failed = 0;

	if (profileMode == MODE_COVERAGE) {
		if (!coverageSpecs)
			coverageSpecs = newList(0);
		else
			disposeItems(coverageSpecs);
		specsChanged = 1;
	}
	while ((id = readHeader(file, &length)) != AR_COVERAGE_END) {
		int done = 0;

		if (profileMode == MODE_COVERAGE)
			if (id == AR_COVERAGE_SPEC) {
				coverageSpec s;
				coverageSpec *made;

				readRecordFromFile(file, done = smaller(length, sizeof(coverageSpec)), &s);
				if (done == sizeof(coverageSpec)) {
					made = newZeroed(sizeof(coverageSpec));
					*made = s;
					addItem(coverageSpecs, made);
				}
			} else if (id == AR_COVERAGE_MOST) {
				unsigned before = mostCount;

				readRecordFromFile(file, done = smaller(length, sizeof(mostCount)), &mostCount);
				setMostCount(mostCount);
				if (mostCount != before)
					useAreaLimit(0, 0, 1);
			} else {
				failed = 1;
				break;
			}
		if (!skipRecord(file, length - done))
			failed = 1;
	}
	specsChanged = 1;
	changedKind(W_COVERAGE);
	return failed;
}

int far pascal saveCoverageSpecs(int file)
{
	int n;
	coverageSpec *s;

	if (coverageSpecs) {
		writeRecordToFile(file, AR_COVERAGE, 0, 0);
		writeRecordToFile(file, AR_COVERAGE_MOST, sizeof(mostCount), &mostCount);
		for (n = 1; listCount(coverageSpecs) >= n; n++) {
			s = listItem(coverageSpecs, n);
			writeRecordToFile(file, AR_COVERAGE_SPEC, sizeof(coverageSpec), s);
		}
		return writeRecordToFile(file, AR_COVERAGE_END, 0, 0);
	}
	return 1;
}

#ifndef TDW
#pragma codeseg
#endif

int far placeOfModule(int module)
{
	coveredModule **p;
	unsigned n;

	if (coveredModules)
		for EACH_ITEM(coveredModule, coveredModules, p, n)
			if ((*p)->module == module)
				return n;
	return 0;
}

int far pascal selectedBlockAddress(window *w, address *to)
{
	int n;

	if (w->pane == COVERAGE_PANE) {
		n = DATA(w)->lines->line;
		if (grouping == GROUP_BLOCKS) {
			if (onlyUnreached == 0)
				shownBlockAddress(n, to);
			else
				unreachedAddress(n, to);
			return 1;
		} else if (grouping == GROUP_ROUTINES) {
			int module;
			int routine;

			routine = shownRoutine(n, &module);
			addressOfNumbered(routine, to);
			return 1;
		}
	}
	return 0;
}

int far setMostCount(unsigned most)
{
	int before = countBits;

	mostCount = most;
	countBits = most == 1 ? 1 : most > 0xFF ? 16 : 8;
	onlyUnreached = countBits == 1 ? 1 : 0;
	return countBits != before ? 1 : 0;
}

/* bug (read, not run): the block's number in the symbol table becomes the number of the line, which is right only while the window has all
   modules, in their order */
void far selectBlockAt(address *at)
{
	window *w;
	coverageData *d;
	int block;

	if ((w = findKind(W_COVERAGE)) != 0) {
		d = w->data;
		if (grouping == GROUP_BLOCKS) {
			block = blockAt(at, 0);
			if (onlyUnreached == 1 || lineOrder == BY_COUNT)
				return;
			d->lines->top = d->lines->line = block;
			drawCoverageWindow(w);
		}
	}
}

/* ---- "Display" */
#define ITEM_WHICH	1
#define ITEM_SORT	4
#define ITEM_GROUPING	7
#define ITEM_OK		10

extern dialogItem coverageDisplayItems[];
dialog coverageDisplay = { { 0, 0 }, { 33, 10 }, 1, 0, 0, ITEM_OK, "Coverage Display", coverageDisplayItems };
dialogItem coverageDisplayItems[] = {
	{ DI_TEXT, { 1, 0 }, { 13, 2 }, BOX, "Display" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "All", 'A', { 0 }, 429, HT_COVERAGE_WHICH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Not hit", 'N', { 0 }, 429, HT_COVERAGE_WHICH },
	{ DI_TEXT, { 1, 4 }, { 13, 2 }, BOX, "Sort" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Address", 'd', { 0 }, 431, HT_COVERAGE_SORT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Count", 'C', { 0 }, 431, HT_COVERAGE_SORT },
	{ DI_TEXT, { 17, 0 }, { 13, 3 }, BOX, "Group" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Block", 'B', { 0 }, 430, HT_COVERAGE_GROUPING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Routine", 'R', { 0 }, 430, HT_COVERAGE_GROUPING },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Module", 'M', { 0 }, 430, HT_COVERAGE_GROUPING },
	{ DI_BUTTON, { 2, 8 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 10, 8 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 22, 8 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 432, HT_HELP },
	{ DI_END }
};

static void near setWhich(dialog *d, int on)
{
	if (on) {
		refreshItem(d, ITEM_WHICH);
		refreshItem(d, ITEM_WHICH + 1);
	} else {
		setItemOff(d, ITEM_WHICH);
		setItemOff(d, ITEM_WHICH + 1);
	}
}

static void near setGrouping(dialog *d, int on)
{
	if (on) {
		refreshItem(d, ITEM_GROUPING);
		refreshItem(d, ITEM_GROUPING + 1);
		refreshItem(d, ITEM_GROUPING + 2);
	} else {
		setItemOff(d, ITEM_GROUPING);
		setItemOff(d, ITEM_GROUPING + 1);
		setItemOff(d, ITEM_GROUPING + 2);
	}
}

static void near setSorting(dialog *d, int on)
{
	if (on) {
		refreshItem(d, ITEM_SORT);
		refreshItem(d, ITEM_SORT + 1);
	} else {
		setItemOff(d, ITEM_SORT);
		setItemOff(d, ITEM_SORT + 1);
	}
}

/* only blocks can be sorted, or left out when they were reached; and with counts of one bit there is nothing to sort */
int far coverageDisplayEvent(dialog *d, int item, int event, window **w)
{
	int changed;
	int which;
	int group;
	int order;

	switch (event) {
	case DE_PREPARE:
		selectRadioButton(d, ITEM_WHICH, onlyUnreached);
		selectRadioButton(d, ITEM_GROUPING, grouping);
		selectRadioButton(d, ITEM_SORT, lineOrder);
		if (mostCount == 1 || onlyUnreached == 1 || grouping != GROUP_BLOCKS)
			setSorting(d, 0);
		else
			setSorting(d, 1);
		if (grouping == GROUP_BLOCKS) {
			d->first = onlyUnreached + ITEM_WHICH;
			setWhich(d, 1);
		} else {
			d->first = grouping + ITEM_GROUPING;
			setWhich(d, 0);
		}
		if (onlyUnreached == 0)
			setGrouping(d, 1);
		else
			setGrouping(d, 0);
		break;
	case DE_CHANGED:
		switch (item) {
		case ITEM_GROUPING:
			setWhich(d, 1);
			if (mostCount != 1)
				setSorting(d, 1);
			break;
		case ITEM_GROUPING + 1:
		case ITEM_GROUPING + 2:
			setWhich(d, 0);
			if (mostCount != 1)
				setSorting(d, 0);
			break;
		case ITEM_WHICH:
			setGrouping(d, 1);
			if (mostCount != 1)
				setSorting(d, 1);
			break;
		case ITEM_WHICH + 1:
			setGrouping(d, 0);
			if (mostCount != 1)
				setSorting(d, 0);
			break;
		}
		break;
	case DE_DONE:
		if (item == ITEM_OK) {
			changed = 0;
			if ((which = whichIsOn(d, ITEM_WHICH)) != onlyUnreached) {
				onlyUnreached = which;
				changed = 1;
			}
			if ((group = whichIsOn(d, ITEM_GROUPING)) != grouping) {
				grouping = group;
				changed = 1;
			}
			if (mostCount != 1)
				if ((order = whichIsOn(d, ITEM_SORT)) != lineOrder) {
					lineOrder = order;
					changed = 1;
				}
			if (changed) {
				specsChanged = 1;
				redraw = 1;
				changeOfKind(*w, W_COVERAGE);
			}
		}
		break;
	}
	return 0;
}

int far chooseCoverageDisplay(window *w)
{
	window *which = w;

	return runDialogBox(&coverageDisplay, (dialogHandler)coverageDisplayEvent, &which);
}
