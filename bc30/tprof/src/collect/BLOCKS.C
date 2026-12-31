/* tprof bc30: ovr108 */
/* opts: -mm -O -d -Y -Z */
/* BLOCKS.C: the blocks for the coverage analysis, as the symbol table has them, and the routines that the Coverage window can show.

   The table has for each segment the number of its first block, and for each block its offset. How many there are in a segment is in
   segmentsByCoverage, once the symbols are loaded. Which module a block belongs to is known only from the segments that the module
   has lines in */
#include "COVERAGE.H"
#include "ROUTINES.H"

typedef struct {		/* global routines that follow one another by name and are in the same module */
	int module;
	int first;
	int count;
} globalRange;

int far pascal firstBlockOfSegment(int segment)
{
	return *(int far *)recordAt(segment, T_COVERAGE);
}

unsigned far * far pascal offsetOfBlock(unsigned block)
{
	return recordAt(block, T_COVERAGE_OFFSETS);
}

static void near pascal blocksOfSegment(int segment, unsigned *count, unsigned *first)
{
	*first = firstBlockOfSegment(segment);
	*count = *(symbolTable->segmentsByCoverage + segment - 1);
}

/* from block FROM on, when it is not 0 */
static int near pascal visitBlocksOfSegment(int segment, unsigned from, blockVisitor visit, void *context)
{
	unsigned count, first;
	address at;

	at.segment = SEGMENT_OF(codeSegmentNumber(segment));
	blocksOfSegment(segment, &count, &first);
	if (first && (!from || from >= first && first + count > from)) {
		if (from) {
			count -= from - first;
			first = from;
		}
		while (count--) {
			at.offset = *offsetOfBlock(first);
			if (!visit(first++, &at, context))
				return 0;
		}
	}
	return 1;
}

/* nothing in the program calls it */
void far pascal visitAllBlocks(blockVisitor visit, void *context)
{
	unsigned segment;

	if (headerOfSymbols.segments && blockTotal)
		for (segment = 1; segment <= headerOfSymbols.segments; segment++)
			if (!visitBlocksOfSegment(segment, 0, visit, context))
				break;
}

unsigned far blocksOfProgram(void)
{
	return blockTotal;
}

int far pascal visitBlocksOfModule(int module, blockVisitor visit, void *context)
{
	return visitBlocksFrom(module, 0, visit, context);
}

int far pascal visitBlocksFrom(int module, unsigned first, blockVisitor visit, void *context)
{
	int result = 1;
	moduleRecord far *m;
	int n, left;
	list *seen;
	int segment;

	if (module) {
		m = moduleRecordAt(module);
		n = m->correlations;
		left = m->correlationCount;
		seen = newList(0);
		while (left--) {
			segment = correlationRecord(n++)->segment;
			if (!findItem(seen, (void *)segment)) {
				if (!visitBlocksOfSegment(segment, first, visit, context)) {
					result = 0;
					break;
				}
				addItem(seen, (void *)segment);
			}
		}
		disposeList(seen);
	}
	return result;
}

int far blocksInModule(int module)
{
	moduleRecord far *m;
	int n, left;
	unsigned all;
	list *seen;
	int segment;
	unsigned count, first;

	m = moduleRecordAt(module);
	n = m->correlations;
	left = m->correlationCount;
	all = 0;
	seen = newList(0);
	while (left--) {
		segment = correlationRecord(n++)->segment;
		if (!findItem(seen, (void *)segment)) {
			blocksOfSegment(segment, &count, &first);
			all += count;
			addItem(seen, (void *)segment);
		}
	}
	disposeList(seen);
	return all;
}

/* for findSorted() */
int far pascal compareWithBlock(unsigned offset, unsigned far *block)
{
	return compareNumbers(offset, *block);
}

/* blockAt() among the COUNT blocks from FIRST on.
   bug (read, not run): while tablesInFile it finds a block only when AT is exactly where it begins: otherwise n becomes 0 before the
   last part, which would take the next one or the one before */
static int near pascal findBlock(address *at, unsigned count, unsigned first, int next)
{
	unsigned far *p;
	unsigned n = 0;

	if (tablesInFile) {
		unsigned from = first;
		unsigned probe;
		unsigned left = count;
		unsigned half;
		int order = 0;

		while (left > 0) {
			half = left >> 1;
			n = probe = from + half;
			order = compareWithBlock(at->offset, offsetOfBlock(probe));
			if (order == 0)
				break;
			if (order < 0)
				left = half;
			else {
				n = from = probe + 1;
				left = left - half - 1;
			}
		}
		if (order)
			n = 0;
	} else {
		p = findSorted((void *)at->offset, (char far *)offsetOfBlock(first), count, sizeof(unsigned),
			(comparison)compareWithBlock);
		if (p)
			n = numberOfRecord(p, T_COVERAGE_OFFSETS);
		else if (lastProbe)
			n = numberOfRecord(lastProbe, T_COVERAGE_OFFSETS);
	}
	if (n) {
		int order;

		order = compareWithBlock(at->offset, offsetOfBlock(n));
		if (next && order > 0) {
			n++;
			if (first + count <= n)
				n = 0;
		} else if (!next && order < 0) {
			n--;
			if (n < first)
				n = 0;
		}
	}
	if (n) {
		p = offsetOfBlock(n);
		at->offset = *p;
		return n;
	}
	return 0;
}

int far pascal blockAt(address *at, int next)
{
	unsigned count, first;

	blocksOfSegment(segmentNumberFromAddress(at), &count, &first);
	return findBlock(at, count, first, next);
}

/* ---- the routines that the window shows: first the global ones, by name, then those of one module after the other */

int far routinesCountedIn(int module)
{
	return *(routinesOfModules + module - 1);
}

/* the symbol of the routine with this number among those of the modules; MODULE is the one that it is in */
static int far routineOfModules(unsigned number, int *module)
{
	unsigned before = 0;
	unsigned m;
	unsigned count;

	for (m = 0; m < headerOfSymbols.modules; m++) {
		count = routinesOfModules[m];
		if (before + count >= number) {
			*module = m + 1;
			return routineOfModule(m + 1, number - before);
		}
		before += count;
	}
	return 0;
}

int far pascal shownRoutine(unsigned number, int *module)
{
	int symbol = 0;

	*module = 0;
	if (symbolTable->units && number <= routineGlobals)
		symbol = procedureInUnit(number);
	else if ((symbol = shownGlobal(number)) == 0)
		symbol = routineOfModules(number - countShownGlobals(), module);
	return symbol;
}

/* the blocks of the routine that is at AT, and how many of them were reached. AT becomes the beginning of the first */
void far pascal countBlocksOfRoutine(address *at, unsigned *blocks, unsigned *reached)
{
	int segment;
	unsigned count, first;
	int number;
	unsigned far *p;
	scope far *s;
	unsigned last;

	*blocks = *reached = 0;
	segment = segmentNumberFromAddress(at);
	blocksOfSegment(segment, &count, &first);
	if (segment) {
		number = searchScopeOfAddress(at, codeSegmentNumber(segment));
		if (number) {
			s = scopeRecordAt(number);
			last = s->offset + s->length - 1;
			first = findBlock(at, count, first, 0);
			p = offsetOfBlock(first);
			while (*p <= last) {
				++*blocks;
				if (blockCount(first++))
					++*reached;
				p = tablesInFile ? offsetOfBlock(first) : p + 1;
			}
		}
	}
}

/* fills shownGlobals.
   bug (read, not run): the last range gets one routine too few, when it reaches to the end */
void far findShownGlobals(void)
{
	unsigned module;
	unsigned far *p;
	int total;
	globalRange *range;
	int n;
	globalRange *made;

	if (symbolTable->globalCount) {
		module = 0;
		p = globalModules;
		total = numberOfGlobalNames();
		range = 0;
		if (!shownGlobals)
			shownGlobals = newList(1);
		else
			disposeItems(shownGlobals);
		for (n = 1; n <= total; n++, p++)
			if (*p != module) {
				if (range)
					range->count = n - range->first;
				if (*p && placeOfModule(*p)) {
					made = newZeroed(sizeof(globalRange));
					made->module = *p;
					made->first = n;
					addItem(shownGlobals, range = made);
				} else
					range = 0;
				module = *p;
			}
		if (range)
			range->count = total - range->first;
	}
}

int far countShownGlobals(void)
{
	int all = 0;

	if (listCount(shownGlobals)) {
		globalRange **p;
		unsigned n;

		for (p = (globalRange **)shownGlobals->items, n = 0; shownGlobals->count > n; n++, p++)
			all += (*p)->count;
	}
	return all;
}

int far shownGlobal(unsigned number)
{
	if (listCount(shownGlobals)) {
		unsigned before = 0;
		globalRange **p;
		unsigned n;

		for (p = (globalRange **)shownGlobals->items, n = 0; shownGlobals->count > n; n++, p++) {
			if (before + (*p)->count >= number)
				return (*p)->first + number - before - 1;
			before += (*p)->count;
		}
	}
	return 0;
}
