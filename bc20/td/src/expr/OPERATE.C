/* target: ovr082 */
/* tdw: seg029_0000 */
/* td286: seg097 */
/* td286 bc30: seg101 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg037_0000 */
/* td bc30: ovr084 */
/* OPERATE.C: what the operators in an expression do with the values of their nodes */
#include "PRIVATE.H"
#if defined(BC30) && !defined(TD286)	/* match: declared before the headers, for their order in memory */
char newPointer;
PRIVATE char postIncrement;
PRIVATE char pendingNode;	/* the operand */
PRIVATE char pendingFlags;	/* its NF_ */
PRIVATE char skipDepth;
#endif
#include "EXPRPAS.H"
#include "FPUWIN.H"

/* variables that the headers declare */
#if defined(BC30) && !defined(TD286)
PRIVATE address currentObject;
PRIVATE int currentClass;
#else
PRIVATE char skipDepth;
PRIVATE char postIncrement;
static char pendingNode;	/* the operand */
static char pendingFlags;	/* its NF_ */
PRIVATE address currentObject;
#ifdef BC30
char newPointer;
#endif
PRIVATE int currentClass;
#endif

#define SIGN_BIT	0x8000		/* in the last word of a long double */

/* the sign of the long double at R, which the 286 version reaches through a far pointer */
#if defined(TD286) || defined(BC30) && !defined(INSTALLER)
#define IS_NEGATIVE(r)	(((unsigned far *)(r))[4] & SIGN_BIT)
#define CHANGE_SIGN(r)	(((unsigned far *)(r))[4] ^= SIGN_BIT)
#define CLEAR_SIGN(r)	(((unsigned far *)(r))[4] &= ~SIGN_BIT)
#else
#define IS_NEGATIVE(r)	((r)->w[4] & SIGN_BIT)
#define CHANGE_SIGN(r)	((r)->w[4] = (r)->w[4] ^ SIGN_BIT)
#define CLEAR_SIGN(r)	((r)->w[4] = (r)->w[4] & ~SIGN_BIT)
#endif
#define VALUE_FLAGS	(NF_MEMORY | NF_REGISTER | NF_BITS | NF_OWN)

static extended half = {0, 0, 0, 0x8000, 0x3FFE};		/* 0.5 */

/* what an operator between two operands works on, by the TC_ of both */
#define WITH_NONE	0
static char combinations[TC_NONE - 1][TC_NONE - 1] = {
	{WITH_INTEGERS, WITH_REALS, WITH_OFFSET, WITH_OFFSET, 0, 0, WITH_SET, 0},
	{WITH_REALS, WITH_REALS, 0, 0, 0, 0, 0, 0},
	{WITH_OFFSET, 0, WITH_POINTERS, WITH_POINTERS, 0, 0, 0, 0},
	{WITH_OFFSET, 0, WITH_POINTERS, WITH_POINTERS, 0, WITH_POINTERS, 0, 0},
	{0, 0, 0, 0, 0, 0, 0, 0},
	{0, 0, 0, WITH_POINTERS, 0, 0, 0, 0},
	{0, 0, 0, 0, 0, 0, 0, 0},
	{0, 0, 0, 0, 0, 0, WITH_SET, WITH_CHOICES}
};

/* 1 when P can be changed: it is in memory or in a register. 0 after an error */
int far pascal isMemory(node *p)
{
	if (p->flags & (NF_MEMORY | NF_REGISTER | NF_BITS))
		return 1;
	noteMistakeOnce(ERROR_NOT_IN_MEMORY);
	return 0;
}

/* P is the result of a comparison or of && and ||, or the difference of two pointers: an int */
static void near pascal makeInt(node *p)
{
	p->kind = NK_OPERAND;
	p->type = TYPE_INT;
}

#if defined(TDW) || defined(TD286)
#define CALL_PART	1
#include "CALLNODE.C"
#undef CALL_PART
#endif

/* puts the value of P into the program, where P has it from. A register of the coprocessor is marked as used */
static void near pascal storeNode(node *p)
{
	union {
		extended real;
		char *space;
	} x;
	int kind;

	if (p->flags & NF_BITS) {
		writeBitField(p->v.w[2], p->v.w[0], &p->at);
		p->v.i[0] = extractBitFieldValue(p->v.w[2], readWord(&p->at), p->type);
	} else {
		storeReal(&p->v.real, &x, kind = typeKind(p->type));
		if (kind == TID_SET)
			putSetBack(p, x.space);
		else if (kind == TID_PSTR)
			writeBlock(x.space, &p->at, typeSize(p->type));
		else
			writeMemoryOrRegisters(&x, &p->at, p->flags & NF_OWN, typeSize(p->type));
	}
	if (p->type == TYPE_LONG_DOUBLE && p->flags & NF_OWN)
		setTag(p->op, 1);
	programChanged();
}

/* the same, but the program is not changed while an expression is only parsed */
static void near pascal storeUnlessParsing(node *p)
{
	if (!onlyParse)
		storeNode(p);
}

/* how many bytes further the pointer P leads when 1 is added to it */
int far pascal unitForPointer(node *p)
{
	if (p->flags & NF_UNSCALED)
		return 1;
	return typeSize(findTarget(p->type, 0, p->flags & NF_OWN));
}

/* 1 for the kinds of truth values of Pascal */
static int near pascal isBoolean(int kind)
{
#ifdef TD286
	return kind == TID_BOOL;
#else
	return kind == TID_BOOL || kind == TID_WORD_BOOL || kind == TID_LONG_BOOL;
#endif
}

/* works out the operator NUMBER, which has only an operand on the right */
void far pascal doUnaryOperation(char number)
{
	node *q, *p;
	char op, keepsPlace;

	p = &nodeList[number];
	q = &nodeList[p->right];
	op = p->op;
	keepsPlace = 0;
	if (op == OP_SIZEOF) {
		if (typeKind(q->type) == TID_CLASS)
			q->v.n = (unsigned)trueSize(q->type, &q->at);
		else
			q->v.n = typeSize(q->type);
		p->type = TYPE_UINT;
	} else {
		char step = 1;
		int class;

		switch (class = classOfType(q->type)) {
		case TC_INTEGER:
			switch (op) {
			case OP_SUCC:
			case OP_PRED:
				stepValue(q, op);
				break;
			case OP_ADD:
			case OP_ROUND:
			case OP_TRUNC:
				break;
			case OP_ABS:
				if (q->v.n >= 0)
					break;
				/* fall through */
			case OP_SUBTRACT:
				switch (typeKind(q->type)) {
				case TID_UCHAR:
					q->v.n = -q->v.i[0];
					p->type = TYPE_INT;
					break;
				case TID_UINT:
				case TID_ULONG:
					q->v.n = -q->v.n;
					p->type = TYPE_LONG;
					break;
				case TID_SCHAR:
					q->v.n = -q->v.c[0];
					break;
				case TID_SINT:
					q->v.n = -q->v.i[0];
					break;
				default:
					q->v.n = -q->v.n;
					break;
				}
				break;
			case OP_COMPLEMENT:
				switch (typeKind(q->type)) {
				case TID_UCHAR:
					q->v.n = ~(unsigned char)q->v.c[0];
					break;
				case TID_UINT:
					q->v.n = ~q->v.w[0];
					break;
				default:
					q->v.n = ~q->v.n;
					break;
				}
				break;
			case OP_NOT:
				q->v.n = !q->v.n;
				break;
			case OP_DECREMENT:
				step = -1;
				/* fall through */
			case OP_INCREMENT:
				if (isMemory(q)) {
					q->v.n += step;
					storeUnlessParsing(q);
				}
				break;
			case OP_LO:
				q->v.n = (unsigned char)q->v.c[0];
				break;
			case OP_HI:
				q->v.n = (unsigned char)(q->v.w[0] >> 8);
				break;
			case OP_SWAP: {
				unsigned swapped;

				swapped = ((unsigned char)q->v.c[0] << 8) + (unsigned char)(q->v.w[0] >> 8);
				q->v.n = swapped;
			}
				break;
			case OP_AND:
				if (takeAddressOfOperand(q, p->type))
					break;
				/* fall through */
			default:
				noteMistakeOnce(ERROR_WITH_INTEGER);
				break;
			}
			break;
		case TC_REAL:
			switch (op) {
			case OP_ADD:
				break;
			case OP_SUBTRACT:
				CHANGE_SIGN(&q->v);
				break;
			case OP_ABS:
				CLEAR_SIGN(&q->v);
				break;
			case OP_ROUND:
				if (IS_NEGATIVE(&q->v))
					subtractExtended(&q->v.real, &half);
				else
					addExtended(&q->v.real, &half);
				/* fall through */
			case OP_TRUNC:
				q->v.n = extendedToLong(&q->v.real);
				break;
			case OP_DECREMENT:
				step = -1;
				/* fall through */
			case OP_INCREMENT:
				if (isMemory(q)) {
					extended x;

					longToExtended(step, &x);
					addExtended(&q->v.real, &x);
					storeUnlessParsing(q);
				}
				break;
			case OP_AND:
				if (takeAddressOfOperand(q, p->type))
					break;
				/* fall through */
			default:
				noteMistakeOnce(ERROR_WITH_REAL);
				break;
			}
			break;
		case TC_ARRAY:
			switch (op) {
			case OP_AND:
				takeAddressOfOperand(q, p->type);
				break;
			case OP_MULTIPLY:
				if (!followPointer(q))
					noteMistakeOnce(ERROR_WITH_ARRAY);
				keepsPlace = 1;
				loadNodeValue(q, 1);
				/* bug (read, not run): the value that was just read is lost. With a pointer, below, the order
				   is right */
				q->v.n = p->v.n;
				break;
			case OP_LENGTH:
				if (typeKind(q->type) == TID_PSTR) {
					if (q->flags & NF_MEMORY)
						loadNodeValue(q, 1);
					q->v.n = *(unsigned char *)q->v.space;
					q->type = TYPE_INT;
					break;
				}
				/* fall through */
			default:
				syntaxError();
				break;
			}
			break;
		case TC_POINTER:
			switch (op) {
			case OP_INCREMENT:
				q->v.w[0] += unitForPointer(q);
				storeUnlessParsing(q);
				break;
			case OP_DECREMENT:
				q->v.w[0] -= unitForPointer(q);
				storeUnlessParsing(q);
				break;
			case OP_MULTIPLY:
				if (!followPointer(q))
					noteMistakeOnce(ERROR_WITH_ARRAY);
				keepsPlace = 1;
				q->v.n = p->v.n;
				loadNodeValue(q, 1);
				break;
			case OP_NOT:
				q->v.n = !nodeIsTrue(q);
				break;
			case OP_SEG:
				q->v.n = q->v.w[1];
				break;
			case OP_OFS:
				q->v.n = q->v.w[0];
				break;
			case OP_AND:
				if (takeAddressOfOperand(q, p->type))
					break;
				/* fall through */
			default:
				noteMistakeOnce(ERROR_WITH_POINTER);
				break;
			}
			break;
		case TC_FUNCTION:
			if (op == OP_AND && typeKind(q->type) != TID_SPECIAL || op == OP_MULTIPLY) {
				p->type = q->type;
				q->v.at = q->at;
			} else
				noteMistakeOnce(ERROR_WITH_POINTER);
			break;
		case TC_CHOICE:
			switch (op) {
			case OP_AND:
				if (takeAddressOfOperand(q, p->type))
					break;
				noteMistakeOnce(ERROR_WITH_INTEGER);
				break;
			case OP_SUCC:
			case OP_PRED:
				stepValue(q, op);
				break;
			case OP_COMPLEMENT:
			case OP_NOT:
				if (isBoolean(typeKind(q->type)))
					q->v.n = !nodeIsTrue(q);
				else
					noteMistakeOnce(ERROR_WITH_INTEGER);
				break;
			case OP_LENGTH:
				if (q->type == TYPE_PCHAR) {
					q->v.n = 1;
					q->type = TYPE_INT;
					break;
				}
				/* fall through */
			default:
				noteMistakeOnce(ERROR_WITH_INTEGER);
				break;
			}
			break;
		case TC_STRUCT:
		case TC_SET:
		case TC_OTHER:
		case TC_NONE:
			if (op == OP_AND && takeAddressOfOperand(q, p->type))
				break;
			if (class == TC_STRUCT)
				noteMistakeOnce(ERROR_WITH_STRUCT);
			else if (class == TC_SET)
				noteMistakeOnce(ERROR_WITH_SET);
			else
				noteMistakeOnce(ERROR_NO_TYPE);
			break;
		}
	}
	if (!keepsPlace)
		q->flags &= ~VALUE_FLAGS;
	else
		q->flags = p->flags;
	q->type = p->type;
	*p = *q;
}

/* a variable without a type is taken as a word */
void far pascal loadWordValue(node *p)
{
	if (p->type == TYPE_VOID && p->flags & NF_MEMORY) {
		p->type = TYPE_UINT;
		loadNodeValue(p, 0);
	}
}

/* P is an array: makes it a pointer to the first element */
void far pascal arrayToPointer(node *p)
{
	typeRecord far *t;
	int kind;
	typeBuffer own;

	t = typeNumbered(p->type);
	kind = programModelType();
	if (kind == DATA_NEAR && p->at.segment != programDs)
		kind = DATA_FAR;
	setmem(&own, sizeof(own), 0);
	chooseModel(&own, kind);
	switch (t->id) {
	case TID_ARRAY:
	case TID_PARRAY:
		own.type.to = t->to;
		p->v.at = p->at;
		break;
	case TID_PSTR:
		own.type.to = TYPE_PCHAR;
		p->v.at = p->at;
		break;
	}
	p->type = addType(&own);
	if (p->flags & NF_MEMORY)
		p->flags = p->flags & ~(NF_MEMORY | NF_REGISTER | NF_OWN);
}

/* works out the operator NUMBER between two operands */
void far pascal applyTwoOperands(char number)
{
	node *q, *r;
	node *p;
	int left, right;
	int op;
	char withOffset;

	q = &nodeList[nodeList[number].left];
	r = &nodeList[nodeList[number].right];
	p = &nodeList[number];
	op = p->op;
	withOffset = 0;
	if (op == OP_COLON && p->flags & NF_UNSCALED) {
		loadWordValue(q);
		loadWordValue(r);
	}
	left = classOfType(q->type);
	right = classOfType(r->type);
	if (!bothKnownTypes(left, right))
		return;
	if (op == OP_COLON) {
		if (combinations[left][right] == WITH_INTEGERS || combinations[left][right] == WITH_OFFSET
		    || combinations[left][right] == WITH_POINTERS) {
			r->v.w[0] = r->v.w[0];
			r->v.w[1] = q->v.w[0];
			r->flags = 0;
			r->type = p->type;
			q = r;
		} else
			wrongOperandType();
	} else {
		switch (combinations[left][right]) {
		case WITH_REALS:
			switch (op) {
			case OP_ADD:
				addExtended(&q->v.real, &r->v.real);
				break;
			case OP_SUBTRACT:
				subtractExtended(&q->v.real, &r->v.real);
				break;
			case OP_MULTIPLY:
				multiplyExtended(&q->v.real, &r->v.real);
				break;
			case OP_DIVIDE:
				divideExtended(&q->v.real, &r->v.real);
				break;
			case OP_UNEQUAL:
				q->v.n = compareExtended(&q->v.real, &r->v.real) ? 1 : 0;
				break;
			case OP_EQUAL:
				q->v.n = compareExtended(&q->v.real, &r->v.real) == 0 ? 1 : 0;
				break;
			case OP_LESS:
				q->v.n = compareExtended(&q->v.real, &r->v.real) < 0 ? 1 : 0;
				break;
			case OP_GREATER:
				q->v.n = compareExtended(&q->v.real, &r->v.real) > 0 ? 1 : 0;
				break;
			case OP_NOT_LESS:
				q->v.n = compareExtended(&q->v.real, &r->v.real) >= 0 ? 1 : 0;
				break;
			case OP_NOT_GREATER:
				q->v.n = compareExtended(&q->v.real, &r->v.real) <= 0 ? 1 : 0;
				break;
			default:
				wrongOperandType();
				break;
			}
			if (makesComparisonResult(op)) {
				q->v.n = q->v.n ? -1 : 0;
				makeInt(q);
			}
			break;
		case WITH_INTEGERS:
			if (makesComparisonResult(op))
				compareLongs(q, r, op, isUnsignedType(q->type));
			else
				switch (op) {
				case OP_ADD:
					q->v.n += r->v.n;
					break;
				case OP_SUBTRACT:
					q->v.n -= r->v.n;
					break;
				case OP_MULTIPLY:
					q->v.n *= r->v.n;
					break;
				/* bug (read, not run): numbers of the type unsigned long are divided, and shifted to the right, as
				   if they had a sign: with ul = 4000000000, ul / 2 gives 4147483648 */
				case OP_DIVIDE:
				case OP_DIV:
					if (r->v.n == 0) {
						noteMistakeOnce(ERROR_DIVIDE);
						break;
					} else
						q->v.n /= r->v.n;
					break;
				case OP_REMAINDER:
					if (r->v.n == 0) {
						noteMistakeOnce(ERROR_DIVIDE);
						break;
					} else
						q->v.n %= r->v.n;
					break;
				case OP_AND:
					q->v.n &= r->v.n;
					break;
				case OP_OR:
					q->v.n |= r->v.n;
					break;
				case OP_XOR:
					q->v.n ^= r->v.n;
					break;
				case OP_EQV:
					q->v.n = ~(q->v.n ^ r->v.n);
					break;
				case OP_IMP:
					q->v.n = ~q->v.n | r->v.n;
					break;
				case OP_SHIFT_LEFT:
					q->v.n <<= r->v.n;
					break;
				case OP_SHIFT_RIGHT:
					q->v.n >>= r->v.n;
					break;
				}
			break;
		case WITH_OFFSET:
			withOffset = 1;
			/* fall through */
		case WITH_POINTERS: {
			int segments, offsets;		/* below 0, 0 or above it, as the segments and offsets compare */
			int unit;
			long apart;

			if (left == TC_ARRAY)
				arrayToPointer(q);
			if (right == TC_ARRAY)
				arrayToPointer(r);
			if (left == TC_FUNCTION)
				q->v.at = q->at;
			if (right == TC_FUNCTION)
				r->v.at = r->at;
			segments = 0;
			apart = (long)q->v.w[0] - r->v.w[0];
			if (typeKind(q->type) == TID_FAR || typeKind(r->type) == TID_FAR) {
				long apart;

				apart = (long)q->v.w[1] - r->v.w[1];
				segments = apart ? apart < 0 ? -1 : 1 : 0;
			}
			offsets = apart ? apart < 0 ? -1 : 1 : 0;
			unit = unitForPointer(q);
			switch (op) {
			case OP_ADD:
				if (left == TC_INTEGER) {
					node *other;

					other = q;
					q = r;
					r = other;
					unit = unitForPointer(q);
				}
				if ((withOffset || q->flags & NF_UNSCALED && !segments) && unit) {
					int kind;

					kind = typeKind(q->type);
					if (kind == TID_SEG)
						q->v.w[1] = r->v.i[0] * unit;
#if !defined(TDW) && !defined(TD286)
					else if (kind == TID_FAR && typeNumbered(q->type)->info == HUGE_POINTER) {
						if (right == TC_INTEGER)
							q->v.w[1] += r->v.n * unit >> 4;
						else
							q->v.w[1] += r->v.w[0] * (long)unit >> 4;
						q->v.w[0] += r->v.w[0] * (long)unit & 0x0F;
					}
#endif
					else
						q->v.w[0] += r->v.i[0] * unit;
				} else
					noteMistakeOnce(ERROR_WITH_POINTER);
				break;
			case OP_SUBTRACT:
				if (unit && left != TC_INTEGER) {
					if (!withOffset) {
						q->v.i[0] = (q->v.i[0] - r->v.i[0]) / unit;
						makeInt(q);
					} else
						q->v.w[0] -= r->v.i[0] * unit;
				} else
					noteMistakeOnce(ERROR_WITH_POINTER);
				break;
			case OP_UNEQUAL:
				q->v.n = segments || offsets ? 1 : 0;
				break;
			case OP_EQUAL:
				q->v.n = !segments && !offsets ? 1 : 0;
				break;
			case OP_LESS:
				q->v.n = segments == 0 ? offsets < 0 ? 1 : 0 : segments < 0 ? 1 : 0;
				break;
			case OP_GREATER:
				q->v.n = segments == 0 ? offsets > 0 ? 1 : 0 : segments > 0 ? 1 : 0;
				break;
			case OP_NOT_LESS:
				q->v.n = segments == 0 ? offsets >= 0 ? 1 : 0 : segments >= 0 ? 1 : 0;
				break;
			case OP_NOT_GREATER:
				q->v.n = segments == 0 ? offsets <= 0 ? 1 : 0 : segments <= 0 ? 1 : 0;
				break;
			}
			if (makesComparisonResult(op)) {
				q->v.n = q->v.n ? -1 : 0;
				makeInt(q);
			}
			break;
		}
		case WITH_CHOICES:
			if (makesComparisonResult(op)) {
				compareLongs(q, r, op, 0);
				break;
			}
			if (isBoolean(typeKind(q->type)) && isBoolean(typeKind(r->type)))
				switch (op) {
				case OP_AND:
					q->v.w[0] &= r->v.w[0];
					break;
				case OP_OR:
					q->v.w[0] |= r->v.w[0];
					break;
				case OP_XOR:
					q->v.w[0] ^= r->v.w[0];
					break;
				default:
					wrongOperandType();
					break;
				}
			else
				wrongOperandType();
			break;
		case WITH_SET:
			if (op == OP_IN) {
				q->v.n = r->v.space[(unsigned char)q->v.c[0] / 8] >> (unsigned char)q->v.c[0] % 8 & 1 ? -1 : 0;
				makeInt(q);
				break;
			}
			/* fall through */
		case WITH_NONE:
			wrongOperandType();
		}
		q->flags &= ~VALUE_FLAGS;
	}
	if (p->flags & NF_UNSCALED)
		q->flags |= NF_UNSCALED;
	*p = *q;
}

/* works out node NUMBER, an && or ||. The right side is only looked at when the left one does not decide */
void far pascal logicalOperator(int number)
{
	node *q, *p;
	node *r;
	int left, right;
	int op;
	char isTrue;

	p = &nodeList[number];
	q = &nodeList[p->left];
	r = &nodeList[p->right];
	left = classOfType(q->type);
	right = classOfType(r->type);
	op = nodeList[number].op;
	if (!bothKnownTypes(left, right))
		return;
	isTrue = nodeIsTrue(q);
	if (op == OP_LOGICAL_OR) {
		if (!isTrue) {
			evaluateNode(p->right);
			q->v.n = nodeIsTrue(r);
		} else
			q->v.n = 1;
	} else if (isTrue) {
		evaluateNode(p->right);
		q->v.n = nodeIsTrue(r);
	}
	q->flags &= ~VALUE_FLAGS;
	makeInt(q);
	nodeList[number] = *q;
}

/* works out node NUMBER, an assignment */
void far pascal applyAssignment(char number)
{
	node *q, *r;
	int left, right;

	q = &nodeList[nodeList[number].left];
	r = &nodeList[nodeList[number].right];
	left = classOfType(q->type);
	right = classOfType(r->type);
	if (!bothKnownTypes(left, right))
		return;
	if (q->flags & NF_BITS)
		q->v.i[0] = r->v.i[0];
	else if (left == TC_ARRAY) {
		if (right == TC_CHOICE) {
			((char far *)q->v.pointer)[0] = 1;
			((char far *)q->v.pointer)[1] = r->v.c[0];
		} else {
			int longest;

#if defined(BC30) && !defined(TD286)
			if (*(char far *)r->v.pointer > (longest = typeSize(q->type) - 1))
#else
			if ((longest = typeSize(q->type) - 1) < *(char far *)r->v.pointer)
#endif
				*(char far *)r->v.pointer = longest;
			q->v.real = r->v.real;
		}
	} else
		q->v.real = r->v.real;
	if (isMemory(q) && expressionError == NO_ERROR)
		storeNode(q);
	q->flags &= ~VALUE_FLAGS;
	nodeList[number] = *q;
}

/* does the ++ or -- behind an operand whose old value the expression has used */
void far finishPendingSteps(void)
{
	node *p;
	extended old;
	char flags;
	int class;

	p = &nodeList[pendingNode];
	flags = p->flags;
	if (expressionError == NO_ERROR) {
		p->flags = pendingFlags;
		old = p->v.real;
		class = classOfType(p->type);
		if (isMemory(p)) {
			if (class == TC_NONE)
				noteMistakeOnce(ERROR_NO_TYPE);
			else
				switch (class) {
				case TC_INTEGER:
					p->v.n += postIncrement;
					storeUnlessParsing(p);
					break;
				case TC_REAL: {
					extended x;

					longToExtended(postIncrement, &x);
					addExtended(&p->v.real, &x);
					storeUnlessParsing(p);
					break;
				}
				case TC_POINTER:
					p->v.w[0] += postIncrement * unitForPointer(p);
					storeUnlessParsing(p);
					break;
				default:
					noteMistakeOnce(ERROR_COMBINATION);
				}
		}
		p->flags = flags;
		p->v.real = old;
		postIncrement = 0;
	}
}

/* works out the operator NUMBER, which comes behind its operand: ++, --, a member, or OP_THROUGH, the way to
   a virtual parent */
void far pascal postfixOperatorStep(char number)
{
	node *q, *p;
	address at;
	char step = 1;

	p = &nodeList[number];
	q = &nodeList[p->left];
	switch (p->op) {
	case OP_DECREMENT:
		step = -1;
		/* fall through */
	case OP_INCREMENT:
		if (postIncrement && isMemory(&nodeList[p->left]))
			finishPendingSteps();
		postIncrement = step;
		pendingNode = p->left;
		pendingFlags = q->flags;
		q->flags &= ~VALUE_FLAGS;
		break;
	case OP_DOT:
		currentObject = q->at;
		currentClass = q->type;
		q->type = p->type;
		if (headerOfSymbols.flags & DF_CPP && p->right == NO_NODE && isMethod(p->type))
			selfOffset = offsetOfParent(typeNumbered(p->type)->more[0], currentClass, &currentObject);
		else
			selfOffset = 0;
		q->flags |= NF_MEMORY;
		if (p->flags & NF_STATIC_DATA) {
			q->at = p->at;
			loadNodeValue(q, 1);
		} else if (p->flags & NF_VIRTUAL) {
			if (headerOfSymbols.flags & DF_CPP && p->right != NO_NODE) {
				q->at = p->v.at;
				findAddressInVirtualTable(nodeList[p->right].v.i[0], &q->at, p->at.offset, q->type);
			} else
				findAddressInVirtualTable(classByType(currentClass), &q->at, p->at.offset, q->type);
		} else if (p->flags & NF_FUNCTION) {
			q->at = p->at;
			q->flags |= p->flags & NF_STATIC;
		} else {
			q->at.offset += p->at.offset;
			if (classOfType(q->type) == TC_INTEGER && p->v.bits[1]) {
				q->v.i[0] = extractBitFieldValue(p->v.w[2], readWord(&q->at), q->type);
				q->flags = q->flags & ~(NF_MEMORY | NF_REGISTER | NF_OWN) | NF_BITS;
				q->v.bits[1] = p->v.bits[1];
				q->flags &= ~NF_MEMORY;
			} else {
				q->v.n = p->v.n;
				loadNodeValue(q, 1);
			}
		}
		break;
	case OP_THROUGH:
		at = q->at;
		at.offset += p->v.w[0];
		at.offset = readWord(&at);
		q->at = at;
		break;
	}
	*p = *q;
}

#ifdef BC30
#define CLASS_IN(q)	((q)->v.i[0])
#else
#define CLASS_IN(q)	(nodeList[p->right].v.i[0])
#endif

/* node NUMBER is a member that the pointer to a member on its right gives: finds out which one */
void far pascal useMemberPointer(char number)
{
	node *p, *q;
#ifdef BC30
	node *object;
#endif
	typeRecord far *t;

	p = &nodeList[number];
	q = &nodeList[p->right];
#ifdef BC30
	object = &nodeList[p->left];
#endif
	t = typeNumbered(p->type);
#ifdef BC30
	if (!newPointer)
#endif
	if (t->id == TID_SPECIAL) {
		struct {
			int offset;		/* of the class that has the function, in the object */
			int slot;		/* in the virtual table, counted from 1, or 0 */
			address at;		/* the function, or where the pointer to the table lies */
		} value;

		readMemoryOrRegisters(&value, &q->at, q->flags & NF_OWN, sizeof(value));
		p->flags &= ~(NF_REGISTER | NF_OWN);
		if (value.slot) {
			p->flags |= NF_VIRTUAL | NF_MEMORY;
			p->at.offset = value.slot - 1;
			if (hasFarVirtualTable(CLASS_IN(q)))
				p->v.at = value.at;
			else {
				p->v.at.offset = value.at.offset;
				p->v.at.segment = staticsOfProgram;
			}
		} else {
			p->flags |= NF_FUNCTION | NF_MEMORY;
			p->at = value.at;
			if ((t->info & CONVENTION) <= NEAR_PASCAL)
				p->at.segment = programAt.segment;
		}
		selfOffset += value.offset;
	} else {
		readMemoryOrRegisters(&p->at, &q->at, q->flags & NF_OWN, 2);
		if (--p->at.offset == 0xFFFF)
			noteMistakeOnce(ERROR_COMBINATION);
		p->v.bits[1] = 0;
	}
#ifdef BC30
	else {
		char inheritance;		/* MP_ */
		char convention;
		char id;

		convention = t->info & CONVENTION;
		id = t->id;
		inheritance = typeNumbered(q->type)->info;
		if (id == TID_SPECIAL || id == TID_FUNCTION) {
			struct {
				address at;
				int added;		/* to `this` */
				int base;		/* where the object has the pointer to the virtual parent, and 1; or 0 */
			} value;
			int slot;
			int table;

			readMemoryOrRegisters(&value, &q->at, q->flags & NF_OWN, sizeof(value));
			p->flags &= ~(NF_REGISTER | NF_OWN);
			readVirtualThunk(&value.at, &slot, &table);
			if (slot) {
				p->flags |= NF_VIRTUAL | NF_MEMORY;
				p->at.offset = slot - 1;
				p->v.at = object->at;
				p->v.at.offset = table - 1;
			} else {
				p->flags |= NF_FUNCTION | NF_MEMORY;
				p->at = value.at;
				if (convention <= NEAR_PASCAL)
					p->at.segment = programAt.segment;
			}
			if (inheritance == MP_VIRTUAL && value.base) {
				address place;

				place = object->at;
				place.offset += value.base - 1;
				selfOffset = readWord(&place) - currentObject.offset;
			}
#ifdef TD286
			selfOffset += value.added;
#else
			selfOffset = selfOffset + value.added;
#endif
		} else {
			struct {
				int offset;		/* and 1 */
				int base;
			} value;

			readMemoryOrRegisters(&value, &q->at, q->flags & NF_OWN, sizeof(value));
			if (inheritance == MP_VIRTUAL && value.base) {
				address place;

				place = object->at;
				place.offset += value.base - 1;
				object->at.offset = readWord(&place);
			}
			p->at.offset = value.offset;
			if (--p->at.offset == 0xFFFF)
				noteMistakeOnce(ERROR_COMBINATION);
			p->v.bits[1] = 0;
		}
	}
#endif
}

#if defined(TDW) || defined(TD286)
#define CALL_PART	2
#include "CALLNODE.C"
#undef CALL_PART
#include "EVALNODE.C"
#endif

#ifndef TD286
/* a segment of the program has moved: changes it in COUNT nodes from P on.
   match: `move = move' makes no code. It gives MOVE one use more than FLAGS, and so DI; without it FLAGS gets DI. The
   original had something else there that made no code, and it is not known what */
void far pascal moveSegment(node *p, int count, segmentMove *move)
{
	int flags;

	move = move;
	while (count--) {
		flags = p->flags;
		if (p->kind == NK_OPERAND && flags & (NF_MEMORY | NF_REGISTER) && !(flags & NF_COPROCESSOR)
		    && !(flags & NF_MEMBER) && p->at.segment == move->from)
			p->at.segment = move->to;
		p++;
	}
}
#endif
