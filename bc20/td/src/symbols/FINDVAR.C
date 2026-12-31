/* target: ovr150 */
/* tdw: seg011_0000 */
/* td286: seg036 */
/* td286 bc30: seg038 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr151 */
/* tdw bc30: seg012_0000 */
/* td bc30: ovr157 ovr158 ovr159 */
/* FINDVAR.C: which variable a name means where the program stands, for expressions and for the lists of variables. findNamed() and
   findAnywhereName() are the ways in; findVisible() looks only where the function at an address can see.

   The file makes two overlays, FINDVAR_TEXT and FINDVAR2_TEXT, whose functions alternate here. That it is one source is shown by
   its data: tables of the first lie between texts of the second */
#include "MENUS.H"
#include "EXPR.H"
#include "PASUNITS.H"
#include "STACKWIN.H"
#include "ASK.H"
#include "UNMANGLE.H"
#include "INSPECT.H"
#if defined(BC30) && !defined(TD286)
#include "WINPROG.H"
#include "LOADPROG.H"
#endif

#ifdef BC30
#include "NAMEHASH.H"
#define FIRST_RANGE	40		/* symbol.offset of a register variable: from here on a number of a variableRange, plus 39 */
#endif

static char returnValue[10];		/* what a function gave back, out of the program's registers */

/* ---- the first overlay: finds the variable that a name means; numbers as long doubles */

/* copy N bytes of the symbol table's data, from number FIRST on, or as many as there are */
void far pascal readTableDataBytes(void *to, int first, int n)
{
	if ((unsigned)(first + n) > headerOfSymbols.dataCount + 1)
		n = headerOfSymbols.dataCount + 1 - first;
	farMemmove(to, recordAt(first, T_DATA), n);
}

/* is CLASS, a TC_, one whose values are numbers? */
int far pascal isNumber(int class)
{
	return class == TC_INTEGER || class == TC_REAL || class == TC_CHOICE;
}

#ifndef TDW
#pragma codeseg FINDVAR2_TEXT
#endif
/* the first value of a TYPE that can number an array or a set, and how many there are; 0 if it cannot */
int far pascal rangeValues(int type, long *first, long *count)
{
	int known = 1;
	int page;
	typeRecord far *t;

	page = holdPageOrMark();
	t = typeNumbered(type);
	switch (t->id) {
	case TID_SCHAR:
	case TID_SINT:
	case TID_SLONG:
	case TID_UCHAR:
	case TID_UINT:
	case TID_ULONG:
	case TID_PCHAR:
		*first = RANGE(t)->low;
		*count = RANGE(t)->high - RANGE(t)->low + 1;
		break;
	case TID_ENUM:
	case TID_TYPEDEF:
		*first = LOW(t);
		*count = HIGH(t) - LOW(t) + 1;
		break;
	case TID_BOOL:
#ifndef TD286					/* TD286.EXE does not have these two types, here and below */
	case TID_WORD_BOOL:
	case TID_LONG_BOOL:
#endif
		*first = 0;
		*count = 2;
		break;
	default:
		known = 0;
	}
	switchToPage(page);
	return known;
}

/* open an Inspector window for what the function gives back that the program is about to leave */
int far inspectReturnValue(void)
{
	int n;
	int found;

	n = scopeOfAddress(&programAt);
	if (n) {
		char name[NAME_SIZE];
		address at;
		scope far *s;
		int last;

		at = programAt;
		s = scopeRecordAt(n);
		last = s->length - 1;
		at.offset = s->offset;
		if ((found = nameAddress(&at, name, NAME_ANY)) == NAME_GLOBAL || found == NAME_IN_MODULE) {
			int type;
			sourcePlace p;

			if (symbolTable->units)
				return inspectObjectSymbol(foundSymbol);
			type = foundSymbol->type;
			at.offset += last;
			if (PLACE_OF(&at, &p) && p.module == programPlace.module && p.file == programPlace.file
			    && (p.line == programPlace.line || p.line == -programPlace.line)) {
				typeRecord far *t;

				t = typeNumbered(type);
				if (functionResultValue(returnValue, t->to)) {
					at.offset = (unsigned)returnValue;
					at.segment = _DS;
					return showInspectorWindow(&at, t->to, "return value", AT_CONSTANT, 0, 0);
				}
			}
		}
	}
	return 0;
}

/* is TYPE a number, a pointer, a choice or a string? */
int far pascal isScalarType(int type)
{
	char id;

	id = typeKind(type);
	return id >= TID_SCHAR && id <= TID_BCD || id == TID_NEAR || id == TID_FAR || id == TID_SET || id == TID_ENUM
		|| id == TID_BOOL || id == TID_TYPEDEF || id == TID_PSTR
#ifndef TD286
		|| id == TID_WORD_BOOL || id == TID_LONG_BOOL
#endif
		;
}

/* assign the value of the expression TEXT, and show the windows anew when that went well */
int far pascal assignValueRefresh(address *at, int type, char *text, int registerNumber, unsigned mask)
{
	int result;

	if ((result = assignValueText(at, type, text, registerNumber, mask)) != 0)
		changedKind(W_EVERY);
	return result;
}

#ifndef TDW
#pragma codeseg
#endif
/* how many symbols of MODULE have an address */
unsigned far pascal countWithAddress(int module)
{
	return *(symbolTable->moduleSymbols + module - 1) ? (*(symbolTable->moduleSymbols + module - 1))->byAddress : 0;
}

/* how many symbols with an address all units of a Turbo Pascal program have */
int far unitCount(void)
{
	int n = 0;

	if (symbolTable->units)
		n = symbolNumberInUnit(0, 0);
	return n;
}

#ifdef BC30
#ifdef TD286
static
#endif
variableRange far * far pascal variableRangeAt(int number)
{
	return recordAt(number, T_VARIABLE_RANGES);
}

#ifdef TD286
#define FOUND		goto tried		/* match: the two compilers join the ways out differently */
#define NOT_FOUND	break
#else
#define FOUND		break
#define NOT_FOUND	found = 0; break
#endif

/* optimized code keeps a variable in one register here and in another there. The offset of its symbol is then a number of the first
   of its ranges. S gets the place that it has where the program stands; when it has none there, a place on the stack
   from any of the ranges. 0 without that */
int far pascal findOptimized(symbol *s, address *at)
{
	int found = 1;

	if (classOf(s) == SC_REGISTER && s->offset >= FIRST_RANGE) {
#ifdef TD286
		char kind;
		variableRange far *range;
		int number;

		number = s->offset - (FIRST_RANGE - 1);
#else
		int number;
		variableRange far *range;
		char kind;

		number = s->offset - FIRST_RANGE + 1;
#endif
		range = variableRangeAt(number);
		if (at->segment == programAt.segment)
			for (;;) {
				if (range->start <= programAt.offset && range->end >= programAt.offset) {
					s->offset = range->offset;
					s->flags = range->flags;
					FOUND;
				}
				if (!range->next) {
					NOT_FOUND;
				}
				range = variableRangeAt(range->next);
			}
#ifdef TD286
		found = 0;
tried:
#else
		else
			found = 0;
#endif
		if (!found) {
			range = variableRangeAt(number);
			for (;;) {
				kind = range->flags & SC_MASK;
				if (kind == SC_AUTO || kind == SC_PASCAL_VAR) {
					s->offset = range->offset;
					s->flags = range->flags;
					found = 1;
					break;
				}
				if (!range->next)
					break;
				range = variableRangeAt(range->next);
			}
		}
	}
	return found;
}

#endif
/* the name of the object in its functions: of Pascal and of C */
char *otherThisNames[] = { "SELF", "THIS" };
char *thisNames[] = { "self", "this" };

/* the symbol "this" or "self" among COUNT symbols from NUMBER on, or 0 */
symbol far * far pascal findThis(int number, int count)
{
	symbol far *s;

	for (s = symbolEntryAt(number); count; count--) {
		char class;

		class = classOf(s);
		if (s->name && class < SC_TYPEDEF) {
			int page;
			char far *name;
			int differs;
			int cpp;

			page = holdPageOrMark();
			name = nameBytes(s->name);
			cpp = headerOfSymbols.flags & DF_CPP ? 1 : 0;
			if ((differs = farStrcmp(thisNames[cpp], name)) != 0)
				differs = farStrcmp(otherThisNames[cpp], name);
			switchToPage(page);
			if (!differs)
				return s;
		}
		s = tablesInFile ? symbolEntryAt(++number) : s + 1;
	}
	return 0;
}

/* find the symbol NAME that the function at AT can see: in its blocks from the inside out, then among the members of its
   class. The result is its type or UNKNOWN_TYPE. AT gets its address, and SCOPEFOUND its scope if it is on the stack.
   CLASS is 0 for a variable, or SC_TYPEDEF or SC_TAG; SEGMENT is the one that AT is in, or 0 */
int far pascal findVisible(address *at, int *flags, char *name, int *scopeFound, char class, segmentRecord far *segment)
{
	scope block;
	unsigned last;
	unsigned codeSegment;
	int module;
	unsigned n;

	if (!segment)
		return UNKNOWN_TYPE;
	n = segment->scopes;
	last = n + segment->scopeCount;
	codeSegment = segment->segment;
	module = segment->module;
	for (; n < last; n++) {
		unsigned next;			/* where the scope behind this one begins */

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
			int member;
			int count;
			int type;
			symbol far *s;

			s = symbolEntryAt(block.symbols);
			count = block.symbolCount;
			while (count--) {
				char kind;

				kind = classOf(s);
				if (s->name && (!class && kind < SC_TYPEDEF || kind == class)) {
					int page, differs;

					page = holdPageOrMark();
					differs = farStrcmp(name, nameBytes(s->name));
					switchToPage(page);
					if (!differs) {
#ifdef BC30
						symbol copy;
#define IT	(&copy)

						copy = *s;
						if (!findOptimized(&copy, at)) {
							noteMistakeOnce(ERROR_NOT_AVAILABLE);
							return UNKNOWN_TYPE;
						}
#else
#define IT	s
#endif
						type = IT->type;
						if (!class) {
							resolveSymbol(IT, at, flags);
							if (kind == SC_AUTO || kind == SC_PASCAL_VAR) {
								if (IT->segment) {
									address place;

									if (IT->flags & SC_PARAMETER && codeSegment == programAt.segment
									    && block.offset == programAt.offset) {
										place.segment = programStack;
										place.offset = programBp + IT->segment;
										readBlock(at, &place, sizeof(address));
									} else {
										place = *(address far *)&symbolEntryAt(IT->segment)->offset;
										*scopeFound = innerScopeOf(&place);
									}
								} else
									*scopeFound = n;
							} else if (kind == SC_REGISTER)
								*scopeFound = n;
						}
						return type;
					}
				}
				if (tablesInFile)
					s = symbolEntryAt(block.symbols + block.symbolCount - count);
				else
					s++;
			}
			if (!class && debugExtra.classes) {
				int function;

				if ((member = searchForClassNamedInScope(n, name)) != 0 && (type = addressOfMember(member, at, flags)) != UNKNOWN_TYPE) {
					*scopeFound = n;
					return type;
				}
				function = block.function;
				if (headerOfSymbols.flags & DF_CPP && block.parent)
					function = scopeRecordAt(block.parent)->function;
				if (function || headerOfSymbols.flags & DF_CPP && !block.parent) {
					symbol far *f;

					if (!function) {
						address place;

						place.offset = block.offset;
						place.segment = codeSegment;
						f = globalSymbolOf(&place);
					} else
						f = symbolEntryAt(function);
					if (f && isMemberFunction(typeNumbered(f->type))) {
						int thisType;
						unsigned offset, mask;
						int thisFlags = 0;
						address thisAt;
						char bits;

						if ((f = findThis(block.symbols, block.symbolCount)) != 0) {
							int classType;

							resolveSymbol(f, &thisAt, &thisFlags);
							classType = thisType = f->type;
							if (isPointerType(classType) || isReference(classType))
								classType = typeNumbered(classType)->to;
							type = findMemberByName(classType, name, &offset, &mask, &bits);
							if (!type && headerOfSymbols.flags & DF_CPP) {
								int base;

								base = typeNumbered(classType)->to;
								if (member == base || (member = findClassInModuleWithName(module, name)) != 0 && parentWithin(member, base))
#ifdef BC30
								{
									list *scopes;		/* nothing reads it */

									scopes = newList(1);
									addItem(scopes, (void *)n);
									type = memberName(member, &offset, &mask, &bits);
									disposeList(scopes);
								}
#else
									type = memberName(member, &offset, &mask, &bits);
#endif
							}
							if (type) {
								*at = thisAt;
								*flags = thisFlags;
								*scopeFound = n;
								memberNode(offset, thisType, type, n, mask, bits);
								return thisType;
							}
						}
					}
				}
			}
			if (!block.parent) {
				if (next) {
					at->offset = next;
					return findVisible(at, flags, name, scopeFound, class, whichSegment(at));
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

#ifndef TDW
#pragma codeseg FINDVAR2_TEXT
#endif
/* the type of the symbol NAME of the class CLASS, an SC_, that can be seen from AT; or 0 */
static int near pascal classInScope(char *name, address *at, int class)
{
	int scope;
	int type;

#ifdef BC30
	int known;

#ifdef TD286
	if ((known = nameNumbered(name)) != 0)
#else
	known = nameNumbered(name);
	if (known)
#endif
#endif
	if ((type = findVisible(at, 0, name, &scope, class, whichSegment(at))) != UNKNOWN_TYPE)
		return type;
	if (symbolTable->units && (type = lookInUnits(at, name, class, 0)) != UNKNOWN_TYPE)
		return type;
	if (chosenModule) {
		address place;

		if ((type = symbolNamedInModule(&place, name, chosenModule, class, 0)) != UNKNOWN_TYPE)
			return type;
	}
	return 0;
}

/* the type with the tag NAME that can be seen from AT, or 0 */
int far pascal lookByTagName(char *name, address *at)
{
	return classInScope(name, at, SC_TAG);
}

/* the same for a typedef */
int far pascal lookForTypeName(char *name, address *at)
{
	return classInScope(name, at, SC_TYPEDEF);
}

#ifndef TDW
#pragma codeseg
#endif
/* is a value of the type ID, a TID_, one number or word without parts? */
int far pascal isElementaryValue(unsigned char id)
{
	return id >= TID_SCHAR && id <= TID_BCD || id == TID_ENUM || id == TID_TYPEDEF || id == TID_BOOL || id == TID_PWORD
		|| id == TID_TBYTE || id == TID_NEAR386 || id == TID_FAR386
#ifndef TD286
		|| id == TID_WORD_BOOL || id == TID_LONG_BOOL
#endif
		;
}

#ifndef TDW
#pragma codeseg FINDVAR2_TEXT
#endif
typedef char * (far *lineSource)(int n, void far *context);	/* as pickFromList() wants it; matchName() ignores CONTEXT */

/* the name of the Nth match, for the list to choose from */
char * far matchName(int n)
{
	n = (int)listItem(matchingNames, n);
	nameText(symbolEntryAt(n)->name, spelledName);
	readableName(spelledName, scratch, NAME_SIZE, 0, 0, 1);
	return scratch;
}

/* take the only symbol in matchingNames, or let the user choose one of several. The result is its type or UNKNOWN_TYPE, and TO
   gets its address */
int far pascal chooseMatchSymbol(address *to, int *flags)
{
	int number = 0;
	int type = UNKNOWN_TYPE;

	if (listCount(matchingNames) == 1)
		number = (int)listItem(matchingNames, 1);
	else if (expressionError != ERROR_SILENT) {
		if (mayShowList && (number = pickFromList(&headings[PICK_SYMBOL], (lineSource)matchName, WITHOUT_VALUE (lineCounter)matchCount, 0, 0, 0)) != 0) {
			askedOnce = 1;
			number = (int)listItem(matchingNames, number);
		} else
			nameIsAmbiguous();
	}
	if (number) {
		foundSymbol = symbolEntryAt(number);
		resolveSymbol(symbolEntryAt(number), to, flags);
		type = foundSymbol->type;
	}
	return type;
}

#ifndef TDW
#pragma codeseg
#endif
/* find the symbol NAME: if INSCOPE among what can be seen from AT, then in the current module, the units, the global symbols, and
   if EVERYWHERE in the other modules. The result is its type or UNKNOWN_TYPE, and AT gets its address. SCOPEFOUND is -1 for a
   symbol of a module that is on the stack */
static int near pascal lookUpVariable(address *at, int *flags, char *name, int *scopeFound, char everywhere, int inScope)
{
	int type;
	unsigned module;
	int length;
	char *cppName = 0;
#ifdef BC30
	int nameKnown;
	int cppNameKnown;
#define KNOWN(number)	(number)
#else
#define KNOWN(number)	1
#endif
	segmentRecord far *segment;

	charsToCompare = 0;
	if (headerOfSymbols.flags & DF_CPP) {
		disposeList(matchingNames);
		matchingNames = newList(0);
		if (*name == '@') {
			cppName = copyText(name);
			name = 0;
		} else
			cppName = buildName(name, 0);
		length = strlen(cppName);
	}
	*scopeFound = 0;
#ifdef BC30
	nameKnown = nameNumbered(name);		/* without that no table needs to be searched for it */
	cppNameKnown = nameNumbered(cppName);
#endif
	setState(STATE_WAIT);
	segment = whichSegment(at);
	if (inScope && segment && segment->module == chosenModule && name && KNOWN(nameKnown))
		if ((type = findVisible(at, flags, name, scopeFound, 0, segment)) != UNKNOWN_TYPE)
			goto found;
	if (chosenModule && expressionError != ERROR_SILENT) {
		if (name && KNOWN(nameKnown) && (type = symbolNamedInModule(at, name, chosenModule, 0, flags)) != UNKNOWN_TYPE) {
			if (foundSymbol && classOf(foundSymbol) == SC_AUTO)
				*scopeFound = -1;
			goto found;
		}
		if (cppName && KNOWN(cppNameKnown) && expressionError != ERROR_SILENT) {
			charsToCompare = length;
			symbolNamedInModule(at, cppName, chosenModule, 0, flags);
			if (listCount(matchingNames))
				name = 0;
			else
				type = UNKNOWN_TYPE;
			charsToCompare = 0;
		}
		if (!at->segment && !at->offset) {
			moduleRecord far *m;
			segmentRecord far *s;

			m = moduleRecordAt(chosenModule);
			s = 0;
			if (m->correlations)
				s = codeSegmentNumber(correlationRecord(m->correlations)->segment);
			else if (symbolTable->units)
				s = codeSegmentNumber(chosenModule);
			if (s) {
#ifdef TD286					/* TD286.EXE knows nothing of Windows */
				at->segment = s->segment;
#else
				at->segment = windowsProgram ? selectors[s->segment] : s->segment;
#endif
				at->offset = s->offset;
			}
		}
	}
	if (symbolTable->units && KNOWN(nameKnown) && (type = lookInUnits(at, name, 0, flags)) != UNKNOWN_TYPE)
		goto found;
	if (name && expressionError != ERROR_SILENT && (type = findGlobalSymbolNamed(at, name, flags)) != UNKNOWN_TYPE)
		goto found;
	if (cppName && expressionError != ERROR_SILENT) {
		charsToCompare = length;
		findGlobalSymbolNamed(at, cppName, flags);
		if (listCount(matchingNames))
			name = 0;
		else
			type = UNKNOWN_TYPE;
		charsToCompare = 0;
	}
	if (name && everywhere && expressionError != ERROR_SILENT)
		for (module = 1; module <= headerOfSymbols.modules; module++)
#ifdef BC30
			if (chosenModule != module) {
				if (nameKnown)
					type = symbolNamedInModule(at, name, module, 0, flags);
				if (type == UNKNOWN_TYPE && cppNameKnown)
					type = symbolNamedInModule(at, cppName, module, 0, flags);
				if (type == UNKNOWN_TYPE)
					continue;
#else
			if (chosenModule != module && (type = symbolNamedInModule(at, name, module, 0, flags)) != UNKNOWN_TYPE) {
#endif
				if (foundSymbol && classOf(foundSymbol) == SC_AUTO)
					*scopeFound = -1;
				goto found;
			}
#if defined(BC30) && !defined(TD286)
	if (name && isWindows()) {
		savedTable far *t;
		savedTable far *now;

		now = currentTable;		/* the global symbols of the other modules whose tables are kept */
		firstTable();
		while ((t = nextTable()) != 0)
			if (t != now) {
				useSavedTable(t);
				if ((type = findGlobalSymbolNamed(at, name, flags)) != UNKNOWN_TYPE) {
					if ((unsigned)type > TYPE_TBYTE)
						type = 0;		/* its number means nothing in the current table */
					useSavedTable(now);
					goto found;
				}
			}
		useSavedTable(now);
	}
#endif
	if (listCount(matchingNames))
		type = chooseMatchSymbol(at, flags);
found:
	dispose(cppName);
	return type;
}

/* the two ways in: first what can be seen from AT, or without that */
int far pascal findNamed(address *at, int *flags, char *name, int *scopeFound, char everywhere)
{
	return lookUpVariable(at, flags, name, scopeFound, everywhere, 1);
}

int far pascal findAnywhereName(address *at, int *flags, char *name, int *scopeFound, char everywhere)
{
	return lookUpVariable(at, flags, name, scopeFound, everywhere, 0);
}

/* the number of the type ID at FROM as a long double */
void far pascal toLongDouble(void *from, extended *to, int id)
{
	if (id == TID_SQUAD || id == TID_UQUAD)
		int64ToExtended((int64 *)from, to);
	else if (id == TID_FLOAT)
		floatToExtended((float *)from, to);
	else if (id == TID_REAL48)
		realToExtended((pascalReal *)from, to);
	else if (id == TID_DOUBLE)
		doubleToExtended((double *)from, to);
	else
		*to = *(extended *)from;
}

/* the same, but it becomes a double where it is */
void far pascal numberToDoubleValue(void *x, int id)
{
	extended number;

	toLongDouble(x, &number, id);
	extendedToDouble(&number, x);
}

/* the BP of the latest call of the function to which scope NUMBER belongs, or 0 */
unsigned far pascal frameForScope(int number)
{
	pairs *calls;
#if defined(BC30) && !defined(TD286)
	pair *p;
#endif
	scope far *s;

	if (number && !isNotFunction(s = scopeRecordAt(number))) {
		while (!s->function && s->parent)
			s = scopeRecordAt(number = s->parent);
		if (!isNotFunction(s) && (calls = callList()) != 0) {
#if defined(BC30) && !defined(TD286)
			int n;
			activation *a;
#else
			pair *p;
			activation *a;
			int n;
#endif

			for (p = calls->items, n = 0; calls->count > n; n++, p++) {
				a = p->second;
				if (a->scope == number)
					return a->bp;
			}
		}
	}
	return NO_FRAME;
}

#ifndef TDW
#pragma codeseg FINDVAR2_TEXT
#endif
/* open an Inspector window for the Nth entry of L */
int far pascal inspectEntry(int n, pairs *l)
{
	value *v;

	v = secondOf(l, n);
	if (v) {
		if (v->type || !v->where)
			return showInspectorWindow(&v->at, v->type, firstOfPair(l, n), v->where ? AT_REGISTER : AT_MEMORY, 0, 0);
		shortBeep();
	}
	return 0;
}

/* assign a new value, which the user types, to the Nth entry of L */
int far pascal changeEntryValue(int n, pairs *l)
{
	value *v;

	v = secondOf(l, n);
	if (v)
		return assignValueAt(&v->at, v->type, firstOfPair(l, n), v->where, 0);
	return 0;
}

/* the address and the type of the Nth entry of L; 0 when there is none */
int far pascal entryPlaceAndType(int n, pairs *l, address *to, int *type)
{
	value *v;

	v = secondOf(l, n);
	if (v) {
		*to = v->at;
		*type = v->type;
		return 1;
	}
	return 0;
}

#ifndef TDW
#pragma codeseg
#endif
/* does the program stand in the function that begins where scope NUMBER does? */
int far pascal inCurrentScope(int number)
{
	address at;

	scopeAddress(&at, number);
	return scopeOfAddress(&at) == scopeOfAddress(&programAt);
}

#ifndef TDW
#pragma codeseg FINDVAR2_TEXT
#endif
/* the type of the object whose member function scope NUMBER belongs to, or UNKNOWN_TYPE; AT gets the address of the object */
int far pascal typeOfObject(address *at, int number)
{
	scope far *s;
	int type;

	if (number)
		for (s = scopeRecordAt(number); !isNotFunction(s); s = scopeRecordAt(number = s->parent)) {
			if (s->function || !s->parent && headerOfSymbols.flags & DF_CPP) {
				int page;
				symbol far *function;

				page = holdPageOrMark();
				if (!s->function)
					function = globalSymbolOf(at);
				else
					function = symbolEntryAt(s->function);
				if (function && isMemberFunction(typeNumbered(function->type))) {
					symbol far *this;

					at->offset = frameForScope(number);
					switchToPage(page);
					if (at->offset != NO_FRAME && (this = findThis(s->symbols, s->symbolCount)) != 0) {
						type = this->type;
						at->segment = programStack;
						at->offset += this->offset;
						followFarPointer(at);
						if (isPointerType(type) || isReference(type))
							type = typeNumbered(type)->to;
						return type;
					}
					return UNKNOWN_TYPE;
				}
				switchToPage(page);
			}
			if (!s->parent)
				return UNKNOWN_TYPE;
		}
	return UNKNOWN_TYPE;
}
#ifdef BC30

/* ---- the functions of a program, a unit or a module, one after the other: a third overlay */
#ifndef TDW
#pragma codeseg FINDVAR3_TEXT
#endif

#ifndef TD286
static
#endif
int far pascal isFunctionKind(int kind)
{
	return kind == TID_FUNCTION || kind == TID_SPECIAL || kind == TID_PROTOTYPE;
}

int far pascal functionPlace(symbol far *s, address *to)
{
	int page;
	int isFunction;

	if (classOf(s) == SC_STATIC) {
		isFunction = 0;
		symbolPlace(s, to);
#ifdef TD286
		if (classOf(s) == SC_STATIC) {
#else
		if (classOf(s) == SC_STATIC && !isImports(s)) {
#endif
			page = holdPageOrMark();
			if (s->type) {
				char kind;

				kind = rawTypeAt(s->type)->id;
				isFunction = isFunctionKind(kind);
			}
			switchToPage(page);
		}
		return isFunction;
	}
	return 0;
}

int far globalSymbolCount(void)
{
	return headerOfSymbols.globals;
}

unsigned far pascal scopeSymbolCount(int number)
{
	return scopeRecordAt(number)->symbolCount;
}

unsigned far pascal moduleSymbolCount(int module)
{
	sortedSymbols far *symbols;

	symbols = *(symbolTable->moduleSymbols + module - 1);
	if (!symbols)
		return 0;
	return symbols->byAddress;
}

symbol far * far pascal symbolOfScope(int n, int number)
{
	scope s;

	s = *scopeRecordAt(number);
	return symbolEntryAt(s.symbols + n - 1);
}

symbol far * far pascal symbolOfModule(int n, int module)
{
	return symbolByAddress(n, module);
}
#endif
