/* target: ovr138 */
/* tdw: seg008_0000 */
/* td286: seg033 */
/* td286 bc30: seg034 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg009_0000 */
/* td bc30: ovr144 */
/* also at: 0FEE 1004 101A 1030 109B */
/* ASMPARSE.C: the scanner and the parser for expressions of the assembler. The parser goes down from an assignment through a
   level for each precedence to the operands, and builds the tree in nodeList. The operands of instructions are read here, too */
#include "TEXTS.H"
#include "EXPRASM.H"
#include "OVERLAYS.H"

#define LONGEST_STRING	64

/* by OP_. The entries with a blank are operators that the assembler does not have: the scanner has skipped blanks, so they never
   fit */
static operatorEntry operators[] = {
	{equalsText, OF_ASSIGN},
	{plusText, OF_UNARY},
	{minusText, OF_UNARY},
	{starText, OF_UNARY},
	{slashText, 0},
	{blankText, 0},
	{blankText, 0},
	{blankText, 0},
	{blankText, 0},
	{blankText, 0},
	{dotText, OF_POSTFIX},
	{openText, OF_POSTFIX},
	{closeText, 0},
	{openIndex, OF_POSTFIX},
	{closeIndex, 0},
	{colonText, 0},
	{commaText, 0},
	{hashText, 0},
	{0, 0}
};

/* the operators that are words, and what they are */
static char *wordOperators[] = {
	notText, modText, shlText, shrText, andText, orText, xorText, "eq", "ne", "lt", "le", "gt", "ge", 0
};
typedef struct {
	int op;
	char flags;			/* OF_ */
} operatorMeaning;
static operatorMeaning wordMeanings[] = {
	{OP_COMPLEMENT, OF_UNARY},
	{OP_REMAINDER, 0},
	{OP_SHIFT_LEFT, 0},
	{OP_SHIFT_RIGHT, 0},
	{OP_AND, 0},
	{OP_OR, 0},
	{OP_XOR, 0},
	{OP_EQUAL, 0},
	{OP_UNEQUAL, 0},
	{OP_LESS, 0},
	{OP_NOT_GREATER, 0},
	{OP_GREATER, 0},
	{OP_NOT_LESS, 0}
};

/* by AK_ */
char *sizeNames[] = {
	"st", byteText, wordText, dwordText, qwordText, tbyteText, "fword", pwordText, nearText, farWord, ptrWord, "$",
	"offset", "seg", 0
};

/* the operators before an operand. No token becomes one of the first two: the assembler's `low' and `high' are missing above */
static int byteOperators[2] = {OP_LO, OP_HI};
static int signs[2] = {OP_ADD, OP_SUBTRACT};
/* what operators can work on, for matchOperands() */
static int pointerOperators[8] = {
	OP_UNEQUAL, OP_EQUAL, OP_LESS, OP_GREATER, OP_NOT_LESS, OP_NOT_GREATER, OP_ADD, OP_SUBTRACT
};
/* the types of whole numbers with a sign and without, by their size */
static int integerTypes[2][3] = {{TYPE_CHAR, TYPE_INT, TYPE_LONG}, {TYPE_UCHAR, TYPE_UINT, TYPE_ULONG}};
static int integerOperators[6] = {OP_SHIFT_RIGHT, OP_SHIFT_LEFT, OP_AND, OP_OR, OP_XOR, OP_REMAINDER};
/* the operators between two operands, by level, for operatorLevel() */
static int products[5] = {OP_SHIFT_RIGHT, OP_SHIFT_LEFT, OP_MULTIPLY, OP_DIVIDE, OP_REMAINDER};
static int sums[2] = {OP_ADD, OP_SUBTRACT};
static int comparisons[6] = {OP_EQUAL, OP_UNEQUAL, OP_LESS, OP_GREATER, OP_NOT_GREATER, OP_NOT_LESS};
static int ands[1] = {OP_AND};
static int ors[2] = {OP_OR, OP_XOR};

#ifdef TD286				/* three names that have to fit another order of the variables there */
#define segmentNode nodeOfSegment
#define hasRadixR bitsOfReal
#define onlyType onlyWant
#endif
static int onlyType;			/* the text is a type and nothing else: near, far and ptr make pointers */
static char bracketDepth;		/* of [ ]: here a name stands for its address */
static char wantsAddress;		/* inside of a size, offset or seg: here, too */
static char hasRadixR;			/* the last number had an r behind it: it is the bits of a real */
static char segmentNode;		/* the operand before a colon, or NO_NODE */
static char inOperand;			/* of an instruction: there a size may stand before something without a type */
char wordsAreNames;
char usuallyDecimal;
address *dollarAt;
char dotWillDo;

static char near readExpression(void);

/* 1 when DIGIT is one of a number with BASE */
static int near pascal isDigitOf(char digit, char base)
{
	return digit >= 0 && digit < base;
}

/* reads a string into nameOfToken, up to QUOTE; a quote in it is written twice. One character is a TK_CHARACTER */
static void near pascal readString(char quote)
{
	char c;
	char *p = nameOfToken;

	tokenLength = 0;
	for (;;) {
		if ((c = *++exprText, c) == quote) {	/* match: Turbo C 2.01 reads c again here, and only with the comma */
			if (exprText[1] != quote) {
				exprText++;
				break;
			}
			*p++ = *++exprText;
		} else if (c && tokenLength < LONGEST_STRING)
			*p++ = c;
		else {
			noteMistakeOnce(ERROR_CHARACTER);
			break;
		}
		tokenLength = p - nameOfToken;
	}
	if (tokenLength == 1) {
		*(char *)&tokenNumber = nameOfToken[0];
		currentKind = TK_CHARACTER;
	} else {
		if (tokenLength == 0)
			noteMistakeOnce(ERROR_CHARACTER);
		currentKind = TK_STRING;
	}
}

/* reads the next token into currentKind and what belongs to it, and gives currentKind, too. The letter behind a number says its
   base: h, d, o or q, b; r is for the bits of a real. Without a letter it is hexadecimal, or decimal
   while usuallyDecimal is set.
   So the number is read twice: first up to the letter, to know the base, and then for its value */
int far scanAssemblerToken(void)
{
	int c;

	textOfStart = exprText = passBlanks(exprText);
	if ((c = *exprText) == 0)
		currentKind = TK_END;
	else if (isDigit(c) || c == '.' && isDigit(exprText[1]) && !unitsFirst) {
		char digit, previous, highest;
		char *start = exprText;
		union {
			unsigned char bytes[10];
			long n;
			extended all;
		} number;
		int base;
		int isWrong = 0;

		base = 0;
		hasRadixR = 0;
		setmem(&number, sizeof(number), 0);
		previous = digit = highest = 0;
		while (c) {
			if (c == '.') {
				if (base)
					isWrong = 1;
				base = 10;
				break;
			}
			previous = digit;
			digit = hexValue(c);
			if (!isDigit(c) && !isHexValue(digit)) {
				if (c == 'o' || c == 'O' || c == 'q' || c == 'Q' || c == 'h' || c == 'H' || c == 'r' || c == 'R')
					exprText++;
				break;
			}
			highest = larger(highest, previous);	/* the last one may be the letter b or d */
			exprText++;
			c = *exprText;
		}
		if (!isWrong && base != 10) {
			c = exprText[-1];
			if (c == 'd' || c == 'D' || usuallyDecimal && c != 'h' && c != 'H')
				isWrong = !isDigitOf(highest, base = 10);
			else if (c == 'o' || c == 'O' || c == 'q' || c == 'Q') {
				highest = larger(highest, previous);
				isWrong = !isDigitOf(highest, base = 8);
			} else if (c == 'b' || c == 'B')
				isWrong = !isDigitOf(highest, base = 2);
			else
				base = 16;
		}
		if (!isWrong) {
			for (c = *(exprText = start); c; c = *++exprText) {
				if (base == 10) {
					if (!isDigit(c)) {
						if (c == '.') {
							getReal(start);
							currentKind = TK_REAL;
							goto done;
						}
						if (c == 'd' || c == 'D')
							exprText++;
						break;
					}
					number.n = number.n * 10 + (c - '0');
				} else if (base == 16) {
					if (!appendHexDigit(number.bytes, c)) {
						if (c == 'h' || c == 'H')
							exprText++;
						else if (c == 'r' || c == 'R') {
							hasRadixR = 1;
							exprText++;
						}
						break;
					}
				} else if (base == 8) {
					if (!appendOctalDigit(number.bytes, c)) {
						/* bug (read, not run): a tab stands behind the last Q, so a number that ends in
						   Q leaves the letter for the next token */
						if (c == 'o' || c == 'O' || c == 'q' || c == 'Q\t')
							exprText++;
						break;
					}
				} else if (!appendBinaryDigit(number.bytes, c)) {
					if (c == 'b' || c == 'B')
						exprText++;
					break;
				}
			}
		}
		if (isWrong)
			syntaxError();
		tokenNumber.real = number.all;
		currentKind = TK_INTEGER;
	} else if (isNameStart(c)) {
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
		if ((operatorOfToken = findTextIgnoringCase(sizeNames, nameOfToken)) >= 0)
			currentKind = TK_KEYWORD;
		else if ((operatorOfToken = registerName()) >= 0)
			currentKind = TK_REGISTER;
		else if (!wordsAreNames && (operatorOfToken = findTextIgnoringCase(wordOperators, nameOfToken)) >= 0) {
			operatorMeaning *meaning = &wordMeanings[operatorOfToken];

			operatorOfToken = meaning->op;
			operatorFlags = meaning->flags;
			currentKind = TK_OPERATOR;
		} else {
			p = nameOfToken;
			adaptCase(p);
			currentKind = TK_NAME;
		}
	} else if (c == '"' || c == '\'')
		readString(c);
	else if (recognizeNextOperator(operators, COUNT(operators)))
		currentKind = TK_OPERATOR;
	else {
		if (c != ';' && c != ',')
			noteMistakeOnce(ERROR_UNKNOWN);
		currentKind = TK_END;
	}
done:
	if (currentKind == TK_NAME || currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX_END)
		dotWillDo = 0;			/* what follows is a member */
	else
		dotWillDo = 1;
	return currentKind;
}

/* makes P a far pointer to TYPE */
static void near pascal makeFarPointer(node *p, int type)
{
	typeBuffer t;

	setmem(&t, sizeof(t), 0);
	t.type.id = TID_FAR;
	t.type.size = 4;
	t.type.to = type;
	p->type = addType(&t);
	p->flags |= NF_UNSCALED;
}

/* when a segment was given, puts segment:offset above node NUMBER, which makes it a far pointer to TYPE. Gives the top */
static char near pascal withSegment(char number, int type)
{
	if (segmentNode != NO_NODE && expressionError == NO_ERROR) {
		number = makeNode(NK_OPERATOR, OP_COLON, type, segmentNode, number, 0);
		makeFarPointer(&nodeList[number], type);
	}
	return number;
}

/* a constant, a name, a register or an expression in brackets ( ).
   bug (read, not run): a number of more than 32 bits is a quad only when bits 32 to 47 are not all 0.
   bug (read, not run): 32767 fits into an int, too, but gets the type unsigned */
static char far readOperand(void)
{
	char number, n;
	node *p;

	number = makeNode(NK_OPERAND, 0, 0, NO_NODE, NO_NODE, 0);
	p = &nodeList[number];
	p->flags |= NF_UNSCALED;
	switch (currentKind) {
	case TK_END:
		noteMistakeOnce(ERROR_END);
		break;
	case TK_CHARACTER:
		p->type = TYPE_CHAR;
		p->v.real = tokenNumber.real;
		break;
	case TK_INTEGER:
		if (tokenNumber.w[4] || hasRadixR)
			p->type = TYPE_TBYTE;
		else if (tokenNumber.w[2])
			p->type = TYPE_QUAD;
		else
			p->type = tokenNumber.u >= 0x7FFF ? tokenNumber.u >= 0x10000 ? TYPE_LONG : TYPE_UINT : TYPE_INT;
		p->v.real = tokenNumber.real;
		if (tokenNumber.u < 0x10000)
			number = withSegment(number, TYPE_VOID);
		break;
	case TK_REAL:
		p->v.real = tokenNumber.real;
		p->type = TYPE_LONG_DOUBLE;
		break;
	case TK_NAME:
		p->at = evalAddress;
		p = &nodeList[number = readNameOrLineOperand(scanAssemblerToken, number)];
		if (expressionError == NO_ERROR && classOfType(p->type) != TC_FUNCTION
		    && (bracketDepth || wantsAddress || *exprText == '[')) {
			int type = makePointerTo(p->type, DATA_FAR);

			number = makeNode(NK_OPERATOR, OP_AND, type, NO_NODE, number, 0);
		}
		number = withSegment(number, p->type);
		break;
	case TK_KEYWORD:
		switch (operatorOfToken) {
		case AK_HERE:
			p->v.at = *dollarAt;
			makeFarPointer(p, TYPE_VOID);
			break;
		case AK_ST:
			n = 0;
			scanAssemblerToken();
			if (currentKind == TK_OPERATOR && operatorOfToken == OP_OPEN) {
				scanAssemblerToken();
				n = *(char *)&tokenNumber;
				if (!(currentKind == TK_INTEGER && tokenNumber.u <= 7
				    && (scanAssemblerToken(), currentKind == TK_OPERATOR && operatorOfToken == OP_CLOSE)))
					noteMistakeOnce(ERROR_SYNTAX);
				scanAssemblerToken();
			}
			p->at.segment = _DS;
			p->flags = NF_REGISTER | NF_OWN;
			p->op = n;
			p->at.offset = (unsigned)&((extended *)savedFpu.registers)[n];
			p->type = TYPE_LONG_DOUBLE;
			return number;
		default:
			noteMistakeOnce(ERROR_KEYWORD);
		}
		break;
	case TK_REGISTER:
		useRegister(p, operatorOfToken);
		number = withSegment(number, TYPE_VOID);
		break;
	case TK_OPERATOR:
		if (operatorOfToken == OP_MODULE || operatorOfToken == OP_DOT) {
			number = readNameOrLineOperand(scanAssemblerToken, number);
			break;
		}
		if (operatorOfToken == OP_OPEN) {
			char segment = segmentNode;

			segmentNode = NO_NODE;
			treeSize--;		/* it is not needed */
			scanAssemblerToken();
			number = readExpression();
			if (!(currentKind == TK_OPERATOR && operatorOfToken == OP_CLOSE))
				noteMistakeOnce(ERROR_NO_CLOSE);
			segmentNode = segment;
			number = withSegment(number, TYPE_VOID);
			break;
		}
		/* fall through */
	default:				/* also for another operator */
		syntaxError();
	}
	scanAssemblerToken();
	return number;
}

/* [address], or an operand with [index] behind it any number of times: what is at the sum of all. A number in the brackets is
   an offset; with a segment before it, it is a far pointer.
   bug (read, not run): bracketDepth is not counted down again behind an index, only behind brackets that stand alone. So after
   a[bx] each name in the rest of the expression stands for its address */
static char near bracketLevel(void)
{
	char number, segment;
	int hasBrackets = 0;

	segment = segmentNode;
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX) {
		segmentNode = NO_NODE;
		bracketDepth++;
		scanAssemblerToken();
		number = readExpression();
		if (currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX_END) {
			hasBrackets = 1;
			scanAssemblerToken();
		} else
			noteMistakeOnce(ERROR_NO_INDEX_END);
		bracketDepth--;
	} else
		number = followReference(readOperand());
	while (currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX) {
		char index;

		bracketDepth++;
		scanAssemblerToken();
		index = readExpression();
		if (currentKind == TK_OPERATOR && operatorOfToken == OP_INDEX_END) {
			number = makeNode(NK_OPERATOR, OP_ADD, nodeList[number].type, number, index, 0);
			hasBrackets = 1;
			scanAssemblerToken();
		} else
			noteMistakeOnce(ERROR_NO_INDEX_END);
	}
	if (hasBrackets && expressionError == NO_ERROR) {
		node old;

		if (segmentNode == NO_NODE)
			segmentNode = segment;
		if (classOfType(nodeList[number].type) == TC_INTEGER) {
			if (segmentNode == NO_NODE) {
				typeBuffer t;

				setmem(&t, sizeof(t), 0);
				if (typeSize(nodeList[number].type) == 4) {
					t.type.id = TID_FAR;
					t.type.size = 4;
				} else {
					t.type.id = TID_NEAR;
					t.type.size = 2;
				}
				t.type.to = TYPE_VOID;
				number = makeNode(NK_CAST, 0, addType(&t), NO_NODE, number, 0);
				nodeList[number].flags |= NF_UNSCALED;
			} else
				number = withSegment(number, TYPE_VOID);
		}
		old = nodeList[number];
		followPointer(&old);
		number = makeNode(NK_OPERATOR, OP_MULTIPLY, old.type, NO_NODE, number, 0);
		nodeList[number].flags &= ~NF_OWN;
		nodeList[number].flags |= NF_UNSCALED | NF_UNKNOWN | NF_MEMORY;
	}
	segmentNode = segment;
	return number;
}

/* low and high; but the scanner does not know these words */
static char near byteLevel(void)
{
	char number;
#ifndef TD286
	node old;
#endif

	if (currentKind == TK_OPERATOR && isOneOf(operatorOfToken, byteOperators, COUNT(byteOperators))) {
		char op, right;
#ifdef TD286
		node old;
#endif
		int type;

		op = operatorOfToken;
		scanAssemblerToken();
		old = nodeList[right = byteLevel()];
		type = old.type;
		number = makeNode(NK_OPERATOR, op, type, NO_NODE, right, 0);
	} else
		number = bracketLevel();
	return number;
}

/* + and - before an operand */
static char near signLevel(void)
{
	char number;

	if (currentKind == TK_OPERATOR && isOneOf(operatorOfToken, signs, COUNT(signs))) {
		char op, right;
		node old;
		int type;

		op = operatorOfToken;
		scanAssemblerToken();
		old = nodeList[right = signLevel()];
		type = old.type;
		number = makeNode(NK_OPERATOR, op, type, NO_NODE, right, 0);
	} else
		number = byteLevel();
	return number;
}

/* an operand and the members behind dots. In brackets, or behind a size or offset, a member stands for its address, too */
static char near memberLevel(void)
{
	char number;
	node old;
	node *p;

	number = signLevel();
	p = &nodeList[number];
	old = *p;
	while (currentKind == TK_OPERATOR && operatorOfToken == OP_DOT && expressionError == NO_ERROR) {
		unsigned offset, mask;

		scanAssemblerToken();
		if (wantsAddress || bracketDepth) {
			old = nodeList[number];
			followPointer(&old);
			number = makeNode(NK_OPERATOR, OP_MULTIPLY, old.type, NO_NODE, number, 0);
			p = &nodeList[number];
			p->flags &= ~NF_OWN;
			p->flags |= NF_UNSCALED | NF_MEMORY;
		}
		if (classOfType(p->type) != TC_STRUCT && !onlyParse)
			noteMistakeOnce(ERROR_NOT_STRUCT);
		else {
			char bits, object;

			object = number;
			activeNode = &object;
			if (currentKind == TK_NAME
			    && (onlyParse || (old.type = findMemberByName(p->type, nameOfToken, &offset, &mask, &bits)) != 0)) {
				number = makeNode(NK_OPERATOR, OP_DOT, old.type, object, NO_NODE, 0);
				p = &nodeList[number];
				p->at.offset = offset;
				if ((p->v.bits[1] = mask) != 0)
					p->flags |= NF_BITS;
				else
					p->flags |= NF_MEMORY;
				setMemberFlags(p, bits);
				p->flags |= NF_UNSCALED;
				takeRoomForKind(p, typeKind(p->type));
				if (wantsAddress || bracketDepth) {
					int type = makePointerTo(p->type, DATA_FAR);

					number = makeNode(NK_OPERATOR, OP_AND, type, NO_NODE, number, 0);
					nodeList[number].flags |= NF_UNSCALED;
				}
			} else
				noteMistakeOnce(ERROR_NOT_MEMBER);
		}
		scanAssemblerToken();
		number = followReference(number);
	}
	return number;
}

/* 1 when an operand of OP may be a pointer */
static int near pascal takesPointer(int op)
{
	return isOneOf(op, pointerOperators, COUNT(pointerOperators));
}

/* the type of whole numbers that have SIZE bytes, or 0 when that is 0 */
static int near pascal integerTypeOf(int size, int isUnsigned)
{
	int type = 0;

	if (size) {
		if (size-- > 2)
			size = 2;
		type = integerTypes[isUnsigned][size];
	}
	return type;
}

/* looks whether OP takes the nodes *LEFT and *RIGHT, and puts casts above them: to long double when one of them is real,
   and to the larger one of two whole numbers */
static void near pascal matchOperands(char *left, char *right, char op)
{
	if (!onlyParse) {
		node *l = &nodeList[*left], *r = &nodeList[*right];
		int leftClass = classOfType(l->type), rightClass = classOfType(r->type);
		char isArithmetic, isInteger, isComparison;

		isArithmetic = isOneOf(op, arithmeticOperators, COUNT(arithmeticOperators));
		isInteger = isComparison = 0;
		if (!isArithmetic && (isInteger = isOneOf(op, integerOperators, COUNT(integerOperators))) == 0)
			isComparison = makesComparisonResult(op);
		if (leftClass == TC_REAL || rightClass == TC_REAL) {
			if (isArithmetic || isComparison) {
				if (leftClass != TC_REAL)
					*left = makeNode(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *left, 0);
				if (rightClass != TC_REAL)
					*right = makeNode(NK_CAST, 0, TYPE_LONG_DOUBLE, NO_NODE, *right, 0);
			}
			if (isInteger)
				wrongOperandType();
		} else if (leftClass == TC_INTEGER && rightClass == TC_INTEGER && (isInteger || isArithmetic || isComparison)) {
			int leftSize = typeSize(l->type), rightSize = typeSize(r->type);
			char isUnsigned = isUnsignedType(l->type) || isUnsignedType(r->type);

			if (leftSize != rightSize) {
				int type = integerTypeOf(larger(leftSize, rightSize), isUnsigned);

				*left = makeNode(NK_CAST, 0, type, NO_NODE, *left, 0);
				*right = makeNode(NK_CAST, 0, type, NO_NODE, *right, 0);
			}
		} else if (leftClass == TC_POINTER || leftClass == TC_ARRAY || rightClass == TC_POINTER || rightClass == TC_ARRAY) {
			if (!takesPointer(op))
				noteMistakeOnce(ERROR_WITH_POINTER);
		} else
			wrongOperandType();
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
		scanAssemblerToken();
		right = operand();
		matchOperands(&left, &right, op);
		left = makeNode(NK_OPERATOR, op, nodeList[left].type, left, right, 0);
	}
	return left;
}

/* the levels of the operators with two operands: each one calls the next for its operands */
static char near productLevel(void)
{
	return operatorLevel(memberLevel, products, COUNT(products));
}

static char near sumLevel(void)
{
	return operatorLevel(productLevel, sums, COUNT(sums));
}

static char near comparisonLevel(void)
{
	return operatorLevel(sumLevel, comparisons, COUNT(comparisons));
}

/* not, before an operand */
static char near notLevel(void)
{
	char number;

	if (currentKind == TK_OPERATOR && operatorOfToken == OP_COMPLEMENT) {
		char op, right;
		node old;
		int type;

		op = operatorOfToken;
		scanAssemblerToken();
		old = nodeList[right = notLevel()];
		type = old.type;
		number = makeNode(NK_OPERATOR, op, type, NO_NODE, right, 0);
	} else
		number = comparisonLevel();
	return number;
}

static char near andLevel(void)
{
	return operatorLevel(notLevel, ands, COUNT(ands));
}

static char near orLevel(void)
{
	return operatorLevel(andLevel, ors, COUNT(ors));
}

/* segment:offset. The segment is kept in segmentNode, and withSegment() puts it above the operands behind it */
static char near segmentLevel(void)
{
	char number;

	number = orLevel();
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_COLON) {
		segmentNode = number;
		scanAssemblerToken();
		number = segmentLevel();
	}
	return number;
}

/* reads the name of a type or a size, and a ptr behind it. *TYPE becomes UNKNOWN_TYPE for another name or keyword
   (0 for a keyword while onlyType is set), and stays as it is for another token */
static void near pascal readAssemblerType(int *type)
{
	typeBuffer t;

	if (currentKind == TK_NAME) {
		if ((*type = lookForTypeName(nameOfToken, &evalAddress)) == 0)
			*type = lookByTagName(nameOfToken, &evalAddress);
		if (*type)
			scanAssemblerToken();
		else
			*type = UNKNOWN_TYPE;
	} else if (currentKind == TK_KEYWORD) {
		switch (operatorOfToken) {
		case AK_BYTE:
			*type = TYPE_CHAR;
			break;
		case AK_WORD:
		case AK_NEAR:
			*type = TYPE_INT;
			break;
		case AK_DWORD:
		case AK_FAR:
			*type = TYPE_LONG;
			break;
		case AK_QWORD:
			*type = TYPE_QUAD;
			break;
		case AK_FWORD:
		case AK_PWORD:
			setmem(&t, sizeof(t), 0);
			t.type.size = 6;
			t.type.id = TID_PWORD;
			*type = addType(&t);
			break;
		case AK_TBYTE:
			*type = TYPE_TBYTE;
			break;
		default:
			if (onlyType)
				*type = 0;
			else {
				*type = UNKNOWN_TYPE;
				return;
			}
		}
		scanAssemblerToken();
	}
	if (currentKind == TK_KEYWORD && operatorOfToken == AK_PTR) {
		if (onlyType) {
			setmem(&t, sizeof(t), 0);
			chooseModel(&t, *type == TYPE_INT ? DATA_NEAR : DATA_FAR);	/* near ptr, or far ptr */
			t.type.to = *type;
			*type = addType(&t);
		}
		scanAssemblerToken();
	}
}

/* a size or type before an operand, with or without ptr: the operand becomes a pointer to that type */
static char near sizeLevel(void)
{
	char number;
	int type = UNKNOWN_TYPE;

	readAssemblerType(&type);
	if (type != UNKNOWN_TYPE) {
		typeBuffer t;

		wantsAddress++;
		number = segmentLevel();
		wantsAddress--;
		setmem(&t, sizeof(t), 0);
		t.type.to = type;
		if (segmentNode == NO_NODE && !(nodeList[number].flags & NF_MEMORY)) {
			t.type.size = 2;
			t.type.id = TID_NEAR;
		} else {
			t.type.size = 4;
			t.type.id = TID_FAR;
			number = withSegment(number, type);
		}
		if (nodeList[number].type == TYPE_VOID && !inOperand)
			noteMistakeOnce(ERROR_CAST);
		number = makeNode(NK_CAST, 0, addType(&t), NO_NODE, number, 0);
		nodeList[number].flags |= NF_UNSCALED;
		return number;
	}
	return segmentLevel();
}

/* offset and seg */
static char near offsetLevel(void)
{
	char number;

	if (currentKind == TK_KEYWORD && (operatorOfToken == AK_OFFSET || operatorOfToken == AK_SEG)) {
#if defined(BC30) && !defined(TD286)
		int word;
		char segment;

		segment = segmentNode;
		word = operatorOfToken;
#else
		char segment = segmentNode;
		int word = operatorOfToken;

#endif
		wantsAddress++;
		scanAssemblerToken();
		number = makeNode(NK_OPERATOR, word == AK_SEG ? OP_SEG : OP_OFS, TYPE_UINT, NO_NODE, sizeLevel(), 0);
		segmentNode = segment;
		number = withSegment(number, TYPE_VOID);
		wantsAddress--;
	} else
		number = sizeLevel();
	return number;
}

/* node *NUMBER is to be assigned to node TARGET: numbers and pointers of another type get a cast. Whole structures and arrays
   cannot be assigned.
   bug (read, not run): a bracket is in the wrong place, so typeKind() gets the result of the comparison: 0 or 1. That is true
   for every value but one whose type has the number that TID_ARRAY has as a kind. So structures and all others get a cast, too,
   and no message */
void far pascal adaptAsmValue(char target, char *number)
{
	node *to = &nodeList[target];
	node *from;
	int toClass;
	int class;

	if (isMemory(to) && !onlyParse) {
		from = &nodeList[*number];
		toClass = classOfType(to->type);
		class = classOfType(from->type);
		if (to->type != from->type) {
			if ((toClass == TC_REAL || toClass == TC_INTEGER || toClass == TC_POINTER)
			    && (class == TC_REAL || class == TC_INTEGER || class == TC_POINTER || typeKind(from->type == TID_ARRAY)))
				*number = makeNode(NK_CAST, 0, to->type, NO_NODE, *number, 0);
			else
				wrongOperandType();
		} else if (toClass == TC_ARRAY || toClass == TC_STRUCT || toClass == TC_OTHER)
			wrongOperandType();
	}
}

/* an expression with its assignments.
   bug (read, not run): a = anywhere in the rest of the text, in a string too, makes it an assignment, and one that is not at
   the end of the first operand is a syntax error */
static char near readExpression(void)
{
	if (strchr(exprText, '=')) {
		int target;

		target = memberLevel();
		if (currentKind == TK_OPERATOR && operatorFlags & OF_ASSIGN) {
			char value;

			if (changesForbidden) {
				noteMistakeOnce(ERROR_CHANGES);
				return 0;
			}
			scanAssemblerToken();
			value = readExpression();
			if (expressionError == NO_ERROR) {
				adaptAsmValue(target, &value);
				target = makeNode(NK_OPERATOR, OP_ASSIGN, nodeList[target].type, target, value, 0);
			}
			return target;
		}
		syntaxError();
		return 0;
	}
	return offsetLevel();
}

/* gets the scanner and the parser ready for TEXT */
void far pascal startAssemblerText(char *text)
{
	exprText = text;
	nextOwnType = parserTypes;
	expressionError = NO_ERROR;
	bracketDepth = wantsAddress = 0;
	dotWillDo = 1;
}

/* the tree from the current token on, to the end of the text or a comma */
static char far readWholeTree(void)
{
	char number;

	segmentNode = NO_NODE;
	treeSize = 0;
	number = readExpression();
	if (currentKind != TK_END && !(currentKind == TK_OPERATOR && operatorOfToken == OP_COMMA))
		noteMistakeOnce(ERROR_EXTRA);
	return number;
}

/* the tree for an operand of an instruction, from the current token on. Gives the number of its top */
char far parseInstructionOperand(void)
{
	char number;

	evalAddress = *dollarAt;
	codeToStubSegment(&evalAddress);
	noteContext();
	localsOfFrame = 0;
	frameAddress = 0;
	inOperand = 1;
	startAssemblerText(exprText);
	number = readWholeTree();
	inOperand = 0;
	return number;
}

/* the tree for the expression TEXT; $ is where the program stands. Gives the number of its top */
char far pascal translateAssemblerText(char *text)
{
	startAssemblerText(text);
	dollarAt = &programCounter;
	scanAssemblerToken();
	return readWholeTree();
}

/* the scanner, for textToBytes() and the assembler */
tokenReader far assemblerTokenReader(void)
{
	return scanAssemblerToken;
}

/* reads the name of a type at exprText. Gives the type, or UNKNOWN_TYPE */
int far typeInAssembler(void)
{
	int type = UNKNOWN_TYPE;

	scanAssemblerToken();
	onlyType = 1;
	readAssemblerType(&type);
	onlyType = 0;
	return type;
}
