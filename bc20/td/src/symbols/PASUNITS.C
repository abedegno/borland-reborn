/* target: ovr158 */
/* tprof: ovr132 */
/* tdw: seg015_0E56 */
/* opts: -mm -O -d -Y -Z */
/* PASUNITS.C: Turbo Pascal: the symbols of its units, values of sets and files, and where a run-time error was */
#include <dos.h>
#include "EXPR.H"
#include "OVERLAYS.H"
#include "PASUNITS.H"
#include "INSPECT.H"

#define SET_TEXT	0x49		/* no more elements when the text is that long */
#define FILE_CLOSED	0xD7B0		/* a file variable: its word at FILE_MODE has this or one of the next three */
#define FILE_MODE	2
#define FILE_NAME	0x30
#define EXE_IMAGE	0x10		/* paragraphs from the PSP to the image */

#ifndef PROFILER
/* the set AT, as "[a,b,d..f]". ELEMENTTYPE 0: that of the set's TYPE */
void far pascal putValueAsSet(address *at, register char *to, int type, int elementType)
{
	char *start;
	unsigned char bits;
	unsigned last;
	unsigned run;			/* so many elements before this one are in the set */
	int bit;
	long first, count;
	typeRecord far *t;
	register unsigned n;

	start = to;
	bits = readByte(at);
	run = 0;
	if (!elementType)
		elementType = typeNumbered(type)->to = TYPE_UCHAR;	/* and for the next time */
	rangeValues(type = elementType, &first, &count);
	t = typeNumbered(type);
	n = (unsigned char)first;
	last = n + (int)count - 1;
	bits >>= bit = n & 7;
	*to++ = '[';
	while (n <= last && start + SET_TEXT > to) {
		if (bits & 1 && run++ == 0) {
			scalarTypeText(to, (long)n, t);
			to += strlen(to);
		}
		if ((!(bits & 1) || n == last) && run) {
			if (run > 1) {
				if (run == 2)
					*to++ = ',';
				else if (run > 2) {
					*to++ = '.';
					*to++ = '.';
				}
				scalarTypeText(to, (long)(n - (n == last && bits & 1 ? 0 : 1)), t);
				to += strlen(to);
			}
			*to++ = ',';
			run = 0;
		}
		n++;
		if (++bit == 8) {
			at->offset++;
			bit = 0;
			bits = readByte(at);
		} else
			bits >>= 1;
	}
	if (to[-1] == ',')
		to--;
	if (start + SET_TEXT > to)
		*to++ = ']';
	*to = 0;
}

/* put the index of part N of an array into TO, in brackets, and into VALUE without them. T is the type of the array, which
   is shown from element FIRST on. Parts are numbered from 2 on, as in VALUES.C */
void far pascal elementBrackets(typeRecord far *t, register char *value, char *to, unsigned first, register unsigned n)
{
	long low, count;

	rangeValues(INDEX_TYPE(t), &low, &count);
	scalarTypeText(value, low + first + n - 2, typeNumbered(INDEX_TYPE(t)));
	sprintf(to, "[%s]", value);
}
#endif

/* the symbol at AT in unit number UNIT, or 0 */
static symbol far * near pascal symbolInOneUnit(register address *at, register int unit)
{
	sortedSymbols far *symbols;

	symbols = *(symbolTable->unitSymbols + unit - 1);
	if (!symbols)
		return 0;
	if (tablesInFile)
		return findSymbolThroughOffsets(at, (segmentIndex far *)*(symbolTable->unitSymbols + symbolTable->units + unit - 1));
	return findSorted(at, (char far *)localSymbolInScope(1, unit), symbols->byAddress, sizeof(symbol),
		(comparison)compareWithSymbol);
}

/* the symbol at AT in the unit of S or those around it, or 0; TO gets the unit's name */
symbol far * far pascal symbolInUnit(address *at, scope far *s, char *to)
{
	symbol far *found;
	scope here;
	register int number;
	register int page;

	if (s) for (;;) {
		here = *s;
		number = numberOfRecord(s = scopeOfAlias(s), T_SCOPES);
		if (s->symbolCount && (found = symbolInOneUnit(at, number)) != 0) {
			page = holdPageOrMark();
			nameText(moduleRecordAt(number)->name, to);
			switchToPage(page);
			return found;
		}
		if (!here.parent)
			break;
		s = scopeRecordAt(here.parent);
	}
	return 0;
}

#ifdef PROFILER
/* the same, only in the unit of S itself and without its name */
symbol far * far pascal symbolInThisUnitAt(register address *at, scope far *s)
{
	symbol far *found;
	register int number;

	if (s) {
		number = numberOfRecord(s = scopeOfAlias(s), T_SCOPES);
		if (s->symbolCount && (found = symbolInOneUnit(at, number)) != 0)
			return found;
	}
	return 0;
}
#endif

/* symbol N of a scope, from 1 on */
symbol far * far pascal localSymbolInScope(register int n, register int scopeNumber)
{
	return symbolEntryAt(scopeRecordAt(scopeNumber)->symbols + n - 1);
}

/* the first scope from S outwards that is no function, or 0 */
static scope far * near pascal scopeOutside(scope far *s)
{
	while (!isNotFunction(s))
		if (s->parent)
			s = scopeRecordAt(s->parent);
		else {
			s = 0;
			break;
		}
	return s;
}

/* the scope of the unit whose code S is, or 0 */
scope far * far pascal unitScopeFor(segmentRecord far *s)
{
	scope far *result = 0;

	if (s)
		result = scopeOutside(scopeRecordAt(s->scopes));
	return result;
}

/* the type of NAME in the scope S, or UNKNOWN_TYPE. CLASS 0: anything but typedefs and tags; otherwise only this SC_ */
static int near pascal lookInScope(scope far *s, address *to, char *name, char class, int *flags)
{
	register int number;
	register int type;

	if (s->symbolCount) {
		if (class == 0) {
			int member;

			number = numberOfRecord(s, T_SCOPES);
			if ((type = symbolInScopeByName(to, name, number, flags)) != UNKNOWN_TYPE)
				return type;
			if (debugExtra.classes && (member = searchForClassNamedInScope(number, name)) != 0
			    && (type = addressOfMember(member, to, flags)) != UNKNOWN_TYPE)
				return type;
		} else {
			symbol far *entry;
			int page;
			int order;
			scope here;

			here = *s;
			entry = symbolEntryAt(here.symbols);
			number = here.symbolCount;
			while (number--) {
				if (entry->name && classOf(entry) == class) {
					page = holdPageOrMark();
					order = farStrcmp(name, nameBytes(entry->name));
					switchToPage(page);
					if (!order)
						return entry->type;
				}
				if (tablesInFile)
					entry = symbolEntryAt(here.symbols + here.symbolCount - number);
				else
					entry++;
			}
		}
	}
	return UNKNOWN_TYPE;
}

/* the same for a program with units: first in the unit that TO is in and in those it uses, and without a CLASS in all */
int far pascal lookInUnits(address *to, char *name, char class, int *flags)
{
	scope far *s;
	scope here;
	register int type;
	register int unit;

	s = unitScopeFor(whichSegment(to));
	if (s) {
		for (;;) {
			here = *s;
			s = scopeOfAlias(s);
			if ((type = lookInScope(s, to, name, class, flags)) != UNKNOWN_TYPE)
				return type;
			if (!here.parent)
				break;
			s = scopeRecordAt(here.parent);
		}
		if (class == 0)
			for (unit = 1; symbolTable->units >= unit; unit++)
				if ((type = lookInScope(scopeRecordAt(unit), to, name, class, flags)) != UNKNOWN_TYPE)
					return type;
	}
	return UNKNOWN_TYPE;
}

#ifndef PROFILER
/* the number of the symbol that comes as number *N in UNIT and those that it uses, or in all units when UNIT is 0; *N gets the
   unit it is in. When N is 0, how many symbols there are.
   match: *N is read then, too: the word at DGROUP:0, which is 0 */
int far pascal symbolNumberInUnit(register int unit, register unsigned *n)
{
	int one;
	scope far *s;
	unsigned total;
	int number;
	sortedSymbols far *symbols;
	unsigned count;
	scope here;

	one = unit;
	if (!unit)
		unit = 1;
	s = scopeOutside(scopeRecordAt(unit));
	if (s) {
		total = 0;
		for (;;) {
			here = *s;
			number = numberOfRecord(s = scopeOfAlias(s), T_SCOPES);
			if (s->symbolCount) {
				symbols = *(symbolTable->unitSymbols + number - 1);
				if (symbols) {
					count = symbols->byAddress;
					if (!n)
						total += count;
					else if (*n <= count) {
						count = *n;
						*n = number;
						return scopeOfAlias(&here)->symbols + count - 1;
					} else
						*n -= count;
				}
			}
			if (!here.parent)
				break;
			s = scopeRecordAt(one ? here.parent : ++unit);
		}
		if (!*n)
			return total;
	}
	return 0;
}
#endif

#ifdef PROFILER
/* the module that has symbol NUMBER, or 0. It looks at the scopes from the first one on, until one has no parent */
int far pascal moduleWithSymbolNumber(register unsigned number)
{
	scope far *s;
	int module;
	scope here;
	register int i = 1;

	s = scopeRecordAt(i);
	if (s) for (;;) {
		here = *s;
		module = numberOfRecord(s = scopeOfAlias(s), T_SCOPES);
		if (s->symbolCount && s->symbols <= number && s->symbols + s->symbolCount > number)
			return module;
		if (!here.parent)
			break;
		s = scopeRecordAt(++i);
	}
	return 0;
}
#endif

/* give back the expanded memory that the program has its overlays in */
void far freeUnitEms(void)
{
	address at;
	register int handle;

	if (lookInSystemUnit(&at, "OVREMSHANDLE") != UNKNOWN_TYPE && (handle = readWord(&at)) != 0)
		freeEms(handle, 1);
}

/* the address of the run-time error that ended the program; 0 when there was none */
int far pascal whereError(register address *to)
{
	address at;

	if (lookInSystemUnit(&at, "ERRORADDR") != UNKNOWN_TYPE) {
		readBlock(to, &at, sizeof(address));
		if (to->segment || to->offset) {
			to->segment += programPsp + EXE_IMAGE;
			codeToStubSegment(to);
			return 1;
		}
	}
	return 0;
}

#ifndef PROFILER
/* open an Inspector window for the variable with the name of the function S, unless that gives nothing back. In Turbo Pascal
   that name stands for the result (inferred). 0 when there is no window */
int far pascal inspectObjectSymbol(symbol far *s)
{
	symbol copy;
	typeRecord far *t;
	char name[82];

	copy = *s;
	t = typeNumbered(copy.type);
	if (isSubroutine(t->id) && t->to != TYPE_VOID) {
		nameText(copy.name, name);
		return inspectExpression(copyText(name));
	}
	return 0;
}

/* a file variable, as "(OUTPUT,'NAME.TXT')", or "()" when it has not been assigned */
void far pascal fileVariableAsText(register address *at, register char *to)
{
	static char *modes[] = { "CLOSED", "INPUT", "OUTPUT", "OPEN" };
	address a;
	unsigned mode;
	int assigned;

	a = *at;
	assigned = 0;
	*to++ = '(';
	a.offset += FILE_MODE;
	if ((mode = readWord(&a) - FILE_CLOSED) < 4) {
		strcpy(to, modes[mode]);
		assigned = 1;
	} else
		*to = assigned = 0;
	to += strlen(to);
	if (assigned) {
		*to++ = ',';
		*to++ = '\'';
		for (a.offset = at->offset + FILE_NAME; (*to = readByte(&a)) != 0; to++, a.offset++)
			;
		*to++ = '\'';
	}
	*to++ = ')';
	*to = 0;
}

/* is TYPE one whose values can be compared with a pointer, or cast to one (inferred)? */
int far mayBePointer(register int type)
{
	register int class;

	class = classOfType(type);
	return class == TC_INTEGER || class == TC_POINTER || class == TC_CHOICE;
}
#endif
