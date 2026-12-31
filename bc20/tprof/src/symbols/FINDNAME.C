/* tprof: ovr099 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr107 */
/* FINDNAME.C: what a name means that the user has typed or that a file of areas has: a routine, a line, or any symbol; and
   the members of classes. The last part is what the profiler needs of VALUES.C of Turbo Debugger */
#define parserTypes	typesOfDebugger	/* SYMBOLS.H declares the array of Turbo Debugger; see below */
#include "CLASSES.H"
#include "ADDRTEXT.H"
#include "EXPR.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "ROUTINES.H"
#undef parserTypes

#define SYMBOL_IS_DATA	18		/* errors: "Symbol %s is a data symbol" */
#ifdef BC30
#define MEMBER_NAME	82		/* room for the name of a member */
#else
#define MEMBER_NAME	40
#endif

#ifndef BC30				/* there ROUTCNT.C has these */
int foundMember;
int parserTypes;			/* stands for the array of types that the debugger makes itself, for typeNumbered() of
					   SYMRECS.C. The profiler makes none, and there are only two bytes. That it is an
					   int is a guess */
address endOfCode;
#endif

/* the symbol NAME that the function at AT can see: in its blocks from the inside out. Gives back the type or UNKNOWN_TYPE,
   and the address in AT */
static int near pascal findVisibleHere(address *at, char *name)
{
	segmentRecord far *segment;
	unsigned last;
	unsigned next;			/* where the scope behind this one begins */
	symbol far *s;
	int count;
	char kind;
	int page, differs;
	scope block;
	unsigned n;

	segment = whichSegment(at);
	if (!segment)
		return UNKNOWN_TYPE;
	n = segment->scopes;
	last = n + segment->scopeCount;
	for (; n < last; n++) {
		block = *scopeRecordAt(n);
		if (isNotFunction(&block) || !isInScope(at->offset, &block))
			continue;
		next = 0;
		block = *scopeRecordAt(n = innerScopeAt(n, last - 1, at->offset));
		if (!block.parent && last - 1 > n) {
			if ((next = scopeRecordAt(n + 1)->offset) >= block.offset + block.length)
				next = 0;
		}
		for (;;) {
			s = symbolEntryAt(block.symbols);
			count = block.symbolCount;
			while (count--) {
				kind = classOf(s);
				if (s->name && kind == SC_STATIC) {
					page = holdPageOrMark();
					differs = farStrcmp(name, nameBytes(s->name));
					switchToPage(page);
					if (!differs) {
						int type = s->type;

						*at = *(address far *)&s->offset;
						return type;
					}
				}
				if (tablesInFile)
					s = symbolEntryAt(block.symbols + block.symbolCount - count);
				else
					s++;
			}
			if (!block.parent) {
				if (next) {
					at->offset = next;
					return findVisibleHere(at, name);
				}
				return UNKNOWN_TYPE;
			}
			block = *scopeRecordAt(n = block.parent);
			if (isNotFunction(&block))
				return UNKNOWN_TYPE;
		}
	}
	return UNKNOWN_TYPE;
}

/* the symbol NAME: what can be seen from AT when that is in the chosen module, then this module, the units, the global
   symbols, and the other modules. Its type or UNKNOWN_TYPE, and its address in AT */
int far pascal findSymbolAnywhere(address *at, char *name)
{
	int flags;
	unsigned i;
	segmentRecord far *segment;
	segmentRecord far *first;
	int type;

	segment = whichSegment(at);
	setState(STATE_WAIT);
	charsToCompare = 0;
	if (segment && segment->module == chosenModule && (type = findVisibleHere(at, name)) != UNKNOWN_TYPE)
		return type;
	if (chosenModule) {
		if ((type = symbolNamedInModule(at, name, chosenModule, 0, &flags)) != UNKNOWN_TYPE)
			return type;
		if (!at->segment && !at->offset) {
			first = codeSegmentNumber(correlationRecord(moduleRecordAt(chosenModule)->correlations)->segment);
			at->segment = SEGMENT_OF(first);
			at->offset = first->offset;
		}
	}
	if (symbolTable->units && (type = lookInUnits(at, name, 0, &flags)) != UNKNOWN_TYPE)
		return type;
	if ((type = findGlobalSymbolNamed(at, name, &flags)) != UNKNOWN_TYPE)
		return type;
	for (i = 1; i <= headerOfSymbols.modules; i++)
		if (chosenModule != i && (type = symbolNamedInModule(at, name, i, 0, &flags)) != UNKNOWN_TYPE)
			return type;
	return type;
}

/* where the routine or line TEXT is. NAME_, or 0 when there is none; COMPLAIN: a message then */
int far pascal evaluateRoutine(address *to, char *text, char complain)
{
	int kind;

	kind = evaluateLocation(text, 0, to, complain);
#ifdef BC30
	if (kind && kind != NAME_ADDRESS) {
#else
	if (kind) {
#endif
		if (kind == NAME_LINE || isRoutine(foundSymbol))
			return kind;
		if (complain)
			showMessage(&errors[SYMBOL_IS_DATA], text);
	}
	return 0;
}

/* the same for the text of a line, without a message */
int far pascal evaluateLineOnly(address *to, char *text)
{
	return evaluateCodeLine(text, 0, to) ? NAME_LINE : 0;
}

/* the size of TYPE, 0 without one */
int far pascal knownTypeSize(int type)
{
	int page;
	int size;

	page = holdPageOrMark();
	size = 0;
	if (type)
		size = typeNumbered(type)->size;
	switchToPage(page);
	return size;
}

int far pascal isSubroutine(int kind)
{
	return kind == TID_FUNCTION || kind == TID_SPECIAL || kind == TID_PROTOTYPE;
}

int far pascal isLabelKind(int kind)
{
	return kind == TID_LABEL;
}

member far * far pascal memberAt(int number)
{
	return recordAt(number, T_MEMBERS);
}

static int near pascal isMember(int bits)
{
	return (bits & ~LAST_MEMBER) != IS_FLAGGED;
}

static int near pascal isLast(unsigned char bits)
{
	return bits & LAST_MEMBER;
}

/* go on over the member M: OFFSET is the place in the structure, SLOT that in the virtual table.
   bug (read, not run): & WIDTH_MASK leaves the kind of a function in BITS (8 of 48h), so a function counts as a bit field:
   SLOT never moves. And a bit field does not move OFFSET, so what comes behind one is found too early */
static void far pascal skipOver(member far *m, unsigned *offset, int *slot)
{
	int bits;

	bits = m->bits;
	if ((bits & ~LAST_MEMBER) == IS_FLAGGED)
		*offset = m->name;
	else if ((bits = bits & WIDTH_MASK) != 0)
		;			/* match: nothing is done, but the test is there */
	else if (has(bits, MB_FUNCTION)) {
		if (has(bits, MB_VIRTUAL))
			*slot += knownTypeSize(m->value);
	} else
		*offset += knownTypeSize(m->value);
}

/* look for the member NAME among those from NUMBER on. Its type or 0; AT is moved on to it. KIND is that of the structure;
   BITS gets the flags of a function or static member */
int far pascal lookAmong(int number, char *name, unsigned *at, int *slot, unsigned *mask, char *bits,
	char kind)
{
#ifdef BC30
	int found = 0;
	unsigned offset, base;
	int first;
	member far *m;
	int its;
#else
	unsigned offset, base;
	int first;
	member far *m;
	int its;
#endif
	char text[MEMBER_NAME];		/* bug of 2.0 (read, not run): nameText() does not know the size; a
					   longer name overwrites ITS, M and the others */
#ifndef BC30
	int found = 0;
#endif

	*mask = 0;
	if (number) {
		offset = 0;
		base = 0;
		first = 1;
		m = memberAt(number);
		offset = base = 0;
		for (;;) {
			if (first && !isMember(m->bits)) {
				offset = base = m->name;
				first = 0;
			}
			if (isMember(m->bits)) {
				if (searchKind != SEARCH_NUMBER)
					nameText(m->name, text);
				if (searchKind == SEARCH_PREFIX) {
					if (charsToCompare ? !differsPrefixes(name, text) : !strcmp(text, name)) {
						addItem(matchingNames, (void *)number);
						found = 1;
					}
				} else if ((searchKind == SEARCH_NUMBER && number == (int)name)
						|| (searchKind != SEARCH_NUMBER && !strcmp(text, name))) {
					its = m->bits;
					foundMember = number;
					if (bits && (has(its, MB_FUNCTION) || has(its, MB_STATIC))) {
						*bits = its;
						found = typeOfMember(m);
					} else {
						found = m->value;
						first = 0;
					}
					break;
				}
			}
			if (kind == TID_STRUCT || kind == TID_BIG_STRUCT || kind == TID_CLASS)
				skipOver(m, &offset, slot);
			if (isLast(m->bits))
				break;
			number++;
			m = tablesInFile ? memberAt(number) : m + 1;
		}
		*at += offset - base;
	}
	return found;
}
