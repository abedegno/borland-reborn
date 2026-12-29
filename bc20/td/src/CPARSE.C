/* target: ovr133 */
/* opts: -mm -O -d -Y -Z */
/* also at: 1175 118B 11A1 11B7 11CD 11E3 11F9 120F 1225 */
/* CPARSE.C: the scanner and the parser for expressions of C and C++. The parser goes down from an assignment through a level
   for each precedence to the operands, and builds the tree of nodes[] */
#include <dos.h>
#include "TD.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "E8.H"
#include "E3.H"
#include "E2.H"
#include "E4.H"

#define LONGEST_STRING	64

char escapeLetters[] = "bfnrt\\'";		/* what is written behind a \ for each of specialCharacters */
char specialCharacters[] = "\b\f\n\r\t\\'";

/* by OP_. The entries with a blank are operators that C does not have: the scanner has skipped blanks, so they never fit */
static operatorEntry operators[] = {
	{equalsText, OF_ASSIGN},
	{plusText, OF_UNARY},
	{minusText, OF_UNARY},
	{starText, OF_UNARY},
	{slashText, 0},
	{percentText, 0},
	{blankText, 0},
	{blankText, 0},
	{blankText, 0},
	{"->", OF_POSTFIX},
	{dotText, OF_POSTFIX},
	{openText, OF_POSTFIX},
	{closeText, 0},
	{openIndex, OF_POSTFIX},
	{closeIndex, 0},
	{colonsText, 0},			/* OP_COLON: segment::offset, or a name behind :: */
	{commaText, 0},
	{hashText, 0},
	{"||", 0},
	{"&&", 0},
	{"!=", 0},
	{"==", 0},
	{notLessText, 0},
	{notGreaterText, 0},
	{lessText, 0},
	{greaterText, 0},
	{questionText, 0},
	{colonText, 0},				/* OP_ELSE; outside of a ? : it becomes OP_COLON */
	{referenceText, OF_UNARY},
	{blankText, 0},
	{"~", OF_UNARY},
	{caretText, 0},
	{"|", 0},
	{exclamationText, OF_UNARY},
	{"<<", 0},
	{">>", 0},
	{"++", OF_UNARY | OF_POSTFIX},
	{"--", OF_UNARY | OF_POSTFIX},
	{"<<=", OF_ASSIGN},			/* from here on they have no OP_: see assignments */
	{">>=", OF_ASSIGN},
	{"+=", OF_ASSIGN},
	{"-=", OF_ASSIGN},
	{"*=", OF_ASSIGN},
	{"/=", OF_ASSIGN},
	{"%=", OF_ASSIGN},
	{"&=", OF_ASSIGN},
	{"|=", OF_ASSIGN},
	{"^=", OF_ASSIGN},
	{0, 0}
};
#define COUNT(table)		(sizeof(table) / sizeof(table[0]))
#define OP_SHIFT_LEFT_BY	0x26
#define OP_SHIFT_RIGHT_BY	0x27
#define OP_ADD_TO		0x28
#define OP_SUBTRACT_FROM	0x29
#define OP_MULTIPLY_BY		0x2A
#define OP_DIVIDE_BY		0x2B
#define OP_REMAINDER_OF		0x2C
#define OP_AND_WITH		0x2D
#define OP_OR_WITH		0x2E
#define OP_XOR_WITH		0x2F

/* by KW_ */
static char *keywords[] = {
	charText, intText, "short", longText, floatText, doubleText, "unsigned", nearText, farWord, "huge", "struct", "union",
	"class", enumText, sizeofText, voidText, "signed", "const", "volatile", "static", 0
};
static int integerTypes[2][3] = {{TYPE_CHAR, TYPE_INT, TYPE_LONG}, {TYPE_UCHAR, TYPE_UINT, 0x0C}};	/* unsigned long: 0Ch */
static int pointerOperators[10] = {
	OP_UNEQUAL, OP_EQUAL, OP_LESS, OP_GREATER, OP_NOT_LESS, OP_NOT_GREATER, OP_ADD, OP_SUBTRACT, OP_LOGICAL_AND, OP_LOGICAL_OR
};
static int integerOperators[6] = {OP_SHIFT_RIGHT, OP_SHIFT_LEFT, OP_AND, OP_OR, OP_XOR, OP_REMAINDER};
/* the operators of each level, for operatorLevel() */
static int products[3] = {OP_MULTIPLY, OP_DIVIDE, OP_REMAINDER};
static int sums[2] = {OP_ADD, OP_SUBTRACT};
static int shifts[2] = {OP_SHIFT_RIGHT, OP_SHIFT_LEFT};
static int orders[4] = {OP_LESS, OP_GREATER, OP_NOT_GREATER, OP_NOT_LESS};
static int equalities[2] = {OP_EQUAL, OP_UNEQUAL};
static int bitAnds[1] = {OP_AND};
static int bitXors[1] = {OP_XOR};
static int bitOrs[1] = {OP_OR};
static int logicalAnds[1] = {OP_LOGICAL_AND};
static int logicalOrs[1] = {OP_LOGICAL_OR};
/* the assignments that work something out first, and what */
static struct {
	char assignment, op;
} assignments[] = {
	{OP_ADD_TO, OP_ADD},
	{OP_SUBTRACT_FROM, OP_SUBTRACT},
	{OP_MULTIPLY_BY, OP_MULTIPLY},
	{OP_DIVIDE_BY, OP_DIVIDE},
	{OP_REMAINDER_OF, OP_REMAINDER},
	{OP_AND_WITH, OP_AND},
	{OP_OR_WITH, OP_OR},
	{OP_XOR_WITH, OP_XOR},
	{OP_SHIFT_LEFT_BY, OP_SHIFT_LEFT},
	{OP_SHIFT_RIGHT_BY, OP_SHIFT_RIGHT}
};

static char questionDepth;		/* 9796h: a ? has been read, and a : belongs to it */

/* gives the character that C stands for in a string or behind a ', and leaves textAt at the last letter of it. C is the one
   at textAt.
   bug: behind \x without a hexadecimal digit the result is not set (read, not run) */
static char near pascal escapedCharacter(char c)
{
	char value;
	register int i;
	register char *letter;

	if (c == '\\') {
		textAt++;
		if ((c = *textAt) == 0) {
			noteMistakeOnce(ERROR_STRING);
			return 0;
		}
		if ((letter = strchr(escapeLetters, c)) != 0)
			value = specialCharacters[letter - escapeLetters];
		else if (c == 'x') {
			if (isHexValue(c = hexValue(textAt[1]))) {
				value = c;
				textAt++;
				if (isHexValue(c = hexValue(textAt[1]))) {
					textAt++;
					value = (value << 4) + c;
				}
			}
		} else if (isOctalValue(c - '0')) {
			value = 0;
			c -= '0';
			for (i = 0; i < 3 && isOctalValue(c); i++, textAt++, c = *textAt - '0')
				value = (value << 3) + c;
			textAt--;
		} else
			value = c;
	} else
		value = c;
	return value;
}

/* reads the next token into tokenKind and what belongs to it, and gives tokenKind, too */
int far scanCToken(void)
{
	int c;

	tokenStart = textAt = passBlanks(textAt);
	if ((c = *textAt) == 0)
		return tokenKind = TK_END;
	if (isDigit(c) || c == '.' && isDigit(textAt[1]) && !modulesFirst) {
		char *start = textAt;
		union {
			unsigned char bytes[10];
			long n;
			extended all;
		} number;
		register int base = 10;

		setmem(&number, sizeof(number), 0);
		if (c == '0') {
			register int isWrong = 0;

			textAt++;
			if ((c = *textAt) == '.')
				base = 10;
			else if (c == 'x' || c == 'X') {
				base = 16;
				textAt++;
				c = *textAt;
				if (!isHexValue(hexValue(c)))
					isWrong = 1;
			} else if (c == 'd' || c == 'D') {	/* 0d10 and 0b10 are the debugger's own */
				base = 10;
				textAt++;
				c = *textAt;
				if (!isDigit(c))
					isWrong = 1;
			} else if (c == 'b' || c == 'B') {
				base = 2;
				textAt++;
				if ((c = *textAt) != '0' && c != '1')
					isWrong = 1;
			} else
				base = 8;
			if (isWrong)
				syntaxError();
		}
		while (c) {
			if (base == 10) {
				if (!isDigit(c)) {
					if (c == '.' || c == 'e' || c == 'E') {
						getReal(start);
						return tokenKind = TK_REAL;
					}
					break;
				}
				number.n = number.n * 10 + (c - '0');
			} else if (base == 16) {
				if (!addNextHex(number.bytes, c))
					break;
			} else if (base == 8) {
				if (!shiftBase8(number.bytes, c)) {
					if (c == '.' || c == 'e' || c == 'E') {
						getReal(start);
						return tokenKind = TK_REAL;
					}
					break;
				}
			} else if (!addBinary(number.bytes, c))
				break;
			textAt++;
			c = *textAt;
		}
		tokenNumber.real = number.all;
		if (c == 'l' || c == 'L') {
			textAt++;
			return tokenKind = TK_LONG;
		}
		return tokenKind = TK_INTEGER;
	}
	if (isNameStart(c)) {
		register char *p = tokenText;

		do {
			*p++ = c;
			textAt++;
		} while (isNameCharacter(c = *textAt));
		*p = 0;
		if ((tokenOperator = lookTextCase(keywords, tokenText)) >= 0)
			return tokenKind = TK_KEYWORD;
		if ((tokenOperator = lookTextCase(pseudoRegisters, tokenText)) >= 0)
			return tokenKind = TK_REGISTER;
		p = tokenText;
		adaptCase(p);
		return tokenKind = TK_NAME;
	}
	if (c == '"') {
		register char *p = tokenText;

		tokenLength = 0;
		while ((c = *++textAt) != 0 && c != '"' && expressionError == NO_ERROR && tokenLength < LONGEST_STRING) {
			*p++ = escapedCharacter(c);
			tokenLength = p - tokenText;
		}
		if (*textAt)
			textAt++;
		if (c != '"')
			noteMistakeOnce(ERROR_STRING);
		return tokenKind = TK_STRING;
	}
	if (c == '\'') {
		textAt++;
		tokenNumber.n = escapedCharacter(*textAt);
		textAt++;
		if (*textAt != '\'')
			noteMistakeOnce(ERROR_CHARACTER);
		else
			textAt++;
		return tokenKind = TK_CHARACTER;
	}
	if (recognizeSignOperator(operators, COUNT(operators))) {
		if (readsScope && tokenOperator == OP_COLON)
			tokenOperator = OP_SCOPE;
		else if (tokenOperator == OP_ELSE && !questionDepth)
			tokenOperator = OP_COLON;
		return tokenKind = TK_OPERATOR;
	}
	if (c != ';' && c != ',')
		noteMistakeOnce(ERROR_UNKNOWN);
	return tokenKind = TK_END;
}

/* the type of whole numbers that have SIZE bytes, or 0 when that is 0 */
int far pascal integerTypeForSize(register int size, register int isUnsigned)
{
	register int type = 0;

	if (size) {
		if (size-- > 2)
			size = 2;
		type = integerTypes[isUnsigned & 1][size];
	}
	return type;
}

/* a constant, a name, a register or an expression in brackets */
char far cOperand(void)
{
	char number;
	register node *p;

	number = useNextEntry(NK_OPERAND, 0, 0, NO_NODE, NO_NODE, 0);
	p = &nodes[number];
	switch (tokenKind) {
	case TK_END:
		noteMistakeOnce(ERROR_END);
		break;
	case TK_CHARACTER:
		p->type = TYPE_CHAR;
		p->v.real = tokenNumber.real;
		break;
	case TK_INTEGER:
	case TK_LONG:
		if (tokenKind == TK_LONG)
			p->type = TYPE_LONG;
		else	/* bug: 32767 fits into an int, too, but gets the type unsigned (read, not run) */
			p->type = tokenNumber.u >= 0x7FFF ? tokenNumber.u >= 0x10000 ? TYPE_LONG : TYPE_UINT : TYPE_INT;
		p->v.real = tokenNumber.real;
		break;
	case TK_REAL: {
		register int type = TYPE_DOUBLE;
		extended rounded;
		char suffix;

		if ((suffix = *textAt) == 'f' || suffix == 'F') {
			textAt++;
			type = TYPE_FLOAT;
		}
		/* bug: these want a TID_, so a float is rounded as a real of Pascal; and the rounded number is overwritten
		   (read, not run) */
		storeFrom(&tokenNumber.real, &rounded, type);
		toLongDouble(&rounded, &p->v.real, type);
		p->v.real = tokenNumber.real;
		p->type = type;
		break;
	}
	case TK_NAME:
		number = symbolLineNameOperand((void (far *)(void))scanCToken, number);
		break;
	case TK_KEYWORD:
		noteMistakeOnce(ERROR_KEYWORD);
		break;
	case TK_REGISTER:
		useCpuSymbol(p, tokenOperator);
		break;
	case TK_OPERATOR:
		if (tokenOperator == OP_MODULE || tokenOperator == OP_DOT) {
			number = symbolLineNameOperand((void (far *)(void))scanCToken, number);
			break;
		}
		if (tokenOperator == OP_COLON) {
			scanCToken();
			switch (tokenKind) {
			case TK_NAME:
				if (!onlyParse)
					p->type = globalName(p);
				break;
			default:
				syntaxError();
			}
			break;
		}
		if (tokenOperator == OP_OPEN) {
			nodeCount--;		/* it is not needed */
			scanCToken();
			number = readCExpression();
			if (tokenKind == TK_OPERATOR && tokenOperator == OP_CLOSE)
				break;
			noteMistakeOnce(ERROR_NO_CLOSE);
			break;
		}
	default:				/* also for another operator */
		syntaxError();
	}
	scanCToken();
	return number;
}

/* behind . or ->: finds the member of TYPE that the token names, or that PARENT::NAME names, and gives its type and what
   lookAmong() finds out. Behind a * comes a pointer to a member: then OTHER gets the number of its node. 0 when there is
   none */
static int near pascal memberOperand(int type, unsigned *offset, unsigned *mask, register char *bits, char *other)
{
	register int found = 0;

	if (tokenKind == TK_NAME) {
		int parent;

		if (onlyParse)
			found = 1;
		else if ((found = matchMemberByNameInStructure(type, tokenText, offset, mask, bits)) == 0 && debugMore.classes
		    && (parent = parentNamed(type, tokenText)) != 0) {
			scanCToken();
			if (tokenKind == TK_OPERATOR && tokenOperator == OP_COLON) {
				scanCToken();
				if (tokenKind == TK_NAME) {
					searchMode = SEARCH_IN_CLASS;
					namedClass = parent;
					found = matchMemberByNameInStructure(type, tokenText, offset, mask, bits);
					if (has(*bits, MB_VIRTUAL)) {	/* the parent's own, not that of the virtual table */
						*bits &= ~MB_VIRTUAL;
						*bits |= MB_FUNCTION;
						*offset = foundMember;
					}
					searchMode = SEARCH_EXACT;
				}
			}
		}
	} else if (tokenKind == TK_OPERATOR && tokenOperator == OP_MULTIPLY && typeKind(type) == TID_CLASS) {
		char number;
		typeRecord far *t;

		scanCToken();
		number = cOperand();
		if (expressionError == NO_ERROR && !onlyParse) {
			t = typeNumbered(nodes[number].type);
			if (t->id == TID_TO_MEMBER) {
				int to = t->to;
				int class = CLASS_OF(t);

				if (parentWithin(class, classByType(type))) {
					found = to;
					nodes[number].v.i[0] = class;
					*other = number;
				}
			}
		}
	}
	return found;
}

/* an operand, or segment:offset, with the calls, indexes, members and ++ or -- behind it */
static char near postfixLevel(void)
{
	char number;

	number = followReferred(parseSegmentedValue((void (far *)(void))scanCToken, cOperand));
	while (tokenKind == TK_OPERATOR && operatorFlags & OF_POSTFIX && expressionError == NO_ERROR) {
		char op;
		unsigned offset, mask;
		char bits, other, object;
		node old;
		register node *p;

		p = &nodes[number];
		old = *p;
		op = tokenOperator;
		scanCToken();
		switch (op) {
		case OP_OPEN:
			if (isPointerToFunction(old.type)) {
				number = derefPointer(&old, number);
				p = &nodes[number];
			}
			if (p->flags & NF_SPECIAL)
				noteMistakeOnce(ERROR_CONSTRUCTOR);
			else
				number = readArguments(number);
			break;
		case OP_INCREMENT:
		case OP_DECREMENT:
			if (noChanges)
				noteMistakeOnce(ERROR_CHANGES);
			else if (isScalarType(p->type) || onlyParse && isMemory(p))
				number = useNextEntry(NK_OPERATOR, op, p->type, number, NO_NODE, 0);
			else
				noteMistakeOnce(ERROR_COMBINATION);
			break;
		case OP_INDEX: {
			register int index = readCExpression();

			if (expressionError == NO_ERROR) {
				followPointer(&old);
				if (old.type == 0) {		/* it may be 2[a] */
					old = nodes[index];
					followPointer(&old);
				}
				number = useNextEntry(NK_OPERATOR, OP_ADD, p->type, number, index, 0);
				number = useNextEntry(NK_OPERATOR, OP_MULTIPLY, old.type, NO_NODE, number, 0);
				nodes[number].flags &= ~NF_OWN;
				nodes[number].flags |= NF_MEMORY;
				takeSpaceBy(p, typeKind(p->type));
				if (!(tokenKind == TK_OPERATOR && tokenOperator == OP_INDEX_END))
					noteMistakeOnce(ERROR_NO_INDEX_END);
				scanCToken();
			} else
				wrongOperandType();
			break;
		}
		case OP_ARROW:
		case OP_DOT:
			if (op == OP_ARROW) {
				number = derefPointer(&old, number);
				p = &nodes[number];
			}
			if (getClassKind(p->type) != TC_STRUCT && !onlyParse) {
				if (op == OP_ARROW)
					noteMistakeOnce(ERROR_NOT_IN_MEMORY);
				noteMistakeOnce(ERROR_NOT_STRUCT);
				break;
			}
			bits = 0;
			other = NO_NODE;
			object = nodeCount - 1;
			activeNode = &object;
			if ((old.type = memberOperand(p->type, &offset, &mask, &bits, &other)) != 0) {
				number = useNextEntry(NK_OPERATOR, OP_DOT, old.type, object, other, 0);
				p = &nodes[number];
				if (other == NO_NODE) {
					p->at.offset = offset;
					if ((p->v.bits[1] = mask) != 0)
						p->flags |= NF_BITS;
					else
						p->flags |= NF_MEMORY;
					setMemberFlags(p, bits);
					takeSpaceBy(p, typeKind(p->type));
					scanCToken();
				} else
					p->flags |= NF_MEMORY;
			} else
				noteMistakeOnce(ERROR_NOT_MEMBER);
			break;
		default:
			syntaxError();
		}
		number = followReferred(number);
	}
	return number;
}

/* casts, the operators in front of an operand, and sizeof.
   bug: ++ and -- are not refused here while noChanges is set, as those behind an operand are (read, not run) */
static char near unaryLevel(void)
{
	char number;

	if (tokenKind == TK_OPERATOR && tokenOperator == OP_OPEN) {
		int type = UNKNOWN_TYPE;
		char right;
		typeRecord far *t;

		readCType(&type);
		if (type != UNKNOWN_TYPE) {
			right = unaryLevel();
			/* a far pointer stays far. This changes the record of the type itself */
			if (typeKind(nodes[right].type) == TID_FAR) {
				t = typeNumbered(type);
				if (t->id == TID_NEAR) {
					t->id = TID_FAR;
					t->size = 4;
				}
			}
			number = useNextEntry(NK_CAST, 0, type, NO_NODE, right, 0);
			if (getClassKind(type) == TC_STRUCT || typeKind(type) == TID_TO_MEMBER)
				noteMistakeOnce(ERROR_CAST);
		} else
			number = postfixLevel();
	} else if (tokenKind == TK_OPERATOR && operatorFlags & OF_UNARY) {
		char op, right;
		node old;
		register int type;

		op = tokenOperator;
		scanCToken();
		old = nodes[right = unaryLevel()];
		type = old.type;
		switch (op) {
		case OP_MULTIPLY:
			followPointer(&old);
			type = old.type;
			break;
		case OP_AND:
			type = makePointerTo(old.type, modelDataKind(&contextAt));
			break;
		case OP_NOT:
			type = TYPE_INT;
			break;
		}
		number = useNextEntry(NK_OPERATOR, op, type, NO_NODE, right, 0);
		if (op == OP_MULTIPLY) {
			nodes[number].flags &= ~NF_OWN;
			nodes[number].flags |= NF_MEMORY;
		}
	} else if (tokenKind == TK_KEYWORD && tokenOperator == KW_SIZEOF) {
		scanCToken();
		if (tokenKind == TK_OPERATOR && tokenOperator == OP_OPEN) {
			int type = UNKNOWN_TYPE;
			parserMark mark;

			holdParserPlace(&mark);
			readCType(&type);
			if (type != UNKNOWN_TYPE) {
				number = useNextEntry(NK_OPERAND, 0, TYPE_UINT, NO_NODE, NO_NODE, 0);
				nodes[number].v.n = typeSize(type);
				return number;
			}
			returnParser(&mark);
			scanCToken();
		}
		number = unaryLevel();
		if (expressionError == NO_ERROR)
			number = useNextEntry(NK_OPERATOR, OP_SIZEOF, TYPE_UINT, NO_NODE, number, 0);
	} else
		number = postfixLevel();
	return number;
}

/* 1 when an operand of OP may be a pointer */
static int near pascal takesPointer(register int op)
{
	return isOneOf(op, pointerOperators, 10);
}

/* looks whether OP takes the nodes *LEFT and *RIGHT, and puts casts above them: to long double when one of them is real,
   and to the larger one of two whole numbers */
static void near pascal matchOperands(register char *left, register char *right, char op)
{
	if (!onlyParse) {
		node *l = &nodes[*left], *r = &nodes[*right];
		int leftClass = getClassKind(l->type), rightClass = getClassKind(r->type);
		char isArithmetic, isInteger, isComparison, isLogical;

		isArithmetic = isOneOf(op, arithmeticOperators, 4);
		isLogical = isInteger = isComparison = 0;
		if (!isArithmetic && (isInteger = isOneOf(op, integerOperators, 6)) == 0
		    && (isComparison = makesComparisonResult(op)) == 0)
			isLogical = isOneOf(op, logicalOperators, 2);
		if (leftClass == TC_REAL || rightClass == TC_REAL) {
			if (isArithmetic || isComparison) {
				if (leftClass != TC_REAL)
					*left = useNextEntry(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *left, 0);
				if (rightClass != TC_REAL)
					*right = useNextEntry(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *right, 0);
			}
			if (isInteger)
				wrongOperandType();
		} else if (leftClass == TC_INTEGER && rightClass == TC_INTEGER) {
			if (!isLogical) {
				int leftSize = typeSize(l->type), rightSize = typeSize(r->type);
				char isUnsigned = unsignedTypeHere(l->type) && leftSize >= rightSize
					|| unsignedTypeHere(r->type) && rightSize >= leftSize;

				if (leftSize != rightSize) {
					int type = integerTypeForSize(larger(leftSize, rightSize), isUnsigned);

					*left = useNextEntry(NK_CAST, 0, type, NO_NODE, *left, 0);
					*right = useNextEntry(NK_CAST, 0, type, NO_NODE, *right, 0);
				}
			}
		} else if (leftClass == TC_POINTER || leftClass == TC_ARRAY || rightClass == TC_POINTER || rightClass == TC_ARRAY) {
			if (!takesPointer(op))
				noteMistakeOnce(ERROR_WITH_POINTER);
		} else if (!onlyParse)
			wrongOperandType();
	}
}

/* node *RESULT has been made for OP: gives it the right type where that is not the one of the left operand. What compares
   gets & 1 and a cast to int above it. RIGHT is the right operand */
static void near pascal typeOfResult(register char *result, char right, char op)
{
	if (makesComparisonResult(op) || isOneOf(op, logicalOperators, 2)) {
		char one;

		one = useNextEntry(NK_OPERAND, 0, TYPE_LONG, NO_NODE, NO_NODE, 0);
		nodes[one].v.n = 1;
		*result = useNextEntry(NK_OPERATOR, OP_AND, nodes[*result].type, *result, one, 0);
		*result = useNextEntry(NK_CAST, 0, TYPE_INT, NO_NODE, *result, 0);
	} else {
		int class;
		register int rightClass;

		class = getClassKind(nodes[*result].type);
		rightClass = getClassKind(nodes[right].type);
		if (op == OP_SUBTRACT && class == TC_POINTER && rightClass == TC_POINTER)
			nodes[*result].type = TYPE_INT;
		else if (op == OP_ADD && class == TC_INTEGER && (rightClass == TC_POINTER || rightClass == TC_ARRAY))
			nodes[*result].type = nodes[right].type;
	}
}

typedef char (near *level)(void);

/* operands that OPERAND reads, with any of the COUNT operators in LIST between them; they belong together from the left */
static char near pascal operatorLevel(register level operand, int *list, register int count)
{
	char left, op, right;

	left = operand();
	while (tokenKind == TK_OPERATOR && isOneOf(tokenOperator, list, count)) {
		op = tokenOperator;
		scanCToken();
		right = operand();
		matchOperands(&left, &right, op);
		left = useNextEntry(NK_OPERATOR, op, nodes[left].type, left, right, 0);
		typeOfResult(&left, right, op);
	}
	return left;
}

static char near productLevel(void)
{
	return operatorLevel(unaryLevel, products, COUNT(products));
}

static char near sumLevel(void)
{
	return operatorLevel(productLevel, sums, COUNT(sums));
}

static char near shiftLevel(void)
{
	return operatorLevel(sumLevel, shifts, COUNT(shifts));
}

static char near orderLevel(void)
{
	return operatorLevel(shiftLevel, orders, COUNT(orders));
}

static char near equalityLevel(void)
{
	return operatorLevel(orderLevel, equalities, COUNT(equalities));
}

static char near bitAndLevel(void)
{
	return operatorLevel(equalityLevel, bitAnds, COUNT(bitAnds));
}

static char near bitXorLevel(void)
{
	return operatorLevel(bitAndLevel, bitXors, COUNT(bitXors));
}

static char near bitOrLevel(void)
{
	return operatorLevel(bitXorLevel, bitOrs, COUNT(bitOrs));
}

static char near logicalAndLevel(void)
{
	return operatorLevel(bitOrLevel, logicalAnds, COUNT(logicalAnds));
}

static char near logicalOrLevel(void)
{
	return operatorLevel(logicalAndLevel, logicalOrs, COUNT(logicalOrs));
}

/* ? : makes two nodes: the condition with the second node on its right, and that one with the two values.
   bug: questionDepth is only counted down again when the : is missing. After a complete ? : a single : is not taken as
   segment:offset any more, for the rest of the expression (read, not run) */
static char near conditionLevel(void)
{
	char condition, yes, no;

	condition = logicalOrLevel();
	if (tokenKind == TK_OPERATOR && tokenOperator == OP_QUESTION) {
		questionDepth++;
		scanCToken();
		yes = logicalOrLevel();
		if (tokenKind == TK_OPERATOR && tokenOperator == OP_ELSE) {
			scanCToken();
			no = conditionLevel();
			return useNextEntry(NK_CONDITION, 0, nodes[condition].type, condition,
				useNextEntry(NK_CONDITION, 1, nodes[yes].type, yes, no, 0), 0);
		}
		noteMistakeOnce(ERROR_NO_COLON);
		questionDepth--;
	}
	return condition;
}

/* an expression with its assignments. When there is a = further on, the left side is read first as if it was one; without an
   assignment behind it the parser goes back.
   bug: for -= the node that is assigned stands for both operands in typeOfResult(), so that p -= 1 with a pointer gets
   the type int, as p - p would (read, not run) */
char far readCExpression(void)
{
	if (strchr(textAt, '=')) {
		int target;
		parserMark mark;
		char value;
		register int op;

		holdParserPlace(&mark);
		target = unaryLevel();
		if (tokenKind == TK_OPERATOR && operatorFlags & OF_ASSIGN) {
			if (noChanges) {
				noteMistakeOnce(ERROR_CHANGES);
				return 0;
			}
			op = tokenOperator;
			scanCToken();
			value = readCExpression();
			if (expressionError == NO_ERROR) {
				if (op != OP_ASSIGN) {
					register char *entry;
					char old;
					node *p;

					for (entry = (char *)assignments; *entry != op; entry += 2)
						;
					old = copyTree(target);
					p = &nodes[old];
					matchOperands(&old, &value, entry[1]);
					value = useNextEntry(NK_OPERATOR, entry[1], p->type, old, value, 0);
					typeOfResult(&value, old, entry[1]);
				}
				convertAssigned(target, &value);
				target = useNextEntry(NK_OPERATOR, OP_ASSIGN, nodes[target].type, target, value, 0);
			}
			return target;
		}
		returnParser(&mark);
		scanCToken();
		return conditionLevel();	/* match: two returns that the compiler joins */
	}
	return conditionLevel();
}

/* parses TEXT and gives the number of the tree's top */
char far pascal parseC(register char *text)
{
	char number;

	textAt = text;
	nextOwnType = firstTypes;
	expressionError = NO_ERROR;
	scanCToken();
	questionDepth = 0;
	nodeCount = 0;
	number = readCExpression();
	if (tokenKind != TK_END)
		noteMistakeOnce(ERROR_EXTRA);
	return number;
}

/* the scanner, for textToBytes() */
tokenReader far cTokenReader(void)
{
	return scanCToken;
}

/* reads the type at textAt, with or without brackets round it. UNKNOWN_TYPE when there is none.
   bug: the text with brackets is never given back, because nothing sets COPY (read, not run) */
int far typeInC(void)
{
	int type = UNKNOWN_TYPE;
	int length;
	register char *text;
	register char *copy = 0;

	if (*textAt != '(') {
		length = strlen(textAt);
		if ((text = newZeroed(length + 3)) != 0) {
			strcpy(text + 1, textAt);
			text[0] = '(';
			text[length + 1] = ')';
			textAt = text;
		}
	}
	scanCToken();
	readCType(&type);
	if (copy)
		dispose(copy);
	return type;
}
