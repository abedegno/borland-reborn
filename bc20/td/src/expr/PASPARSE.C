/* target: ovr135 */
/* tdw: seg007_0000 */
/* td286: seg032 */
/* td286 bc30: seg033 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr136 ovr137 */
/* tdw bc30: seg008_0000 */
/* td bc30: ovr141 ovr142 ovr143 */
/* PASPARSE.C: expressions of Pascal: the parser, its parts, and the functions of Turbo Pascal that they may call.

   One source for three overlays; #pragma codeseg says which one the functions behind it go to. TD286.EXE has no overlays and
   all of it in one segment; it does not debug programs for Windows, and so has nothing of Turbo Pascal for Windows: no PChar,
   no handles, no WordBool and LongBool */
#include "EXPRPAS.H"
#include "PASUNITS.H"
#include "TEXTS.H"
#include "EXPRC.H"
#include "TOOLS.H"

/* ---- the parser for expressions of Pascal. It builds the tree that evaluateTree() works out */

#define DECIMAL	10
#define HEXADECIMAL	16

static char inSetConstant;			/* a dot does not belong to a number: 1..5 */

/* the operators, by OP_. A blank stands for those that Pascal does not have or that are words */
static operatorEntry operators[] = {
	{assignText, OF_ASSIGN}, {plusText, OF_UNARY}, {minusText, OF_UNARY}, {starText, 0}, {slashText, 0},
	{blankText, 0}, {blankText, 0}, {blankText, 0},
	{caretText, OF_POSTFIX}, {blankText, 0}, {dotText, OF_POSTFIX}, {openText, OF_POSTFIX}, {closeText, 0},
	{openIndex, OF_POSTFIX}, {closeIndex, 0}, {colonText, 0}, {commaText, 0}, {hashText, 0},
	{blankText, 0}, {blankText, 0},
	{unequalText, 0}, {equalsText, 0}, {notLessText, 0}, {notGreaterText, 0}, {lessText, 0}, {greaterText, 0},
	{blankText, 0}, {blankText, 0},
	{atText, OF_UNARY}, {"@@", OF_UNARY},
	{0, 0}
};
/* those that are words */
static char *operatorWords[] = {notText, divText, modText, andText, shlText, shrText, orText, xorText, inText, 0};
static struct wordOperator {
	int op;
	char flags;
} wordOperators[] = {
	{OP_COMPLEMENT, OF_UNARY}, {OP_DIV, 0}, {OP_REMAINDER, 0}, {OP_AND, 0}, {OP_SHIFT_LEFT, 0}, {OP_SHIFT_RIGHT, 0},
	{OP_OR, 0}, {OP_XOR, 0}, {OP_IN, 0}
};
/* by PK_ */
static char *keywords[] = {
	shortintText, byteText, integerText, wordText, longintText, charText, realText, singleText, doubleText, compText,
	extendedText,
#ifndef TD286				/* of Turbo Pascal for Windows */
	"pchar",
#endif
	nilText, booleanText, stringText, sizeofText, 0
};
/* the functions and variables that the debugger knows itself, by FN_ */
static char *functions[] = {
	"cseg", "dseg", "sseg", "sptr", "ioresult", "addr", "chr", "ord", "odd", "seg", "ofs", "length", "lo", "hi", "swap",
	"memavail", "maxavail", "ptr", "abs", "succ", "pred", "round", "trunc", "mem", "memw", "meml", 0
};
#define FN_CSEG		0
#define FN_DSEG		1
#define FN_SSEG		2
#define FN_SPTR		3
#define FN_IORESULT	4
#define FN_ADDR		5
#define FN_CHR		6
#define FN_ORD		7
#define FN_ODD		8
#define FN_SEG		9
#define FN_OFS		10
#define FN_LENGTH	11
#define FN_LO		12
#define FN_HI		13
#define FN_SWAP		14
/* FN_MEMAVAIL and FN_MAXAVAIL, 15 and 16, are in EXPRPAS.H */
#define FN_PTR		17
#define FN_ABS		18
#define FN_SUCC		19
#define FN_PRED		20
#define FN_ROUND	21
#define FN_TRUNC	22
#define FN_MEM		23
#define FN_MEMW		24
#define FN_MEML		25

char caretIsControl = 0;
static int functionRegisters[] = {19, 21, 20, 6};	/* CS, DS, SS, SP: numbers for useRegister() */
static int equalities[] = {OP_UNEQUAL, OP_EQUAL};
static int integerOperators[] = {OP_SHIFT_RIGHT, OP_SHIFT_LEFT, OP_AND, OP_OR, OP_XOR, OP_REMAINDER, OP_DIV};
static int truthOperators[] = {OP_LOGICAL_AND, OP_LOGICAL_OR, OP_IN};
/* the three levels of operators with two operands, from the one that binds most */
static int multiplying[] = {OP_MULTIPLY, OP_DIVIDE, OP_REMAINDER, OP_DIV, OP_AND, OP_SHIFT_LEFT, OP_SHIFT_RIGHT};
static int adding[] = {OP_ADD, OP_SUBTRACT, OP_OR, OP_XOR};
static int comparing[] = {OP_UNEQUAL, OP_EQUAL, OP_NOT_LESS, OP_NOT_GREATER, OP_LESS, OP_GREATER, OP_IN};

static char near unaryOperand(void);
static char near relation(void);
#ifdef TD286
static char far pascalExpression(void);		/* without overlays only this source calls it, and the calls show that it knew */
#endif

/* reads the next token of the text and gives its kind */
int far scanPascalToken(void)
{
	int c;

	textOfStart = exprText = passBlanks(exprText);
	if ((c = *exprText) != 0) {
		if (isDigit(c) || c == '$' || c == '.' && isDigit(exprText[1]) && !inSetConstant && !unitsFirst) {
#if defined(BC30) && !defined(TD286)
			char *start;
			int base;
			union {
				long n;
				unsigned char bytes[10];
				extended real;
			} number;
#else
			union {
				long n;
				unsigned char bytes[10];
				extended real;
			} number;
			int base;
			char *start;
#endif

			start = exprText;
			setmem(&number, sizeof(number), 0);
			if (c == '$') {
				c = *++exprText;
				base = HEXADECIMAL;
				if (!isHexValue(hexValue(c)))
					syntaxError();
			} else
				base = DECIMAL;
			while (c) {
				if (base == DECIMAL) {
					if (!isDigit(c)) {
						if (c == '.' && !inSetConstant || c == 'e' || c == 'E') {
							getReal(start);
							return currentKind = TK_REAL;
						}
						break;
					}
					number.n = number.n * 10 + (c - '0');
				} else if (base == HEXADECIMAL) {
					if (!appendHexDigit(number.bytes, c))
						break;
				}
				c = *++exprText;
			}
			tokenNumber.real = number.real;
			return currentKind = TK_INTEGER;
		}
		if (isNameStart(c)) {
			char *to = nameOfToken;

			/* bug (read, not run): a name of more than 81 letters runs over the end of nameOfToken */
#ifdef BC30
			for (;;) {
				*to++ = c;
				if (!isNameCharacter(c = *++exprText))
					break;
			}
#else
			do {
				*to++ = c;
			} while (isNameCharacter(c = *++exprText));
#endif
			*to = 0;
			if ((operatorOfToken = findTextIgnoringCase(keywords, nameOfToken)) >= 0)
				currentKind = TK_KEYWORD;
			else if ((operatorOfToken = findTextIgnoringCase(operatorWords, nameOfToken)) >= 0) {
				struct wordOperator *word = &wordOperators[operatorOfToken];

				operatorOfToken = word->op;
				operatorFlags = word->flags;
				return currentKind = TK_OPERATOR;
			} else
				currentKind = TK_NAME;
			to = nameOfToken;
			adaptCase(to);
			return currentKind;
		}
		if (c == '\'' || c == '#' || caretIsControl && c == '^') {
			char part;			/* what comes next: PART_ */
			char *to = nameOfToken;
#define PART_TEXT	0			/* between two ' */
#define PART_NUMBER	1			/* #65 */
#define PART_CONTROL	2			/* ^A */

			tokenLength = 0;
			part = PART_TEXT;
			if (c == '#')
				part = PART_NUMBER;
			if (c == '^')
				part = PART_CONTROL;
			for (;;) {
				c = *++exprText;
				if (part != PART_TEXT) {
					if (part == PART_NUMBER) {
						if (isDigit(c)) {
							*to++ = atol(exprText);
							while (isDigit(*exprText))
								exprText++;
						} else {
							noteMistakeOnce(ERROR_STRING);
							break;
						}
					} else {
						if (c >= 'a' && c <= 'z')
							c += 'A' - 'a';
						*to++ = c - '@' & 0x7F;
						exprText++;
					}
					part = PART_NUMBER;
					if ((c = *exprText) == '\'')
						part = PART_TEXT;
					else if (c == '^')
						part = PART_CONTROL;
					else if (c != '#') {
						part = PART_TEXT;
						tokenLength++;
						break;
					}
				} else {
					if (c == '\'') {
						if ((c = *++exprText) != '\'') {
#if defined(BC30) && !defined(TD286)
							if (c == '#')
								part = PART_NUMBER;
							else if (c == '^')
								part = PART_CONTROL;
							else
								break;
							continue;
#else
							if (c == '#') {
								part = PART_NUMBER;
								continue;
							}
							if (c == '^') {
								part = PART_CONTROL;
								continue;
							}
							break;
#endif
						}
					}
					/* bug (read, not run): without a ' at the end the loop goes on behind the text, up to
					   the next ' in memory */
					if (c == 0)
						noteMistakeOnce(ERROR_STRING);
					if (tokenLength < NAME_SIZE)
						*to++ = c;
				}
				tokenLength = to - nameOfToken;
			}
			if (part != PART_TEXT)
				noteMistakeOnce(ERROR_STRING);
			return currentKind = TK_STRING;
		}
		if (recognizeNextOperator(operators, COUNT(operators)))
			return currentKind = TK_OPERATOR;
		if (c != ';' && c != ',')
			noteMistakeOnce(ERROR_UNKNOWN);
	}
	return currentKind = TK_END;
}

#ifndef TDW
#pragma codeseg PASPARSE2_TEXT
#endif
/* ---- parts of the parser for Pascal: constants of sets, names of types, arguments, and what may be assigned */

#define NO_ELEMENT	0xFFFF

/* puts the elements from *FIRST to LAST into the set, and forgets the first one */
static void near pascal addRange(unsigned *first, unsigned last)
{
	unsigned n;

	for (n = *first; n <= last; n++)
#if defined(TDW) && !defined(BC30)	/* match: |= is what Turbo C 2.01 shows, but the compiler that ../tdw builds makes other code of it here */
		setBits[n >> 3] = setBits[n >> 3] | 1 << (n & 7);
#else
		setBits[n >> 3] |= 1 << (n & 7);
#endif
	*first = NO_ELEMENT;
}

/* P becomes the set whose [ is the current token: [1, 3..5] or ['a'..'z']. The ] is the current one afterwards */
void far pascal parseConstantSet(node *p)
{
	int elements = 0;		/* the type of the elements */
	unsigned first = NO_ELEMENT;		/* of a range, or the last one that was read */
	char done = 0;
	char isRange = 0;			/* two dots were read */
	char oldList = commaIsOperator;
	char any = 0;

	inSetConstant = commaIsOperator = 1;
	takeRoomFor(p, SET_BYTES);
	setBits = p->v.space;
	while (expressionError == NO_ERROR && !done) {
		scanPascalToken();
		switch (currentKind) {
		case TK_INTEGER:
			if (tokenNumber.n < 0 || tokenNumber.n > 255 || elements == TYPE_PCHAR)
				syntaxError();
			else {
				elements = TYPE_UCHAR;
				if (first == NO_ELEMENT) {
					first = (unsigned char)tokenNumber.w[0];
					any = 1;
				} else {
					addRange(&first, (unsigned char)tokenNumber.w[0]);
					first = NO_ELEMENT;
					any = 1;
					isRange = 0;
				}
			}
			break;
		case TK_STRING:
			if (tokenLength != 1 || elements == TYPE_UCHAR)
				syntaxError();
			else {
#ifdef BC30
oneCharacter:
#endif
				elements = TYPE_PCHAR;
				if (first == NO_ELEMENT) {
					first = (unsigned char)nameOfToken[0];
					any = 1;
				} else {
					addRange(&first, (unsigned char)nameOfToken[0]);
					first = NO_ELEMENT;
					any = 1;
					isRange = 0;
				}
			}
			break;
		case TK_OPERATOR:
			if (isRange)
				syntaxError();
			else
				switch (operatorOfToken) {
				case OP_COMMA:
					if (!any)
						syntaxError();
					else if (first != NO_ELEMENT)
						addRange(&first, first);
					first = NO_ELEMENT;
					break;
				case OP_INDEX_END:
					if (first != NO_ELEMENT)
						addRange(&first, first);
					done = 1;
					break;
				case OP_DOT:
					scanPascalToken();
					if (currentKind == TK_OPERATOR && operatorOfToken == OP_DOT) {
						isRange = 1;
						break;
					}
					/* fall through */
				default:
					syntaxError();
					break;
				}
			break;
#ifdef BC30
		case TK_NAME:			/* chr(65) */
			if (!stricmp(nameOfToken, "chr")) {
				long code;

				scanPascalToken();
				if (currentKind == TK_OPERATOR && operatorOfToken == OP_OPEN) {
					scanPascalToken();
					if (currentKind == TK_INTEGER && tokenNumber.n >= 0 && tokenNumber.n <= 255 && elements != TYPE_UCHAR) {
						code = tokenNumber.n;
						scanPascalToken();
						if (currentKind == TK_OPERATOR && operatorOfToken == OP_CLOSE) {
							nameOfToken[0] = code;
							goto oneCharacter;
						}
					}
				}
			}
			/* fall through */
#endif
		default:
			syntaxError();
			break;
		}
	}
	if (expressionError == NO_ERROR) {
		typeBuffer t;

		t.type.id = TID_SET;
		t.type.name = 0;
		t.type.size = SET_BYTES;
		t.type.to = elements == TYPE_PCHAR ? TYPE_PCHAR : 0;
		p->type = addType(&t);
		p->at = p->v.at;
	}
	inSetConstant = 0;
	commaIsOperator = oldList;
}
#ifndef TDW
#pragma codeseg
#endif

/* makes the type of a far pointer to TYPE and gives its number */
int far pascal farPointerType(int type)
{
	typeBuffer t;

	setmem(&t, sizeof(t), 0);
	t.type.to = type;
	chooseModel(&t, DATA_FAR);
	return addType(&t);
}

#ifndef TDW
#pragma codeseg PASPARSE2_TEXT
#endif
/* the token may be the name of a type, with ^ behind it: TYPE gets its number, or UNKNOWN_TYPE. 0 when it is not one, and
   then it is the next token again */
int far pascal readTypeName(int *type)
{
#ifndef TD286
	typeRecord far *p;
#endif
	typeBuffer t;
	parserMark mark;
	int isOther = 0;

	holdParserPlace(&mark);
	if (currentKind == TK_NAME) {
		if ((*type = lookForTypeName(nameOfToken, &evalAddress)) == 0)
			*type = lookByTagName(nameOfToken, &evalAddress);
#ifdef TD286
		if (*type == 0) {
#else					/* the handles of Windows are types, too */
		if (*type == 0 && (*type = isHandleCast(nameOfToken)) == 0) {
#endif
			isOther = 1;
			*type = UNKNOWN_TYPE;
		}
	} else if (currentKind == TK_KEYWORD)
		switch (operatorOfToken) {
		case PK_SHORTINT:
			*type = TYPE_CHAR;
			break;
		case PK_BYTE:
			*type = TYPE_UCHAR;
			break;
		case PK_INTEGER:
			*type = TYPE_INT;
			break;
		case PK_WORD:
			*type = TYPE_UINT;
			break;
		case PK_LONGINT:
			*type = TYPE_LONG;
			break;
		case PK_CHAR:
			*type = TYPE_PCHAR;
			break;
#ifndef TD286
		case PK_PCHAR:
			p = typeNumbered(*type = farPointerType(TYPE_PCHAR));
			p->info |= TO_CHARACTERS;
			break;
#endif
		case PK_COMP:
			*type = TYPE_COMP;
			break;
		case PK_SINGLE:
			*type = TYPE_FLOAT;
			break;
		case PK_REAL:
			*type = TYPE_REAL;
			break;
		case PK_DOUBLE:
			*type = TYPE_DOUBLE;
			break;
		case PK_EXTENDED:
			*type = TYPE_LONG_DOUBLE;
			break;
		case PK_BOOLEAN:
			*type = TYPE_BOOLEAN;
			break;
		case PK_STRING:
			setmem(&t, sizeof(t), 0);
			t.type.id = TID_PSTR;
			t.type.size = STRING_BYTES;
			t.type.info = STRING_BYTES - 1;
			*type = addType(&t);
			break;
		default:
			isOther = 1;
		}
	else
		noteMistakeOnce(ERROR_CAST);
	if (!isOther && expressionError == NO_ERROR)
		for (;;) {
			scanPascalToken();
#if defined(BC30) && !defined(TD286)
			if (currentKind == TK_OPERATOR && operatorOfToken == OP_POINT)
				*type = farPointerType(*type);
			else
				break;
#else
			if (currentKind != TK_OPERATOR || operatorOfToken != OP_POINT)
				break;
			*type = farPointerType(*type);
#endif
		}
	if (isOther) {
		rewindParser(&mark);
		scanPascalToken();
		return 0;
	}
	return 1;
}
#ifndef TDW
#pragma codeseg
#endif

/* the token is an operator with one operand, or a function that is worked out like one. Gives the number of its node */
static int near prefixOperator(void)
{
	char op = operatorOfToken;
	char number;
	node operand;
	int type;

	scanPascalToken();
	operand = nodeList[number = unaryOperand()];
	switch (op) {
	case OP_ADDRESS:
		/* @@ is the address of a variable that holds a procedure, and @ the procedure in it */
		if (!isPointerToFunction(operand.type)) {
			noteMistakeOnce(ERROR_WITH_POINTER);
			break;
		}
		op = OP_AND;
		type = makePointerTo(operand.type, DATA_FAR);
		break;
	case OP_AND:
		if (isPointerToFunction(operand.type))
			return number;
		type = makePointerTo(operand.type, DATA_FAR);
		break;
	default:
		type = operand.type;
	}
	number = makeNode(NK_OPERATOR, op, type, NO_NODE, number, 0);
	if (op == OP_AND)
		number = makeNode(NK_RETYPE, 0, farPointerType(TYPE_VOID), NO_NODE, number, 0);
	else if (op == OP_SUBTRACT && classOfType(type) == TC_INTEGER)
		number = makeNode(NK_CAST, 0, TYPE_LONG, NO_NODE, number, 0);
	return number;
}

/* the operator operatorOfToken with all of an expression as its operand */
static int near operatorFunction(void)
{
	char op = operatorOfToken;
	char number;
	node operand;

	scanPascalToken();
	operand = nodeList[number = relation()];
	return makeNode(NK_OPERATOR, op, operand.type, NO_NODE, number, 0);
}

/* the token is the name of FUNCTION (FN_), and node NUMBER was taken for it. Reads the argument in brackets, but not the
   token behind the ). Gives the number of the node, or 0 */
static int near pascal functionNode(int function, int number)
{
	int type;
	node *p;

	scanPascalToken();
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_OPEN) {
		treeSize--;
		switch (function) {
		case FN_ADDR:
			operatorOfToken = OP_AND;
			number = prefixOperator();
			break;
		case FN_CHR:
			scanPascalToken();
			number = pascalExpression();
			p = &nodeList[number];
			if (!onlyParse && classOfType(p->type) != TC_INTEGER)
				noteMistakeOnce(ERROR_ARGUMENTS);
			number = makeNode(NK_CAST, 0, TYPE_PCHAR, NO_NODE, number, 0);
			break;
		case FN_ORD:
		case FN_SUCC:
		case FN_PRED: {
			long count, first;

			scanPascalToken();
			number = pascalExpression();
			p = &nodeList[number];
			if (!onlyParse && !rangeValues(p->type, &first, &count))
				noteMistakeOnce(ERROR_ARGUMENTS);
			if (function == FN_ORD)
				number = makeNode(NK_CAST, 0, TYPE_LONG, NO_NODE, number, 0);
			else
				number = makeNode(NK_OPERATOR, function == FN_PRED ? OP_PRED : OP_SUCC, p->type, NO_NODE, number, 0);
			break;
		}
		case FN_ODD: {
			int two;

			scanPascalToken();
			number = pascalExpression();
			p = &nodeList[number];
			if (!onlyParse && classOfType(p->type) != TC_INTEGER)
				noteMistakeOnce(ERROR_ARGUMENTS);
			two = makeNode(NK_OPERAND, 0, TYPE_INT, NO_NODE, NO_NODE, 0);
			nodeList[two].v.i[0] = 2;
			number = makeNode(NK_OPERATOR, OP_REMAINDER, p->type, number, two, 0);
			number = makeNode(NK_CAST, 0, TYPE_BOOLEAN, NO_NODE, number, 0);
		}
			break;
		case FN_SEG:
		case FN_OFS:
			operatorOfToken = OP_AND;
			number = makeNode(NK_OPERATOR, function == FN_SEG ? OP_SEG : OP_OFS, TYPE_UINT, NO_NODE, prefixOperator(), 0);
			break;
		case FN_LENGTH:
			operatorOfToken = OP_LENGTH;
			number = prefixOperator();
			nodeList[number].type = TYPE_INT;
			break;
		case FN_LO:
		case FN_HI:
		case FN_SWAP:
			scanPascalToken();
			number = pascalExpression();
			p = &nodeList[number];
			if (!onlyParse && classOfType(p->type) != TC_INTEGER)
				noteMistakeOnce(ERROR_ARGUMENTS);
			number = makeNode(NK_CAST, 0, TYPE_INT, NO_NODE, number, 0);
			if (function == FN_LO)
				number = makeNode(NK_OPERATOR, OP_LO, TYPE_UCHAR, NO_NODE, number, 0);
			else if (function == FN_HI)
				number = makeNode(NK_OPERATOR, OP_HI, TYPE_UCHAR, NO_NODE, number, 0);
			else
				number = makeNode(NK_OPERATOR, OP_SWAP, TYPE_UINT, NO_NODE, number, 0);
			break;
		case FN_MEM:		/* not used: memoryArray() is called for these */
		case FN_MEMW:
		case FN_MEML:
			scanPascalToken();
			number = pascalExpression();
			if (!onlyParse && classOfType(nodeList[number].type) != TC_POINTER)
				syntaxError();
			if (function == FN_MEM)
				type = TYPE_UCHAR;
			else if (function == FN_MEMW)
				type = TYPE_UINT;
			else
				type = TYPE_LONG;
			number = makeNode(NK_CAST, 0, farPointerType(type), NO_NODE, number, 0);
			number = makeNode(NK_OPERATOR, OP_MULTIPLY, type, NO_NODE, number, 0);
			break;
		case FN_PTR: {
			char oldList = commaIsOperator;

			commaIsOperator = 1;
			scanPascalToken();
			number = pascalExpression();
			if (currentKind == TK_OPERATOR && operatorOfToken == OP_COMMA) {
				scanPascalToken();
				number = makeNode(NK_OPERATOR, OP_COLON, farPointerType(TYPE_VOID), number, pascalExpression(), 0);
			} else
				noteMistakeOnce(ERROR_ARGUMENTS);
			commaIsOperator = oldList;
			break;
		}
		case FN_ABS:
		case FN_ROUND:
		case FN_TRUNC:
			operatorOfToken = function == FN_ROUND ? OP_ROUND : function == FN_ABS ? OP_ABS : OP_TRUNC;
			number = operatorFunction();
			if (function != FN_ABS)
				nodeList[number].type = TYPE_LONG;
			break;
		}
		if (currentKind == TK_OPERATOR && operatorOfToken == OP_CLOSE)
			return number;
		noteMistakeOnce(ERROR_NO_CLOSE);
	} else
		syntaxError();
	return 0;
}

/* the same for Mem, MemW and MemL, with [ ] */
static int near pascal memoryArray(int function, int number)
{
	int type;

	scanPascalToken();
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX) {
		treeSize--;
		scanPascalToken();
		number = pascalExpression();
		if (!onlyParse && classOfType(nodeList[number].type) != TC_POINTER)
			noteMistakeOnce(ERROR_NOT_IN_MEMORY);
		if (function == FN_MEM)
			type = TYPE_UCHAR;
		else if (function == FN_MEMW)
			type = TYPE_UINT;
		else
			type = TYPE_LONG;
		number = makeNode(NK_CAST, 0, farPointerType(type), NO_NODE, number, 0);
		number = makeNode(NK_OPERATOR, OP_MULTIPLY, type, NO_NODE, number, 0);
		if (currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX_END)
			return number;
		noteMistakeOnce(ERROR_NO_INDEX_END);
	} else
		syntaxError();
	return 0;
}

/* the token is a name that the program does not have: it may be one of `functions'. Gives the number of the node that has
   it then; it was NUMBER. The error stays when it is not */
static int near pascal builtInName(int number)
{
	int oldError;
	int n;
	node *p;

	p = &nodeList[number];
	oldError = expressionError;
	expressionError = NO_ERROR;
	switch (n = findTextIgnoringCase(functions, nameOfToken)) {
	case FN_CSEG:
	case FN_DSEG:
	case FN_SSEG:
	case FN_SPTR:
		useRegister(p, functionRegisters[n]);
		break;
	case FN_IORESULT:
		if ((p->type = lookInSystemUnit(&p->at, "INOUTRES")) != UNKNOWN_TYPE)
			p->flags = NF_MEMORY;
		else
			expressionError = oldError;
		break;
	case FN_ADDR:
	case FN_CHR:
	case FN_ORD:
	case FN_ODD:
	case FN_SEG:
	case FN_OFS:
	case FN_LENGTH:
	case FN_LO:
	case FN_HI:
	case FN_SWAP:
	case FN_PTR:
	case FN_ABS:
	case FN_SUCC:
	case FN_PRED:
	case FN_ROUND:
	case FN_TRUNC:
		number = functionNode(n, number);
		break;
	case FN_MEM:
	case FN_MEMW:
	case FN_MEML:
		number = memoryArray(n, number);
		break;
	case FN_MEMAVAIL:
	case FN_MAXAVAIL:
		if (symbolTable->units && headerOfSymbols.version <= VERSION_2_09) {
			p->flags = NF_COPROCESSOR;	/* evaluateNode() tells by n which it is */
			p->op = n;
			p->type = TYPE_LONG;
			break;
		}
		/* fall through */
	default:
		expressionError = oldError;
	}
	return number;
}

/* parses a number, a string, a name, a set, a function with its argument, a cast, or an expression in brackets, and reads the
   token behind it. Gives the number of its node */
char far readPascalOperand(void)
{
	char number, oldNumber;
	int oldError;
	int oldOperator;
	node *p, *q;

	number = makeNode(NK_OPERAND, 0, 0, NO_NODE, NO_NODE, 0);
	p = &nodeList[number];
	switch (currentKind) {
	case TK_END:
		noteMistakeOnce(ERROR_END);
		break;
	case TK_STRING:
		if (tokenLength == 1) {
			p->type = TYPE_PCHAR;
			p->v.n = (unsigned char)nameOfToken[0];
		} else {
			typeBuffer t;

			setmem(&t, sizeof(t), 0);
			t.type.id = TID_PSTR;
			t.type.size = (t.type.info = tokenLength) + 1;
			takeRoomFor(p, tokenLength + 1);
			if (expressionError == NO_ERROR) {
				*p->v.space = tokenLength;
				movmem(nameOfToken, p->v.space + 1, tokenLength);
				p->type = addType(&t);
				p->at = p->v.at;
			}
		}
		break;
	case TK_INTEGER:		/* the smallest type that holds it, but 128 gets that of a byte with a sign */
		p->type = tokenNumber.u > 0x80 ? tokenNumber.u >= 0x100 ? tokenNumber.u >= 0x7FFF ? tokenNumber.u >= 0x10000
		    ? TYPE_LONG : TYPE_UINT : TYPE_INT : TYPE_UCHAR : TYPE_CHAR;
		p->v.real = tokenNumber.real;
		break;
	case TK_REAL:
		p->v.real = tokenNumber.real;
		p->type = TYPE_LONG_DOUBLE;
		break;
	case TK_NAME:
	case TK_KEYWORD:
		oldError = expressionError;
		oldNumber = number;
		oldOperator = operatorOfToken;
		number = readNameOrLineOperand(scanPascalToken, number);
		if (currentKind == TK_NAME) {
			if (expressionError != NO_ERROR)
				number = builtInName(number);
		} else if (expressionError != NO_ERROR) {
			expressionError = oldError;
			number = oldNumber;
#if defined(BC30) && !defined(TD286)
			operatorOfToken = oldOperator;
			if (operatorOfToken == PK_NIL) {
#else
			if ((operatorOfToken = oldOperator) == PK_NIL) {
#endif
				p->v.n = 0;
				p->type = farPointerType(TYPE_VOID);
			} else if (operatorOfToken == PK_SIZEOF) {
				scanPascalToken();
				if (currentKind == TK_OPERATOR && operatorOfToken == OP_OPEN) {
					int type = UNKNOWN_TYPE;

					scanPascalToken();
					readTypeName(&type);
					if (type != UNKNOWN_TYPE) {
						p->type = TYPE_UINT;
						p->v.n = typeSize(type);
						break;
					}
				}
				syntaxError();
			} else
				noteMistakeOnce(ERROR_KEYWORD);
		}
		break;
	case TK_OPERATOR:
		if (operatorOfToken == OP_POINT) {
			/* a control character: read again as a string */
			exprText--;
			caretIsControl = 1;
			scanPascalToken();
			number = readPascalOperand();
			caretIsControl = 0;
			return number;
		}
		if (operatorOfToken == OP_MODULE || operatorOfToken == OP_DOT) {
			number = readNameOrLineOperand(scanPascalToken, number);
			break;
		}
		if (operatorOfToken == OP_INDEX) {
			parseConstantSet(p);
			break;
		}
		if (operatorOfToken == OP_OPEN) {
			treeSize--;
			scanPascalToken();
			number = pascalExpression();
			if (currentKind != TK_OPERATOR || operatorOfToken != OP_CLOSE)
				noteMistakeOnce(ERROR_NO_CLOSE);
			break;
		}
		/* fall through */
	default:
		syntaxError();
	}
	if ((currentKind == TK_KEYWORD || currentKind == TK_NAME) && expressionError != NO_ERROR) {
		/* a cast: the name of a type and an expression in brackets */
		int type = UNKNOWN_TYPE;
		int nameError = expressionError;

		expressionError = NO_ERROR;
		treeSize--;
		if (readTypeName(&type)) {
			if (currentKind != TK_OPERATOR || operatorOfToken != OP_OPEN)
				syntaxError();
			else {
				scanPascalToken();
				number = pascalExpression();
				if (type != UNKNOWN_TYPE) {
					int size;

					q = &nodeList[number];
					if (typeSize(type) == (size = typeSize(q->type)) || size == 0)
						number = makeNode(NK_RETYPE, 0, type, NO_NODE, number, 0);
					else if (mayBePointer(type) && mayBePointer(q->type))
						number = makeNode(NK_CAST, 0, type, NO_NODE, number, 0);
					else {
						noteMistakeOnce(ERROR_CAST);
						return 0;
					}
				}
				if (currentKind != TK_OPERATOR || operatorOfToken != OP_CLOSE)
					syntaxError();
			}
		} else
			expressionError = nameError;
	}
	scanPascalToken();
	return number;
}

#ifndef TDW
#pragma codeseg PASPARSE2_TEXT
#endif
/* reads the arguments of a call, whose ( was the last token, and the ). Gives the number of the node for the call of
   FUNCTION, or 0 */
char far pascal callArguments(char function)
{
	char first = NO_NODE;
	char number;
	char count = 0;
	char oldList = commaIsOperator;
	node *p, *last;

	commaIsOperator = 1;
	while (!(currentKind == TK_OPERATOR && operatorOfToken == OP_CLOSE) && expressionError == NO_ERROR) {
		char value = pascalExpression();

		last = &nodeList[number];
		number = makeNode(NK_CALL, CALL_OP, TYPE_VOID, value, NO_NODE, 0);
		if (first == NO_NODE)
			first = number;
		else
			last->right = number;
		if (operatorOfToken == OP_COMMA)
			scanPascalToken();
		else if (currentKind != TK_OPERATOR || operatorOfToken != OP_CLOSE) {
			noteMistakeOnce(ERROR_ARGUMENTS);
			commaIsOperator = oldList;
			return 0;
		}
		count++;
	}
	commaIsOperator = oldList;
	number = makeNode(NK_CALL, PASCAL_CALL, 0, function, first, 0);
	p = &nodeList[number];
	returnKind(nodeList[function].type, &p->type);
	takeRoomForKind(p, typeKind(p->type));
	scanPascalToken();
	return number;
}
#ifndef TDW
#pragma codeseg
#endif

#ifndef TD286
/* 1 for PChar, which can have an index. Not declared near: it returns with a far return */
static int isCharacterPointer(typeRecord far *t)
{
#ifdef BC30
	return t && (t->id == TID_NEAR || t->id == TID_FAR) && t->info & TO_CHARACTERS;
#else
	return (t->id == TID_NEAR || t->id == TID_FAR) && t->info & TO_CHARACTERS;
#endif
}
#endif

/* an operand with what may follow it: ^, an index, a field, or arguments */
static char near operandWithParts(void)
{
	char number;
	node *p;
	int class;

	number = followReference(parseSegmentedValue(scanPascalToken, readPascalOperand));
	while (currentKind == TK_OPERATOR && operatorFlags & OF_POSTFIX && expressionError == NO_ERROR) {
		node before;
		int kind;
		char index;
		char op;
		unsigned offset, mask;
#ifndef TD286
		typeRecord far *t;
#endif

		p = &nodeList[number];
		before = *p;
		op = operatorOfToken;
		scanPascalToken();
		switch (op) {
		case OP_POINT:
			p = &nodeList[number = derefPointer(&before, number)];
			takeRoomForKind(p, typeKind(p->type));
			break;
		case OP_OPEN:
			if (isPointerToFunction(before.type))
				p = &nodeList[number = derefPointer(&before, number)];
			kind = typeKind(p->type);
			if (!onlyParse && !isSubroutine(kind))
				noteMistakeOnce(ERROR_NOT_FUNCTION);
			else if (p->flags & NF_SPECIAL)
				noteMistakeOnce(ERROR_CONSTRUCTOR);
			else
				number = callArguments(number);
			break;
		case OP_INDEX:
#ifdef TD286
			if (classOfType(p->type) != TC_ARRAY && !onlyParse) {
#else					/* a PChar may have an index, too */
			class = classAndRecord(p->type, &t);
			if (class != TC_ARRAY && !isCharacterPointer(t) && !onlyParse) {
#endif
				syntaxError();
			} else {
				char oldList = commaIsOperator;

				commaIsOperator = 1;
#if defined(BC30) && !defined(TD286)
				{
nextIndex:
					index = pascalExpression();
#else
				for (;;) {
					index = pascalExpression();
#endif
					if ((class = classOfType(nodeList[index].type)) == TC_INTEGER || class == TC_CHOICE
					    || onlyParse) {
						typeRecord far *array = typeNumbered(before.type);

						p->type = TYPE_UINT;
						if (array) {
							if (array->id == TID_PARRAY)
								p->type = INDEX_TYPE(array);
							else if (array->id == TID_PSTR)
								p->type = TYPE_UCHAR;
						}
						checkAssignment(number, &index);
						index = makeNode(NK_CHECK, OP_SUBTRACT, nodeList[index].type, NO_NODE, index, 0);
						nodeList[index].scope = p->type;
						p->type = before.type;
						if (class == TC_CHOICE)
							index = makeNode(NK_RETYPE, 0, TYPE_INT, NO_NODE, index, 0);
						followPointer(&before);
						number = makeNode(NK_OPERATOR, OP_ADD, p->type, number, index, 0);
						number = makeNode(NK_OPERATOR, OP_MULTIPLY, before.type, NO_NODE, number, 0);
						(p = &nodeList[number])->flags |= NF_MEMORY;
						takeRoomForKind(p, typeKind(p->type));
						if (operatorOfToken == OP_COMMA) {
							before = *p;
#if defined(BC30) && !defined(TD286)
							scanPascalToken();
							goto nextIndex;
#else
							scanPascalToken();
							continue;
#endif
						}
						if (currentKind != TK_OPERATOR || operatorOfToken != OP_INDEX_END)
							noteMistakeOnce(ERROR_NO_INDEX_END);
						commaIsOperator = oldList;
						scanPascalToken();
					} else
#if defined(BC30) && !defined(TD286)
						wrongOperandType();	/* bug (read, not run): commaIsOperator stays 1 */
#else
						wrongOperandType();	/* bug (read, not run): commaIsOperator stays 1 */
					break;
#endif
				}
			}
			break;
		case OP_DOT:
			if (classOfType(p->type) != TC_STRUCT && !onlyParse)
				noteMistakeOnce(ERROR_NOT_STRUCT);
			else {
				char bits;		/* of the field */
				char active = number;

				activeNode = &active;
				if (currentKind == TK_NAME && (onlyParse
				    || (before.type = findMemberByName(p->type, nameOfToken, &offset, &mask, &bits)) != 0)) {
					number = makeNode(NK_OPERATOR, OP_DOT, before.type, active, NO_NODE, 0);
					p = &nodeList[number];
					p->at.offset = offset;
					if ((p->v.bits[1] = mask) != 0)
						p->flags |= NF_BITS;
					else
						p->flags |= NF_MEMORY;
					setMemberFlags(p, bits);
					takeRoomForKind(p, typeKind(p->type));
				} else
					noteMistakeOnce(ERROR_NOT_MEMBER);
				scanPascalToken();
			}
			break;
		default:
			syntaxError();
			break;
		}
		number = followReference(number);
	}
	return number;
}

/* an operand with an operator before it, or without one; also SizeOf a variable */
static char near unaryOperand(void)
{
	char number;

	if (currentKind == TK_OPERATOR && operatorFlags & OF_UNARY)
		number = prefixOperator();
	else if (currentKind == TK_KEYWORD && operatorOfToken == PK_SIZEOF) {
		parserMark mark;

		holdParserPlace(&mark);
		scanPascalToken();
		number = unaryOperand();
		if (expressionError == NO_ERROR) {
			if (!onlyParse && !(nodeList[number].flags & (NF_MEMORY | NF_REGISTER)))
				noteMistakeOnce(ERROR_NOT_IN_MEMORY);
			else
				number = makeNode(NK_OPERATOR, OP_SIZEOF, TYPE_UINT, NO_NODE, number, 0);
		} else {
			/* not a variable: readPascalOperand() takes the name of a type */
			rewindParser(&mark);
			scanPascalToken();
			number = operandWithParts();
		}
	} else
		number = operandWithParts();
	return number;
}

/* 1 for = and <>, all that Pascal can do with two pointers */
static int near pascal isEquality(int op)
{
	return isOneOf(op, equalities, COUNT(equalities));
}

/* the operand *NUMBER, whose class is CLASS, has to be a real: puts a cast above a whole number */
static void near pascal castToReal(int class, char *number)
{
	if (class != TC_REAL) {
		if (class == TC_INTEGER)
			*number = makeNode(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *number, 0);
		else
			wrongOperandType();
	}
}

/* checks the operands of OP, and puts casts above them when their types are different */
static void near pascal adaptOperands(char *left, char *right, char op)
{
	node *p, *q;
	int class;
	int rightClass;
	char isArithmetic, isInteger, isComparison, isLogical;

	if (!onlyParse) {
		p = &nodeList[*left];
		q = &nodeList[*right];
		class = classOfType(p->type);
		rightClass = classOfType(q->type);
		isArithmetic = isOneOf(op, arithmeticOperators, COUNT(arithmeticOperators));
		isLogical = isInteger = isComparison = 0;
		/* bug (read, not run): 6 leaves out the last one, OP_DIV, so that is not checked when an operand is a real */
		if (!isArithmetic && (isInteger = isOneOf(op, integerOperators, 6)) == 0
		    && (isComparison = makesComparisonResult(op)) == 0)
			isLogical = isOneOf(op, logicalOperators, COUNT(logicalOperators));
		if (class == TC_REAL || rightClass == TC_REAL || op == OP_DIVIDE) {
			if (isArithmetic || isComparison) {
				castToReal(class, left);
				castToReal(rightClass, right);
			}
			if (isInteger)
				wrongOperandType();
		} else if (class == TC_INTEGER && rightClass == TC_INTEGER && !isLogical) {
			int kind = typeKind(p->type);
			int rightKind = typeKind(q->type);

			if (kind != rightKind) {
				int type;
				int isUnsigned, rightIsUnsigned;

				/* bug (read, not run): rightIsUnsigned has no value when the left one has a sign */
				if ((isUnsigned = isUnsignedType(p->type)) != 0
				    && (rightIsUnsigned = isUnsignedType(q->type)) == 0)
					promoteSignedKind(&kind);
				else if (!isUnsigned && rightIsUnsigned)
					promoteSignedKind(&rightKind);
				type = integerTypeOfKind(larger(kind, rightKind));
				*left = makeNode(NK_CAST, 0, type, NO_NODE, *left, 0);
				*right = makeNode(NK_CAST, 0, type, NO_NODE, *right, 0);
			}
		} else if (class == TC_POINTER) {
			if (!isEquality(op))
				noteMistakeOnce(ERROR_WITH_POINTER);
		} else if (!((class == TC_INTEGER || class == TC_CHOICE) && rightClass == TC_SET && op == OP_IN)
		    && !(class == TC_CHOICE && rightClass == TC_CHOICE))
			wrongOperandType();
	}
}

/* gives the result of OP, node *NUMBER, its type: a truth value or a long double */
static void near pascal adaptResult(char *number, char op)
{
	if (makesComparisonResult(op) || isOneOf(op, truthOperators, COUNT(truthOperators))) {
		char one;

		one = makeNode(NK_OPERAND, 0, TYPE_LONG, NO_NODE, NO_NODE, 0);
		nodeList[one].v.n = 1;
		*number = makeNode(NK_OPERATOR, OP_AND, nodeList[*number].type, *number, one, 0);
		*number = makeNode(NK_CAST, 0, TYPE_BOOLEAN, NO_NODE, *number, 0);
	} else if (classOfType(nodeList[*number].type) == TC_REAL && typeKind(nodeList[*number].type) != TID_REAL48)
		*number = makeNode(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *number, 0);
}

/* operands that NEXT reads, with any of the COUNT operators in LIST between them; they belong together from the left */
static char near pascal operatorLevel(level next, int *list, int count)
{
	char left;

	left = next();
	while (currentKind == TK_OPERATOR && isOneOf(operatorOfToken, list, count)) {
		char op, right;

		op = operatorOfToken;
		scanPascalToken();
		right = next();
		adaptOperands(&left, &right, op);
		left = makeNode(NK_OPERATOR, op, nodeList[left].type, left, right, 0);
		adaptResult(&left, op);
	}
	return left;
}

/* the levels of the operators with two operands: each one calls the next for its operands */
static char near term(void)
{
	return operatorLevel(unaryOperand, multiplying, COUNT(multiplying));
}

static char near sum(void)
{
	return operatorLevel(term, adding, COUNT(adding));
}

static char near relation(void)
{
	return operatorLevel(sum, comparing, COUNT(comparing));
}

#ifndef TDW
#pragma codeseg PASPARSE2_TEXT
#endif
/* 1 for the kinds of truth values: Boolean, WordBool and LongBool */
#ifndef TD286
static int near isTruthValue(int kind)
{
	return kind == TID_BOOL || kind == TID_WORD_BOOL || kind == TID_LONG_BOOL;
}
#endif

/* checks that node *NUMBER can be assigned to node TARGET, and puts a cast to the target's type above it where it needs one.
   bug (read, not run): behind a cast, and for two sets, the function goes on to the end, which is an error for most types: so a
   real cannot be given a whole number */
void far pascal checkAssignment(char target, char *number)
{
	int kind, valueKind;
	node *q;
	int valueClass;
	int type, valueType;
	char elements, valueElements;		/* of two sets. match: declared here and not where they are used */
	node *p;
	int class;

	p = &nodeList[target];
	if (isMemory(p) && !onlyParse) {
		q = &nodeList[*number];
		class = classOfType(p->type);
		valueClass = classOfType(q->type);
		type = p->type;
		valueType = q->type;
		if (class == TC_CHOICE && valueClass == TC_CHOICE
		    && plainType(typeNumbered(type))->id == plainType(typeNumbered(valueType))->id)
			return;
		if (type != valueType && (class != TC_INTEGER || valueClass != TC_INTEGER)) {
			if (class == TC_REAL && (valueClass == TC_REAL || valueClass == TC_INTEGER)
			    /* bug (read, not run): TID_ARRAY is a kind, as the function for C has it, but the number of a type is
			       compared with it */
			    || class == TC_POINTER && (valueClass == TC_POINTER || q->type == TID_ARRAY)
			    || class == TC_SET && valueClass == TC_SET) {
				if (class == TC_SET) {
					int valueTo;

					valueTo = typeNumbered(valueType)->to;
					elements = typeKind(typeNumbered(type)->to);
					valueElements = typeKind(valueTo);
					if (elements != valueElements && valueTo != 0)
						wrongOperandType();
				} else
					*number = makeNode(NK_CAST, 0, p->type, NO_NODE, *number, 0);
#ifdef BC30
				return;			/* 2.x went on and complained about each of these that is no string */
#endif
			}
			kind = typeKind(p->type);
			valueKind = typeKind(q->type);
#ifndef TD286
			if (isTruthValue(kind) && isTruthValue(valueKind))
				return;
#endif
			if (kind != TID_PSTR || valueKind != TID_PSTR && valueKind != TID_PCHAR)
				wrongOperandType();
		} else if ((class == TC_ARRAY || class == TC_STRUCT || class == TC_OTHER) && typeKind(p->type) != TID_PSTR)
			wrongOperandType();
	}
}
#ifndef TDW
#pragma codeseg
#endif

/* parses an expression, or an assignment. Gives the number of its node */
char far pascalExpression(void)
{
	if (strchr(exprText, '=')) {
		int target;
		parserMark mark;

		holdParserPlace(&mark);
		target = unaryOperand();
		if (currentKind == TK_OPERATOR && operatorFlags & OF_ASSIGN) {
			char value;

			if (changesForbidden) {
				noteMistakeOnce(ERROR_CHANGES);
				return 0;
			}
			scanPascalToken();
			value = pascalExpression();
			if (expressionError == NO_ERROR) {
				checkAssignment(target, &value);
				value = makeNode(NK_CHECK, OP_SUBTRACT, nodeList[value].type, target, value, 0);
				target = makeNode(NK_OPERATOR, OP_ASSIGN, nodeList[target].type, target, value, 0);
			}
			return target;
		}
		rewindParser(&mark);
		scanPascalToken();
		return relation();	/* match: needed beside the one below */
	}
	return relation();
}

/* parses all of TEXT and gives the number of the tree's top */
char far pascal wholePascalTree(char *text)
{
	char number;

	exprText = text;
	nextOwnType = parserTypes;
	caretIsControl = 0;
	expressionError = NO_ERROR;
	scanPascalToken();
	treeSize = 0;
	number = pascalExpression();
	if (currentKind != TK_END)
		noteMistakeOnce(ERROR_EXTRA);
	return number;
}

/* the scanner, for textToBytes() */
tokenReader far tokenReaderOfPascal(void)
{
	return scanPascalToken;
}

#ifndef TDW
#pragma codeseg PASPARSE3_TEXT
#endif
/* ---- functions of Turbo Pascal that expressions have: MemAvail, MaxAvail, Succ and Pred; and the check of ranges */

/* Turbo Pascal's heap grows up from HeapOrg to HeapPtr. The list of free blocks lies at the other end and grows down: it
   begins at FreePtr and ends at the end of the segment, so the offset 0 means that it is empty */
typedef struct {
	address start, end;		/* the end is the first address behind the block */
} freeBlock;
#define SEGMENT_PARAGRAPHS	0x1000	/* of 64K */

typedef void (near pascal *blockVisitor)(address *at);

#ifdef TD286
#define memoryFound heapMeasuredSize		/* its name there has to put it behind inSetConstant */
#endif
static address memoryFound;			/* not an address but a size: paragraphs, and bytes up to 15 */

/* adds the size of the free block at *AT to `memoryFound' */
static void near pascal addBlock(address *at)
{
	memoryFound.segment += wordAt(at->segment, at->offset + 6) - wordAt(at->segment, at->offset + 2);
	if ((int)(memoryFound.offset += wordAt(at->segment, at->offset + 4)) > 16) {
		memoryFound.offset -= 16;
		memoryFound.segment++;
	}
	if ((int)(memoryFound.offset -= wordAt(at->segment, at->offset)) < 0) {
		memoryFound.offset += 16;
		memoryFound.segment--;
	}
}

/* `memoryFound' becomes the size of the free block at *AT when that is larger */
static void near pascal keepLargest(address *at)
{
	address size;

	if ((size.segment = wordAt(at->segment, at->offset + 6) - wordAt(at->segment, at->offset + 2)) >= memoryFound.segment) {
#ifdef BC30
		if ((int)(size.offset = wordAt(at->segment, at->offset + 4) - wordAt(at->segment, at->offset)) < 0) {
#else
		/* bug (read, not run): the number has no sign, so this is never true, and a block whose end has the smaller
		   offset comes out 64K larger than it is. 3.0 has it right */
		if ((size.offset = wordAt(at->segment, at->offset + 4) - wordAt(at->segment, at->offset)) < 0) {
#endif
			size.offset += 16;
			size.segment--;
		}
		if (size.segment > memoryFound.segment || size.segment == memoryFound.segment && size.offset > memoryFound.offset)
			memoryFound = size;
	}
}

/* takes the room between the end of the heap and the list of free blocks as `memoryFound', and then calls VISIT for each
   block of the list. Gives `memoryFound' in bytes, or 0 when the program is not one of Turbo Pascal */
static long near pascal visitHeap(blockVisitor visit)
{
	address at, heapEnd, free, blocks;
	unsigned least;		/* bytes that the program wants to keep between the two */

	memoryFound.segment = memoryFound.offset = 0;
	if (lookInSystemUnit(&at, "FREEMIN") != UNKNOWN_TYPE) {
		least = readWord(&at);
		if (lookInSystemUnit(&at, "HEAPPTR") != UNKNOWN_TYPE) {
			readBlock(&heapEnd, &at, sizeof(address));
			if (lookInSystemUnit(&at, "FREEPTR") != UNKNOWN_TYPE) {
				readBlock(&free, &at, sizeof(address));
				blocks = free;
				if (free.offset == 0) {
					if (free.segment != 0) {
						blocks.segment += SEGMENT_PARAGRAPHS;
						if (least == 0)
							free.segment += SEGMENT_PARAGRAPHS;
						else
							free.offset -= least;
					}
				} else if (free.offset > least)
					free.offset -= least;
				else
					free.offset = 0;
				free.segment += free.offset >> 4;
				free.offset &= 15;
				if (heapEnd.segment <= free.segment) {
					memoryFound.segment = free.segment - heapEnd.segment;
					if ((int)(memoryFound.offset = free.offset - heapEnd.offset) < 0) {
						if (memoryFound.segment) {
							memoryFound.segment--;
							memoryFound.offset += 16;
						} else
							memoryFound.segment = memoryFound.offset = 0;
					}
				}
				for (free = blocks; free.offset; free.offset += sizeof(freeBlock))
					visit(&free);
			}
		}
	}
	return ((unsigned long)memoryFound.segment << 4) + memoryFound.offset;
}

/* MemAvail: all that is free */
long far heapMemoryLeft(void)
{
	return visitHeap(addBlock);
}

/* MaxAvail: the largest free block */
long far largestFreeBlock(void)
{
	return visitHeap(keepLargest);
}

/* 1 when N is a value of TYPE.
   bug (read, not run): when rangeValues() does not know the type, N is compared with variables that have no value */
int far pascal isInRange(int type, long n)
{
	long first, count;

	/* match: the UL makes the compiler subtract 1; with 1 it adds -1 */
	if (rangeValues(type, &first, &count) && n < first || n > (long)(first + count - 1UL))
		return 0;
	return 1;
}

/* Succ and Pred, by OP: P gets the next or the previous value */
void far pascal stepValue(node *p, int op)
{
	long count, first;

	if (rangeValues(p->type, &first, &count)) {
		if (op == OP_PRED) {
			p->v.n--;
			return;
		}
		if (op == OP_SUCC) {
			p->v.n++;
			return;
		}
	}
	noteMistakeOnce(ERROR_WITH_INTEGER);
}

#ifndef TDW
#pragma codeseg
#endif
/* exprText is at the name of a type: gives its number, or UNKNOWN_TYPE */
int far pascalTypeNamed(void)
{
	int type = UNKNOWN_TYPE;

	scanPascalToken();
	readTypeName(&type);
	return type;
}
