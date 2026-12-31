/* target: ovr077 */
/* tdw: seg027_0000 */
/* td286: seg095 */
/* td286 bc30: seg099 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg035_0000 */
/* td bc30: ovr078 */
/* PARSER.C: what the parsers of the languages share: nodes, names, numbers, operators and registers.
   In TD.EXE of 3.0 CASTS.C takes readMemoryOrRegisters() and loadNodeValue() in: it has an overlay for them, and defines ONLY_VALUES */
#ifndef ONLY_VALUES
#include <dos.h>
#include "PRIVATE.H"
#include "EXPRC.H"
#include "EXPRPAS.H"
#include "EXPRASM.H"
#include "TEXTS.H"

/* variables that the headers declare */
char operatorFlags, treeSize, unitsFirst, askedOnce;
address evalAddress;
sourcePlace lineOfEvaluation;
unsigned frameAddress;
node nodeList[NODES];
union tokenValues tokenNumber;
int tokenLength;
char tokenIsScope;
int localsOfFrame;
char *exprText;
char commaIsOperator;
char *setBits;
PRIVATE tokenReader nextToken;
char nameOfToken[NAME_SIZE + 1];
int operatorOfToken;
typeBuffer parserTypes[OWN_TYPES];
char changesForbidden;
int currentKind;
char *textOfStart;

#define NUMBER_BYTES	10		/* of tokenNumber */
#endif
#define IN_REGISTERS	0xFFFF		/* the segment of a place that is not in memory but in registers: see registerPairs */
#define PAIR		0x40		/* in its offset: it is one of registerPairs, and not a single register */

#ifndef ONLY_VALUES
char registerPlaces[] = {
	0x22, 0x20,							/* ip, flags */
	0x00, 0x08, 0x0C, 0x04, 0x10, 0x14, 0x18, 0x1C,			/* ax, cx, dx, bx, sp, bp, si, di */
	0x00, 0x08, 0x0C, 0x04, 0x01, 0x09, 0x0D, 0x05,			/* al, cl, dl, bl, ah, ch, dh, bh */
	0x2A, 0x24, 0x28, 0x26, 0x2C, 0x2E,				/* es, cs, ss, ds, fs, gs */
	0, 0,
	0x00, 0x08, 0x0C, 0x04, 0x10, 0x14, 0x18, 0x1C			/* eax, ecx, edx, ebx, esp, ebp, esi, edi */
};
char *pseudoRegisters[] = {
	"_IP", "_FLAGS",
	"_AX", "_CX", "_DX", "_BX", "_SP", "_BP", "_SI", "_DI",
	"_AL", "_CL", "_DL", "_BL", "_AH", "_CH", "_DH", "_BH",
	"_ES", "_CS", "_SS", "_DS", "_FS", "_GS",
	blankText, blankText,
	"_EAX", "_ECX", "_EDX", "_EBX", "_ESP", "_EBP", "_ESI", "_EDI",
	0
};
/* a value in two registers has IN_REGISTERS as its segment, and PAIR and the numbers of two of these in the offset, three
   bits each; 0 and 0 stand for all of the first four */
#ifndef VALUES_WITH_CASTS
static
#endif
char registerPairs[] = {0x00, 0x08, 0x0C, 0x04, 0x18, 0x1C, 0x2A, 0x26};	/* ax, cx, dx, bx, si, di, es, ds */
int arithmeticOperators[4] = {OP_MULTIPLY, OP_DIVIDE, OP_ADD, OP_SUBTRACT};
int logicalOperators[2] = {OP_LOGICAL_AND, OP_LOGICAL_OR};
char onlyParse = 0;
char everywhere = 1;
int expressionError = NO_ERROR;
typeBuffer *nextOwnType = parserTypes;
static int comparisons[6] = {OP_LESS, OP_GREATER, OP_NOT_GREATER, OP_NOT_LESS, OP_EQUAL, OP_UNEQUAL};
static struct {
	int kind, type;
} plainTypes[] = {		/* numbers of the types that every table has */
	{TID_SCHAR, TYPE_CHAR}, {TID_SINT, TYPE_INT}, {TID_SLONG, TYPE_LONG}, {TID_UCHAR, TYPE_UCHAR}, {TID_UINT, TYPE_UINT},
	{TID_ULONG, TYPE_ULONG}, {0, 0}
};

/* the names or numbers behind a # lead to nothing */
static void near noSuchSymbol(void)
{
	noteMistakeOnce(ERROR_NO_SYMBOL);
}

/* the two errors that the parsers note most often */
void far syntaxError(void)
{
	noteMistakeOnce(ERROR_SYNTAX);
}

void far wrongOperandType(void)
{
	noteMistakeOnce(ERROR_OPERAND);
}

/* notes the number of a message; the first one stays, unless ERROR_SILENT comes.
   match: the name is spelled in another way than in the header. For the linker that is the same name, but the compiler takes the calls
   below for calls to a function of another file, and they are far calls in the original */
void far pascal notemistakeOnce(int error)
{
	if (expressionError == NO_ERROR || error == ERROR_SILENT)
		expressionError = error;
}

/* keeps the type T with the debugger's own and gives its number. 0 when there is no room */
int far pascal addType(typeBuffer *t)
{
	if (nextOwnType - parserTypes < OWN_TYPES) {
		*nextOwnType++ = *t;
#if defined(BC30) && !defined(TD286)
		return nextOwnType - parserTypes + (FIRST_OWN_TYPE - 1);
#else
		return nextOwnType - parserTypes + FIRST_OWN_TYPE - 1;
#endif
	}
	noteMistakeOnce(ERROR_TOO_COMPLEX);
	return 0;
}

/* the place of TEXT in LIST, which has a 0 at its end, counted from 0, or -1. Capitals and small letters are the same */
int far pascal findTextIgnoringCase(char **list, char *text)
{
	char **p;

	for (p = list; *p; p++)
		if (!stricmp(*p, text))
			return p - list;
	return -1;
}

/* the same, but capitals and small letters are different */
int far pascal findExactText(char **list, char *text)
{
	char **p;

	for (p = list; *p; p++)
		if (!strcmp(*p, text))
			return p - list;
	return -1;
}

/* 1 when N is one of the COUNT numbers in LIST */
int far pascal isOneOf(int n, int *list, int count)
{
	while (count--)
		if (*list++ == n)
			return 1;
	return 0;
}

/* 1 when the value of P is not 0. After an error 0: a real, a number, a choice or a pointer is wanted */
int far pascal nodeIsTrue(node *p)
{
	int class;

	class = classOfType(p->type);
	if (class == TC_INTEGER || class == TC_CHOICE)
		return p->v.n ? 1 : 0;
	else if (class == TC_REAL) {
		extended zero;

		longToExtended(0, &zero);
		return compareExtended(&p->v.real, &zero) ? 1 : 0;
	} else if (class == TC_POINTER)
		return p->v.w[0] && (pointerSegmentOfType(p->type) != SEGMENT_IN_POINTER || p->v.w[1]) ? 1 : 0;
	wrongOperandType();
	return 0;
}

/* makes P what the pointer in it points to. 0 when that has no type */
int far pascal followPointer(node *p)
{
	if (classOfType(p->type) == TC_POINTER) {
		if ((p->at.segment = pointerSegmentOfType(p->type)) == SEGMENT_IN_POINTER)
			p->at.segment = p->v.w[1];
		if (typeKind(p->type) == TID_SEG) {
			p->at.segment = p->v.w[0];
			p->at.offset = p->v.w[1];
		} else
			p->at.offset = p->v.w[0];
		if ((p->type = findTarget(p->type, 0, p->flags & NF_OWN)) == 0)
			return 0;
	} else if ((p->type = findTarget(p->type, &p->at, p->flags & NF_OWN)) == 0)
		return 0;
	p->flags |= NF_MEMORY;
	p->flags &= ~NF_OWN;
	return 1;
}

/* takes the next free node and fills it with KIND (NK_), OP (OP_) and so on. Gives its number, or 0 after an error when
   all are used */
int far pascal makeNode(char kind, char op, int type, int left, int right, int scope)
{
	node *p;

	if (treeSize < NODES - 1) {
		int number = treeSize++;

		p = &nodeList[number];
		p->flags = 0;
		p->kind = kind;
		p->op = op;
		p->type = type;
		p->left = left;
		p->right = right;
		p->scope = scope;
		return number;
	}
	noteMistakeOnce(ERROR_TOO_COMPLEX);
	return 0;
}

/* P gets the type far pointer to void */
void far pascal useVoidPointer(node *p)
{
	typeBuffer t;

	setmem(&t, sizeof(t), 0);
	t.type.id = TID_FAR;
	t.type.size = 4;
	t.type.to = TYPE_VOID;
	p->type = addType(&t);
}

/* 1 for an operator that compares */
int far pascal makesComparisonResult(int op)
{
	return isOneOf(op, comparisons, COUNT(comparisons));
}

/* keeps the place of the parser in MARK */
void far pascal holdParserPlace(parserMark *mark)
{
	mark->text = textOfStart;
	mark->error = expressionError;
	mark->nodeCount = treeSize;
}

/* goes back there: the token that was current then is the next one */
void far pascal rewindParser(parserMark *mark)
{
	exprText = mark->text;
	expressionError = mark->error;
	treeSize = mark->nodeCount;
}

/* takes as many of the free nodes as SIZE bytes need, for a value of P that has no room in the node itself, and lets P
   point there */
void far pascal takeRoomFor(node *p, unsigned size)
{
	node *room;
	int count;

	room = &nodeList[treeSize];
	count = size / sizeof(node) + (size % sizeof(node) ? 1 : 0);
	if (treeSize < NODES - count) {
		treeSize += count;
		setmem(room, count * sizeof(node), 0);
		p->v.at.offset = (unsigned)room;
		p->v.at.segment = _DS;
	} else
		noteMistakeOnce(ERROR_TOO_COMPLEX);
}

/* makes P the register NUMBER of the program */
void far pascal useRegister(node *p, int number)
{
	p->at.segment = _DS;
	p->flags = NF_REGISTER | NF_OWN;
	p->at.offset = (unsigned)&regsOfDebuggee + registerPlaces[number];
	p->op = number;
	if (number >= FIRST_BYTE_REGISTER && number <= LAST_BYTE_REGISTER)
		p->type = TYPE_UCHAR;
	else if (number >= FIRST_LONG_REGISTER)
		p->type = TYPE_ULONG;
	else
		p->type = TYPE_UINT;
}

/* 1 when TYPE is one of whole numbers without a sign, or Pascal's Char */
int far pascal isUnsignedType(int type)
{
	int kind;

	return (kind = typeKind(type)) == TID_UCHAR || kind == TID_UINT || kind == TID_ULONG || kind == TID_PCHAR;
}

/* P is a constant: gets its value. `at' is the number itself, or where it is in the symbol table's data */
static void near pascal loadConstant(node *p)
{
	int class;
	int size;

	class = classOfType(p->type);
	size = typeSize(p->type);
	p->v.at = p->at;
	if (class == TC_REAL) {
		readTableDataBytes(&p->v, p->at.offset, size);
		p->flags |= NF_LONG_VALUE;
	} else if (class == TC_ARRAY) {
		takeRoomFor(p, size);
		readTableDataBytes(p->v.space, p->at.offset, size);
		p->flags |= NF_LONG_VALUE;
	}
	p->at = p->v.at;
}

/* takes the room that a value of KIND needs outside of the node P: a set or a string of Pascal. Other kinds need none */
void far pascal takeRoomForKind(node *p, int kind)
{
	if (kind == TID_SET)
		takeRoomFor(p, SET_BYTES);
	else if (kind == TID_PSTR)
		takeRoomFor(p, STRING_BYTES);
}

/* 1 for the kinds of types that functions have */
int far pascal isSubroutine(int kind)
{
	return kind == TID_FUNCTION || kind == TID_SPECIAL || kind == TID_PROTOTYPE;
}

/* the token is a name: looks for it (in MODULE, unless that is 0) and makes it the node *PP. SCOPE gets the function that a
   local variable belongs to */
static void near pascal lookName(int module, node **pp, int *scope)
{
	int oldModule;
	int isCall;
	int kind;
	parserMark mark;

	oldModule = chosenModule;
	isCall = 0;
	holdParserPlace(&mark);
	nextToken();
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_OPEN)
		isCall = 1;
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_COLON)
		(*pp)->flags |= NF_MEMBER;
	rewindParser(&mark);
	nextToken();
	if (module)
		assumeModuleNumber(module);
	if (((*pp)->type = findNamed(&(*pp)->at, &(*pp)->flags, nameOfToken, scope, everywhere)) == UNKNOWN_TYPE)
		noteMistakeOnce(ERROR_NOT_FOUND);
	else {
		address start;
		int what;

		*pp = nodeList + treeSize - 1;
		kind = typeKind((*pp)->type);
		/* in a function of Pascal its name with a ( is not the variable for the result but a call */
		if (isCall && !isSubroutine(kind) && *scope) {
			unsigned char page;
			char name[NAME_SIZE + 1];

			scopeAddress(&start, *scope);
#if defined(BC30) && !defined(TD286)
			if ((what = nameAddress(&start, name, NAME_ANY)) == NAME_GLOBAL || what == NAME_IN_MODULE) {
#else
			what = nameAddress(&start, name, NAME_ANY);
			if (what == NAME_GLOBAL || what == NAME_IN_MODULE) {
#endif
				page = holdPageOrMark();
				nameText(foundSymbol->name, name);
				switchToPage(page);
				if (!stricmp(name, nameOfToken)) {
					symbolPlace(foundSymbol, &(*pp)->at);
					(*pp)->flags |= NF_MEMORY;
					(*pp)->type = foundSymbol->type;
					*scope = 0;
				}
			}
		}
		takeRoomForKind(*pp, kind);
	}
	if (expressionError == NO_ERROR) {
		if ((*pp)->flags & NF_MEMBER)
			(*pp)->v.i[0] = *scope ? *scope : scopeOfAddress(&evalAddress);
		if ((*pp)->flags == 0)
			loadConstant(*pp);
	}
	if (module)
		switchToModule(oldModule);
}

/* behind a name: # or . and another one. 0 when there is none */
static int near pascal nextNamePart(int module, node **pp, int *scope)
{
	if (*exprText == '#' || *exprText == '.') {
		exprText++;
		nextToken();
		if (currentKind == TK_NAME) {
			if (!onlyParse)
				lookName(module, pp, scope);
			else
				(*pp)->flags |= NF_MEMORY;
		} else
			noSuchSymbol();
		return 1;
	}
	return 0;
}

/* the token may be the name of a module, and behind it # and the name of a file: puts them into PLACE and reads on. 0 when
   it is not a module */
#ifdef BC30
/* is there the number of a line? The text up to the next # or . goes into nameOfToken in any case */
static int near lineNumberHere(void)
{
	int i = 0;

	while (*exprText && *exprText != '#' && *exprText != '.' && i < NAME_SIZE - 1) {
		nameOfToken[i] = *exprText;
		exprText++;
		i++;
	}
	nameOfToken[i] = 0;
	if (isDigit(nameOfToken[0])) {
		tokenNumber.w[0] = atol(nameOfToken);
		currentKind = TK_INTEGER;
		return 1;
	}
	return 0;
}

#endif
static int near pascal moduleAndFile(sourcePlace *place)
{
	unsigned n;
	char *start;

	if (currentKind == TK_NAME) {
		n = moduleNamed(nameOfToken);
		if (n) {
			start = textOfStart;
			place->module = n;
			place->file = 0;
			place->line = 1;
			if (*exprText == '#' || *exprText == '.') {
				n = 0;
				textOfStart = ++exprText;
				while (*exprText && *exprText != '#' && n < NAME_SIZE - 1) {
					nameOfToken[n++] = *exprText++;
				}
				nameOfToken[n] = 0;
				if (*exprText)
					exprText++;
#ifdef BC30
				if ((n = whichFile(nameOfToken, place->module)) != 0) {
					place->file = n - 1;
					nextToken();
				} else {
					exprText = textOfStart;
					if (!lineNumberHere()) {
						exprText = textOfStart;
						nextToken();
					}
				}
#else
				if ((n = whichFile(nameOfToken, place->module)) != 0)
					place->file = n - 1;
				else
					exprText = textOfStart;
				nextToken();
#endif
			} else if (onlyParse) {
				exprText = start;
				nextToken();
			} else
				noSuchSymbol();
			return 1;
		}
	}
	return 0;
}

/* follows the names behind the one that is in *PP: those of the variables of a function, behind # or . */
static void near pascal followNames(node **pp, int module, int *scope)
{
	sourcePlace place;

	place.module = module;
	while (expressionError == NO_ERROR) {
		int isFunction;
		int kind;

		kind = typeKind((*pp)->type);
		isFunction = 0;
		if ((*pp)->kind == NK_OPERATOR && !onlyParse)
			break;
		if ((isFunction = isSubroutine(kind)) != 0 && !onlyParse)
			PLACE_OF(&(*pp)->at, &place);
		if (!isFunction && !onlyParse)
			break;
		if (!nextNamePart(place.module, pp, scope))
			break;
	}
}

/* the token is a name, or # behind which a name or the number of a line comes: MODULE#FILE#LINE#NAME with parts left out,
   or the name of a register. NEXT is the nextToken() of the language, NUMBER the node that gets it. Gives the number of the
   node */
int far pascal readNameOrLineOperand(tokenReader next, int number)
{
	sourcePlace place;
	int scope;
#ifdef BC30
	int found;
	node *p;
#else
	node *p;
	int i;
	int found;
#endif

	place = lineOfEvaluation;
	found = 0;
	p = &nodeList[number];
	if (expressionError != NO_ERROR)
		return number;
	nextToken = next;
	usuallyDecimal = 1;
	p->at = evalAddress;
	if (currentKind != TK_OPERATOR) {
		if (!onlyParse) {
			lookName(place.module, &p, &scope);
			if (expressionError == NO_ERROR) {
				found = 1;
				followNames(&p, place.module, &scope);
			} else if (expressionError != ERROR_TOO_COMPLEX && expressionError != ERROR_AMBIGUOUS
			    && expressionError != ERROR_SILENT) {
				expressionError = NO_ERROR;
				p->flags = 0;
			}
		}
	} else {
#ifdef BC30
		if (!lineNumberHere())
			currentKind = TK_NAME;
#else
		i = 0;
		while (*exprText && *exprText != '#' && *exprText != '.' && i < NAME_SIZE - 1) {
			nameOfToken[i] = *exprText;
			exprText++;
			i++;
		}
		nameOfToken[i] = 0;
		if (isDigit(nameOfToken[0])) {
			tokenNumber.w[0] = atol(nameOfToken);
			currentKind = TK_INTEGER;
		} else
			currentKind = TK_NAME;
#endif
	}
	if (!found) {
		unitsFirst = 1;
		if (moduleAndFile(&place))
			p->at.segment = p->at.offset = 0;
		unitsFirst = 0;
		if (expressionError == NO_ERROR)
			switch (currentKind) {
			case TK_INTEGER:
#ifdef BC30
			{
				list *all;		/* a line of a template has code more than once */

				all = newList(0);
				place.line = tokenNumber.w[0];
				if (!positionOfLine(&p->at, &place, all))
					noSuchSymbol();
				if (!chooseAddress(all, &p->at))
					nameIsAmbiguous();
				disposeListAndItems(all);
			}
#else
				place.line = tokenNumber.w[0];
				if (!positionOfLine(&p->at, &place))
					noSuchSymbol();
#endif
				useVoidPointer(p);
				p->v.at = p->at;
#if defined(BC30) && !defined(TD286)
				if (nextNamePart(place.module, &p, &scope))
					break;
				return p - nodeList;		/* bug (read, not run): usuallyDecimal stays 1 */
#else
				if (!nextNamePart(place.module, &p, &scope))
					return p - nodeList;	/* bug (read, not run): usuallyDecimal stays 1 */
				break;
#endif
			case TK_NAME:
				if (!onlyParse)
					lookName(place.module, &p, &scope);
				else
					p->flags |= NF_MEMORY;
				followNames(&p, place.module, &scope);
				break;
			default:
				noSuchSymbol();
			}
	}
	usuallyDecimal = 0;
	if (expressionError == NO_ERROR)
		p->scope = scope;
	else if ((operatorOfToken = registerName()) != -1) {
		expressionError = NO_ERROR;
		useRegister(p, operatorOfToken);
	}
	return p - nodeList;
}

/* node NUMBER may be a reference of C++: gives the number of the node for what it refers to */
char far pascal followReference(char number)
{
	node *p;

	if (currentKind != TK_END) {
		p = &nodeList[number];
		if (headerOfSymbols.flags & DF_CPP && isReference(p->type)) {
			number = makeNode(NK_OPERATOR, OP_MULTIPLY, typeNumbered(p->type)->to, NO_NODE, number, 0);
			p = &nodeList[number];
			p->flags &= ~NF_OWN;
			p->flags |= NF_MEMORY;
		}
	}
	return number;
}

/* shifts the 10 bytes of N to the left by BITS and puts DIGIT into the room */
static void near pascal shiftDigitIn(unsigned char *n, int bits, unsigned char digit)
{
	int i;

	for (i = NUMBER_BYTES - 1; i >= 0; i--)
		n[i] = (n[i] << bits) + (i ? n[i - 1] >> 8 - bits : 0);
	n[0] |= digit;
}

/* appends the hexadecimal digit DIGIT to N. 0 when it is none */
int far pascal appendHexDigit(unsigned char *n, char digit)
{
	if (!isHexValue(digit = hexValue(digit)))
		return 0;
	shiftDigitIn(n, 4, digit);
	return 1;
}

/* 1 when DIGIT, less '0', is the value of an octal digit */
int far pascal isOctalValue(char digit)
{
	return digit >= 0 && digit <= 7;
}

/* the same as appendHexDigit() for octal digits */
int far pascal appendOctalDigit(unsigned char *n, char digit)
{
	if (!isOctalValue(digit -= '0'))
		return 0;
	shiftDigitIn(n, 3, digit);
	return 1;
}

/* the same for binary digits */
int far pascal appendBinaryDigit(unsigned char *n, char digit)
{
	if ((digit -= '0') < 0 || digit > 1)
		return 0;
	shiftDigitIn(n, 1, digit);
	return 1;
}

/* finds the line of evalAddress */
void far noteContext(void)
{
	lineOfEvaluation.module = lineOfEvaluation.file = lineOfEvaluation.line = 0;
	PLACE_OF(&evalAddress, &lineOfEvaluation);
}

/* parses TEXT in the current language and gives the number of the tree's top */
char far pascal translateWholeTree(char *text)
{
	if (enoughMemory(0x100)) {
		askedOnce = 0;
		noteContext();
		switch (language) {
		case LANGUAGE_PASCAL:
			return wholePascalTree(text);
		case LANGUAGE_ASM:
			return translateAssemblerText(text);
		default:
			return parseC(text);
		}
	}
	noteMistakeOnce(ERROR_NO_MEMORY);
	return 0;
}

/* the number of the type of whole numbers of KIND, or 0 */
int far pascal integerTypeOfKind(int kind)
{
	int *p;

	for (p = (int *)plainTypes; *p && *p != kind; p += 2)
		;
	return p[1];
}

/* an unsigned byte or word is worked with as the next larger number with a sign */
void far pascal promoteSignedKind(int *kind)
{
	if (*kind == TID_UCHAR)
		*kind = TID_SINT;
	else if (*kind == TID_UINT)
		*kind = TID_SLONG;
}

/* stores FROM at TO as a real of KIND */
void far pascal storeReal(extended *from, void *to, int kind)
{
	if (kind == TID_SQUAD || kind == TID_UQUAD)
		extendedToInt64(from, to);
	else if (kind == TID_FLOAT)
		extendedToFloat(from, to);
	else if (kind == TID_REAL48)
		extendedToReal(from, to);
	else if (kind == TID_DOUBLE)
		extendedToDouble(from, to);
	else
		*(extended *)to = *from;
}

/* parses an operand with OPERAND, and when a : follows it a second one: a segment and an offset, which make a pointer */
char far pascal parseSegmentedValue(tokenReader next, char (far *operand)(void))
{
	char number;

	number = operand();
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_COLON) {
		char second;

		next();
		second = operand();
		number = makeNode(NK_OPERATOR, OP_COLON, nodeList[second].type, number, second, 0);
		useVoidPointer(&nodeList[number]);
	}
	return number;
}

#if defined(TDW) || defined(TD286)
#define MEMBER_PART	1
#include "MEMBNODE.C"
#undef MEMBER_PART
#endif

/* reads the real number at TEXT into tokenNumber */
void far pascal getReal(char *text)
{
	exprText = text + textToExtended(text, &tokenNumber.real);
}

/* looks for the longest operator of TABLE, which has COUNT entries with the end, at exprText, and goes on behind it: operatorOfToken
   gets its place in the table, and operatorFlags its OF_. 0 when there is none, or a comma while commaIsOperator is 0 */
int far pascal recognizeNextOperator(operatorEntry *table, int count)
{
	operatorEntry *best = 0;
	char *name;
	operatorEntry *p;

	for (p = table; table + count - 1 > p; p++) {
		char *s;

		name = p->text;
		s = exprText;
		while (*name && *name == *s++)
			name++;
#if defined(BC30) && !defined(TD286)
		if (!*name && (!best || s - exprText > strlen(best->text)))
#else
		if (!*name && (!best || strlen(best->text) < s - exprText))
#endif
			best = p;
	}
	if (best) {
#if defined(BC30) && !defined(TD286)
		if ((operatorOfToken = best - table) == OP_COMMA && !commaIsOperator)
#else
		operatorOfToken = best - table;
		if (operatorOfToken == OP_COMMA && !commaIsOperator)
#endif
			return 0;
		operatorFlags = best->flags;
		exprText += strlen(best->text);
		return 1;
	}
	return 0;
}

/* 1 when a name can begin with C in the current language */
int far pascal isNameStart(char c)
{
	int ok;

	ok = isLetter(c);
	if (!ok) {
		if (language == LANGUAGE_CPP && c == '@')
			ok = 1;
		else if (language == LANGUAGE_C || language == LANGUAGE_PASCAL || language == LANGUAGE_CPP)
			ok = c == '_';
		else if (language == LANGUAGE_ASM)
			ok = c == '_' || dotWillDo && c == '.' || c == '$' || c == '@' || c == '?';
	}
	return ok;
}

/* 1 when it can go on with C */
int far pascal isNameCharacter(char c)
{
	int ok;

	ok = c == '_' || isLetter(c) || isDigit(c);
	if (!ok) {
		if (language == LANGUAGE_ASM)
			ok = c == '$' || c == '@' || c == '?';
		else if (language == LANGUAGE_CPP)
			ok = c == '$' || c == '@';
	}
	return ok;
}

/* what the memory model of the module at evalAddress makes of a pointer: DATA_ */
int far programModelType(void)
{
	return modelDataKind(&evalAddress);
}

/* makes T a pointer of KIND, DATA_ */
void far pascal chooseModel(typeBuffer *t, int kind)
{
	if (kind >= DATA_FAR) {
		if (kind == DATA_HUGE)
			t->type.info = HUGE_POINTER;
		t->type.size = 4;
		t->type.id = TID_FAR;
	} else {
		t->type.size = 2;
		t->type.id = TID_NEAR;
	}
}

/* the number of the register that nameOfToken names, for registerPlaces, or -1 */
int far registerName(void)
{
	int n;

	if ((n = findTextIgnoringCase(registerNames, nameOfToken) + FIRST_WORD_REGISTER) < FIRST_WORD_REGISTER) {
		if ((n = findTextIgnoringCase(segmentNames, nameOfToken)) >= 0)
#if defined(BC30) && !defined(TD286)
			n = n + FIRST_SEGMENT_REGISTER;
#else
			n += FIRST_SEGMENT_REGISTER;
#endif
		else if ((n = findTextIgnoringCase(longNames, nameOfToken)) >= 0)
#if defined(BC30) && !defined(TD286)
			n = n + FIRST_LONG_REGISTER;
#else
			n += FIRST_LONG_REGISTER;
#endif
		else if (!stricmp(ipText, nameOfToken))
			n = 0;
		else
			n = -1;
	}
	return n;
}

#if defined(TDW) || defined(TD286)
#include "CASTS.C"
#endif

#endif
#define REGISTER_AT(place)	(*(int *)((char *)&regsOfDebuggee + (place)))

#ifndef ONLY_VALUES
/* puts SIZE bytes into the program, or with IN_DEBUGGER where TO says there: in the debugger's memory, or in registers of
   the program when the segment is IN_REGISTERS */
void far pascal writeMemoryOrRegisters(void *from, address *to, int inDebugger, int size)
{
	if (!inDebugger)
		writeBlock(from, to, size);
	else if (to->segment == IN_REGISTERS) {
		if (to->offset & PAIR) {
			int low, high;

			low = to->offset & 7;
			high = to->offset >> 3 & 7;
			if (low == 0 && high == 0) {
				REGISTER_AT(registerPairs[0]) = ((int *)from)[0];
				REGISTER_AT(registerPairs[3]) = ((int *)from)[1];
				REGISTER_AT(registerPairs[1]) = ((int *)from)[2];
				REGISTER_AT(registerPairs[2]) = ((int *)from)[3];
			} else {
				REGISTER_AT(registerPairs[low]) = ((int *)from)[0];
				/* bug (read, not run): this should be HIGH, as readMemoryOrRegisters() has it: the first word
				   is lost */
				REGISTER_AT(registerPairs[low]) = ((int *)from)[1];
			}
		} else
			movmem(from, (char *)&regsOfDebuggee + registerPlaces[to->offset + FIRST_WORD_REGISTER], size);
	} else
		farMemmove(*(void far **)to, from, size);
}

#endif
#if defined(ONLY_VALUES) || !defined(VALUES_WITH_CASTS)
/* the reverse of writeMemoryOrRegisters(): gets SIZE bytes from there */
void far pascal readMemoryOrRegisters(void *to, address *from, int inDebugger, int size)
{
	if (!inDebugger)
		readBlock(to, from, size);
	else if (from->segment == IN_REGISTERS) {
		if (from->offset & PAIR) {
			int low, high;

			low = from->offset & 7;
			high = from->offset >> 3 & 7;
			if (low == 0 && high == 0) {
				((int *)to)[0] = REGISTER_AT(registerPairs[0]);
				((int *)to)[1] = REGISTER_AT(registerPairs[3]);
				((int *)to)[2] = REGISTER_AT(registerPairs[1]);
				((int *)to)[3] = REGISTER_AT(registerPairs[2]);
			} else {
				((int *)to)[0] = REGISTER_AT(registerPairs[low]);
				((int *)to)[1] = REGISTER_AT(registerPairs[high]);
			}
		} else
			movmem((char *)&regsOfDebuggee + registerPlaces[from->offset + FIRST_WORD_REGISTER], to, size);
	} else
		farMemmove(to, *(void far **)from, size);
}

/* gets the value of P from where it is. With CONVERT a real becomes a long double. Structures and arrays are too long for
   a node: they stay where they are */
void far pascal loadNodeValue(node *p, int convert)
{
	int class;
	int size;

	class = classOfType(p->type);
	size = typeSize(p->type);
	if (class == TC_SET) {
		long first, count;

		if (rangeValues(typeNumbered(p->type)->to, &first, &count))
			readBlock(p->v.space + (unsigned char)first / 8, &p->at, size);
	} else if (class != TC_STRUCT && class != TC_OTHER && class != TC_ARRAY && class != TC_NONE && !onlyParse) {
		p->v.n = 0;
		readMemoryOrRegisters(&p->v, &p->at, p->flags & NF_OWN, size);
		if (class == TC_INTEGER && !isUnsignedType(p->type)) {
			if (size == 1)
				p->v.n = p->v.c[0];
			else if (size == 2)
				p->v.n = p->v.i[0];
		} else if (class == TC_REAL) {
			if (convert) {
				extended x;

				x = p->v.real;
				toLongDouble(&x, &p->v.real, typeKind(p->type));
			}
		} else if (class == TC_POINTER) {
			int segment;

#if defined(VALUES_WITH_CASTS) || defined(BC30) && defined(TDW)
			segment = pointerSegmentOfType(p->type);
			if (segment != SEGMENT_IN_POINTER)
#else
			if ((segment = pointerSegmentOfType(p->type)) != SEGMENT_IN_POINTER)
#endif
				p->v.i[1] = segment;
		}
	} else if (typeKind(p->type) == TID_PSTR)
		readBlock(p->v.space, &p->at, size);
}

#endif
#ifndef ONLY_VALUES
/* the address of P, which is in memory, becomes its value, and TYPE its type. 0 when it has none */
int far pascal takeAddressOfOperand(node *p, int type)
{
	if (p->flags & NF_MEMORY) {
		p->flags &= ~NF_MEMORY;
		p->v.at = p->at;
		p->type = type;
		return 1;
	}
	return 0;
}

/* changes NAME to how the symbols are written: cut, and in small letters or capitals */
void far pascal adaptCase(char *name)
{
	if (nameLength && strlen(name) > nameLength && !wordsAreNames)
		name[nameLength] = 0;
	if (nameCase == CASE_SMALL)
		lowerCase(name);
	else if (nameCase == CASE_CAPITALS)
		toCapitals(name);
}

#if defined(TDW) || defined(TD286)
#define MEMBER_PART	2
#include "MEMBNODE.C"
#undef MEMBER_PART
#endif

/* the error for a name that has several meanings. It gives nothing back, though it says int */
int far nameIsAmbiguous(void)
{
	noteMistakeOnce(ERROR_AMBIGUOUS);
}

/* P is a member with BITS: sets its NF_. For static data, and for a function that is not virtual, p->at.offset is the number of the
   member, and becomes its address */
void far pascal setMemberFlags(node *p, char bits)
{
	if (has(bits, MB_VIRTUAL))
		p->flags |= NF_VIRTUAL;
	else if (has(bits, MB_FUNCTION) || has(bits, MB_STATIC_FUNCTION) || has(bits, MB_STATIC)) {
		placeStaticMember(memberAt(p->at.offset), &p->at);
		if (has(bits, MB_STATIC))
			p->flags |= NF_STATIC_DATA;
		else {
			if (has(bits, MB_STATIC_FUNCTION))
				p->flags |= NF_STATIC;
			p->flags |= NF_FUNCTION;
		}
	}
	if (has(bits, MB_CONSTRUCTOR) || has(bits, MB_DESTRUCTOR))
		p->flags |= NF_SPECIAL;
}

#ifndef TD286
/* the type for the casts lh2fp and gh2fp, which make a far pointer of a handle of a local or a global block of Windows.
   0 for another NAME */
int far isHandleCast(char *name)
{
	int kind;
	typeBuffer t;

	if (!strcmp(name, "lh2fp"))
		kind = TID_LOCAL_HANDLE;
	else if (!strcmp(name, "gh2fp"))
		kind = TID_GLOBAL_HANDLE;
	else
		return 0;
	setmem(&t, sizeof(t), 0);
	t.type.id = kind;
	t.type.size = 2;
	t.type.to = TYPE_CHAR;
	return addType(&t);
}
#endif
#endif
