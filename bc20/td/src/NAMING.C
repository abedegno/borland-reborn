/* target: ovr150 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr151 */
/* NAMING.C: which variable a name means, for expressions and for the lists of variables.

   One source for two overlays: the tables of ovr150 lie between texts of ovr151 (the name of the file is not known) */
#include "MENUS.H"
#include "EXPR.H"
#include "PASUNITS.H"
#include "STACKWIN.H"
#include "ASK.H"
#include "UNMANGLE.H"
#include "INSPECT.H"

char returnValue[10];

/* ---- ovr150: finds the variable that a name means where the program stands; numbers as long doubles */

/* the N records of the data table from FIRST on, or as many as there are */
void far pascal copyData(void *to, register int first, register int n)
{
	if ((unsigned)(first + n) > headerOfSymbols.dataCount + 1)
		n = headerOfSymbols.dataCount + 1 - first;
	farMemmove(to, recordAt(first, T_DATA), n);
}

/* CLASS is a TC_ */
int far pascal isNumber(register int class)
{
	return class == TC_INTEGER || class == TC_REAL || class == TC_CHOICE;
}

/* how many symbols of MODULE have an address */
unsigned far pascal addressSymbols(register int module)
{
	return *(symbolTable->moduleSymbols + module - 1) ? (*(symbolTable->moduleSymbols + module - 1))->byAddress : 0;
}

int far unitCount(void)
{
	register int n = 0;

	if (symbolTable->units)
		n = symbolNumberInUnit(0, 0);
	return n;
}

#pragma codeseg NAMING2_TEXT
/* ---- ovr151: which symbol a name means, when the program stands in some place; entries of the lists of variables */

/* the first value of a TYPE that can number an array or a set, and how many there are; 0 if it cannot */
int far pascal rangeValues(int type, register long *first, register long *count)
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
	case TID_WORD_BOOL:
	case TID_LONG_BOOL:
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
	int found;
	address at;
	scope far *s;
	int last;
	sourcePlace p;
	typeRecord far *t;
	char name[NAME_SIZE];
	register int type, n;

	if ((n = scopeOfAddress(&programAt)) != 0) {
		at = programAt;
		s = scopeRecordAt(n);
		last = s->length - 1;
		at.offset = s->offset;
		if ((found = nameAddress(&at, name, NAME_ANY)) == NAME_GLOBAL || found == NAME_IN_MODULE) {
			if (symbolTable->units)
				return inspectObjectSymbol(foundSymbol);
			type = foundSymbol->type;
			at.offset += last;
			if (placeOf(&at, &p) && p.module == programPlace.module && p.file == programPlace.file
			    && (p.line == programPlace.line || p.line == -programPlace.line)) {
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

/* the name of the object in its functions: of Pascal and of C */
char *otherThisNames[] = { "SELF", "THIS" };
char *thisNames[] = { "self", "this" };

#pragma codeseg
/* ---- ovr150 goes on */
/* the symbol "this" or "self" among COUNT symbols from NUMBER on, or 0 */
symbol far * far pascal findThis(register int number, register int count)
{
	symbol far *s;
	char class;
	int page;
	char far *name;
	int differs;

	for (s = symbolEntryAt(number); count; count--) {
		class = classOf(s);
		if (s->name && class < SC_TYPEDEF) {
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

/* the symbol NAME that the function at AT can see: in its blocks from the inside out, then among the members of its
   class. Gives back the type or UNKNOWN_TYPE; the address in AT, and the scope if the symbol is on the stack.
   CLASS is 0 for a variable, or SC_TYPEDEF or SC_TAG */
int far pascal findVisible(register address *at, int *flags, char *name, int *scopeFound, char class, segmentRecord far *segment)
{
	unsigned last;
	unsigned codeSegment;
	int module;
	unsigned next;			/* where the scope behind this one begins */
	int member;
	int count;
	int type;
	symbol far *s;
	scope block;
	register unsigned n;

	if (!segment)
		return UNKNOWN_TYPE;
	n = segment->scopes;
	last = n + segment->scopeCount;
	codeSegment = segment->segment;
	module = segment->module;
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
				char kind;

				kind = classOf(s);
				if (s->name && (!class && kind < SC_TYPEDEF || kind == class)) {
					int page, differs;

					page = holdPageOrMark();
					differs = farStrcmp(name, nameBytes(s->name));
					switchToPage(page);
					if (!differs) {
						type = s->type;
						if (!class) {
							resolveSymbol(s, at, flags);
							if (kind == SC_AUTO || kind == SC_PASCAL_VAR) {
								if (s->segment) {
									address place;

									if (s->flags & SC_PARAMETER && codeSegment == programAt.segment
									    && block.offset == programAt.offset) {
										place.segment = programStack;
										place.offset = programBp + s->segment;
										readBlock(at, &place, sizeof(address));
									} else {
										place = *(address far *)&symbolEntryAt(s->segment)->offset;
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
				symbol far *f;

				if ((member = searchForClassNamedInScope(n, name)) != 0 && (type = addressOfMember(member, at, flags)) != UNKNOWN_TYPE) {
					*scopeFound = n;
					return type;
				}
				function = block.function;
				if (headerOfSymbols.flags & DF_CPP && block.parent)
					function = scopeRecordAt(block.parent)->function;
				if (function || headerOfSymbols.flags & DF_CPP && !block.parent) {
					if (!function) {
						address place;

						place.offset = block.offset;
						place.segment = codeSegment;
						f = globalSymbolAtAddress(&place);
					} else
						f = symbolEntryAt(function);
					if (f && isMemberFunction(typeNumbered(f->type))) {
						int thisType;
						unsigned offset, mask;
						int thisFlags = 0;
						address thisAt;
						char bits;
						int classType, base;

						if ((f = findThis(block.symbols, block.symbolCount)) != 0) {
							resolveSymbol(f, &thisAt, &thisFlags);
							classType = thisType = f->type;
							if (isOrdinaryKindPointer(classType) || isReference(classType))
								classType = typeNumbered(classType)->to;
							if ((type = matchMemberByNameInStructure(classType, name, &offset, &mask, &bits)) == 0 && headerOfSymbols.flags & DF_CPP) {
								base = typeNumbered(classType)->to;
								if (member == base || (member = findClassInModuleWithName(module, name)) != 0 && parentWithin(member, base))
									type = memberName(member, &offset, &mask, &bits);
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
					return findVisible(at, flags, name, scopeFound, class, segmentHoldingAddress(at));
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

/* a value of the type ID is one number or word, without parts */
int far pascal isElementaryValue(unsigned char id)
{
	return id >= TID_SCHAR && id <= TID_BCD || id == TID_ENUM || id == TID_TYPEDEF || id == TID_BOOL || id == TID_PWORD
		|| id == TID_TBYTE || id == TID_NEAR386 || id == TID_FAR386 || id == TID_WORD_BOOL || id == TID_LONG_BOOL;
}

/* the symbol NAME: if INSCOPE what can be seen from AT, then the current module, the units, the global symbols, and if
   EVERYWHERE the other modules. Its type or UNKNOWN_TYPE. SCOPEFOUND is -1 for a symbol of a module on the stack */
static int near pascal lookUpVariable(register address *at, int *flags, register char *name, int *scopeFound, char everywhere, int inScope)
{
	int type;
	unsigned module;
	int length;
	char *cppName = 0;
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
	setState(1);
	segment = segmentHoldingAddress(at);
	if (inScope && segment && segment->module == chosenModule && name)
		if ((type = findVisible(at, flags, name, scopeFound, 0, segment)) != UNKNOWN_TYPE)
			goto found;
	if (chosenModule && expressionError != ERROR_SILENT) {
		if (name && (type = symbolNamedInModule(at, name, chosenModule, 0, flags)) != UNKNOWN_TYPE) {
			if (foundSymbol && classOf(foundSymbol) == SC_AUTO)
				*scopeFound = -1;
			goto found;
		}
		if (cppName && expressionError != ERROR_SILENT) {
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
				at->segment = windowsProgram ? selectors[s->segment] : s->segment;
				at->offset = s->offset;
			}
		}
	}
	if (symbolTable->units && (type = lookInUnits(at, name, 0, flags)) != UNKNOWN_TYPE)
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
			if (chosenModule != module && (type = symbolNamedInModule(at, name, module, 0, flags)) != UNKNOWN_TYPE) {
				if (foundSymbol && classOf(foundSymbol) == SC_AUTO)
					*scopeFound = -1;
				goto found;
			}
	if (listCount(matchingNames))
		type = chooseMatchSymbol(at, flags);
found:
	dispose(cppName);
	return type;
}

int far pascal findNamed(address *at, int *flags, register char *name, register int *scopeFound, char everywhere)
{
	return lookUpVariable(at, flags, name, scopeFound, everywhere, 1);
}

int far pascal findAnywhereName(address *at, int *flags, register char *name, register int *scopeFound, char everywhere)
{
	return lookUpVariable(at, flags, name, scopeFound, everywhere, 0);
}

/* the number of the type ID at FROM as a long double */
void far pascal toLongDouble(void *from, register extended *to, register int id)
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
void far pascal numberToDoubleValue(register void *x, register int id)
{
	extended number;

	toLongDouble(x, &number, id);
	extendedToDouble(&number, x);
}

/* the BP of the latest call of the function to which SCOPE belongs, or 0 */
unsigned far pascal frameForScope(int number)
{
	pairs *calls;
	scope far *s;

	if (number && !isNotFunction(s = scopeRecordAt(number))) {
		while (!s->function && s->parent)
			s = scopeRecordAt(number = s->parent);
		if (!isNotFunction(s) && (calls = callList()) != 0) {
			register pair *p;
			register activation *a;
			register int n;

			for (p = calls->items, n = 0; calls->count > n; n++, p++) {
				a = p->second;
				if (a->scope == number)
					return a->bp;
			}
		}
	}
	return 0;
}

/* the program stands in the function that begins as SCOPE does */
int far pascal inCurrentScope(register int number)
{
	address at;

	scopeAddress(&at, number);
	return scopeOfAddress(&at) == scopeOfAddress(&programAt);
}

#pragma codeseg NAMING2_TEXT
/* ---- ovr151 goes on */
/* TYPE is a number, a pointer, a choice or a string */
int far pascal isScalarType(register int type)
{
	char id;

	id = typeKind(type);
	return id >= TID_SCHAR && id <= TID_BCD || id == TID_NEAR || id == TID_FAR || id == TID_SET || id == TID_ENUM
		|| id == TID_BOOL || id == TID_TYPEDEF || id == TID_PSTR || id == TID_WORD_BOOL || id == TID_LONG_BOOL;
}

/* assign the value of the expression TEXT, and show the windows anew when that went well */
int far pascal assignValueRefresh(address *at, int type, char *text, int registerNumber, register unsigned mask)
{
	register int result;

	if ((result = assignValueText(at, type, text, registerNumber, mask)) != 0)
		changedKind(W_EVERY);
	return result;
}

/* the type of the symbol NAME of the class CLASS that can be seen from AT, or UNKNOWN_TYPE */
static int near pascal classInScope(char *name, register address *at, int class)
{
	int scope;
	address place;
	register int type;

	if ((type = findVisible(at, 0, name, &scope, class, segmentHoldingAddress(at))) != UNKNOWN_TYPE)
		return type;
	if (symbolTable->units && (type = lookInUnits(at, name, class, 0)) != UNKNOWN_TYPE)
		return type;
	if (chosenModule && (type = symbolNamedInModule(&place, name, chosenModule, class, 0)) != UNKNOWN_TYPE)
		return type;
	return 0;
}

int far pascal lookByTagName(register char *name, register address *at)
{
	return classInScope(name, at, SC_TAG);
}

int far pascal lookForTypeName(register char *name, register address *at)
{
	return classInScope(name, at, SC_TYPEDEF);
}

typedef char * (far *lineSource)(int n, void far *context);	/* as pickFromList() wants them. These two ignore CONTEXT */

/* the name of the Nth match, for the list to choose from */
char * far matchName(register int n)
{
	n = (int)listItem(matchingNames, n);
	nameText(symbolEntryAt(n)->name, spelledName);
	readableName(spelledName, scratch, NAME_SIZE, 0, 0, 1);
	return scratch;
}

/* let the user choose, when there are several matches; its address, and its type or UNKNOWN_TYPE */
int far pascal chooseMatchSymbol(address *to, int *flags)
{
	register int number = 0;
	register int type = UNKNOWN_TYPE;

	if (listCount(matchingNames) == 1)
		number = (int)listItem(matchingNames, 1);
	else if (expressionError != ERROR_SILENT) {
		if (mayQuestion && (number = pickFromList(&headings[PICK_SYMBOL], (lineSource)matchName, 0, (lineCounter)matchCount, 0, 0, 0)) != 0) {
			askedOnce = 1;
			number = (int)listItem(matchingNames, number);
		} else
			twoSymbolsFit();
	}
	if (number) {
		foundSymbol = symbolEntryAt(number);
		resolveSymbol(symbolEntryAt(number), to, flags);
		type = foundSymbol->type;
	}
	return type;
}

/* open an Inspector window for the Nth entry of L */
int far pascal inspectEntry(int n, register pairs *l)
{
	register value *v;

	if ((v = secondOf(l, n)) != 0) {
		if (v->type || !v->where)
			return showInspectorWindow(&v->at, v->type, firstOfPair(l, n), v->where ? AT_REGISTER : AT_MEMORY, 0, 0);
		shortBeep();
	}
	return 0;
}

int far pascal changeEntryValue(int n, register pairs *l)
{
	register value *v;

	if ((v = secondOf(l, n)) != 0)
		return assignValueAt(&v->at, v->type, firstOfPair(l, n), v->where, 0);
	return 0;
}

int far pascal itemValue(int n, pairs *l, address *to, register int *type)
{
	register value *v;

	if ((v = secondOf(l, n)) != 0) {
		*to = v->at;
		*type = v->type;
		return 1;
	}
	return 0;
}

/* the type of the object whose member function runs in SCOPE, and its address in AT; UNKNOWN_TYPE if there is none */
int far pascal typeOfObject(register address *at, int number)
{
	scope far *s;
	int page;
	symbol far *function;
	symbol far *this;
	register int type;

	if (number)
		for (s = scopeRecordAt(number); !isNotFunction(s); s = scopeRecordAt(number = s->parent)) {
			if (s->function || !s->parent && headerOfSymbols.flags & DF_CPP) {
				page = holdPageOrMark();
				if (!s->function)
					function = globalSymbolAtAddress(at);
				else
					function = symbolEntryAt(s->function);
				if (function && isMemberFunction(typeNumbered(function->type))) {
					at->offset = frameForScope(number);
					switchToPage(page);
					if (at->offset && (this = findThis(s->symbols, s->symbolCount)) != 0) {
						type = this->type;
						at->segment = programStack;
						at->offset += this->offset;
						followFarPointer(at);
						if (isOrdinaryKindPointer(type) || isReference(type))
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
