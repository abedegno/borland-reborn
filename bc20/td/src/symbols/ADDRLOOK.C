/* target: ovr141 */
/* tprof: ovr088 ovr089 seg013 */
/* tdw: seg009_0000 */
/* td286: seg034 */
/* td286 bc30: seg036 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr148 */
/* tprof bc30: ovr098 ovr099 seg015 */
/* tdw bc30: seg010_0000 */
/* tprofw bc30: seg015_0000 */
/* ADDRLOOK.C: from an address to its segment, module, symbol and line, and from a line to its address.
   The last segment and the last line that were found are kept, as the next question is often about the same place */
#include "PRIVATE.H"
#include "PROGRAM.H"
#include "SYMBOLS.H"
#include "SYMLOAD.H"
#include "OVERLAYS.H"
#include "PASUNITS.H"
#if defined(BC30) && !defined(TD286)
#include "WINPROG.H"
#include "LOADPROG.H"
#endif

/* variables that the headers declare */
char withOverlays;
symbol far *foundSymbol;
debugHeader headerOfSymbols;
debugExtension debugExtra;
#if defined(BC30) && !defined(TD286)
long unusedLong;
void far *lastProbe;
#endif
int chosenModule;
char spelledName[NAME_SIZE];
char currentLanguage;
list *directoriesToSearch;
PRIVATE symbolTables tablesOfSymbols;

/* and what is kept from the last search. match: _BSS of 3.0 shows this order */
#ifdef PROFILER
int codeLineBytes;
#endif
PRIVATE address lastLineAddress;	/* the last address whose line was looked up */
static int recentLine;			/* what was found for it: the line; negative when the address is inside the line, */
static int fileOfLine;			/* the file (its number among all), */
static int moduleOfLastLine;		/* and the module */
PRIVATE int segmentFoundNumber;		/* the number of segmentBefore, or 0 */
PRIVATE segmentRecord segmentBefore;	/* the segment of the last address that was looked up */
PRIVATE char classWanted;		/* of a symbol. 0: anything but typedefs and tags; otherwise only this SC_ */

/* Turbo Debugger for Windows and Turbo Debugger 286 have SEARCH.C, SYMRECS.C, this file, SYMBOLS.C and NAMELIST.C as one module, in
   this order; in the first the last function of SYMRECS.C is at the end, the second does not have it */
#if defined(TDW) || defined(TD286)
#include "SEARCH.C"
#include "SYMRECS.C"
#endif

/* The profiler has SYMRECS.C and this file as one module, ovr088, and the functions that the timer needs stay in
   memory. It knows no Windows programs: the segments of its symbols are real ones, never numbers */
#if defined(PROFILER) && !defined(TDW)
#include "SYMRECS.C"
#pragma codeseg LINESEG_TEXT
#define FOR_FILE			/* they are public there: each one has an overlay stub */
#else
#define FOR_FILE	static
#endif

#define BUFFERED_LINES	16		/* so many come at once from diskRecord() */

/* the segment of the symbol S; 0 for what is in no segment */
unsigned far pascal segmentHoldingTheSymbol(symbol far *s)
{
	unsigned segment;

	switch (classOf(s)) {
	case SC_STATIC:
	case SC_ABSOLUTE:
#ifndef KNOWS_WINDOWS
		segment = s->segment;
#else
		segment = windowsProgram ? selectors[s->segment] : s->segment;
#endif
		break;
	case SC_AUTO:
		segment = programStack;
		break;
	default:
		segment = 0;
	}
	return segment;
}

/* comparisons for findSorted() and findFirst(): is what is looked for before the entry of the table (-1), at it (0), or
   behind it (1)? */
int far pascal compareLineOffset(unsigned offset, lineRecord far *line)
{
	return compareNumbers(offset, line->offset);
}

int far pascal compareWithSymbol(address *at, symbol far *s)
{
	address place;

	if (classOf(s) == SC_STATIC) {
		place = *(address far *)&s->offset;
		if (!withOverlays)
			return compareAddresses(at, &place);
		if (at->segment == place.segment)
			return compareNumbers(at->offset, place.offset);
		return compareNumbers(at->segment, place.segment);
	}
	return 1;
}

#if defined(PROFILER) && !defined(TDW)
#pragma codeseg SEGMENT_TEXT "CODE"
#endif
/* the same for a segment: 0 when AT is in S */
int far pascal compareWithSegment(address *at, segmentRecord far *s)
{
	address limit;
	int order;

	limit.segment = s->segment;
	limit.offset = s->offset;
	if (!withOverlays || (order = compareNumbers(at->segment, limit.segment)) == 0) {
		if ((order = compareAddresses(at, &limit)) == 1 && s->length) {
			limit.offset = s->offset + s->length - 1;
			if ((order = compareAddresses(at, &limit)) == -1)
				order = 0;
		}
		if (order == 0 && !s->length)
			order = 1;
	}
	return order;
}

/* the record of the segment that AT is in, or 0 */
segmentRecord far * far pascal whichSegment(address *at)
{
#ifdef KNOWS_WINDOWS
	address place;

	if (windowsProgram) {
		selectorToNumber(at, &place);
		return findFirst(&place, (char far *)codeSegmentNumber(1), headerOfSymbols.segments, sizeof(segmentRecord),
				(comparison)compareWithSegment);
	}
#endif
	return findFirst(at, (char far *)codeSegmentNumber(1), headerOfSymbols.segments, sizeof(segmentRecord),
			(comparison)compareWithSegment);
}

#if defined(PROFILER) && !defined(TDW)
#pragma codeseg
#endif

/* leaves the segment that AT is in in segmentBefore and segmentFoundNumber */
FOR_FILE void far findTheSegmentAt(address *at)
{
#ifndef KNOWS_WINDOWS
	segmentRecord far *s;

	if (!segmentFoundNumber || compareWithSegment(at, &segmentBefore)) {
#else
	address place;
	segmentRecord far *s;

	selectorToNumber(at, &place);
	if (!segmentFoundNumber || compareWithSegment(&place, &segmentBefore)) {
#endif
		s = whichSegment(at);
		if (s) {
			segmentBefore = *s;
			segmentFoundNumber = numberOfRecord(s, T_SEGMENTS);
		} else
			segmentFoundNumber = 0;
	}
#if defined(BC30) && !defined(TD286)
	else if ((windowsProgram ? selectors[segmentBefore.segment] : segmentBefore.segment) != at->segment)
		segmentFoundNumber = 0;		/* it is that of another module (inferred) */
#endif
}

/* the record of the module that AT is in, or 0 */
moduleRecord far * far pascal moduleOfAddress(address *at)
{
	findTheSegmentAt(at);
	return segmentFoundNumber ? moduleRecordAt(segmentBefore.module) : 0;
}

/* the number of the module that AT is in, or 0 */
int far pascal moduleNumberOfCode(address *at)
{
	findTheSegmentAt(at);
	return segmentFoundNumber ? segmentBefore.module : 0;
}

#ifdef PROFILER
/* the number of the segment that AT is in, or 0 */
int far pascal segmentNumberFromAddress(address *at)
{
	findTheSegmentAt(at);
	return segmentFoundNumber;
}
#endif

/* the number of the line of AT among the COUNT ones from LINES on. INSIDE gets 1 when the line begins before AT */
static int near pascal findLine(address *at, lineRecord far *lines, unsigned count, int *inside)
{
	if (tablesInFile) {
		int first, middle;
		unsigned left, half;
		int order;
		int number;

		first = numberOfRecord(lines, T_LINES);
		for (left = count; left > 0; ) {
			half = left >> 1;
			number = middle = first + half;
			order = compareLineOffset(at->offset, lineRecordAt(middle));
			if (order == 0)
				break;
			if (order < 0)
				left = half;
			else {
				number = first = middle + 1;
				left = left - half - 1;
			}
		}
		if (order != 0 && number) {
			if (compareLineOffset(at->offset, lineRecordAt(number)) < 0)
				number--;
			*inside = 1;
		}
		return number;
	} else
		lines = findSorted((void *)at->offset, (char far *)lines, count, sizeof(lineRecord), (comparison)compareLineOffset);
	if (!lines && lastProbe) {
		if ((lines = lastProbe)->offset > at->offset)
			lines--;
		*inside = 1;
	}
	return lines ? numberOfRecord(lines, T_LINES) : 0;
}

/* where the lines of the file that comes as number I in S end */
static unsigned near pascal endOfLines(segmentRecord far *s, unsigned i)
{
	if (s->correlationCount - 1 > i)
		return lineRecordAt(correlationRecord(s->correlations + i + 1)->lines)->offset;
	return s->offset + s->length;
}

/* the line of AT, which is in S, and its file; negative when the line begins before AT; or 0. LINESTART may be 0; it does not get the
   place where the line begins when the line is the same as the last time (a bug, read, not run) */
#ifdef BC30
#define LINE_OF(at, s, file, lineStart)	lineOfAddress(at, s, file, lineStart)
FOR_FILE int far pascal lineOfAddress(address *at, segmentRecord far *s, int *file, unsigned *lineStart)
#else
#define LINE_OF(at, s, file, lineStart)	lineOfAddress(at, s, file)
FOR_FILE int far pascal lineOfAddress(address *at, segmentRecord far *s, int *file)
#endif
{
	int i;

#ifdef KNOWS_WINDOWS
	if (!windowsProgram)
#endif
	{
		at->offset += (at->segment - s->segment) << 4;
		at->segment = s->segment;
	}
	if (compareAddresses(at, &lastLineAddress) == 0) {
		*file = fileOfLine;
		return recentLine;
	}
	for (i = 0; s->correlationCount > i; i++) {
		unsigned end;
		lineRecord far *found;
		lineRecord far *line;
		correlation c;

		c = *correlationRecord(s->correlations + i);
		end = endOfLines(s, i);
		line = lineRecordAt(c.lines);
		if (line->offset <= at->offset && at->offset < end) {
			int inside = 0;
			int number;

			*file = c.file;
			number = findLine(at, line, c.lineCount, &inside);
			if (number) {
				found = lineRecordAt(number);
				if (number != c.lines && i) {
					unsigned offset = found->offset;

					if (lineRecordAt(number - 1)->offset == offset)
						number--;
					found = lineRecordAt(number);
				}
				fileOfLine = *file;
				moduleOfLastLine = s->module;
				lastLineAddress = *at;
#ifdef BC30
				if (lineStart)
					*lineStart = found->offset;
#endif
				return recentLine = inside ? -found->number : found->number;
			}
		}
	}
	return 0;
}

int far pascal compareIndexEntry(unsigned offset, unsigned far *entry)
{
	return compareNumbers(offset, *entry);
}

/* the symbol at AT by the index S; without one lastProbe is the symbol that comes near */
symbol far * far pascal findSymbolThroughOffsets(address *at, segmentIndex far *s)
{
	unsigned far *found;

	if (s)
		do {
			if (s->segment == at->segment) {
				found = findSorted((void *)at->offset, (char far *)s->offsets, s->count, sizeof(int),
						(comparison)compareIndexEntry);
				if (found) {
					lastProbe = symbolEntryAt(found + s->first - s->offsets);
					return lastProbe;
				}
				lastProbe = symbolEntryAt((unsigned far *)lastProbe + s->first - s->offsets);
				return 0;
			}
		} while (!(s++)->last);
	return 0;
}

/* the symbol of MODULE at AT, or 0 */
symbol far * far pascal searchSymbolAt(address *at, int module)
{
	sortedSymbols far *symbols;

	symbols = *(symbolTable->moduleSymbols + module - 1);
	if (!symbols)
		return 0;
	if (tablesInFile)
		return findSymbolThroughOffsets(at, (segmentIndex far *)*(symbolTable->moduleSymbols + headerOfSymbols.modules + module - 1));
	return findSorted(at, (char far *)symbolByAddress(1, module), symbols->byAddress, sizeof(symbol),
			(comparison)compareWithSymbol);
}

/* the symbol at AT in the scopes of S: first the innermost scope of the function there, then the ones around it.
   In front of its name, for TO, come the names of the functions that it is in */
FOR_FILE symbol far * far pascal lookThroughScopes(segmentRecord far *s, address *at, char *to)
{
	char functions[NAME_SIZE];
	unsigned end;
	unsigned number;

	number = s->scopes;
	end = number + s->scopeCount;
	functions[0] = 0;
	for (; number < end; number++) {
		scope around;

		around = *scopeRecordAt(number);
		if (!isNotFunction(&around) && isInScope(at->offset, &around)) {
			int inner;

#ifndef TD286
			if ((inner = innerScopeAt(number, end - 1, at->offset)) != 0)
#else
			inner = innerScopeAt(number, end - 1, at->offset);
			if (inner)
#endif
				around = *scopeRecordAt(number = inner);
			for (;;) {
				symbol far *candidate;
				int left;

				candidate = symbolEntryAt(around.symbols);
				left = around.symbolCount;
				while (left--) {
					if (compareWithSymbol(at, candidate) == 0) {
						strncat(to, functions, NAME_SIZE - strlen(to) - 1);
						return candidate;
					}
					candidate = tablesInFile ? symbolEntryAt(around.symbols + around.symbolCount - left)
							: candidate + 1;
				}
				if (!around.parent)
					return 0;
				around = *scopeRecordAt(number = around.parent);
				if (isNotFunction(&around))
					return 0;
				while (around.function && at->offset != around.offset && !isNotFunction(&around)) {
					char name[NAME_SIZE];

					putFullSymbolName(symbolEntryAt(around.function), name, 0);
					strcat(name, separators[language - 1]);
					strncat(name, functions, NAME_SIZE - strlen(name) - 3);
					strcpy(functions, name);
#if defined(BC30) && !defined(TD286)
					if (around.parent)
						around = *scopeRecordAt(around.parent);
					else
						break;
#else
					if (!around.parent)
						break;
					around = *scopeRecordAt(around.parent);
#endif
				}
				around = *scopeRecordAt(number);
			}
		}
	}
	return 0;
}

/* the global symbol at AT, or 0 */
symbol far * far pascal globalSymbolOf(address *at)
{
#if (defined(TDW) || defined(TD286)) && defined(BC30)
#ifdef TDW					/* match: the order of the variables */
	unsigned count;
	symbol far *found;
#else
	symbol far *found;
#endif
	unsigned first;
	tableBlock *block;

	if (tablesInFile)
		return findSymbolThroughOffsets(at, symbolTable->globalIndex);
	first = symbolTable->firstWithAddress;
	block = tableBlocks[T_SYMBOLS];
	while (block && block->next) {		/* the last one has no global symbols */
#ifndef TDW
		unsigned count;

#endif
		count = block->size / sizeof(symbol);
		found = findSorted(at, (char far *)symbolEntryAt(first), count, sizeof(symbol), (comparison)compareWithSymbol);
		if (found)
			return found;
		block = block->next;
		first += count;
	}
	return 0;
#else
	if (tablesInFile)
		return findSymbolThroughOffsets(at, symbolTable->globalIndex);
	return findSorted(at, (char far *)symbolEntryAt(symbolTable->firstWithAddress),
			symbolTable->globalCount - symbolTable->firstWithAddress, sizeof(symbol), (comparison)compareWithSymbol);
#endif
}

/* a name for AT, which WHAT may limit to one of the kinds NAME_; the result is the kind. In TO comes "name",
   "#module#name", "#module#line" or "#module#file#line", in Pascal with . and without the first */
#ifdef BC30
static int far pascal nameOf(address *at, char *to, char what)
#else
int far pascal nameAddress(address *at, char *to, char what)
#endif
{
	char known;
#ifdef KNOWS_WINDOWS
	address place;
#endif

#ifndef KNOWS_WINDOWS
#define numbered at		/* it has a real segment already */
#else
#define numbered (&place)
	selectorToNumber(at, &place);
#endif
	foundSymbol = 0;
	if (what == NAME_ANY || what == NAME_GLOBAL) {
		foundSymbol = globalSymbolOf(numbered);
		if (foundSymbol) {
			putFullSymbolName(foundSymbol, to, 0);
			return NAME_GLOBAL;
		}
	}
	findTheSegmentAt(at);
	if (segmentFoundNumber)
		known = 1;
	else {
		known = 0;
		findTheSegmentAt(&programCounter);
	}
	if (segmentFoundNumber) {
		char *p = to;
		moduleRecord m;

		m = *moduleRecordAt(segmentBefore.module);
		if (language != LANGUAGE_PASCAL)
			*p++ = *separators[language - 1];
		nameText(m.name, p);
		strcat(to, separators[language - 1]);
		if (what == NAME_ANY || what == NAME_IN_MODULE) {
			foundSymbol = searchSymbolAt(numbered, segmentBefore.module);
			if (!foundSymbol && symbolTable->units) {
				if ((foundSymbol = symbolInUnit(numbered, unitScopeFor(&segmentBefore), to)) == 0)
					foundSymbol = lookThroughScopes(&segmentBefore, numbered, to);
				else
					strcat(to, separators[language - 1]);
			}
		}
		if (foundSymbol) {
			putFullSymbolName(foundSymbol, scratch, 0);
			strncat(to, scratch, NAME_SIZE - strlen(to) - 1);
			return NAME_IN_MODULE;
		}
		if (known && segmentBefore.correlationCount && (what == NAME_ANY || what == NAME_LINE)) {
			int file;
			int line;
			address copy;

			copy = *numbered;
			if ((line = LINE_OF(&copy, &segmentBefore, &file, 0)) > 0) {
				if (file != m.files) {
					nameText(getFileAt(file)->name, scratch);
					strncat(to, scratch, NAME_SIZE - strlen(to) - 6);
					strcat(to, separators[language - 1]);
				}
				sprintf(to + strlen(to), lineFormat, line);
				return NAME_LINE;
			}
		}
	}
	return 0;
}

#ifdef BC30
int far pascal nameAddress(address *at, char *to, char what)
{
	int kind;
#ifdef TD286

	kind = nameOf(at, to, what);
#elif defined(PROFILER)

	if ((kind = nameOf(at, to, what)) == 0)
		;				/* match: the profiler looks nowhere else, but it asks */
#else
	savedTable far *t;
	savedTable far *now;

	if ((kind = nameOf(at, to, what)) == 0 && isWindows() && !segmentFoundNumber) {
		now = currentTable;		/* AT may be in another module of the program whose symbols are kept */
		firstTable();
		while (!segmentFoundNumber && (t = nextTable()) != 0)
			if (t != now) {
				useSavedTable(t);
				if ((kind = nameOf(at, to, what)) != 0)
					break;
			}
		useSavedTable(now);
		forgetLastFound();
	}
#endif
	return kind;
}

#endif
/* the same; the address as a number when it has no name */
char far pascal symbolicAddress(address *at, char *to, char what)
{
	address copy;

	if ((what = nameAddress(at, to, what)) == 0) {
		copy = *at;
		adjustSegment(&copy.segment);
		sprintf(to, addressFormat, copy.segment, copy.offset);
	}
	return what;
}

/* the address of the line P, or of the next one that has code, among the lines C; DISTANCE gets how many lines that is
   after P. The result is
	0	there is no such line
	1	a later line, and the line before it has the same address
	2	the line P or a later one
	3	the line P, and the line before it has the same address
   With ALL each place that has code of the line P is added to it, as a lineCode */
#ifdef BC30
static int near pascal lineAddress(list *all, address *to, sourcePlace *p, correlation far *c, int *distance)
#else
static int near pascal lineAddress(address *to, sourcePlace *p, correlation far *c, int *distance)
#endif
{
	lineRecord far *line;
	int buffered = BUFFERED_LINES;
	int left, more, result, first;
	segmentRecord s;
	int number;

	number = c->lines;
	left = c->lineCount;
	result = 2;
	s = *codeSegmentNumber(c->segment);
	to->offset = to->segment = 0;		/* until the end: the number of the best line, and how far it is off */
	line = lineRecordAt(first = number);
	while (left--) {
#if defined(BC30) && !defined(TD286)
		if ((more = line->number - p->line) == 0) {
#else
		more = line->number - p->line;
		if (more == 0) {
#endif
			if (tablesInFile && number != first && (buffered == 1 || buffered == BUFFERED_LINES))
				line = lineRecordAt(number - 1) + 1;
			to->offset = number;
#ifdef PROFILER
			if (left) {
				if (line[1].number == line->number)
					to->offset++;
				codeLineBytes = line[1].offset - line->offset;
			} else
				codeLineBytes = s.offset + s.length - line->offset;
#else
			if (left && line[1].number == line->number)
				to->offset++;
#endif
			if (number != first && line[-1].offset == line->offset)
				result = 3;
#ifdef BC30
			if (all) {
				lineCode *found;

				found = newZeroed(sizeof(lineCode));
#ifndef KNOWS_WINDOWS
				found->at.segment = s.segment;
#else
				found->at.segment = windowsProgram ? selectors[s.segment] : s.segment;
#endif
				found->at.offset = line->offset;
				found->distance = 0;
				found->how = result;
				addItem(all, found);
			} else
				break;
			result = 2;
#else
			break;
#endif
		}
#ifdef BC30
		if (more > 0 && !listCount(all) && (!to->segment || to->segment > more)) {
#else
		if (more > 0 && (!to->segment || to->segment > more)) {
#endif
			to->segment = more;
			to->offset = number;
		}
		number++;
		if (tablesInFile && buffered-- == 1) {
			line = lineRecordAt(number);
			buffered = BUFFERED_LINES;
		} else
			line++;
	}
	if ((number = to->offset) != 0) {
		if (number != first)
			line = lineRecordAt(number - 1) + 1;
		else
			line = lineRecordAt(number);
#ifndef KNOWS_WINDOWS
		to->segment = s.segment;
#else
		to->segment = windowsProgram ? selectors[s.segment] : s.segment;
#endif
		to->offset = line->offset;
		if ((*distance = line->number - p->line) != 0 && number != first && line[-1].offset == line->offset)
			result = 1;
	} else
		result = 0;
	return result;
}

#define NO_LINE	0x7FFF			/* a distance: none was found yet */

/* the address of the line P, or of the nearest one after it. The result is
	0	there is no such line
	1	the line itself
	2	the line itself, and the line before it has the same address
	3	a later line, and the line before it has the same address
	4	a later line */
#ifdef BC30
int far pascal positionOfLine(address *to, sourcePlace *p, list *all)
{
	address at;
	int distance;
#ifndef TD286
	int nearest = NO_LINE, how = 0;
	int i;
	moduleRecord m;
	moduleRecord far *r;
#else
	int i;
	moduleRecord m;
	moduleRecord far *r;
	int nearest = NO_LINE, how = 0;
#endif

	r = moduleRecordAt(p->module);
	if (!r)
		return 0;
	m = *r;
	for (i = 0; i < m.correlationCount; i++) {
		correlation far *c;

		c = correlationRecord(m.correlations + i);
		if (c->file == p->file + m.files) {
			int page;

			page = holdPageOrMark();
			if ((how = lineAddress(all, &at, p, c, &distance)) != 0 && distance < nearest) {
				*to = at;
				if ((nearest = distance) == 0) {
					if (tablesInFile)
						forgetMark(page);
					if (!all)
						break;
				}
			}
			switchToPage(page);
		}
	}
	if (nearest == 0)
		how--;
	else if (nearest != NO_LINE)
		how = how == 1 ? 3 : 4;
	else
		how = 0;
	if (to->offset >= 0xFFFC)		/* no code (inferred) */
		how = 0;
	if (all && !listCount(all)) {
		lineCode *found;

		found = newZeroed(sizeof(lineCode));
		found->at = *to;
		found->distance = nearest;
		found->how = how;
		addItem(all, found);
	}
	return how;
}
#else
int far pascal positionOfLine(address *to, sourcePlace *p)
{
	address at;
	int distance;
	int nearest = NO_LINE, how = 0;
	int i;
	moduleRecord m;
	moduleRecord far *r;

	r = moduleRecordAt(p->module);
	if (r) {
		m = *r;
		for (i = 0; i < m.correlationCount; i++) {
			correlation far *c;

			c = correlationRecord(m.correlations + i);
			if (c->file == p->file + m.files) {
				int page;

				page = holdPageOrMark();
				if ((how = lineAddress(&at, p, c, &distance)) != 0 && distance < nearest) {
					*to = at;
					if ((nearest = distance) == 0) {
						if (tablesInFile)
							forgetMark(page);
						break;
					}
				}
				switchToPage(page);
			}
		}
		if (nearest == 0)
			return how - 1;
		if (nearest != NO_LINE)
			return how == 1 ? 3 : 4;
	}
	return 0;
}
#endif

/* the line of AT, or 0; negative when it begins before AT. P gets it too, with the module and the file */
#ifdef BC30
int far pascal placeOf(address *at, sourcePlace *p, unsigned *lineStart)
#else
int far pascal placeOf(address *at, sourcePlace *p)
#endif
{
	address copy;

	p->module = 0;
	findTheSegmentAt(at);
	if (segmentFoundNumber && segmentBefore.correlationCount) {
		copy = *at;
		p->module = segmentBefore.module;
		p->line = LINE_OF(&copy, &segmentBefore, &p->file, lineStart);
		p->file -= (int)moduleRecordAt(p->module)->files;
	} else
		p->line = 0;
	return p->line;
}

/* where the line that AT is in begins and how long it is. What comes behind it goes into lineAfter and nextLinePlace,
   and the result is 1 when that is a line of the same function, or the function ends there (inferred) */
int far pascal rangeForLineAddress(address *at, unsigned *start, int *length)
{
	int i;

	nextLinePlace.line = 0;
	findTheSegmentAt(at);
	if (segmentFoundNumber && segmentBefore.correlationCount) {
		int scopeNumber;

		scopeNumber = searchScopeOfAddress(at, &segmentBefore);
		for (i = 0; i < segmentBefore.correlationCount; i++) {
			int inside = 0;
			lineRecord far *line;
			lineRecord far *first;
			correlation c;
			unsigned end;

			c = *correlationRecord(segmentBefore.correlations + i);
			end = endOfLines(&segmentBefore, i);
			if (scopeNumber) {
				scope far *s;
				unsigned scopeEnd = (s = scopeRecordAt(scopeNumber))->offset + s->length;

				if (scopeEnd > end)
					inside = 1;
				else
					end = scopeEnd;
			} else
				inside = 1;
			first = lineRecordAt(c.lines);
			if (first->offset <= at->offset && at->offset < end) {
				int unused;
				int number;

				number = findLine(at, first, c.lineCount, &unused);
				if (number) {
					unsigned offset;
					int buffered;

					buffered = BUFFERED_LINES;
					line = lineRecordAt(number);
					*start = line->offset;
					do {
						offset = line->offset;
						number++;
						if (tablesInFile && buffered-- == 1) {
							line = lineRecordAt(number);
							buffered = BUFFERED_LINES;
						} else
							line++;
					} while (c.lines + c.lineCount > number && line->offset == offset);
					if (first + c.lineCount != line) {
						lineAfter.segment = programAt.segment;
						if (line->offset < end) {
							lineAfter.offset = end = line->offset;
							inside = 1;
						} else {
							inside = 0;
							lineAfter.offset = end;
						}
						nextLinePlace.module = programPlace.module;
						nextLinePlace.file = programPlace.file;
						nextLinePlace.line = line->number;
					}
					*length = end - *start;
					return inside;
				}
			}
		}
	}
	*start = at->offset;
	*length = 0;
	return 0;
}

#if defined(TDW) || defined(TD286)
#include "SYMBOLS.C"
#include "NAMELIST.C"
#endif
#if defined(TDW) || defined(PROFILER) && defined(BC30)
#define SYMRECS_END
#include "SYMRECS.C"
#endif

#ifdef PROFILER
/* what countAtAddress() has counted for MODULE */
unsigned long far ticksForAModule(int module)
{
	return *(symbolTable->moduleTicks + (module - 1));
}

void far resetAllTicksOfModules(void)
{
	long far *p;

	for (p = symbolTable->moduleTicks; symbolTable->moduleTicks + headerOfSymbols.modules > p; p++)
		*p = 0;
}

#ifndef TDW
#pragma codeseg SEGMENT_TEXT "CODE"
#endif
/* the timer found the program at AT: count it for the module */
void far countAtAddress(address *at)
{
	segmentRecord far *s;

	s = whichSegment(at);
	if (s)
		(*(symbolTable->moduleTicks + (s->module - 1)))++;
}
#ifndef TDW
#pragma codeseg
#endif

#ifdef BC30
/* the same as in SYMRECS.C */
int far compilerOptionsOf(int module)
{
	return headerOfSymbols.version > VERSION_3_00 ? *(int far *)recordAt(module, T_COMPILER_OPTIONS) : 0;
}
#endif
#endif
