/* target: ovr135 */
/* opts: -mm -O -d -Y -Z */
/* also at: 165B 1671 */
/* PASPARSE.C: the parser for expressions of Pascal. It builds the tree that evaluateTree() works out */
#include "EXPRPAS.H"
#include "PASUNITS.H"
#include "TEXTS.H"

#define DECIMAL	10
#define HEXADECIMAL	16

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
	extendedText, "pchar", nilText, booleanText, stringText, sizeofText, 0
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
#define FN_MEMAVAIL	15
#define FN_MAXAVAIL	16
#define FN_PTR		17
#define FN_ABS		18
#define FN_SUCC		19
#define FN_PRED		20
#define FN_ROUND	21
#define FN_TRUNC	22
#define FN_MEM		23
#define FN_MEMW		24
#define FN_MEML		25

char pascalTokens = 0;
static int functionRegisters[] = {19, 21, 20, 6};	/* CS, DS, SS, SP: numbers as useCpuSymbol() has them */
static int equalities[] = {OP_UNEQUAL, OP_EQUAL};
static int integerOperators[] = {OP_SHIFT_RIGHT, OP_SHIFT_LEFT, OP_AND, OP_OR, OP_XOR, OP_REMAINDER, OP_DIV};
static int truthOperators[] = {OP_LOGICAL_AND, OP_LOGICAL_OR, OP_IN};
/* the three levels of operators with two operands, from the one that binds most */
static int multiplying[] = {OP_MULTIPLY, OP_DIVIDE, OP_REMAINDER, OP_DIV, OP_AND, OP_SHIFT_LEFT, OP_SHIFT_RIGHT};
static int adding[] = {OP_ADD, OP_SUBTRACT, OP_OR, OP_XOR};
static int comparing[] = {OP_UNEQUAL, OP_EQUAL, OP_NOT_LESS, OP_NOT_GREATER, OP_LESS, OP_GREATER, OP_IN};

static char near unaryOperand(void);
static char near relation(void);

/* reads the next token of the text and gives its kind */
int far scanPascalToken(void)
{
	int c;

	textOfStart = exprText = passBlanks(exprText);
	if ((c = *exprText) != 0) {
		if (isDigit(c) || c == '$' || c == '.' && isDigit(exprText[1]) && !inSetConstant && !unitsFirst) {
			union {
				long n;
				unsigned char bytes[10];
				extended real;
			} number;
			register int base;
			register char *start;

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
					if (!addNextHex(number.bytes, c))
						break;
				}
				c = *++exprText;
			}
			tokenNumber.real = number.real;
			return currentKind = TK_INTEGER;
		}
		if (isNameStart(c)) {
			register char *to = nameOfToken;

			do {			/* bug: a name of more than 81 letters runs over the end of nameOfToken (read, not run) */
				*to++ = c;
			} while (isNameCharacter(c = *++exprText));
			*to = 0;
			if ((operatorOfToken = findSpellingIgnoring(keywords, nameOfToken)) >= 0)
				currentKind = TK_KEYWORD;
			else if ((operatorOfToken = findSpellingIgnoring(operatorWords, nameOfToken)) >= 0) {
				register struct wordOperator *word = &wordOperators[operatorOfToken];

				operatorOfToken = word->op;
				seenOperators = word->flags;
				return currentKind = TK_OPERATOR;
			} else
				currentKind = TK_NAME;
			to = nameOfToken;
			adaptCase(to);
			return currentKind;
		}
		if (c == '\'' || c == '#' || pascalTokens && c == '^') {
			char part;			/* what comes next: PART_ */
			register char *to = nameOfToken;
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
							if (c == '#') {
								part = PART_NUMBER;
								continue;
							}
							if (c == '^') {
								part = PART_CONTROL;
								continue;
							}
							break;
						}
					}
					/* bug: without a ' at the end the loop goes on behind the text, up to the next ' in
					   memory (read, not run) */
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
		if (recognizeSignOperator(operators, COUNT(operators)))
			return currentKind = TK_OPERATOR;
		if (c != ';' && c != ',')
			noteMistakeOnce(ERROR_UNKNOWN);
	}
	return currentKind = TK_END;
}

/* makes the type of a far pointer to TYPE and gives its number */
int far pascal farPointerType(register int type)
{
	typeBuffer t;

	setmem(&t, sizeof(t), 0);
	t.type.to = type;
	chooseModel(&t, 1);
	return addType(&t);
}

/* the token is an operator with one operand, or a function that is worked out like one. Gives the number of its node */
static int near prefixOperator(void)
{
	char op = operatorOfToken;
	char number;
	node operand;
	register int type;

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
		type = makePointerTo(operand.type, 1);
		break;
	case OP_AND:
		if (isPointerToFunction(operand.type))
			return number;
		type = makePointerTo(operand.type, 1);
		break;
	default:
		type = operand.type;
	}
	number = useNextEntry(NK_OPERATOR, op, type, NO_NODE, number, 0);
	if (op == OP_AND)
		number = useNextEntry(NK_RETYPE, 0, farPointerType(TYPE_VOID), NO_NODE, number, 0);
	else if (op == OP_SUBTRACT && getClassKind(type) == TC_INTEGER)
		number = useNextEntry(NK_CAST, 0, TYPE_LONG, NO_NODE, number, 0);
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
	return useNextEntry(NK_OPERATOR, op, operand.type, NO_NODE, number, 0);
}

/* the token is the name of FUNCTION (FN_), and node NUMBER was taken for it. Reads the argument in brackets, but not the
   token behind the ). Gives the number of the node, or 0 */
static int near pascal functionNode(int function, register int number)
{
	int type;
	register node *p;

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
			if (!onlyParse && getClassKind(p->type) != TC_INTEGER)
				noteMistakeOnce(ERROR_ARGUMENTS);
			number = useNextEntry(NK_CAST, 0, TYPE_PCHAR, NO_NODE, number, 0);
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
				number = useNextEntry(NK_CAST, 0, TYPE_LONG, NO_NODE, number, 0);
			else
				number = useNextEntry(NK_OPERATOR, function == FN_PRED ? OP_PRED : OP_SUCC, p->type, NO_NODE, number, 0);
			break;
		}
		case FN_ODD: {
			int two;

			scanPascalToken();
			number = pascalExpression();
			p = &nodeList[number];
			if (!onlyParse && getClassKind(p->type) != TC_INTEGER)
				noteMistakeOnce(ERROR_ARGUMENTS);
			two = useNextEntry(NK_OPERAND, 0, TYPE_INT, NO_NODE, NO_NODE, 0);
			nodeList[two].v.i[0] = 2;
			number = useNextEntry(NK_OPERATOR, OP_REMAINDER, p->type, number, two, 0);
			number = useNextEntry(NK_CAST, 0, TYPE_BOOLEAN, NO_NODE, number, 0);
			break;
		}
		case FN_SEG:
		case FN_OFS:
			operatorOfToken = OP_AND;
			number = useNextEntry(NK_OPERATOR, function == FN_SEG ? OP_SEG : OP_OFS, TYPE_UINT, NO_NODE, prefixOperator(), 0);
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
			if (!onlyParse && getClassKind(p->type) != TC_INTEGER)
				noteMistakeOnce(ERROR_ARGUMENTS);
			number = useNextEntry(NK_CAST, 0, TYPE_INT, NO_NODE, number, 0);
			if (function == FN_LO)
				number = useNextEntry(NK_OPERATOR, OP_LO, TYPE_UCHAR, NO_NODE, number, 0);
			else if (function == FN_HI)
				number = useNextEntry(NK_OPERATOR, OP_HI, TYPE_UCHAR, NO_NODE, number, 0);
			else
				number = useNextEntry(NK_OPERATOR, OP_SWAP, TYPE_UINT, NO_NODE, number, 0);
			break;
		case FN_MEM:		/* not used: memoryArray() is called for these */
		case FN_MEMW:
		case FN_MEML:
			scanPascalToken();
			number = pascalExpression();
			if (!onlyParse && getClassKind(nodeList[number].type) != TC_POINTER)
				syntaxError();
			if (function == FN_MEM)
				type = TYPE_UCHAR;
			else if (function == FN_MEMW)
				type = TYPE_UINT;
			else
				type = TYPE_LONG;
			number = useNextEntry(NK_CAST, 0, farPointerType(type), NO_NODE, number, 0);
			number = useNextEntry(NK_OPERATOR, OP_MULTIPLY, type, NO_NODE, number, 0);
			break;
		case FN_PTR: {
			char oldList = byteMode;

			byteMode = 1;
			scanPascalToken();
			number = pascalExpression();
			if (currentKind == TK_OPERATOR && operatorOfToken == OP_COMMA) {
				scanPascalToken();
				number = useNextEntry(NK_OPERATOR, OP_COLON, farPointerType(TYPE_VOID), number, pascalExpression(), 0);
			} else
				noteMistakeOnce(ERROR_ARGUMENTS);
			byteMode = oldList;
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
static int near pascal memoryArray(int function, register int number)
{
	register int type;

	scanPascalToken();
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX) {
		treeSize--;
		scanPascalToken();
		number = pascalExpression();
		if (!onlyParse && getClassKind(nodeList[number].type) != TC_POINTER)
			noteMistakeOnce(ERROR_NOT_IN_MEMORY);
		if (function == FN_MEM)
			type = TYPE_UCHAR;
		else if (function == FN_MEMW)
			type = TYPE_UINT;
		else
			type = TYPE_LONG;
		number = useNextEntry(NK_CAST, 0, farPointerType(type), NO_NODE, number, 0);
		number = useNextEntry(NK_OPERATOR, OP_MULTIPLY, type, NO_NODE, number, 0);
		if (currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX_END)
			return number;
		noteMistakeOnce(ERROR_NO_INDEX_END);
	} else
		syntaxError();
	return 0;
}

/* the token is a name that the program does not have: it may be one of `functions'. Gives the number of the node that has
   it then; it was NUMBER. The error stays when it is not */
static int near pascal builtInName(register int number)
{
	int oldError;
	int n;
	register node *p;

	p = &nodeList[number];
	oldError = expressionError;
	expressionError = NO_ERROR;
	switch (n = findSpellingIgnoring(functions, nameOfToken)) {
	case FN_CSEG:
	case FN_DSEG:
	case FN_SSEG:
	case FN_SPTR:
		useCpuSymbol(p, functionRegisters[n]);
		break;
	case FN_IORESULT:
		if ((p->type = lookInSystemName(&p->at, "INOUTRES")) != -1)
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
		if (symbolTable->units && headerOfSymbols.version <= 0x209) {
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
	int type;
	int nameError;
	int size;
	typeBuffer t;
	register node *p, *q;

	number = useNextEntry(NK_OPERAND, 0, 0, NO_NODE, NO_NODE, 0);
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
			setmem(&t, sizeof(t), 0);
			t.type.id = TID_PSTR;
			t.type.size = (t.type.info = tokenLength) + 1;
			getRoomIn(p, tokenLength + 1);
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
		number = symbolLineNameOperand(scanPascalToken, number);
		if (currentKind == TK_NAME) {
			if (expressionError != NO_ERROR)
				number = builtInName(number);
		} else if (expressionError != NO_ERROR) {
			expressionError = oldError;
			number = oldNumber;
			if ((operatorOfToken = oldOperator) == PK_NIL) {
				p->v.n = 0;
				p->type = farPointerType(TYPE_VOID);
			} else if (operatorOfToken == PK_SIZEOF) {
				scanPascalToken();
				if (currentKind == TK_OPERATOR && operatorOfToken == OP_OPEN) {
					type = UNKNOWN_TYPE;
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
			pascalTokens = 1;
			scanPascalToken();
			number = readPascalOperand();
			pascalTokens = 0;
			return number;
		}
		if (operatorOfToken == OP_MODULE || operatorOfToken == OP_DOT) {
			number = symbolLineNameOperand(scanPascalToken, number);
			break;
		}
		if (operatorOfToken == OP_INDEX) {
			constantSet(p);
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
		type = UNKNOWN_TYPE;
		nameError = expressionError;
		expressionError = NO_ERROR;
		treeSize--;
		if (readTypeName(&type)) {
			if (currentKind != TK_OPERATOR || operatorOfToken != OP_OPEN)
				syntaxError();
			else {
				scanPascalToken();
				number = pascalExpression();
				if (type != UNKNOWN_TYPE) {
					q = &nodeList[number];
					if (typeSize(type) == (size = typeSize(q->type)) || size == 0)
						number = useNextEntry(NK_RETYPE, 0, type, NO_NODE, number, 0);
					else if (mayBePointer(type) && mayBePointer(q->type))
						number = useNextEntry(NK_CAST, 0, type, NO_NODE, number, 0);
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

/* 1 for PChar, which can have an index. Not declared near: it returns with a far return */
static int isCharacterPointer(typeRecord far *t)
{
	return (t->id == TID_NEAR || t->id == TID_FAR) && t->info & TO_CHARACTERS;
}

/* an operand with what may follow it: ^, an index, a field, or arguments */
static char near operandWithParts(void)
{
	char number;
	char unused;			/* match: a byte that nothing uses */
	int kind;
	char index;
	char op;
	unsigned offset, mask;
	typeRecord far *t;
	char bits;			/* of the field; and while an index is read, the old byteMode */
	char active;
	typeRecord far *array;
	node before;
	register node *p;
	register int class;

	number = followReferred(parseSegmentedValue(scanPascalToken, readPascalOperand));
	while (currentKind == TK_OPERATOR && seenOperators & OF_POSTFIX && expressionError == NO_ERROR) {
		p = &nodeList[number];
		before = *p;
		op = operatorOfToken;
		scanPascalToken();
		switch (op) {
		case OP_POINT:
			number = derefPointer(&before, number);
			p = &nodeList[number];
			takeSpaceBy(p, typeKind(p->type));
			break;
		case OP_OPEN:
			if (isPointerToFunction(before.type)) {
				number = derefPointer(&before, number);
				p = &nodeList[number];
			}
			kind = typeKind(p->type);
			if (!onlyParse && !isSubroutine(kind))
				noteMistakeOnce(ERROR_NOT_FUNCTION);
			else if (p->flags & NF_SPECIAL)
				noteMistakeOnce(ERROR_CONSTRUCTOR);
			else
				number = callArguments(number);
			break;
		case OP_INDEX:
			class = lookRecordType(p->type, &t);
			if (class != TC_ARRAY && !isCharacterPointer(t) && !onlyParse) {
				syntaxError();
				break;
			}
			bits = byteMode;
			byteMode = 1;
			for (;;) {
				index = pascalExpression();
				class = getClassKind(nodeList[index].type);
				if (class == TC_INTEGER || class == TC_CHOICE || onlyParse) {
					array = typeNumbered(before.type);
					p->type = TYPE_UINT;
					if (array) {
						if (array->id == TID_PARRAY)
							p->type = INDEX_TYPE(array);
						else if (array->id == TID_PSTR)
							p->type = TYPE_UCHAR;
					}
					checkAssignment(number, &index);
					index = useNextEntry(NK_CHECK, OP_SUBTRACT, nodeList[index].type, NO_NODE, index, 0);
					nodeList[index].scope = p->type;
					p->type = before.type;
					if (class == TC_CHOICE)
						index = useNextEntry(NK_RETYPE, 0, TYPE_INT, NO_NODE, index, 0);
					followPointer(&before);
					number = useNextEntry(NK_OPERATOR, OP_ADD, p->type, number, index, 0);
					number = useNextEntry(NK_OPERATOR, OP_MULTIPLY, before.type, NO_NODE, number, 0);
					(p = &nodeList[number])->flags |= NF_MEMORY;
					takeSpaceBy(p, typeKind(p->type));
					if (operatorOfToken == OP_COMMA) {
						before = *p;
						scanPascalToken();
						continue;
					}
					if (currentKind != TK_OPERATOR || operatorOfToken != OP_INDEX_END)
						noteMistakeOnce(ERROR_NO_INDEX_END);
					byteMode = bits;
					scanPascalToken();
				} else
					wrongOperandType();	/* bug: byteMode stays 1 (read, not run) */
				break;
			}
			break;
		case OP_DOT:
			if (getClassKind(p->type) != TC_STRUCT && !onlyParse)
				noteMistakeOnce(ERROR_NOT_STRUCT);
			else {
				active = number;
				activeNode = &active;
				if (currentKind == TK_NAME && (onlyParse
				    || (before.type = matchMemberByNameInStructure(p->type, nameOfToken, &offset, &mask, &bits)) != 0)) {
					number = useNextEntry(NK_OPERATOR, OP_DOT, before.type, active, NO_NODE, 0);
					p = &nodeList[number];
					p->at.offset = offset;
					if ((p->v.bits[1] = mask) != 0)
						p->flags |= NF_BITS;
					else
						p->flags |= NF_MEMORY;
					setMemberFlags(p, bits);
					takeSpaceBy(p, typeKind(p->type));
				} else
					noteMistakeOnce(ERROR_NOT_MEMBER);
				scanPascalToken();
			}
			break;
		default:
			syntaxError();
		}
		number = followReferred(number);
	}
	return number;
}

/* an operand with an operator before it, or without one; also SizeOf a variable */
static char near unaryOperand(void)
{
	char number;
	parserMark mark;

	if (currentKind == TK_OPERATOR && seenOperators & OF_UNARY)
		number = prefixOperator();
	else if (currentKind == TK_KEYWORD && operatorOfToken == PK_SIZEOF) {
		holdParserPlace(&mark);
		scanPascalToken();
		number = unaryOperand();
		if (expressionError == NO_ERROR) {
			if (!onlyParse && !(nodeList[number].flags & (NF_MEMORY | NF_REGISTER)))
				noteMistakeOnce(ERROR_NOT_IN_MEMORY);
			else
				number = useNextEntry(NK_OPERATOR, OP_SIZEOF, TYPE_UINT, NO_NODE, number, 0);
		} else {
			/* not a variable: readPascalOperand() takes the name of a type */
			returnParser(&mark);
			scanPascalToken();
			number = operandWithParts();
		}
	} else
		number = operandWithParts();
	return number;
}

static int near pascal isEquality(register int op)
{
	return isOneOf(op, equalities, COUNT(equalities));
}

/* the operand *NUMBER, whose class is CLASS, has to be a real: puts a cast above a whole number */
static void near pascal castToReal(register int class, register char *number)
{
	if (class != TC_REAL) {
		if (class == TC_INTEGER)
			*number = useNextEntry(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *number, 0);
		else
			wrongOperandType();
	}
}

/* checks the operands of OP, and puts casts above them when their types are different */
static void near pascal adaptOperands(char *left, register char *right, char op)
{
	node *p, *q;
	int rightClass;
	char isArithmetic, isInteger, isComparison, isLogical;
	int kind, rightKind;
	int type;
	int isUnsigned, rightIsUnsigned;
	register int class;

	if (!onlyParse) {
		p = &nodeList[*left];
		q = &nodeList[*right];
		class = getClassKind(p->type);
		rightClass = getClassKind(q->type);
		isArithmetic = isOneOf(op, arithmeticOperators, 4);
		isLogical = isInteger = isComparison = 0;
		/* bug: 6 leaves out the last one, OP_DIV, so that is not checked when an operand is a real (read, not run) */
		if (!isArithmetic && (isInteger = isOneOf(op, integerOperators, 6)) == 0
		    && (isComparison = makesComparisonResult(op)) == 0)
			isLogical = isOneOf(op, logicalOperators, 2);
		if (class == TC_REAL || rightClass == TC_REAL || op == OP_DIVIDE) {
			if (isArithmetic || isComparison) {
				castToReal(class, left);
				castToReal(rightClass, right);
			}
			if (isInteger)
				wrongOperandType();
		} else if (class == TC_INTEGER && rightClass == TC_INTEGER && !isLogical) {
			kind = typeKind(p->type);
			rightKind = typeKind(q->type);
			if (kind != rightKind) {
				/* bug: rightIsUnsigned has no value when the left one has a sign (read, not run) */
				if ((isUnsigned = unsignedTypeHere(p->type)) != 0
				    && (rightIsUnsigned = unsignedTypeHere(q->type)) == 0)
					promoteSignedKind(&kind);
				else if (!isUnsigned && rightIsUnsigned)
					promoteSignedKind(&rightKind);
				type = typeNumberByKindHere(larger(kind, rightKind));
				*left = useNextEntry(NK_CAST, 0, type, NO_NODE, *left, 0);
				*right = useNextEntry(NK_CAST, 0, type, NO_NODE, *right, 0);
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
static void near pascal adaptResult(register char *number, char op)
{
	char one;

	if (makesComparisonResult(op) || isOneOf(op, truthOperators, COUNT(truthOperators))) {
		one = useNextEntry(NK_OPERAND, 0, TYPE_LONG, NO_NODE, NO_NODE, 0);
		nodeList[one].v.n = 1;
		*number = useNextEntry(NK_OPERATOR, OP_AND, nodeList[*number].type, *number, one, 0);
		*number = useNextEntry(NK_CAST, 0, TYPE_BOOLEAN, NO_NODE, *number, 0);
	} else if (getClassKind(nodeList[*number].type) == TC_REAL && typeKind(nodeList[*number].type) != TID_REAL48)
		*number = useNextEntry(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *number, 0);
}

/* parses operands with scanPascalToken, and between them the operators that LIST has */
static char near pascal operatorLevel(register level next, int *list, register int count)
{
	char left, op, right;

	left = next();
	while (currentKind == TK_OPERATOR && isOneOf(operatorOfToken, list, count)) {
		op = operatorOfToken;
		scanPascalToken();
		right = next();
		adaptOperands(&left, &right, op);
		left = useNextEntry(NK_OPERATOR, op, nodeList[left].type, left, right, 0);
		adaptResult(&left, op);
	}
	return left;
}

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

/* parses an expression, or an assignment. Gives the number of its node */
char far pascalExpression(void)
{
	int target;
	parserMark mark;
	char value;

	if (strchr(exprText, '=')) {
		holdParserPlace(&mark);
		target = unaryOperand();
		if (currentKind == TK_OPERATOR && seenOperators & OF_ASSIGN) {
			if (changesForbidden) {
				noteMistakeOnce(ERROR_CHANGES);
				return 0;
			}
			scanPascalToken();
			value = pascalExpression();
			if (expressionError == NO_ERROR) {
				checkAssignment(target, &value);
				value = useNextEntry(NK_CHECK, OP_SUBTRACT, nodeList[value].type, target, value, 0);
				target = useNextEntry(NK_OPERATOR, OP_ASSIGN, nodeList[target].type, target, value, 0);
			}
			return target;
		}
		returnParser(&mark);
		scanPascalToken();
		return relation();	/* match: needed beside the one below */
	}
	return relation();
}

/* parses all of TEXT and gives the number of the tree's top */
char far pascal wholePascalTree(register char *text)
{
	char number;

	exprText = text;
	nextOwnType = typesOfLeft;
	pascalTokens = 0;
	expressionError = NO_ERROR;
	scanPascalToken();
	treeSize = 0;
	number = pascalExpression();
	if (currentKind != TK_END)
		noteMistakeOnce(ERROR_EXTRA);
	return number;
}

tokenReader far tokenReaderOfPascal(void)
{
	return scanPascalToken;
}

/* exprText is at the name of a type: gives its number, or UNKNOWN_TYPE */
int far pascalTypeNamed(void)
{
	int type = UNKNOWN_TYPE;

	scanPascalToken();
	readTypeName(&type);
	return type;
}
