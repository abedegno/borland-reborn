/* target: ovr133 */
/* tdw: seg006_0000 */
/* td286: seg031 */
/* td286 bc30: seg032 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg007_03FA */
/* td bc30: ovr139 */
/* also at: 1175 118B 11A1 11B7 11CD 11E3 11F9 120F 1225 */
/* CPARSE.C: the scanner and the parser for expressions of C and C++. The parser goes down from an assignment through a level
   for each precedence to the operands, and builds the tree in nodeList */
#include <dos.h>
#include "EXPRC.H"
#include "TEXTS.H"

/* variables that the headers declare */
char *activeNode;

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

/* by CK_ */
static char *keywords[] = {
	charText, intText, "short", longText, floatText, doubleText, "unsigned", nearText, farWord, "huge", "struct", "union",
	"class", enumText, sizeofText, voidText, "signed", "const", "volatile", "static", 0
};
/* the types of whole numbers with a sign and without, by their size */
static int integerTypes[2][3] = {{TYPE_CHAR, TYPE_INT, TYPE_LONG}, {TYPE_UCHAR, TYPE_UINT, TYPE_ULONG}};
/* what an operator works on, for matchOperands() */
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

static char questionDepth;		/* a ? has been read, and a : belongs to it */

/* gives the character that C stands for in a string or behind a ', and leaves exprText at the last letter of it. C is the one
   at exprText.
   bug (read, not run): behind \x without a hexadecimal digit the result is not set */
static char near pascal escapedCharacter(char c)
{
	char value;
	int i;
	char *letter;

	if (c == '\\') {
		exprText++;
		if ((c = *exprText) == 0) {
			noteMistakeOnce(ERROR_STRING);
			return 0;
		}
		letter = strchr(escapeLetters, c);
		if (letter)
			value = specialCharacters[letter - escapeLetters];
		else if (c == 'x') {
			c = hexValue(exprText[1]);
			if (isHexValue(c)) {
				value = c;
				exprText++;
				c = hexValue(exprText[1]);
				if (isHexValue(c)) {
					exprText++;
					value = (value << 4) + c;
				}
			}
		} else if (isOctalValue(c - '0')) {
			value = 0;
			c -= '0';
			for (i = 0; i < 3 && isOctalValue(c); i++, exprText++, c = *exprText - '0')
				value = (value << 3) + c;
			exprText--;
		} else
			value = c;
	} else
		value = c;
	return value;
}

/* reads the next token into currentKind and what belongs to it, and gives currentKind, too */
int far scanCToken(void)
{
	int c;

	textOfStart = exprText = passBlanks(exprText);
	if ((c = *exprText) == 0)
		return currentKind = TK_END;
	if (isDigit(c) || c == '.' && isDigit(exprText[1]) && !unitsFirst) {
		char *start = exprText;
		union {
			unsigned char bytes[10];
			long n;
			extended all;
		} number;
		int base = 10;

		setmem(&number, sizeof(number), 0);
		if (c == '0') {
			int isWrong = 0;

			exprText++;
#ifdef BC30
			c = *exprText;
			if (c == '.')
#else
			if ((c = *exprText) == '.')
#endif
				base = 10;
			else if (c == 'x' || c == 'X') {
				base = 16;
				exprText++;
				c = *exprText;
				if (!isHexValue(hexValue(c)))
					isWrong = 1;
			} else if (c == 'd' || c == 'D') {	/* 0d10 and 0b10 are the debugger's own */
				base = 10;
				exprText++;
				c = *exprText;
				if (!isDigit(c))
					isWrong = 1;
			} else if (c == 'b' || c == 'B') {
				base = 2;
				exprText++;
#ifdef BC30
				c = *exprText;
				if (c != '0' && c != '1')
#else
				if ((c = *exprText) != '0' && c != '1')
#endif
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
						return currentKind = TK_REAL;
					}
					break;
				}
				number.n = number.n * 10 + (c - '0');
			} else if (base == 16) {
				if (!appendHexDigit(number.bytes, c))
					break;
			} else if (base == 8) {
				if (!appendOctalDigit(number.bytes, c)) {
					if (c == '.' || c == 'e' || c == 'E') {
						getReal(start);
						return currentKind = TK_REAL;
					}
					break;
				}
			} else if (!appendBinaryDigit(number.bytes, c))
				break;
			exprText++;
			c = *exprText;
		}
		tokenNumber.real = number.all;
		if (c == 'l' || c == 'L') {
			exprText++;
			return currentKind = TK_LONG;
		}
		return currentKind = TK_INTEGER;
	}
	if (isNameStart(c)) {
		char *p = nameOfToken;

		/* bug (read, not run): a name of more than 81 letters runs over the end of nameOfToken */
#ifdef BC30
		for (;;) {
			*p++ = c;
			exprText++;
			if (!isNameCharacter(c = *exprText))
				break;
		}
#else
		do {
			*p++ = c;
			exprText++;
		} while (isNameCharacter(c = *exprText));
#endif
		*p = 0;
		if ((operatorOfToken = findExactText(keywords, nameOfToken)) >= 0)
			return currentKind = TK_KEYWORD;
		if ((operatorOfToken = findExactText(pseudoRegisters, nameOfToken)) >= 0)
			return currentKind = TK_REGISTER;
		p = nameOfToken;
		adaptCase(p);
		return currentKind = TK_NAME;
	}
	if (c == '"') {
		char *p = nameOfToken;

		tokenLength = 0;
		while ((c = *++exprText) != 0 && c != '"' && expressionError == NO_ERROR && tokenLength < LONGEST_STRING) {
			*p++ = escapedCharacter(c);
			tokenLength = p - nameOfToken;
		}
		if (*exprText)
			exprText++;
		if (c != '"')
			noteMistakeOnce(ERROR_STRING);
		return currentKind = TK_STRING;
	}
	if (c == '\'') {
		exprText++;
		tokenNumber.n = escapedCharacter(*exprText);
		exprText++;
		if (*exprText != '\'')
			noteMistakeOnce(ERROR_CHARACTER);
		else
			exprText++;
		return currentKind = TK_CHARACTER;
	}
	if (recognizeNextOperator(operators, COUNT(operators))) {
		if (tokenIsScope && operatorOfToken == OP_COLON)
			operatorOfToken = OP_SCOPE;
		else if (operatorOfToken == OP_ELSE && !questionDepth)
			operatorOfToken = OP_COLON;
		return currentKind = TK_OPERATOR;
	}
	if (c != ';' && c != ',')
		noteMistakeOnce(ERROR_UNKNOWN);
	return currentKind = TK_END;
}

/* the type of whole numbers that have SIZE bytes, or 0 when that is 0 */
int far pascal integerTypeForSize(int size, int isUnsigned)
{
	int type = 0;

	if (size) {
		if (size-- > 2)
			size = 2;
		type = integerTypes[isUnsigned & 1][size];
	}
	return type;
}

#if defined(TDW) || defined(TD286)
#define CASTS_PART	1
#include "CCASTS.C"
#undef CASTS_PART
#endif

/* a constant, a name, a register or an expression in brackets */
char far cOperand(void)
{
	char number;
	node *p;

	number = makeNode(NK_OPERAND, 0, 0, NO_NODE, NO_NODE, 0);
	p = &nodeList[number];
	switch (currentKind) {
	case TK_END:
		noteMistakeOnce(ERROR_END);
		break;
	case TK_CHARACTER:
		p->type = TYPE_CHAR;
		p->v.real = tokenNumber.real;
		break;
	case TK_INTEGER:
	case TK_LONG:
		if (currentKind == TK_LONG)
			p->type = TYPE_LONG;
		else	/* bug (seen by running): 32767 fits into an int, too, but gets the type unsigned */
			p->type = tokenNumber.u >= 0x7FFF ? tokenNumber.u >= 0x10000 ? TYPE_LONG : TYPE_UINT : TYPE_INT;
		p->v.real = tokenNumber.real;
		break;
	case TK_REAL: {
		int type = TYPE_DOUBLE;
		extended rounded;
		char suffix;

		if ((suffix = *exprText) == 'f' || suffix == 'F') {
			exprText++;
			type = TYPE_FLOAT;
		}
		/* bug (read, not run): these want a TID_, so a float is rounded as a real of Pascal; and the rounded number is
		   overwritten */
		storeReal(&tokenNumber.real, &rounded, type);
		toLongDouble(&rounded, &p->v.real, type);
		p->v.real = tokenNumber.real;
		p->type = type;
		break;
	}
	case TK_NAME:
		number = readNameOrLineOperand(scanCToken, number);
		break;
	case TK_KEYWORD:
		noteMistakeOnce(ERROR_KEYWORD);
		break;
	case TK_REGISTER:
		useRegister(p, operatorOfToken);
		break;
	case TK_OPERATOR:
		if (operatorOfToken == OP_MODULE || operatorOfToken == OP_DOT) {
			number = readNameOrLineOperand(scanCToken, number);
			break;
		}
		if (operatorOfToken == OP_COLON) {
			scanCToken();
			switch (currentKind) {
			case TK_NAME:
				if (!onlyParse)
					p->type = globalName(p);
				break;
			default:
				syntaxError();
				break;
			}
			break;
		}
		if (operatorOfToken == OP_OPEN) {
			treeSize--;		/* it is not needed */
			scanCToken();
			number = readCExpression();
			if (currentKind != TK_OPERATOR || operatorOfToken != OP_CLOSE)
				noteMistakeOnce(ERROR_NO_CLOSE);
			break;
		}
	default:				/* also for another operator */
		syntaxError();
	}
	scanCToken();
	return number;
}

#if defined(TDW) || defined(TD286)
#define CASTS_PART	2
#include "CCASTS.C"
#undef CASTS_PART
#endif

/* behind . or ->: finds the member of TYPE that the token names, or that PARENT::NAME names, and gives its type and what
   lookAmong() finds out. Behind a * comes a pointer to a member: then OTHER gets the number of its node. 0 when there is
   none */
static int near pascal memberOperand(int type, unsigned *offset, unsigned *mask, char *bits, char *other)
{
	int found = 0;

	if (currentKind == TK_NAME) {
		int parent;

		if (onlyParse)
			found = 1;
		else if ((found = findMemberByName(type, nameOfToken, offset, mask, bits)) == 0 && debugExtra.classes
		    && (parent = parentNamed(type, nameOfToken)) != 0) {
			scanCToken();
			if (currentKind == TK_OPERATOR && operatorOfToken == OP_COLON) {
				scanCToken();
				if (currentKind == TK_NAME) {
					searchKind = SEARCH_IN_CLASS;
					namedClass = parent;
					found = findMemberByName(type, nameOfToken, offset, mask, bits);
					if (has(*bits, MB_VIRTUAL)) {	/* the parent's own, not that of the virtual table */
						*bits &= ~MB_VIRTUAL;
						*bits |= MB_FUNCTION;
						*offset = foundMember;
					}
					searchKind = SEARCH_EXACT;
				}
			}
		}
	} else if (currentKind == TK_OPERATOR && operatorOfToken == OP_MULTIPLY && typeKind(type) == TID_CLASS) {
		char number;

		scanCToken();
		number = cOperand();
		if (expressionError == NO_ERROR && !onlyParse) {
			typeRecord far *t = typeNumbered(nodeList[number].type);

#ifdef BC30
			if (t->id == TID_TO_MEMBER || t->id == TID_MEMBER_POINTER) {
				int to = t->to;
				int class;

				newPointer = t->id == TID_MEMBER_POINTER;
				class = CLASS_OF(t);
#else
			if (t->id == TID_TO_MEMBER) {
				int to = t->to;
				int class = CLASS_OF(t);
#endif

				if (parentWithin(class, classByType(type))) {
					found = to;
					nodeList[number].v.i[0] = class;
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

	number = followReference(parseSegmentedValue(scanCToken, cOperand));
	while (currentKind == TK_OPERATOR && operatorFlags & OF_POSTFIX && expressionError == NO_ERROR) {
		node old;
		char op;
		unsigned offset, mask;
		node *p;

		p = &nodeList[number];
		old = *p;
		op = operatorOfToken;
		scanCToken();
		switch (op) {
		case OP_OPEN:
			if (isPointerToFunction(old.type)) {
				p = &nodeList[number = derefPointer(&old, number)];
			}
			if (p->flags & NF_SPECIAL)
				noteMistakeOnce(ERROR_CONSTRUCTOR);
			else
				number = readArguments(number);
			break;
		case OP_INCREMENT:
		case OP_DECREMENT:
			if (changesForbidden)
				noteMistakeOnce(ERROR_CHANGES);
			else if (isScalarType(p->type) || onlyParse && isMemory(p))
				number = makeNode(NK_OPERATOR, op, p->type, number, NO_NODE, 0);
			else
				noteMistakeOnce(ERROR_COMBINATION);
			break;
		case OP_INDEX: {
			int index = readCExpression();

			if (expressionError == NO_ERROR) {
				followPointer(&old);
				if (old.type == 0) {		/* it may be 2[a] */
					old = nodeList[index];
					followPointer(&old);
				}
				number = makeNode(NK_OPERATOR, OP_ADD, p->type, number, index, 0);
				number = makeNode(NK_OPERATOR, OP_MULTIPLY, old.type, NO_NODE, number, 0);
				nodeList[number].flags &= ~NF_OWN;
				nodeList[number].flags |= NF_MEMORY;
				takeRoomForKind(p, typeKind(p->type));
				if (!(currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX_END))
					noteMistakeOnce(ERROR_NO_INDEX_END);
				scanCToken();
			} else
				wrongOperandType();
			break;
		}
		case OP_ARROW:
		case OP_DOT:
			if (op == OP_ARROW) {
				p = &nodeList[number = derefPointer(&old, number)];
			}
			if (classOfType(p->type) != TC_STRUCT && !onlyParse) {
				if (op == OP_ARROW)
					noteMistakeOnce(ERROR_NOT_IN_MEMORY);
				noteMistakeOnce(ERROR_NOT_STRUCT);
				break;
			}
			{
				char bits = 0, other = NO_NODE, object = treeSize - 1;

				activeNode = &object;
				if ((old.type = memberOperand(p->type, &offset, &mask, &bits, &other)) != 0) {
					number = makeNode(NK_OPERATOR, OP_DOT, old.type, object, other, 0);
					p = &nodeList[number];
					if (other == NO_NODE) {
						p->at.offset = offset;
						if ((p->v.bits[1] = mask) != 0)
							p->flags |= NF_BITS;
						else
							p->flags |= NF_MEMORY;
						setMemberFlags(p, bits);
						takeRoomForKind(p, typeKind(p->type));
						scanCToken();
					} else
						p->flags |= NF_MEMORY;
				} else
					noteMistakeOnce(ERROR_NOT_MEMBER);
				break;
			}
		default:
			syntaxError();
		}
		number = followReference(number);
	}
	return number;
}

/* casts, the operators in front of an operand, and sizeof.
   bug (seen by running): ++ and -- are not refused here while changesForbidden is set, as those behind an operand are. A watch ++x
   changes x each time it is shown */
static char near unaryLevel(void)
{
	char number;

	if (currentKind == TK_OPERATOR && operatorOfToken == OP_OPEN) {
		int type = UNKNOWN_TYPE;

		readCType(&type);
		if (type != UNKNOWN_TYPE) {
			char right = unaryLevel();
#ifdef BC30
			unsigned char kind;
#endif

			/* a far pointer stays far. This changes the record of the type itself */
			if (typeKind(nodeList[right].type) == TID_FAR) {
				typeRecord far *t = typeNumbered(type);

				if (t->id == TID_NEAR) {
					t->id = TID_FAR;
					t->size = 4;
				}
			}
			number = makeNode(NK_CAST, 0, type, NO_NODE, right, 0);
#ifdef BC30
			if (classOfType(type) == TC_STRUCT || (kind = typeKind(type)) == TID_TO_MEMBER || kind == TID_MEMBER_POINTER)
#else
			if (classOfType(type) == TC_STRUCT || typeKind(type) == TID_TO_MEMBER)
#endif
				noteMistakeOnce(ERROR_CAST);
		} else
			number = postfixLevel();
	} else if (currentKind == TK_OPERATOR && operatorFlags & OF_UNARY) {
#if defined(BC30) && !defined(TD286)
		char op;
		node old;
		int type;
		char right;
#else
		char op, right;
		node old;
		int type;
#endif

		op = operatorOfToken;
		scanCToken();
		old = nodeList[right = unaryLevel()];
		type = old.type;
		switch (op) {
		case OP_MULTIPLY:
			followPointer(&old);
			type = old.type;
			break;
		case OP_AND:
			type = makePointerTo(old.type, modelDataKind(&evalAddress));
			break;
		case OP_NOT:
			type = TYPE_INT;
			break;
		default:
			break;
		}
		number = makeNode(NK_OPERATOR, op, type, NO_NODE, right, 0);
		if (op == OP_MULTIPLY) {
			nodeList[number].flags &= ~NF_OWN;
			nodeList[number].flags |= NF_MEMORY;
		}
	} else if (currentKind == TK_KEYWORD && operatorOfToken == CK_SIZEOF) {
		scanCToken();
		if (currentKind == TK_OPERATOR && operatorOfToken == OP_OPEN) {
			int type = UNKNOWN_TYPE;
			parserMark mark;

			holdParserPlace(&mark);
			readCType(&type);
			if (type != UNKNOWN_TYPE) {
				number = makeNode(NK_OPERAND, 0, TYPE_UINT, NO_NODE, NO_NODE, 0);
				nodeList[number].v.n = typeSize(type);
				return number;
			}
			rewindParser(&mark);
			scanCToken();
		}
		number = unaryLevel();
		if (expressionError == NO_ERROR)
			number = makeNode(NK_OPERATOR, OP_SIZEOF, TYPE_UINT, NO_NODE, number, 0);
	} else
		number = postfixLevel();
	return number;
}

/* 1 when an operand of OP may be a pointer */
static int near pascal takesPointer(int op)
{
	return isOneOf(op, pointerOperators, COUNT(pointerOperators));
}

/* looks whether OP takes the nodes *LEFT and *RIGHT, and puts casts above them: to long double when one of them is real,
   and to the larger one of two whole numbers */
static void near pascal matchOperands(char *left, char *right, char op)
{
	if (!onlyParse) {
		node *l = &nodeList[*left], *r = &nodeList[*right];
		int leftClass = classOfType(l->type), rightClass = classOfType(r->type);
		char isArithmetic, isInteger, isComparison, isLogical;

		isArithmetic = isOneOf(op, arithmeticOperators, COUNT(arithmeticOperators));
		isLogical = isInteger = isComparison = 0;
		if (!isArithmetic && (isInteger = isOneOf(op, integerOperators, COUNT(integerOperators))) == 0
		    && (isComparison = makesComparisonResult(op)) == 0)
			isLogical = isOneOf(op, logicalOperators, COUNT(logicalOperators));
		if (leftClass == TC_REAL || rightClass == TC_REAL) {
			if (isArithmetic || isComparison) {
				if (leftClass != TC_REAL)
					*left = makeNode(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *left, 0);
				if (rightClass != TC_REAL)
					*right = makeNode(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *right, 0);
			}
			if (isInteger)
				wrongOperandType();
		} else if (leftClass == TC_INTEGER && rightClass == TC_INTEGER) {
			if (!isLogical) {
				int leftSize = typeSize(l->type), rightSize = typeSize(r->type);
				char isUnsigned = isUnsignedType(l->type) && leftSize >= rightSize
					|| isUnsignedType(r->type) && rightSize >= leftSize;

				if (leftSize != rightSize) {
					int type = integerTypeForSize(larger(leftSize, rightSize), isUnsigned);

					*left = makeNode(NK_CAST, 0, type, NO_NODE, *left, 0);
					*right = makeNode(NK_CAST, 0, type, NO_NODE, *right, 0);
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
static void near pascal typeOfResult(char *result, char right, char op)
{
	if (makesComparisonResult(op) || isOneOf(op, logicalOperators, COUNT(logicalOperators))) {
		char one;

		one = makeNode(NK_OPERAND, 0, TYPE_LONG, NO_NODE, NO_NODE, 0);
		nodeList[one].v.n = 1;
		*result = makeNode(NK_OPERATOR, OP_AND, nodeList[*result].type, *result, one, 0);
		*result = makeNode(NK_CAST, 0, TYPE_INT, NO_NODE, *result, 0);
	} else {
		int class;
		int rightClass;

		class = classOfType(nodeList[*result].type);
		rightClass = classOfType(nodeList[right].type);
		if (op == OP_SUBTRACT && class == TC_POINTER && rightClass == TC_POINTER)
			nodeList[*result].type = TYPE_INT;
		else if (op == OP_ADD && class == TC_INTEGER && (rightClass == TC_POINTER || rightClass == TC_ARRAY))
			nodeList[*result].type = nodeList[right].type;
	}
}

/* operands that OPERAND reads, with any of the COUNT operators in LIST between them; they belong together from the left */
static char near pascal operatorLevel(level operand, int *list, int count)
{
	char left;

	left = operand();
	while (currentKind == TK_OPERATOR && isOneOf(operatorOfToken, list, count)) {
		char op, right;

		op = operatorOfToken;
		scanCToken();
		right = operand();
		matchOperands(&left, &right, op);
		left = makeNode(NK_OPERATOR, op, nodeList[left].type, left, right, 0);
		typeOfResult(&left, right, op);
	}
	return left;
}

/* the levels of the operators with two operands: each one calls the next for its operands */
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
   bug (seen by running): questionDepth is only counted down again when the : is missing. After a complete ? : a single : is not taken
   as segment:offset any more, for the rest of the expression */
static char near conditionLevel(void)
{
	char condition;

	condition = logicalOrLevel();
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_QUESTION) {
		char yes;

		questionDepth++;
		scanCToken();
		yes = logicalOrLevel();
		if (currentKind == TK_OPERATOR && operatorOfToken == OP_ELSE) {
			char no;

			scanCToken();
			no = conditionLevel();
			return makeNode(NK_CONDITION, 0, nodeList[condition].type, condition,
				makeNode(NK_CONDITION, 1, nodeList[yes].type, yes, no, 0), 0);
		}
		noteMistakeOnce(ERROR_NO_COLON);
		questionDepth--;
	}
	return condition;
}

#if defined(TDW) || defined(TD286)
#define CASTS_PART	3
#include "CCASTS.C"
#undef CASTS_PART
#endif

/* an expression with its assignments. When there is a = further on, the left side is read first as if it was one; without an
   assignment behind it the parser goes back.
   For -= the node that is assigned stands for both operands in typeOfResult(), so that with a pointer the difference p - 1 gets the
   type int, as p - p would. No harm was seen by running it: the assignment has the type of its target, and p -= 1 gave the right
   pointer, near and far */
char far readCExpression(void)
{
	if (strchr(exprText, '=')) {
		int target;
		parserMark mark;

		holdParserPlace(&mark);
		target = unaryLevel();
		if (currentKind == TK_OPERATOR && operatorFlags & OF_ASSIGN) {
			char value, old;
#if defined(BC30) && !defined(TD286)
			register node *p;
#else
			node *p;
#endif
			register int op;		/* match: register */
			register char *entry;		/* match: register */

			if (changesForbidden) {
				noteMistakeOnce(ERROR_CHANGES);
				return 0;
			}
			op = operatorOfToken;
			scanCToken();
			value = readCExpression();
			if (expressionError == NO_ERROR) {
				if (op != OP_ASSIGN) {
					for (entry = (char *)assignments; *entry != op; entry += 2)
						;
					p = &nodeList[old = copyTree(target)];
					matchOperands(&old, &value, entry[1]);
					value = makeNode(NK_OPERATOR, entry[1], p->type, old, value, 0);
					typeOfResult(&value, old, entry[1]);
				}
				convertAssigned(target, &value);
				target = makeNode(NK_OPERATOR, OP_ASSIGN, nodeList[target].type, target, value, 0);
			}
			return target;
		}
		rewindParser(&mark);
		scanCToken();
		return conditionLevel();	/* match: two returns that the compiler joins */
	}
	return conditionLevel();
}

/* parses all of TEXT and gives the number of the tree's top */
char far pascal parseC(char *text)
{
	char number;

	exprText = text;
	nextOwnType = parserTypes;
	expressionError = NO_ERROR;
	scanCToken();
	questionDepth = 0;
	treeSize = 0;
	number = readCExpression();
	if (currentKind != TK_END)
		noteMistakeOnce(ERROR_EXTRA);
	return number;
}

/* the scanner, for textToBytes() */
tokenReader far cTokenReader(void)
{
	return scanCToken;
}

/* reads the type at exprText, with or without brackets round it. UNKNOWN_TYPE when there is none.
   bug (read, not run): the text with brackets is never given back, because nothing sets COPY */
int far typeInC(void)
{
#ifdef TD286		/* match: the same variables, in the order in which that compiler places them */
	char *text;
	char *copy;
	int length;
	int type = UNKNOWN_TYPE;

	copy = 0;
#else
	int type = UNKNOWN_TYPE;
#ifdef BC30
	char *copy = 0;
	int length;
	char *text;
#else
	int length;
	char *text;
	char *copy = 0;
#endif

#endif
	if (*exprText != '(') {
		length = strlen(exprText);
		text = newZeroed(length + 3);
		if (text) {
			strcpy(text + 1, exprText);
			text[0] = '(';
			*(text + length + 1) = ')';
			exprText = text;
		}
	}
	scanCToken();
	readCType(&type);
	if (copy)
		dispose(copy);
	return type;
}
