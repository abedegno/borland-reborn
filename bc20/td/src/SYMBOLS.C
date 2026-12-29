/* target: ovr142 */
/* tprof: ovr090 */
/* opts: -mm -O -d -Y -Z */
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
#ifdef PROFILER
#include "ADDRTEXT.H"
#endif

#define CHARACTERS	(LONGEST_SYMBOL - 2)	/* of a mangled name that are copied to make it readable */

/* the order of NAME and the name of symbol *NUMBER. When charsToCompare is not 0, only so many characters count; then a
   longer name without a $ behind them, and a member function, do not count as found */
int far pascal compareSymbolName(register char *name, unsigned far *number)
{
	int page;
	symbol far *s;
	int type;
	char far *text;
	char copy[LONGEST_SYMBOL];
	register int order;

	page = holdPageOrMark();
	s = symbolEntryAt(*number);
	type = s->type;
	text = nameBytes(s->name);
	if (charsToCompare) {
		if ((order = farMemcmp(name, text, charsToCompare)) == 0)
			if (farStrlen(text) > charsToCompare && text[charsToCompare] != '$')
				order = -1;
	} else {
		if ((*text == '@' && debugExtra.classes) || (headerOfSymbols.flags & DF_CPP)) {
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

/* 0 when S has the name NAME and the class classWanted */
int far pascal compareSymbol(char *name, symbol far *s)
{
	int page, type;
	char far *text;
	char copy[LONGEST_SYMBOL];
	register int order;
	register int length;

	order = 1;
	if ((!classWanted && classOf(s) < SC_TYPEDEF) || classOf(s) == classWanted) {
		page = holdPageOrMark();
		type = s->type;
		text = nameBytes(s->name);
		if (charsToCompare) {
			if ((order = farMemcmp(name, text, charsToCompare)) == 0 && text[charsToCompare] != '$')
				order = -1;
		} else {
			if ((*text == '@' && debugExtra.classes) || (headerOfSymbols.flags & DF_CPP)) {
				if ((length = farStrlen(text)) > CHARACTERS)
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
	register char *with;
	register int length;

	length = strlen(name);
	if ((with = newZeroed(length + 2)) != 0) {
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
	register char *with;
	register int length;

	length = strlen(name);
	if ((with = newZeroed(length + 2)) != 0) {
		strcpy(with, name);
		with[strlen(with)] = '_';
		if (length == nameLength)
			with[nameLength] = 0;
	}
	return with;
}

/* put into TO where foundSymbol is; its type, or UNKNOWN_TYPE without one */
static int near pascal resolveFound(register address *to, register int *flags)
{
	if (foundSymbol) {
		resolveSymbol(foundSymbol, to, flags);
		return foundSymbol->type;
	}
	return UNKNOWN_TYPE;
}

/* the type of the symbol NAME of MODULE, or UNKNOWN_TYPE; its address goes into TO. When charsToCompare is not 0, all symbols that
   begin like NAME are added to matchingNames instead, and the result is UNKNOWN_TYPE */
int far pascal symbolNamedInModule(address *to, char *name, int module, char class, register int *flags)
{
	int end;
	symbol far *s;
	moduleRecord m;
	register int number;

	m = *moduleRecordAt(module);
	if (m.symbolCount) {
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
			if (number >= end)
				break;
			s = tablesInFile ? symbolEntryAt(number) : s + 1;
		}
		if (charsToCompare)
			return UNKNOWN_TYPE;
	}
	if (module == chosenModule && !class && debugExtra.classes && flags) {
		number = findClassInModuleWithName(module, name);
		if (number)
#ifdef PROFILER
			return tryQualifiedName(number, to, flags);	/* a simpler one, in ADDRTEXT.C */
#else
			return addressOfMember(number, to, flags);
#endif
	}
	return UNKNOWN_TYPE;
}

/* FOUND is one of several names in INDEX that begin alike: add all of them to matchingNames */
static void near pascal addMatches(unsigned far *found, unsigned far *index, unsigned count, register char *name)
{
	register int number;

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
   bug: (read) the string for the other spelling is not disposed of when that finds the symbol */
static int near pascal findInIndex(char *name, unsigned far *index, register int count, address *to, int *flags, char underscore)
{
	unsigned far *found;
	register char *other = 0;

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

int far pascal findGlobalSymbolNamed(address *to, register char *name, register int *flags)
{
	return findInIndex(name, recordAt(1, T_GLOBALS_BY_NAME), symbolTable->globalCount, to, flags, 1);
}

/* the symbol of MODULE that comes as number NUMBER by address */
symbol far * far pascal symbolByAddress(register int number, register int module)
{
	return symbolEntryAt(*((*(symbolTable->moduleSymbols + module - 1))->symbols + number - 1));
}

/* the same as findGlobalSymbolNamed() in a unit of Turbo Pascal */
int far pascal symbolInScopeByName(address *to, char *name, register int scope, register int *flags)
{
	if (!*(symbolTable->unitSymbols + scope - 1))
		return UNKNOWN_TYPE;
	return findInIndex(name, (*(symbolTable->unitSymbols + scope - 1))->symbols,
			(*(symbolTable->unitSymbols + scope - 1))->byName, to, flags, 1);
}

/* put the text of name NUMBER into TO; that of 0 is "" */
void far pascal nameText(register int number, register char *to)
{
	int page;

	page = holdPageOrMark();
	if (number)
		farStrcpy(to, nameBytes(number));
	else
		*to = 0;
	switchToPage(page);
}

scope far * far pascal scopeRecordAt(register int number)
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
int far pascal isInScope(register unsigned offset, scope far *s)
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
	unsigned first, count;
	int page;
	scope far *s;
	register unsigned i;
	register int result = 0;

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
long far pascal fileTimeAtLink(register sourcePlace *p)
{
	return getFileAt(moduleRecordAt(p->module)->files + p->file)->time;
}

/* what LOOKUP.C keeps from the last search is not true any more */
void far forgetLastFound(void)
{
	lastLineAddress.segment = lastLineAddress.offset = 0;
	foundSymbol = 0;
	segmentFoundNumber = 0;
}

/* look for NAME in the last unit, which is System in a Turbo Pascal program (inferred) */
int far pascal lookInSystemUnit(address *to, register char *name)
{
	int flags;
	scope far *s;
	register int result = UNKNOWN_TYPE;

	s = scopeRecordAt(symbolTable->units);
	if (s && s->symbolCount)
		result = symbolInScopeByName(to, name, symbolTable->units, &flags);
	return result;
}

#ifndef PROFILER
/* does the current symbol table belong to the program itself, and not to one of its libraries? */
int far isTableOfProgram(void)
{
	register int number;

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
void far pascal programStartPlace(register address *to)
{
	sourcePlace place;
	moduleRecord far *m;
	int moduleLanguage;
	register int type;

	if (placeOf(to, &place) > 0)
		return;
	type = findGlobalSymbolNamed(to, "main", 0);
#ifndef PROFILER
	if (type == UNKNOWN_TYPE && isWindows()) {
		type = findGlobalSymbolNamed(to, nameCase ? "winmain" : "WINMAIN", 0);
		if (type == UNKNOWN_TYPE)
			type = findGlobalSymbolNamed(to, nameCase ? "libmain" : "LIBMAIN", 0);
	}
#endif
	if (type == UNKNOWN_TYPE) {
		type = findGlobalSymbolNamed(to, "main_", 0);
		if (type != UNKNOWN_TYPE)
			headerOfSymbols.flags = headerOfSymbols.flags | DF_UNDERBAR;
	}
	if (type != UNKNOWN_TYPE) {
		m = moduleOfAddress(to);
		moduleLanguage = m ? m->language : -1;
		if (!startAtEntry) {
			type = typeKind(type);
			if ((type == TID_FUNCTION || type == TID_PROTOTYPE || type == TID_LABEL)
					&& (moduleLanguage == LANGUAGE_C || moduleLanguage == LANGUAGE_CPP || (headerOfSymbols.flags & DF_UNDERBAR)))
				return;
		}
	}
	*to = startAddress;
}

/* the number of the last scope from FIRST to LAST that OFFSET is in, as long as they begin inside FIRST; or 0.
   An inner scope comes behind the outer one */
int far pascal innerScopeAt(register unsigned first, unsigned last, unsigned offset)
{
	unsigned end, start;
	scope far *s;
	register int result = 0;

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
void far pascal resolveSymbol(symbol far *s, register address *to, register int *flags)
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
int far pascal typeKind(register int type)
{
	if (!type || type == UNKNOWN_TYPE)
		return TID_NONE;
	return typeNumbered(type)->id;
}

#ifdef PROFILER
/* what nameAddress() would make a name of for AT, in numbers: NAME is the number of the symbol's name, or the line and
   FILE its file, from 0 in the module. WHAT and the result are NAME_ */
int far pascal nameOrLineFor(register address *at, register int *name, unsigned char *file, char what)
{
	char known;
	int fileNumber;
	int line;
	address copy;
	char unused[NAME_SIZE];
	moduleRecord m;

	foundSymbol = 0;
	if (what == NAME_ANY || what == NAME_GLOBAL) {
		foundSymbol = globalSymbolOf(at);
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
			if ((line = lineOfAddress(&copy, &segmentBefore, &fileNumber)) > 0) {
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
char lineFormat[] = "%d";		/* of LOOKUP.C */
char addressFormat[] = "%.4x:%.4x";

void far putAddressAsText(address *a, char *to)
{
	address at;
	char *prefix, *suffix;

	prefix = hexPrefixes[language - 1];
	suffix = hexSuffixes[language - 1];
	at = *a;
	adjustSegment(&at.segment);
	sprintf(to, "%s%.4x%s:%s%.4x%s", prefix, at.segment, suffix, prefix, at.offset, suffix);
}
