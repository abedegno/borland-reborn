/* target: ovr150 */
/* opts: -mm -O -d -Y -Z */
/* VARIABLE.C: finds the variable that a name means where the program stands; numbers as long doubles */
#include "MENUS.H"
#include "EXPR.H"
#include "PASUNITS.H"
#include "STACKWIN.H"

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
