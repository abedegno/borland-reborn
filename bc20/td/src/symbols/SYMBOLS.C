/* target: ovr142 */
/* tprof: ovr090 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr100 */
/* td bc30: ovr149 */
/* SYMBOLS.C: finds symbols by name and scopes by address, and works out where a symbol is */
#include "FILES.H"
#include "PROGRAM.H"
#include "UNMANGLE.H"
#include "CLASSES.H"
#include "OVERLAYS.H"
#include "PASUNITS.H"
#include "WINPROG.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef BC30
#include "NAMEHASH.H"
#endif
#ifdef PROFILER
#include "ADDRTEXT.H"
#endif

#if !defined(TDW) && !defined(TD286)
/* what ADDRLOOK.C keeps */
extern address lastLineAddress;		/* the last address whose line was looked up */
extern segmentRecord segmentBefore;	/* the segment of the last address that was looked up */
extern int segmentFoundNumber;		/* its number, or 0 */
extern char classWanted;		/* of a symbol. 0: anything but typedefs and tags; otherwise only this SC_ */
#endif

#define CHARACTERS	(LONGEST_SYMBOL - 2)	/* of a mangled name that are copied to make it readable */

#ifndef BC30
/* the order of NAME and the name of symbol *NUMBER. When charsToCompare is not 0, only so many characters count; then a
   longer name without a $ behind them, and a member function, do not count as found */
int far pascal compareSymbolName(char *name, unsigned far *number)
{
	int page;
	symbol far *s;
	int type;
	char far *text;
	int order;

	page = holdPageOrMark();
	s = symbolEntryAt(*number);
	type = s->type;
	text = nameBytes(s->name);
	if (charsToCompare) {
		order = farMemcmp(name, text, charsToCompare);
		if (order == 0)
			if (farStrlen(text) > charsToCompare && text[charsToCompare] != '$')
				order = -1;
	} else {
		if ((*text == '@' && debugExtra.classes) || (headerOfSymbols.flags & DF_CPP)) {
			char copy[LONGEST_SYMBOL];

			farMemmove(copy, text, CHARACTERS);
			readableName(copy, scratch, NAME_SIZE - 1, 0, 0, 0);
			text = scratch;
		}
		order = farStrcmp(name, text);
	}
	if (order == 0 && charsToCompare && isMemberFunction(typeNumbered(type)))
		order = -1;
	switchToPage(page);
	return order;
}
#endif

/* 0 when S has the name NAME and the class classWanted */
int far pascal compareSymbol(char *name, symbol far *s)
{
	int page, type;
	char far *text;
	int order;

	order = 1;
	if ((!classWanted && classOf(s) < SC_TYPEDEF) || classWanted == classOf(s)) {
		page = holdPageOrMark();
		type = s->type;
		text = nameBytes(s->name);
		if (charsToCompare) {
			order = farMemcmp(name, text, charsToCompare);
			if (order == 0 && text[charsToCompare] != '$')
				order = -1;
		} else {
			if ((*text == '@' && debugExtra.classes) || (headerOfSymbols.flags & DF_CPP)) {
				char copy[LONGEST_SYMBOL];
				int length;

				length = farStrlen(text);
				if (length > CHARACTERS)
					length = CHARACTERS;
				farMemmove(copy, text, length);
				copy[length] = 0;
				readableName(copy, scratch, NAME_SIZE - 1, 0, 0, 0);
				text = scratch;
			}
			order = farStrcmp(name, text);
		}
		if (order == 0 && !membersToo)
			order = isMemberFunction(typeNumbered(type));
		switchToPage(page);
	}
	return order;
}

/* a new string: _ and NAME. No longer than nameLength, as NAME may have been cut there */
char * far pascal prependUnderscoreName(char *name)
{
	char *with;
	int length;

	length = strlen(name);
	with = newZeroed(length + 2);
	if (with) {
		*with = '_';
		strcpy(with + 1, name);
		if (length == nameLength)
			with[nameLength] = 0;
	}
	return with;
}

/* a new string: NAME and _ */
char * far pascal appendUnderbar(char *name)
{
	char *with;
	int length;

	length = strlen(name);
	with = newZeroed(length + 2);
	if (with) {
		strcpy(with, name);
		with[strlen(with)] = '_';
		if (length == nameLength)
			with[nameLength] = 0;
	}
	return with;
}

/* put into TO where foundSymbol is; its type, or UNKNOWN_TYPE without one */
static int near pascal resolveFound(address *to, int *flags)
{
	if (foundSymbol) {
		resolveSymbol(foundSymbol, to, flags);
		return foundSymbol->type;
	}
	return UNKNOWN_TYPE;
}

/* the type of the symbol NAME of MODULE, or UNKNOWN_TYPE; its address goes into TO. When charsToCompare is not 0, all symbols that
   begin like NAME are added to matchingNames instead, and the result is UNKNOWN_TYPE */
int far pascal symbolNamedInModule(address *to, char *name, int module, char class, int *flags)
{
	moduleRecord m;
	int number;

	m = *moduleRecordAt(module);
	if (m.symbolCount) {
		int end;
		symbol far *s;

		number = m.symbols;
		end = m.symbols + m.symbolCount;
		s = symbolEntryAt(number);
		classWanted = class;
		for (;;) {
			if (compareSymbol(name, s) == 0) {
				if (charsToCompare)
					addItem(matchingNames, (void *)number);
				else {
					foundSymbol = s;
					return resolveFound(to, flags);
				}
			}
			number++;
#if defined(BC30) && !defined(TD286)
			if (number < end)
				s = tablesInFile ? symbolEntryAt(number) : s + 1;
			else
				break;
#else
			if (number >= end)
				break;
			s = tablesInFile ? symbolEntryAt(number) : s + 1;
#endif
		}
		if (charsToCompare)
			return UNKNOWN_TYPE;
	}
	if (module == chosenModule && !class && debugExtra.classes && flags) {
#if defined(BC30) && !defined(TD286)
		int member;
#else
#define member number
#endif

		if ((member = findClassInModuleWithName(module, name)) != 0)
#ifdef PROFILER
			return tryQualifiedName(member, to, flags);	/* a simpler one, in ADDRTEXT.C */
#else
			return addressOfMember(member, to, flags);
#endif
#undef member
	}
	return UNKNOWN_TYPE;
}

#ifdef BC30
/* adds the numbers of the symbols NAME to L; when there are none, those of _NAME (when UNDERSCORE), NAME_ or NAME in capitals. Gives how
   many there are */
static int near pascal findSpellings(char *name, list *l, int underscore)
{
	char *other = 0;
	int found;

	found = symbolsNamed(name, l);
	if (!found && underscore && !charsToCompare) {
		other = prependUnderscoreName(name);
		found = symbolsNamed(other, l);
		if (!found) {
			dispose(other);
			other = 0;
		}
	}
	if ((headerOfSymbols.flags & DF_UNDERBAR) && !found) {
		other = appendUnderbar(name);
		found = symbolsNamed(other, l);
		if (!found) {
			dispose(other);
			other = 0;
		}
	}
	if (!found && !nameCase) {
		other = copyText(name);
		toCapitals(other);
		found = symbolsNamed(other, l);
		if (!found) {
			dispose(other);
			other = 0;
		}
	}
	dispose(other);
	return listCount(l);
}

int far pascal findGlobalSymbolNamed(address *to, char *name, int *flags)
{
	int type;
	list *found;

	found = newList(1);
	type = UNKNOWN_TYPE;
	if (findSpellings(name, found, 1)) {
		if (charsToCompare) {
			unsigned *number;
			int left;

			number = found->items;
			left = found->count;
			while (left--) {
				symbol far *s;

				s = symbolEntryAt(*number);
				if (!isMemberFunction(typeNumbered(s->type)))
					addItem(matchingNames, (void *)*number);
				number++;
			}
		} else {
			foundSymbol = symbolEntryAt((int)listItem(found, 1));
			type = resolveFound(to, flags);
		}
	}
	disposeList(found);
	return type;
}
#else
/* FOUND is one of several names in INDEX that begin alike: add all of them to matchingNames */
static void near pascal addMatches(unsigned far *found, unsigned far *index, unsigned count, char *name)
{
	int number;

	number = found - index;
	for (;;) {
		if (compareSymbolName(name, found)) {
			found++;
			number++;
			break;
		}
		if (!number)
			break;
		found--;
		number--;
	}
	while (number++ < count) {
		addItem(matchingNames, (void *)*found++);
		if (compareSymbolName(name, found))
			break;
	}
}

/* look for NAME in INDEX, which has COUNT numbers of symbols by name; also as _NAME (when UNDERSCORE), NAME_ and in
   capitals. The result is as that of symbolNamedInModule().
   bug (read, not run): the string for the other spelling is not disposed of when that finds the symbol */
static int near pascal findInIndex(char *name, unsigned far *index, int count, address *to, int *flags, char underscore)
{
	unsigned far *found;
	char *other = 0;

	found = findSorted(name, (char far *)index, count, sizeof(int), (comparison)compareSymbolName);
	if (!found && underscore && !charsToCompare) {
		other = prependUnderscoreName(name);
		found = findSorted(other, (char far *)index, count, sizeof(int), (comparison)compareSymbolName);
		if (!found) {
			dispose(other);
			other = 0;
		}
	}
	if ((headerOfSymbols.flags & DF_UNDERBAR) && !found) {
		other = appendUnderbar(name);
		found = findSorted(other, (char far *)index, count, sizeof(int), (comparison)compareSymbolName);
		if (!found) {
			dispose(other);
			other = 0;
		}
	}
	if (!found && !nameCase) {
		other = copyText(name);
		toCapitals(other);
		found = findSorted(other, (char far *)index, count, sizeof(int), (comparison)compareSymbolName);
		if (!found) {
			dispose(other);
			other = 0;
		}
	}
	if (found) {
		if (charsToCompare)
			addMatches(found, index, count, other ? other : name);
		else {
			foundSymbol = symbolEntryAt(*found);
			return resolveFound(to, flags);
		}
	}
	dispose(other);
	return UNKNOWN_TYPE;
}

int far pascal findGlobalSymbolNamed(address *to, char *name, int *flags)
{
	return findInIndex(name, recordAt(1, T_GLOBALS_BY_NAME), symbolTable->globalCount, to, flags, 1);
}
#endif

/* the symbol of MODULE that comes as number NUMBER by address */
symbol far * far pascal symbolByAddress(int number, int module)
{
	return symbolEntryAt(*((*(symbolTable->moduleSymbols + module - 1))->symbols + number - 1));
}

/* the same as findGlobalSymbolNamed() in a unit of Turbo Pascal */
#ifdef BC30
int far pascal symbolInScopeByName(address *to, char *name, int unit, int *flags)
{
	int type;
	list *found;

	found = newList(1);
	type = UNKNOWN_TYPE;
	if (findSpellings(name, found, 0)) {
		scope far *s;
		unsigned first, last;
		int left;
		unsigned *number;

		s = scopeRecordAt(unit);
		first = s->symbols;
		last = first + s->symbolCount - 1;
		number = found->items;
		left = found->count;
		while (left--) {
			if (*number >= first && *number <= last) {
				foundSymbol = symbolEntryAt(*number);
				type = resolveFound(to, flags);
				break;
			}
			number++;
		}
	}
	disposeList(found);
	return type;
}
#else
int far pascal symbolInScopeByName(address *to, char *name, int scope, int *flags)
{
	if (!*(symbolTable->unitSymbols + scope - 1))
		return UNKNOWN_TYPE;
	return findInIndex(name, (*(symbolTable->unitSymbols + scope - 1))->symbols,
			(*(symbolTable->unitSymbols + scope - 1))->byName, to, flags, 1);
}
#endif

/* put the text of name NUMBER into TO; that of 0 is "" */
void far pascal nameText(int number, char *to)
{
	int page;

	page = holdPageOrMark();
	if (number)
		farStrcpy(to, nameBytes(number));
	else
		*to = 0;
	switchToPage(page);
}

scope far * far pascal scopeRecordAt(int number)
{
	return recordAt(number, T_SCOPES);
}

int far pascal isNotFunction(scope far *s)
{
	return s->function == SCOPE_UNIT || s->function == SCOPE_ALIAS;
}

scope far * far pascal scopeOfAlias(scope far *s)
{
	return s->function == SCOPE_ALIAS ? scopeRecordAt(s->symbols) : s;
}

/* does the scope S, or the one that it stands for, contain OFFSET? */
int far pascal isInScope(unsigned offset, scope far *s)
{
	int page;
	int result;

	page = holdPageOrMark();
	s = scopeOfAlias(s);
	if (!s->length && s->function != SCOPE_UNIT)
		result = s->offset == offset;
	else
		result = s->offset <= offset && s->offset + s->length > offset;
	switchToPage(page);
	return result;
}

/* the number of the scope of SEGMENT that AT is in, or 0: the unit, or else the first scope that is a function or has no
   parent */
int far pascal searchScopeOfAddress(address *at, segmentRecord far *segment)
{
#ifndef TD286
	int result = 0;
	unsigned first, count;
	int page;
	scope far *s;
	unsigned i;
#else
	unsigned first, count;
	int page;
	scope far *s;
	unsigned i;
	int result = 0;
#endif

	first = segment->scopes;
	count = segment->scopeCount;
	page = holdPageOrMark();
	if (symbolTable->units)
		if ((s = unitScopeFor(segment)) != 0 && isInScope(at->offset, s))
			result = numberOfRecord(s, T_SCOPES);
	if (!result) {
		s = scopeRecordAt(first);
		for (i = 0; i < count; i++, s = tablesInFile ? scopeRecordAt(first + i) : s + 1)
			if ((s->function || !s->parent) && isInScope(at->offset, s)) {
				result = first + i;
				break;
			}
	}
	switchToPage(page);
	return result;
}

/* the time that the source file had when it was compiled */
long far pascal fileTimeAtLink(sourcePlace *p)
{
	return getFileAt(moduleRecordAt(p->module)->files + p->file)->time;
}

/* what ADDRLOOK.C keeps from the last search is not true any more */
void far forgetLastFound(void)
{
	lastLineAddress.segment = lastLineAddress.offset = 0;
	foundSymbol = 0;
	segmentFoundNumber = 0;
}

/* look for NAME in the last unit, which is System in a Turbo Pascal program (inferred) */
int far pascal lookInSystemUnit(address *to, char *name)
{
	int flags;
	scope far *s;
	int result = UNKNOWN_TYPE;

	s = scopeRecordAt(symbolTable->units);
	if (s && s->symbolCount)
		result = symbolInScopeByName(to, name, symbolTable->units, &flags);
	return result;
}

#ifdef KNOWS_WINDOWS
/* does the current symbol table belong to the program itself, and not to one of its libraries? */
int far isTableOfProgram(void)
{
	int number;

	if (isWindows()) {
		for (number = 1; windowsModules() >= number && moduleHandle(number) != symbolsModuleHandle; number++)
			;
		return !stricmp(nameIn(dllName(number)), nameIn(programPath()));
	}
	return 1;
}
#endif

char language = LANGUAGE_ASM;
symbolTables *symbolTable = &tablesOfSymbols;
char *separators[] = { hashText, dotText, hashText, hashText, hashText };

/* where to go first: to main(), or whatever the program calls it, when the program begins where no line is known.
   main() of an assembler module does not count */
void far pascal programStartPlace(address *to)
{
	sourcePlace place;
	int type;

	if (PLACE_OF(to, &place) > 0)
		return;
	type = findGlobalSymbolNamed(to, "main", 0);
#ifdef KNOWS_WINDOWS
	if (type == UNKNOWN_TYPE && isWindows()) {
		type = findGlobalSymbolNamed(to, nameCase ? "winmain" : "WINMAIN", 0);
		if (type == UNKNOWN_TYPE)
			type = findGlobalSymbolNamed(to, nameCase ? "libmain" : "LIBMAIN", 0);
	}
#endif
	if (type == UNKNOWN_TYPE) {
		type = findGlobalSymbolNamed(to, "main_", 0);
		if (type != UNKNOWN_TYPE)
			headerOfSymbols.flags |= DF_UNDERBAR;
	}
	if (type != UNKNOWN_TYPE) {
		moduleRecord far *m;
		int moduleLanguage;

		m = moduleOfAddress(to);
		moduleLanguage = m ? m->language : -1;
		if (!startAtEntry) {
			if (((type = typeKind(type)) == TID_FUNCTION || type == TID_PROTOTYPE || type == TID_LABEL)
					&& (moduleLanguage == LANGUAGE_C || moduleLanguage == LANGUAGE_CPP || (headerOfSymbols.flags & DF_UNDERBAR)))
				return;
		}
	}
	*to = startPlace;
}

/* the number of the last scope from FIRST to LAST that OFFSET is in, as long as they begin inside FIRST; or 0.
   An inner scope comes behind the outer one */
int far pascal innerScopeAt(unsigned first, unsigned last, unsigned offset)
{
#ifndef TD286				/* match: the order that suits each compiler */
	int result = 0;
	unsigned end, start;
	scope far *s;
#else
	unsigned end, start;
	scope far *s;
	int result = 0;
#endif

	s = scopeRecordAt(first);
	end = s->offset + s->length - 1;
	while (first <= last && (start = s->offset) <= end) {
		if (isInScope(offset, s))
			result = first;
		else if (offset < start)
			break;
		s = scopeRecordAt(++first);
	}
	return result;
}

/* the address of S into TO: for a register its number and the segment 0xFFFF. A constant's value is put there as if
   it were an address. FLAGS, when there are any, get VF_. The profiler does not say which register */
void far pascal resolveSymbol(symbol far *s, address *to, int *flags)
{
	switch (classOf(s)) {
	case SC_AUTO:
	case SC_PASCAL_VAR:
		to->segment = programStack;
		to->offset = s->offset;
		if (flags) {
			*flags |= VF_MEMORY;
			if (classOf(s) == SC_PASCAL_VAR)
				*flags |= VF_BY_ADDRESS;
		}
		break;
	case SC_REGISTER:
#ifndef PROFILER
		to->segment = 0xFFFF;		/* no address */
		to->offset = s->offset;
#endif
		if (flags)
			*flags |= VF_REGISTER;
		break;
	case SC_STATIC:
	case SC_ABSOLUTE:
		symbolPlace(s, to);
		if (flags)
			*flags |= VF_MEMORY;
		break;
	case SC_CONSTANT:
		if (flags)
			*flags = 0;
		*to = *(address far *)&s->offset;
	}
}

/* the TID_ of a type */
int far pascal typeKind(int type)
{
	if (!type || type == UNKNOWN_TYPE)
		return TID_NONE;
	return typeNumbered(type)->id;
}

#ifdef PROFILER
/* what nameAddress() would make a name of for AT, in numbers: NAME is the number of the symbol's name, or the line and
   FILE its file, from 0 in the module. WHAT and the result are NAME_ */
int far pascal nameOrLineFor(address *at, int *name, unsigned char *file, char what)
{
	char known;
#ifdef BC30
	address place;
#endif
	int fileNumber;
	int line;
	address copy;
	char unused[NAME_SIZE];
	moduleRecord m;

#ifdef BC30
#define numbered (&place)
	selectorToNumber(at, &place);
#else
#define numbered at
#endif
	foundSymbol = 0;
	if (what == NAME_ANY || what == NAME_GLOBAL) {
		foundSymbol = globalSymbolOf(numbered);
		if (foundSymbol) {
			*name = foundSymbol->name;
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
		m = *moduleRecordAt(segmentBefore.module);
		if (what == NAME_ANY || what == NAME_IN_MODULE) {
			foundSymbol = searchSymbolAt(at, segmentBefore.module);
			if (!foundSymbol && symbolTable->units)
				if ((foundSymbol = symbolInUnit(at, unitScopeFor(&segmentBefore), unused)) == 0)
					foundSymbol = lookThroughScopes(&segmentBefore, at, unused);
		}
		if (foundSymbol) {
			*name = foundSymbol->name;
			return NAME_IN_MODULE;
		}
		if (known && segmentBefore.correlationCount && (what == NAME_ANY || what == NAME_LINE)) {
			copy = *at;
#ifdef BC30
			if ((line = lineOfAddress(&copy, &segmentBefore, &fileNumber, 0)) > 0) {
#else
			if ((line = lineOfAddress(&copy, &segmentBefore, &fileNumber)) > 0) {
#endif
				*file = fileNumber - m.files;
				*name = line;
				return NAME_LINE;
			}
		}
	}
	return 0;
}
#endif

/* how the languages write a number in hexadecimal: by language - 1. BASIC has no form here, and gets a 0 */
char *hexPrefixes[] = { "0X", "$", 0, "0", "0X" };
char *hexSuffixes[] = { noText, noText, 0, "H", noText };
char lineFormat[] = "%d";		/* of ADDRLOOK.C */
char addressFormat[] = "%.4x:%.4x";

void far putAddressAsText(address *a, char *to)
{
#ifndef TD286
	char *prefix, *suffix;
	address at;
#else
	address at;
	char *prefix, *suffix;
#endif

#ifdef BC30
	if (nameAddress(a, to, NAME_ANY))
		return;
#endif
	prefix = hexPrefixes[language - 1];
	suffix = hexSuffixes[language - 1];
	at = *a;
	adjustSegment(&at.segment);
	sprintf(to, "%s%.4x%s:%s%.4x%s", prefix, at.segment, suffix, prefix, at.offset, suffix);
}
