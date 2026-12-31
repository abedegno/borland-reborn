/* target: ovr093 */
/* tdw: seg039_0000 */
/* td286: seg041 */
/* td286 bc30: seg043 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg051_0000 */
/* td bc30: ovr095 */
/* ASMOPER.C: the assembler's operands. The parser of ASMPARSE.C makes a tree out of the text. Here the tree is worked out in a
   way of its own: a register is not replaced by its contents, but noted as a part of the address, and counts as 0 in the sum.
   So [bx+si+4] becomes the number 4 and the two registers */
#include "ASSEMBLE.H"
#include "TOOLS.H"
#include "PRIVATE.H"

/* numbers of registers as pseudoRegisters[] has them, in node.op. The processor's own number is what is left when the first
   one of the group is taken away */
#define FIRST_WORD_REGISTER	2
#define LAST_WORD_REGISTER	9
#define LONG_ESP		(FIRST_LONG_REGISTER + 4)

#define TYPE_LAST_SIMPLE	0x19		/* the last of the types that every table has */
#define ERROR_NO_ASSIGNMENT	BY_VERSION(0x116, 0x118)

/* the processor's numbers of the registers that a 16-bit address can have */
#define BX	3
#define BP	5
#define SI	6
#define DI	7

static char memorySeen = 0;			/* there were brackets: the operand is in memory */
static unsigned char override = NO_PREFIX;	/* the segment before a colon */

/* what two operands can do together, by their TC_: which kinds of operators. As in OPERATE.C, but for three entries */
static char combinations[TC_NONE - 1][TC_NONE - 1] = {
	{WITH_INTEGERS, WITH_REALS, 0, WITH_OFFSET, 0, 0, WITH_SET, 0},
	{WITH_REALS, WITH_REALS, 0, 0, 0, 0, 0, 0},
	{WITH_OFFSET, 0, WITH_POINTERS, WITH_POINTERS, 0, 0, 0, 0},
	{WITH_OFFSET, 0, WITH_POINTERS, WITH_POINTERS, 0, 0, 0, 0},
	{0, 0, 0, 0, 0, 0, 0, 0},
	{0, 0, 0, 0, 0, 0, 0, 0},
	{0, 0, 0, 0, 0, 0, 0, 0},
	{0, 0, 0, 0, 0, 0, WITH_SET, WITH_CHOICES}
};
/* pairs for lookUp(): the bytes something has, and its AK_ */
static unsigned char sizeWords[] = {6, 0, 0, 1, AK_BYTE, 2, AK_WORD, 4, AK_DWORD, 8, AK_QWORD, 10, AK_TBYTE};
static unsigned char scaleBits[] = {0, 0, 0x40, 0, 0x80, 0, 0, 0, 0xC0};	/* for the third byte: by the scale */

#ifdef TD286
#define castSeen castForMemory			/* its name there has to put it behind nextRegister */
#endif
#ifndef BC30
static char castSeen;				/* a type was given for the memory */
#endif
typedef struct {
	unsigned char number;
	unsigned char scale;			/* 1, or what it is multiplied by */
} addressRegister;
ONLY_HERE addressRegister registers[2];		/* those of the address */
ONLY_HERE addressRegister *nextRegister;		/* behind the last one */
#ifdef BC30
ONLY_HERE char castSeen;				/* a type was given for the memory */
#endif

static void near pascal foldNode(char number);

/* when P is a register, adds it to registers[] and makes a plain number out of the node */
static void near pascal noteRegister(node *p)
{
	char number = p->op;

	if (p->flags & NF_OWN) {
		char isLong = number >= FIRST_LONG_REGISTER;
		if (nextRegister > registers && isLong ^ longAddress || nextRegister >= &registers[2])
			setError(ERROR_REGISTERS);
		longAddress = isLong;
		nextRegister->number = number;
		p->flags &= ~(NF_OWN | NF_REGISTER | NF_MEMORY);
		nextRegister++;
	}
}

/* an operator with one operand */
static void near pascal foldUnary(char number)
{
	node *p = &nodeList[number];
	node *right = &nodeList[p->right];
	char op = p->op;

	switch (op) {
	case OP_SEG:
		right->flags &= ~(NF_REGISTER | NF_MEMORY);
		right->v.w[0] = right->v.w[1];
		right->type = TYPE_UINT;
		break;
	case OP_OFS:
		right->flags &= ~(NF_REGISTER | NF_MEMORY);
		right->type = TYPE_UINT;
		break;
	case OP_ADD:
		break;
	case OP_SUBTRACT:
		right->v.n = -right->v.n;
		break;
	case OP_COMPLEMENT:
		right->v.n = ~right->v.n;
		break;
	case OP_NOT:
		right->v.n = !right->v.n;
		break;
	case OP_AND:
		break;
	default:
		noteMistakeOnce(ERROR_WITH_INTEGER);
		break;
	case OP_MULTIPLY:				/* the parser puts it above brackets */
		noteRegister(right);
		memorySeen++;
		if (!(right->flags & (NF_REGISTER | NF_MEMORY)) && !castSeen)
			right->type = 0;
		right->flags |= NF_MEMORY;
		break;
	}
	*p = *right;
}

/* an operator with two operands. Registers can be added, and multiplied by a number */
static void near pascal foldBinary(char number)
{
	node *left = &nodeList[nodeList[number].left];
	node *right = &nodeList[nodeList[number].right];
	node *p = &nodeList[number];
	int leftClass = classOfType(left->type);
	int rightClass = classOfType(right->type);
	int leftRegister = left->flags & NF_OWN;
	int rightRegister = right->flags & NF_OWN;
	int op = p->op;

	if (op == OP_COLON) {
		if (combinations[leftClass][rightClass] == WITH_REALS || combinations[leftClass][rightClass] == 0)
			wrongOperandType();
		if (leftRegister && left->op >= FIRST_SEGMENT_REGISTER && left->op <= LAST_SEGMENT_REGISTER) {
			override = left->op - FIRST_SEGMENT_REGISTER;
			left = right;
		} else {
			right->v.w[0] = right->v.w[0];		/* match: it is assigned to itself */
			right->v.w[1] = left->v.w[0];
			right->flags = 0;
			right->type = p->type;
			left = right;
		}
	} else {
		if (leftRegister && p->op != OP_ADD && p->op != OP_SUBTRACT && p->op != OP_MULTIPLY
		    || rightRegister && p->op != OP_ADD && p->op != OP_MULTIPLY)
			setError(ERROR_REGISTER_USE);
		noteRegister(left);
		noteRegister(right);
		if (makesComparisonResult(op))
			compareLongs(left, right, op, isUnsignedType(left->type));
		else
			switch (op) {
			case OP_ADD:
				left->v.n += right->v.n;
				break;
			case OP_SUBTRACT:
				left->v.n -= right->v.n;
				break;
			case OP_MULTIPLY:
				if (leftRegister) {
					nextRegister[-1].scale = right->v.n;
					left->v.n = 0;
				} else if (rightRegister) {
					nextRegister[-1].scale = left->v.n;
					left->v.n = 0;
				} else
					left->v.n *= right->v.n;
				break;
			case OP_DIVIDE:
			case OP_DIV:
				if (right->v.n == 0)
					noteMistakeOnce(ERROR_DIVIDE);
				else
					left->v.n /= right->v.n;
				break;
			case OP_REMAINDER:
				if (right->v.n == 0)
					noteMistakeOnce(ERROR_DIVIDE);
				else
					left->v.n %= right->v.n;
				break;
			case OP_AND:
				left->v.n &= right->v.n;
				break;
			case OP_OR:
				left->v.n |= right->v.n;
				break;
			case OP_XOR:
				left->v.n ^= right->v.n;
				break;
			case OP_EQV:
				left->v.n = ~(left->v.n ^ right->v.n);
				break;
			case OP_IMP:
				left->v.n = ~left->v.n | right->v.n;
				break;
			case OP_SHIFT_LEFT:
				left->v.n <<= right->v.n;
				break;
			case OP_SHIFT_RIGHT:
				left->v.n >>= right->v.n;
				break;
			}
	}
	*p = *left;
}

/* || and &&, which the assembler's scanner does not have */
static void near pascal foldLogical(unsigned char number)
{
	node *p = &nodeList[number];
	node *left = &nodeList[p->left];
	node *right = &nodeList[p->right];
	int leftClass = classOfType(left->type);
	int rightClass = classOfType(right->type);
	int op = nodeList[number].op;

	if (combinations[leftClass][rightClass] == WITH_INTEGERS) {
		if (op == OP_LOGICAL_OR) {
			if (left->v.n == 0) {
				foldNode(p->right);
				left->v.n = left->v.n || right->v.n;
			}
		} else if (left->v.n) {
			foldNode(p->right);
			left->v.n = left->v.n && right->v.n;
		}
		left->flags &= ~(NF_BITS | NF_REGISTER | NF_MEMORY);
	} else
		wrongOperandType();
	nodeList[number] = *left;
}

/* a member of a structure: the parser has left its offset in the node */
static void near pascal foldMember(char number)
{
	node *p = &nodeList[number];
	node *left = &nodeList[p->left];

	switch (p->op) {
	case OP_DOT:
		left->at.offset += p->at.offset;
		left->type = p->type;
		left->flags |= NF_MEMORY;
		break;
	default:
		noteMistakeOnce(ERROR_NO_ASSIGNMENT);
	}
	*p = *left;
}

/* works out node NUMBER and what is below it. The value of something in memory is its address */
static void near pascal foldNode(char number)
{
	node *p;

	if (number == NO_NODE || expressionError != NO_ERROR)
		return;
	p = &nodeList[number];
	switch (p->kind) {
	case NK_OPERAND:
		addFrame(p);
		if (p->flags & NF_OWN && p->type != TYPE_LONG_DOUBLE) {
			p->flags &= ~(NF_REGISTER | NF_MEMORY);
			p->type = TYPE_INT;
			p->v.n = 0;
		}
		if (p->flags & (NF_REGISTER | NF_MEMORY))
			p->v.at = p->at;
		break;
	case NK_OPERATOR:
		if (p->left >= 0) {
			foldNode(p->left);
			if (p->right >= 0) {
				if (p->op == OP_LOGICAL_AND || p->op == OP_LOGICAL_OR)
					foldLogical(number);
				else {
					foldNode(p->right);
					if (p->op == OP_ASSIGN)
						noteMistakeOnce(ERROR_NO_ASSIGNMENT);
					else
						foldBinary(number);
				}
			} else
				foldMember(number);
		} else if (p->right >= 0) {
			foldNode(p->right);
			foldUnary(number);
		}
		break;
	case NK_CAST:
		foldNode(p->right);
		nodeList[p->right].type = p->type;
		*p = nodeList[p->right];
		castSeen = 1;
		break;
	}
}

/* when P is a pointer, the size of O becomes that of what it points to, if there is a word for it */
static void near pascal takeSize(operand *o, node *p)
{
	int type;

	if ((type = p->type) != 0) {
		typeRecord far *t = typeNumbered(type);
		if (t->id == TID_NEAR || t->id == TID_FAR) {
			type = lookUp(sizeWords, typeSize(t->to));
			if (type > 0)
				o->size = type;
		}
	}
}

/* an error unless the register is multiplied by 1, 2, 4 or 8. ESP cannot be multiplied */
static void near pascal checkScale(addressRegister *r)
{
	char scale = r->scale;

	if (r->number == LONG_ESP && scale > 1 || scale != 1 && scale != 2 && scale != 4 && scale != 8)
		setError(ERROR_REGISTERS);
}

/* reads an operand of the instruction, from the current token on, into O: a register, memory with or without registers in its
   address, a constant, or a far address. Mistakes go to setError().
   bug (seen by running): with registers of 16 bits only the product of the numbers of the two is looked at. cx is 1 and dx is 2, so
   [bx+cx] becomes [bx], and [bx+dx] becomes [si].
   bug (seen by running): [eax*4] has no base register, which the processor takes from the first two bits of the second byte. That is
   right alone, but with a number behind it these bits are changed for the number's size, and then ebp is the base: [eax*4+10h] becomes
   [ebp+eax*4+10h] */
void far pascal readInstructionOperand(operand *o)
{
	char number;
	node *p;

	o->number = 0;
	o->size = 0;
	o->segment = instructionSegment;
	number = parseInstructionOperand();
	setError(expressionError);
	castSeen = memorySeen = 0;
	override = NO_PREFIX;
	nextRegister = registers;
	registers[0].number = registers[1].number = 0;
	registers[0].scale = registers[1].scale = 1;
	foldNode(number);
	setError(expressionError);
	p = &nodeList[number];
	if (override != NO_PREFIX)
		o->prefix = override;
	if (memorySeen && nextRegister > registers) {			/* memory, with registers in the address */
		long offset = p->v.n;

		o->kind = OK_MEMORY;
		if (longAddress) {
			unsigned char first;		/* the first register, where the index is in the third byte */

			o->modrm = RM_SIB;
			checkScale(&registers[0]);
			checkScale(&registers[1]);
			registers[0].number -= FIRST_LONG_REGISTER;
			first = registers[0].number << 3;
			if (registers[0].scale != 1 && registers[1].scale != 1)
				setError(ERROR_REGISTERS);
			if (registers[1].number > 0) {
				unsigned char both;

				registers[1].number -= FIRST_LONG_REGISTER;
				both = registers[1].number << 3 | registers[0].number;
				o->sib = registers[0].scale > 1 ? scaleBits[registers[0].scale] | first | registers[1].number
					: registers[1].scale > 1 ? scaleBits[registers[1].scale] | both : both;
				if (offset == 0 && RM(o->sib) == RM_NUMBER32)
					o->modrm |= MOD_BYTE;		/* [ebp+...] is there only with a displacement */
			} else if (registers[0].scale > 1)
				o->sib = scaleBits[registers[0].scale] | first | RM_NUMBER32;	/* no base */
			else if (registers[0].number == LONG_ESP - FIRST_LONG_REGISTER)
				o->sib = NO_INDEX << 3 | RM_SIB;	/* [esp] needs the third byte */
			else if ((o->modrm = registers[0].number) == RM_NUMBER32 && offset == 0)
				o->modrm |= MOD_BYTE;			/* [ebp], as above */
		} else {
			unsigned char product = registers[0].number - FIRST_WORD_REGISTER;	/* of the registers' numbers */

			if (registers[1].number)
				product *= registers[1].number - FIRST_WORD_REGISTER;
			if (registers[0].scale != 1 || registers[1].scale != 1)
				setError(ERROR_REGISTERS);
			switch (product) {
			case BX:
				o->modrm = 7;
				break;
			case BP:
				o->modrm = offset ? RM_NUMBER16 : MOD_BYTE | RM_NUMBER16;	/* [bp], as above */
				break;
			case SI:
				o->modrm = 4;
				break;
			case DI:
				o->modrm = 5;
				break;
			case BX * SI:
				o->modrm = 0;
				break;
			case BP * SI:
				o->modrm = 2;
				break;
			case BX * DI:
				o->modrm = 1;
				break;
			case BP * DI:
				o->modrm = 3;
				break;
			default:
				setError(ERROR_REGISTERS);
			}
		}
		if (offset && (o->modrm & MOD) == 0)
			o->modrm |= offset >= -0x80 && offset < 0x7F ? MOD_BYTE : MOD_WORD;
		o->number = offset;
		takeSize(o, p);
	} else if (p->flags & NF_OWN && p->scope == 0) {		/* a register */
		char n = p->op;

		if (nextRegister > registers || override != NO_PREFIX)
			setError(ERROR_OPERANDS);
		if (n >= FIRST_LONG_REGISTER) {
			dwordOperands++;
			n -= FIRST_LONG_REGISTER - FIRST_WORD_REGISTER;
		}
		if (p->type == TYPE_LONG_DOUBLE) {
			o->number = n;
			o->kind = OK_ST;
		} else {
			if (n >= FIRST_WORD_REGISTER && n <= LAST_WORD_REGISTER) {
				o->kind = OK_REG16;
				o->size = AK_WORD;
				o->modrm = o->number = n - FIRST_WORD_REGISTER;
			} else if (n >= FIRST_BYTE_REGISTER && n <= LAST_BYTE_REGISTER) {
				o->kind = OK_REG8;
				o->size = AK_BYTE;
				o->modrm = o->number = n - FIRST_BYTE_REGISTER;
			} else if (n >= FIRST_SEGMENT_REGISTER && n <= LAST_SEGMENT_REGISTER) {
				o->kind = OK_SEGMENT;
				o->modrm = o->number = n - FIRST_SEGMENT_REGISTER;
			} else
				setError(ERROR_OPERANDS);
			o->modrm |= MOD;
		}
	} else if (p->flags & (NF_REGISTER | NF_MEMORY)
		   && !(!memorySeen && (instructionNumber == INS_JMP || instructionNumber == INS_CALL))) {
		/* memory at a number */
		takeSize(o, p);
		o->kind = OK_MEMORY;
		o->number = p->v.i[0];
		o->segment = p->v.w[1];
		o->modrm = RM_NUMBER16;
	} else {							/* a constant, or where a jump leads to */
		int size = typeSize(findTarget(p->type, 0, p->flags & NF_OWN));

		o->kind = OK_CONSTANT;
		o->number = p->v.n;
		if ((unsigned)p->type > TYPE_ULONG && (unsigned)p->type <= TYPE_LAST_SIMPLE)
			setError(ERROR_OPERANDS);
		if (pointerSegmentOfType(p->type) == SEGMENT_IN_POINTER && (p->v.w[1] != instructionSegment || size == 4))
			o->kind = OK_FAR;
	}
}
