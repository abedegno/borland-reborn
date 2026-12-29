/* target: ovr151 */
/* opts: -mm -O -d -Y -Z */
/* PICKSYM.C: which symbol a name means, when the program stands in some place; entries of the lists of variables */
#include "ASK.H"
#include "UNMANGLE.H"
#include "EXPR.H"
#include "PASUNITS.H"
#include "INSPECT.H"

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
					return showInspectorWindow(&at, t->to, returnValueText, AT_CONSTANT, 0, 0);
				}
			}
		}
	}
	return 0;
}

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
