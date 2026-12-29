/* tprof: ovr099 */
/* opts: -mm -O -d -Y -Z */
/* FINDNAME.C: what a name means that the user has typed or that a file of areas has: a routine, a line, or any symbol; and the members
   of classes. The last part is what the profiler needs of VALUES.C of Turbo Debugger */
#define typesOfLeft	typesOfDebugger	/* SYMBOLS.H declares the array of Turbo Debugger; see below */
#include "P4.H"
#include "P10.H"
#include "CLASSES.H"
#include "MENUS.H"
#include "MESSAGES.H"
#undef typesOfLeft

extern unsigned moduleTotal;		/* 849Ch: as in the header of the symbols */

#define NOT_A_ROUTINE	18		/* errors: "Symbol not a routine name" */
#define MEMBER_NAME	40		/* room for the name of a member */

int foundMember;
int typesOfLeft;			/* 8654h: stands for the array of types that the debugger makes itself, for typeNumbered() of
					   RECORDS.C. The profiler makes none, and there are only two bytes. That it is an int is a guess */
address endOfCode;			/* 8656h. That it is of this file is inferred: it lies between these and the variables of VECTORS.C */

/* the symbol NAME that the function at AT can see: in its blocks from the inside out. Gives back the type or UNKNOWN_TYPE, and the
   address in AT */
static int near pascal findVisibleHere(register address *at, char *name)
{
	segmentRecord far *segment;
	unsigned last;
	unsigned next;			/* where the scope behind this one begins */
	symbol far *s;
	int count;
	char kind;
	int page, differs;
	scope block;
	register unsigned n;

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
						register int type = s->type;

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

/* the symbol NAME: what can be seen from AT when that is in the chosen module, then this module, the units, the global symbols, and the
   other modules. Its type or UNKNOWN_TYPE, and its address in AT */
int far pascal findSymbolAnywhere(register address *at, char *name)
{
	int flags;
	unsigned i;
	segmentRecord far *segment;
	segmentRecord far *first;
	register int type;

	segment = whichSegment(at);
	setState(1);
	charsToCompare = 0;
	if (segment && segment->module == chosenModule && (type = findVisibleHere(at, name)) != UNKNOWN_TYPE)
		return type;
	if (chosenModule) {
		if ((type = symbolNamedInModule(at, name, chosenModule, 0, &flags)) != UNKNOWN_TYPE)
			return type;
		if (!at->segment && !at->offset) {
			first = codeSegmentNumber(correlationRecord(moduleRecordAt(chosenModule)->correlations)->segment);
			at->segment = first->segment;
			at->offset = first->offset;
		}
	}
	if (symbolTable->units && (type = lookInUnits(at, name, 0, &flags)) != UNKNOWN_TYPE)
		return type;
	if ((type = findGlobalSymbolNamed(at, name, &flags)) != UNKNOWN_TYPE)
		return type;
	for (i = 1; i <= moduleTotal; i++)
		if (chosenModule != i && (type = symbolNamedInModule(at, name, i, 0, &flags)) != UNKNOWN_TYPE)
			return type;
	return type;
}

/* where the routine or line TEXT is. NAME_, or 0 when there is none; COMPLAIN: a message then */
int far pascal evaluateRoutine(address *to, register char *text, char complain)
{
	register int kind;

	if ((kind = evaluateLocation(text, 0, to, complain)) != 0) {
		if (kind == NAME_LINE || isRoutine(foundSymbol))
			return kind;
		if (complain)
			showMessage(&errors[NOT_A_ROUTINE], text);
	}
	return 0;
}

/* the same for the text of a line, without a message */
int far pascal evaluateLineOnly(register address *to, register char *text)
{
	return evaluateCodeLine(text, 0, to) ? NAME_LINE : 0;
}

/* the size of TYPE, 0 without one */
int far pascal knownTypeSize(register int type)
{
	int page;
	register int size;

	page = holdPageOrMark();
	size = 0;
	if (type)
		size = typeNumbered(type)->size;
	switchToPage(page);
	return size;
}

int far pascal isSubroutine(register int kind)
{
	return kind == TID_FUNCTION || kind == TID_SPECIAL || kind == TID_PROTOTYPE;
}

int far pascal isLabelKind(register int kind)
{
	return kind == TID_LABEL;
}

member far * far pascal memberAt(register int number)
{
	return recordAt(number, T_MEMBERS);
}

static int near pascal isMember(register int bits)
{
	return (bits & ~LAST_MEMBER) != IS_FLAGGED;
}

static int near pascal isLast(register unsigned char bits)
{
	return bits & LAST_MEMBER;
}

/* go on over the member M: OFFSET is the place in the structure, SLOT that in the virtual table.
   bug: (read) & WIDTH_MASK leaves the kind of a function in BITS (8 of 48h), so a function counts as a bit field: SLOT never moves.
   And a bit field does not move OFFSET, so what comes behind one is found too early */
static void far pascal skipOver(member far *m, register unsigned *offset, int *slot)
{
	register int bits;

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

/* look for the member NAME among those from NUMBER on. Its type or 0; AT is moved on to it. KIND is that of the structure; BITS gets the
   flags of a function or static member */
int far pascal lookAmong(register int number, char *name, unsigned *at, int *slot, unsigned *mask, char *bits,
	char kind)
{
	unsigned offset, base;
	int first;
	member far *m;
	int its;
	char text[MEMBER_NAME];		/* bug: (read) nameText() does not know the size; a longer name overwrites ITS, M and the others */
	register int found = 0;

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
						found = typeOfMemberOf(m);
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
