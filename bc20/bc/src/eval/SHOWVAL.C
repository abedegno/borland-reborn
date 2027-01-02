/* target: ovr201 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* in 3.0: 181 at 0000 */
/* cc in 3.0: BC30 */
/* opts in 3.0: -K -d */
/* SHOWVAL.C: the debugger: works out the tree of an expression, whose nodes the compiler part has made, and shows values and addresses
   as text */
#include "NAMES30.H"
#ifdef BC30
#define BCC			/* the compiler's records are those of the whole compiler */
#include "TREES.H"
#include "CPP.H"
#else
#include "RTL.H"
#include "DATA.H"
#include "IDE.H"
#include "POOL.H"
#include "EXPROP.H"
#include "KIND.H"
#include "MSG.H"
#endif
#include "HEAPPOOL.H"
#include "LOADPROG.H"
#include "DEBUGTAB.H"
#include "EVALUATE.H"
#include "SHOWVAL.H"
#include "INSPITEM.H"
#include "VERSION.H"

#define FAILED		1		/* for ERROR_JUMP_BUFFER */


#ifdef BC30
#define GET_TYPE_FLAGS_ALT_HOOK(type)	POINTER_MODE_OF(type)
#define GET_TYPE_KIND_HOOK(type)	KIND_OF(type)
#define ENUM_KIND_OF(type)		KIND_OF(AS_ENUM(type)->base)
#define DEBUG_TYPE_OF(type)		((type)->debug_id)
#define MODE_HOOK(kind)			BASIC_TYPES[kind]
#define NEW_CONST_NODE_HOOK		MAKE_INT_CONSTANT
#define NEW_EXPR_NODE_HOOK		MAKE_NODE
#define SIZE_OF_TYPE_CHECKED_HOOK	TYPE_SIZE
#define BCC_NODE_REAL(value, type)	MAKE_REAL_CONSTANT(type, value)
#define BCC_NODE_TO_TYPE		CONVERT_EXPR_TO_TYPE
#define FOLD_CONSTANT_NODE		FOLD_CONSTANTS
extern EXPR FOLD_CONSTANTS(EXPR node);
#define TOKEN_CONVERT			TRUNCATE_CONSTANT
#define TYPE_KIND_OF(type)		KIND_OF(type)
#define TYPE_TARGET_OF(type)		TARGET_OF(type)
#define ELEMENT_TYPE_OF(type)		TARGET_OF(type)
#define ARRAY_COUNT_OF(type)		((type)->more.count)
#define EXPR_FLAGS			KIND_FLAGS
#define KIND_IS(kind, flag)		(KIND_FLAGS[kind] & (flag))
#define UNSIGNED_KIND			KF_UNSIGNED
#define INTEGER_KIND			KF_INTEGER
#define SIZE_OF_KIND(kind)		(KIND_SIZES[kind].size)
#define IS_RECORD(kind)			((kind) == TK_STRUCT)
#define IS_MEMBER_POINTER(node)		(VALUE_KIND_OF(node) == TK_MEMBER_PTR)
#define IS_TO_MEMBER(type, node)	(KIND_OF(type) == TK_MEMBER_PTR)
#define EOP_BASED_DEREF			0x37	/* as in CLASSES.H of the compiler */
extern unsigned PROGRAM_SEGMENT;	/* the segment of the PSP of BC.EXE */
#define PSP_OF_IDE			PROGRAM_SEGMENT
#else
#define SIZE_OF_KIND(kind)		KIND_SIZE_TABLE[(kind) * 4]
#define PSP_OF_IDE			PROGRAM_PSP
#define KIND_IS(kind, flag)		((EXPR_FLAGS + 1)[(kind) - 1] & (flag))
#define ENUM_KIND_OF(type)		GET_TYPE_KIND_HOOK(type)
#define DEBUG_TYPE_OF(type)		debugType(type)
#define IS_RECORD(kind)			((kind) == TK_STRUCT || (kind) == TK_UNION)
#define IS_MEMBER_POINTER(node)		(VALUE_KIND_OF(node) == TK_NEAR_PTR && isMemberPointer(TYPE_OF(node)))
#define IS_TO_MEMBER(type, node)	isMemberPointer(TYPE_OF(node))
extern unsigned EXPR_POOL_SEG;
extern long (*TOKEN_CONVERT)(long value, int kind);
extern unsigned (*GET_TYPE_FLAGS_ALT_HOOK)(unsigned type);	/* how near: 1 ES, 2 CS, 3 SS, 4 DS */
extern unsigned char (*GET_TYPE_KIND_HOOK)(unsigned type);
extern unsigned (*MODE_HOOK)(unsigned kind);			/* the plain type of that kind */
extern unsigned (*NEW_CONST_NODE_HOOK)(unsigned type, long value);
extern unsigned (*NEW_EXPR_NODE_HOOK)(unsigned operator, unsigned type, unsigned left, unsigned right);
extern unsigned (*SIZE_OF_TYPE_CHECKED_HOOK)(unsigned type);
extern unsigned char TYPE_KIND_OF(unsigned type);
extern unsigned TYPE_TARGET_OF(unsigned type);
extern unsigned ELEMENT_TYPE_OF(unsigned type);
extern unsigned ARRAY_COUNT_OF(unsigned type);
extern unsigned BCC_NODE_REAL(void far *value, unsigned type);
extern unsigned BCC_NODE_TO_TYPE(unsigned node, unsigned type);
extern unsigned FOLD_CONSTANT_NODE(unsigned node);
#endif
extern void RTL_LDOUBLE_TO_FLOAT(extended far *from, float far *to);
extern void RTL_LDOUBLE_TO_DOUBLE(extended far *from, double far *to);
#ifdef BC30
extern void RTL_LTOA(long n, char far *to, int base);
extern void RTL_ULTOA(unsigned long n, char far *to, int base);
#define RTL_LTOA10(n, to)	RTL_LTOA(n, to, 10)
#define RTL_ULTOA10(n, to)	RTL_ULTOA(n, to, 10)
#elif defined(REAL_MODE_PROGRAM)
extern char far *far pascal longToText(long number, char far *to);		/* LONGTEXT.C */
extern char far *far pascal unsignedToText(unsigned long number, char far *to);
#define RTL_LTOA10	longToText
#define RTL_ULTOA10	unsignedToText
#else
extern void RTL_LTOA10(long n, char far *to);
extern void RTL_ULTOA10(unsigned long n, char far *to);
#endif
#ifdef BC30
extern char UNMANGLE(char far *name, char far *buffer, int size, char far *classname, char far *member, int arguments);
#else
extern int UNMANGLE(char far *name, char far *buffer, int size, char far *classname, char far *member, int arguments);
#endif
extern unsigned far BCC_MESSAGE_IMAGE[];		/* the compiler part's messages: a table of offsets, then the texts */

#define END_TEXT()	(*((char _seg *)*outputSegment + outputAt) = 0)

/* ---- the variables: SHOWVAL.H has what they are for */
#ifndef BC30				/* there it is in EVALUATE.C */
unsigned numberOfValues;
#endif
unsigned dsOfIde;
unsigned unusedWord;		/* not used */
unsigned far *outputSegment;
char near *outputAt;
char far *endOfOutput;
int (far *growOutput)(void);

/* writes a character, and a 0 behind it */
void putChar(char c)
{
	int more;

	if (outputAt >= (char near *)endOfOutput) {
		if (*outputSegment == _DS || *outputSegment == _SS || !growOutput) {
			END_TEXT();
			LONG_JUMP(ERROR_JUMP_BUFFER, FAILED);
		}
		more = growOutput();
		if (!more) {
			END_TEXT();
			LONG_JUMP(ERROR_JUMP_BUFFER, FAILED);
		}
		endOfOutput += more;
	}
	*(int far *)((char _seg *)*outputSegment + outputAt) = (unsigned char)c;
	outputAt++;
}

/* the address of what NODE stands for */
#ifdef BC30
void far *findAddress(EXPR node)
{
	symbol far *s;
	void far *at;
	registers far *place;
	int offset;

	switch (OP_OF(node)) {
	case EOP_COMMA:
		valueNode(LEFT_OF(node));
		return findAddress(RIGHT_OF(node));
	case EOP_BOTH:
		at = findAddress(LEFT_OF(node));
		valueNode(RIGHT_OF(node));
		return at;
	case EOP_SYMBOL:
	case EOP_PARAM:
		s = readEntry(T_SYMBOLS, SYMBOL_OF(node), 0);
		switch (s->flags.class) {
		case SC_STATIC:
		case SC_ABSOLUTE:
			return FAR_POINTER(s->segment, s->offset + DISTANCE_OF(node));
		case SC_AUTO:
			return MK_FP(savedRegisters.ss, s->offset + savedRegisters.bp + DISTANCE_OF(node));
		case SC_REGISTER:
			place = haveExtended ? serverRegisters : programRegisters;
			return (char far *)place + registerPlaces[(unsigned char)s->offset];
		}
		break;
	case EOP_DEREF:
		node = LEFT_OF(node) = valueNode(LEFT_OF(node));
		if (OP_OF(node) != EOP_CONST) break;
		if (VALUE_KIND_OF(node) == TK_NEAR_PTR) {
			int segment;

			switch (POINTER_MODE_OF(TYPE_OF(node))) {
			case 2: segment = savedRegisters.cs; break;
			case 1: segment = savedRegisters.es; break;
			case 3: segment = savedRegisters.ss; break;
			case 4: segment = savedRegisters.ds; break;
			}
			return FAR_POINTER(segment, LOW_NUMBER_OF(node));
		}
		if (VALUE_KIND_OF(node) == TK_SEG_PTR) {
			node->left.words.high = node->left.words.low;
			node->left.words.low = 0;
		}
		return (void far *)NUMBER_OF(node);
	case EOP_BASED_DEREF:		/* the pointer at its address counts from the segment where it lies */
		at = findAddress(LEFT_OF(node));
		node = LEFT_OF(node) = valueNode(LEFT_OF(node));
		if (OP_OF(node) != EOP_CONST) break;
		return FAR_POINTER(at, LOW_NUMBER_OF(node));
	case EOP_REGISTER:
		offset = REGISTER_OF(node);
		place = haveExtended ? serverRegisters : programRegisters;
		return (char far *)place + offset;
	}
	_REPORT_ERROR(MSG_IRREDUCIBLE_EXPRESSION);
}
#else
void far *findAddress(EXPR node)
{
	symbol far *s;
	void far *at;
	int segment;

	switch (OP_OF(node)) {
	case EOP_COMMA:
		valueNode(LEFT_OF(node));
		return findAddress(RIGHT_OF(node));
	case EOP_BOTH:
		at = findAddress(LEFT_OF(node));
		valueNode(RIGHT_OF(node));
		return at;
	case EOP_SYMBOL:
		s = readEntry(T_SYMBOLS, SYMBOL_OF(node), 0);
		switch (s->flags.class) {
		case SC_STATIC:
		case SC_ABSOLUTE:
			return FAR_POINTER(s->segment, s->offset + DISTANCE_OF(node));
		case SC_AUTO:
			return FAR_POINTER(savedRegisters.ss, s->offset + savedRegisters.bp + DISTANCE_OF(node));
		case SC_REGISTER:
#ifdef REAL_MODE_PROGRAM
			if (haveExtended) return (char far *)serverRegisters + registerPlaces[(unsigned char)s->offset];
#endif
			return (char far *)programRegisters + registerPlaces[(unsigned char)s->offset];
		}
		break;
	case EOP_DEREF:
		node = LEFT_OF(node) = valueNode(LEFT_OF(node));
		if (OP_OF(node) != EOP_CONST) break;
		if (VALUE_KIND_OF(node) == TK_NEAR_PTR) {
			switch (GET_TYPE_FLAGS_ALT_HOOK(TYPE_OF(node))) {
			case 2: segment = savedRegisters.cs; break;
			case 1: segment = savedRegisters.es; break;
			case 3: segment = savedRegisters.ss; break;
			case 4: segment = savedRegisters.ds; break;
			}
			return FAR_POINTER(segment, LOW_NUMBER_OF(node));
		}
		if (VALUE_KIND_OF(node) == TK_SEG_PTR)
			return (void _seg *)LOW_NUMBER_OF(node);
		return (void far *)NUMBER_OF(node);
	case EOP_REGISTER:
#ifdef REAL_MODE_PROGRAM
		if (haveExtended) return (char far *)serverRegisters + REGISTER_OF(node);
#endif
		return (char far *)programRegisters + REGISTER_OF(node);
	}
	_REPORT_ERROR(MSG_IRREDUCIBLE_EXPRESSION);
}
#endif

/* stores the low bits of the constant VALUE into the bit field FIELD of the program */
static void near storeBits(EXPR field, EXPR value)
{
	unsigned bits, mask;
	unsigned far *at;
#ifdef REAL_MODE_PROGRAM
	unsigned word;
#endif

	mask = (1 << BIT_WIDTH_OF(field)) - 1;
	bits = LOW_NUMBER_OF(value) & mask;
	at = findAddress(LEFT_OF(field));
#ifdef REAL_MODE_PROGRAM
	word = loadWord(at);
	word &= ~(mask << BIT_SHIFT_OF(field));
	word |= bits << BIT_SHIFT_OF(field);
	storeWord(at, word);
#else
	*at &= ~(mask << BIT_SHIFT_OF(field));
	*at |= bits << BIT_SHIFT_OF(field);
#endif
}

/* Stores the value of the constant NODE at TO in the program, in the size of its kind; a struct is copied from its address.
   bug (seen by running): a union is not stored: after u2 = u1 the result shows u1, and u2 is as before.
   bug (read, not run): in BCX.OVY a struct is copied from its address in the program without a selector for it */
void storeValue(void far *to, EXPR node)
{
	long value;
	extended x;

	value = NUMBER_OF(node);
	switch (VALUE_KIND_OF(node)) {
	case TK_STRUCT:
		storeInProgram(to, (void far *)value, SIZE_OF_TYPE_CHECKED_HOOK(TYPE_OF(node)));
		NUMBER_OF(node) = (long)to;
		break;
	case TK_FLOAT: {
		float f;

		RTL_MEMMOVE(&x, VALUE_AT(node), sizeof(x));
		RTL_LDOUBLE_TO_FLOAT(&x, &f);
		storeInProgram(to, &f, sizeof(f));
	}
		break;
	case TK_DOUBLE: {
		double d;

		RTL_MEMMOVE(&x, VALUE_AT(node), sizeof(x));
		RTL_LDOUBLE_TO_DOUBLE(&x, &d);
		storeInProgram(to, &d, sizeof(d));
	}
		break;
	case TK_LDOUBLE:
		storeInProgram(to, VALUE_AT(node), sizeof(x));
		break;
	case TK_ENUM:
		storeInProgram(to, &value, SIZE_OF_KIND(VALUE_KIND_OF(node)));
		break;
	case TK_CHAR: case TK_UCHAR: case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_LONG: case TK_ULONG:
	case TK_NEAR_PTR: case TK_SEG_PTR: case TK_FAR_PTR: case TK_HUGE_PTR:
		storeInProgram(to, &value, SIZE_OF_KIND(VALUE_KIND_OF(node)));
		break;
	}
}

/* Works NODE out, with its assignments: gives the node of the value. A struct has its address as value */
EXPR valueNode(EXPR node)
{
	EXPR left, other;
	extended x;
	long value, segment;		/* segment: also the value of a bit field */
	void far *at;
#ifdef REAL_MODE_PROGRAM
	union { float f; double d; extended x; } copy;	/* of what is in the program */
#endif
	int word;

	switch (OP_OF(node)) {
#ifdef BC30
	case EOP_ADD:
		if (VALUE_KIND_OF(node) == TK_FAR_PTR || VALUE_KIND_OF(node) == TK_HUGE_PTR) {	/* a distance counts as unsigned */
			if (OP_OF(LEFT_OF(node)) == EOP_CONST) NUMBER_OF(LEFT_OF(node)) &= 0xFFFF;
			if (OP_OF(RIGHT_OF(node)) == EOP_CONST) NUMBER_OF(RIGHT_OF(node)) &= 0xFFFF;
		}
#endif
	default:
		if (RIGHT_OF(node))
			RIGHT_OF(node) = valueNode(RIGHT_OF(node));
		LEFT_OF(node) = valueNode(LEFT_OF(node));
		break;
	case EOP_ADDR:
#ifdef BC30
		node = NEW_CONST_NODE_HOOK(TYPE_OF(node), (long)findAddress(LEFT_OF(node)));
#else
		return NEW_CONST_NODE_HOOK(TYPE_OF(node), (long)findAddress(LEFT_OF(node)));
#endif
	case EOP_CONST:
	case EOP_REAL:
		return node;
#ifdef BC30
	case EOP_DEREF:
		if (VALUE_KIND_OF(LEFT_OF(node)) == TK_NEAR_PTR && DEBUG_PROGRAM_STATE != PROGRAM_LOADED)
			_REPORT_ERROR(MSG_INVALID_INDIRECTION);
	case EOP_SYMBOL:
	case EOP_REGISTER:
	case EOP_PARAM:
	case EOP_AUTO:
	case EOP_BASED_DEREF:
		at = findAddress(node);
#else
	case EOP_SYMBOL:
	case EOP_REGISTER:
	case EOP_DEREF:
		if (OP_OF(node) == EOP_DEREF) {
			if (VALUE_KIND_OF(LEFT_OF(node)) == TK_NEAR_PTR && DEBUG_PROGRAM_STATE != PROGRAM_LOADED)
				_REPORT_ERROR(MSG_INVALID_INDIRECTION);
			at = findAddress(node);
		} else
			at = findAddress(node);
#endif
		switch (VALUE_KIND_OF(node)) {
		default:
			return NEW_CONST_NODE_HOOK(MODE_HOOK(TK_INT), 0);
		case TK_STRUCT:
#ifndef BC30
		case TK_UNION:			/* 3.0 has one kind for both */
#endif
			return NEW_CONST_NODE_HOOK(TYPE_OF(node), (long)at);
		case TK_FLOAT:
#ifdef REAL_MODE_PROGRAM
			readProgram(&copy.f, at, sizeof(copy.f));
			floatToExtended(&copy.f, &x);
#else
			floatToExtended(at, &x);
#endif
			return BCC_NODE_REAL(&x, MODE_HOOK(TK_FLOAT));
		case TK_DOUBLE:
#ifdef REAL_MODE_PROGRAM
			readProgram(&copy.d, at, sizeof(copy.d));
			doubleToExtended(&copy.d, &x);
#else
			doubleToExtended(at, &x);
#endif
			return BCC_NODE_REAL(&x, MODE_HOOK(TK_DOUBLE));
		case TK_LDOUBLE:
#ifdef REAL_MODE_PROGRAM
			readProgram(&copy.x, at, sizeof(copy.x));
			return BCC_NODE_REAL(&copy.x, MODE_HOOK(TK_LDOUBLE));
#else
			return BCC_NODE_REAL(at, MODE_HOOK(TK_LDOUBLE));
#endif
		case TK_SHORT:
		case TK_INT:
		case TK_ENUM:
			if (VALUE_KIND_OF(node) == TK_ENUM && ENUM_KIND_OF(TYPE_OF(node)) == TK_CHAR)
				value = loadByte(at);
			else
				value = (int)loadWord(at);
			return NEW_CONST_NODE_HOOK(TYPE_OF(node), value);
#ifdef BC30
		case TK_MEMBER_PTR:
			left = NEW_CONST_NODE_HOOK(TYPE_OF(node), (long)at);
			return left;
		case TK_NEAR_PTR:
#else
		case TK_NEAR_PTR:
			if (isMemberPointer(TYPE_OF(node))) {
				left = NEW_CONST_NODE_HOOK(TYPE_OF(node), (long)at);
				VALUE_KIND_OF(left) = TK_NEAR_PTR;
				return left;
			}
#endif
			value = loadWord(at);
#ifdef BC30
			segment = isFunctionPointer(TYPE_OF(node)) ? savedRegisters.cs : savedRegisters.ds;
#else
			if (isFunctionPointer(TYPE_OF(node))) segment = savedRegisters.cs;
			else segment = savedRegisters.ds;
#endif
			return NEW_CONST_NODE_HOOK(TYPE_OF(node), segment << 16 | value);
		case TK_USHORT:
		case TK_UINT:
		case TK_SEG_PTR:
			value = loadWord(at);
			return NEW_CONST_NODE_HOOK(TYPE_OF(node), value);
		case TK_UCHAR:
			value = (unsigned char)loadByte(at);
			return NEW_CONST_NODE_HOOK(TYPE_OF(node), value);
		case TK_CHAR:
			value = loadByte(at);
			return NEW_CONST_NODE_HOOK(TYPE_OF(node), value);
		case TK_LONG:
		case TK_ULONG:
		case TK_FAR_PTR:
		case TK_HUGE_PTR:
			value = loadLong(at);
			return NEW_CONST_NODE_HOOK(TYPE_OF(node), value);
		}
	case EOP_ASSIGN:
		other = valueNode(RIGHT_OF(node));
		node = LEFT_OF(node);
		if (OP_OF(node) == EOP_BITS) {
			storeBits(node, other);
			return other;
		}
		at = findAddress(node);
		storeValue(at, other);
		return other;
	case EOP_BITS:
		at = findAddress(LEFT_OF(node));
		word = PROGRAM_WORD(at);
		if (EXPR_FLAGS[VALUE_KIND_OF(node)] & UNSIGNED_KIND) {
			word >>= BIT_SHIFT_OF(node);
			word &= (1 << BIT_WIDTH_OF(node)) - 1;
			segment = (unsigned)word;
		} else {
			word <<= 16 - (BIT_SHIFT_OF(node) + BIT_WIDTH_OF(node));
			word >>= 16 - BIT_WIDTH_OF(node);
			segment = word;
		}
		return NEW_CONST_NODE_HOOK(TYPE_OF(node), segment);
	case EOP_POSTINC:
	case EOP_POSTDEC:
		left = valueNode(LEFT_OF(node));
		other = NEW_EXPR_NODE_HOOK(OP_OF(node) + (EOP_ADD - EOP_POSTINC), TYPE_OF(node), LEFT_OF(node),
			RIGHT_OF(node));
		valueNode(NEW_EXPR_NODE_HOOK(EOP_ASSIGN, TYPE_OF(node), LEFT_OF(node), other));
		return left;
	case EOP_ADD_ASSIGN: case EOP_SUB_ASSIGN: case EOP_MUL_ASSIGN: case EOP_DIV_ASSIGN: case EOP_MOD_ASSIGN:
	case EOP_SHL_ASSIGN: case EOP_SHR_ASSIGN: case EOP_AND_ASSIGN: case EOP_OR_ASSIGN: case EOP_XOR_ASSIGN:
		other = NEW_EXPR_NODE_HOOK(OP_OF(node) + (EOP_ADD - EOP_ADD_ASSIGN), TYPE_OF(node),
			LEFT_OF(node), RIGHT_OF(node));
		return valueNode(NEW_EXPR_NODE_HOOK(EOP_ASSIGN, TYPE_OF(node), LEFT_OF(node), other));
	case EOP_QUESTION:
		left = valueNode(LEFT_OF(node));
		other = RIGHT_OF(node);
		if (NUMBER_OF(left))
			return valueNode(LEFT_OF(other));
		else
			return valueNode(RIGHT_OF(other));
	case EOP_ANDAND:
		left = valueNode(LEFT_OF(node));
		if (NUMBER_OF(left)) {
			left = valueNode(RIGHT_OF(node));
			if (NUMBER_OF(left))
				NUMBER_OF(left) = 1;
		}
		return left;
	case EOP_OROR:
		left = valueNode(LEFT_OF(node));
		if (!NUMBER_OF(left))
			left = valueNode(RIGHT_OF(node));
		if (NUMBER_OF(left))
			NUMBER_OF(left) = 1;
		return left;
	case EOP_CAST:
		left = valueNode(LEFT_OF(node));
		if (OP_OF(left) == EOP_CONST && IS_MEMBER_POINTER(left))
			NUMBER_OF(left) = PROGRAM_WORD((void far *)NUMBER_OF(left));
		return BCC_NODE_TO_TYPE(left, TYPE_OF(node));
	case EOP_BOTH:
		left = valueNode(LEFT_OF(node));
		valueNode(RIGHT_OF(node));
		return left;
	case EOP_COMMA:
		valueNode(LEFT_OF(node));
		return valueNode(RIGHT_OF(node));
	}
	return FOLD_CONSTANT_NODE(node);
}

#define ARGUMENT(type)	(*((type far *)arguments)++)

/* An error of the compiler part while it reads an expression: its message, with the arguments, is the result */
void expressionError(char far *arguments, unsigned number)
{
	unsigned long word;
	long integer;
	char far *text;
	unsigned segment;
	unsigned far *table;
	char format[80];
	char near *p;

	table = (void _seg *)OVR_ENSURE_IMAGE_LOADED(BCC_MESSAGE_IMAGE);
	STRING_COPY(format, (char far *)((unsigned long)FP_SEG(table) << 16 | table[number]));
	p = format;
	segment = FP_SEG(resultText);
	outputSegment = &segment;
	outputAt = (char near *)resultText;
	growOutput = 0;
	endOfOutput = MK_FP(*outputSegment, outputAt + sizeof(valueText) - 1);
	END_TEXT();
	resultIsError = 1;
	while (*p)
		if (*p != '%')
			putChar(*p++);
		else {
			p++;
			switch (*p) {
			case 'd':
				integer = ARGUMENT(int);
				putDecimal(integer);
				break;
			case 'x':
				word = ARGUMENT(unsigned);
				showDigits(word, 1);
				break;
			case 'c':
				putChar(ARGUMENT(int));
				break;
			case 's':
				text = ARGUMENT(char far *);
				putText(text);
				break;
			default:
				break;
			}
			p++;
		}
	LONG_JUMP(ERROR_JUMP_BUFFER, FAILED);
}

/* The value of the expression NODE as text at TO; with numberOfValues, so many values from its address on. *simple becomes 0 when one has
   parts, or is text */
void showExpression(register EXPR node, char far *to, int far *simple)
{
	char far *at;
	unsigned size;
	union { float f; double d; } real;
	extended x;
	REGISTER_20 TYPE type;
	REGISTER_101 unsigned count;
	long value;
	unsigned segment;

	segment = FP_SEG(to);
	outputSegment = &segment;
	outputAt = (char near *)to;
	endOfOutput = MK_FP(*outputSegment, outputAt + sizeof(valueText) - 1);
	growOutput = 0;
	type = TYPE_OF(node);
	if (OP_OF(node) == EOP_ADDR && VALUE_KIND_OF(LEFT_OF(node)) == TK_ARRAY) {
		node = LEFT_OF(node);
		type = TYPE_OF(node);
	}
	if (numberOfValues > 0) {
		count = numberOfValues;
		if (showFlags & SHOW_MEMORY) {
			count = 1;
			size = numberOfValues;
		} else
			size = SIZE_OF_TYPE_CHECKED_HOOK(type);
		at = findAddress(node);
	} else if (showFlags & SHOW_MEMORY) {
		count = 1;
		size = SIZE_OF_TYPE_CHECKED_HOOK(type);
		at = findAddress(node);
	} else if (GET_TYPE_KIND_HOOK(type) == TK_ARRAY) {
		count = 1;
		size = SIZE_OF_TYPE_CHECKED_HOOK(type);
		at = findAddress(node);
	} else {
		node = valueNode(node);
		if (VALUE_KIND_OF(node) == TK_UNDEFINED) {
			STRING_COPY(to, "unknown");
			return;
		}
		switch (OP_OF(node)) {
		case EOP_CONST:
			if (IS_RECORD(VALUE_KIND_OF(node)) || IS_TO_MEMBER(type, node))
				at = (char far *)NUMBER_OF(node);
#ifdef REAL_MODE_PROGRAM
			else if (haveExtended) {	/* showValueAt() is to find the value in the program */
				at = serverBlock;
				storeInProgram(at, VALUE_AT(node), sizeof(long));
			}
#endif
			else {
				value = NUMBER_OF(node);
				at = (char far *)&value;
			}
			break;
		case EOP_REAL:
			RTL_MEMMOVE(&x, VALUE_AT(node), sizeof(x));
			switch (VALUE_KIND_OF(node)) {
			case TK_FLOAT:
				RTL_LDOUBLE_TO_FLOAT(&x, &real.f);
				at = (char far *)&real;
				break;
			case TK_DOUBLE:
				RTL_LDOUBLE_TO_DOUBLE(&x, &real.d);
				at = (char far *)&real;
				break;
			default:
				at = (char far *)&x;
			}
#ifdef REAL_MODE_PROGRAM
			if (haveExtended) {
				storeInProgram(serverBlock, at, sizeof(x));
				at = serverBlock;
			}
#endif
			break;
		}
		count = 1;
		size = SIZE_OF_TYPE_CHECKED_HOOK(type);
	}
	for (;;) {
		if (!showValueAt(type, at, 0, size)) *simple = 0;
		at += size;
		count--;
		if (count == 0) break;
		putText(", ");
	}
}

/* The name of the symbol NEAREST, whose number is NUMBER, and the distance of OFFSET from it: as an element, with + or not at all. Returns
   0 when OFFSET is outside of it (nothing is written then), 2 when the name of a function has the types of the parameters with it, else 1 */
int showSymbol(symbol far *nearest, unsigned number, unsigned offset)
{
	unsigned call;
	char far *name;
	char far *p;
	unsigned n;
	unsigned type;
	int result;
	typeRecord far *element;
	typeRecord record[2];
	char text[SYMBOL_ROOM];
	char plain[80];
	char module[SYMBOL_ROOM];
	moduleRecord near *m;

	result = 1;
	offset -= nearest->offset;
	type = nearest->type;
	if (type) readEntry(T_TYPES, type, record);
	if (offset) {
		if (!type || offset >= record[0].size) return 0;
		if (record[0].id == TID_ARRAY) {
			element = readEntry(T_TYPES, record[0].to, 0);
			n = element->size;
			if (n == 0 || offset % n) putText("(char*)");
			else offset = offset / n;
		} else
			putText("(char*)");
	}
	if (type && record[0].id != TID_ARRAY && record[0].id != TID_SPECIAL && record[0].id != TID_FUNCTION)
		putChar('&');
	name = STRING_COPY(text, loadName(nearest->name));
	if (number > tableHeader.globals) {
		m = 0;
		for (n = tableHeader.modules; n > 0; n--, m++)
			if ((allModules + m)->symbols <= number && (allModules + m)->symbols + (allModules + m)->symbolCount > number) break;
		if (n) {
			putChar('.');
			p = STRING_COPY(module, loadName((allModules + m)->name));
			while (*p) putChar(TOLOWER(*p++));
			putChar('.');
		}
	} else if (type && (record[0].id == TID_SPECIAL || record[0].id == TID_FUNCTION)) {
		call = record[0].info;
		if (!(call & 3) && *name == '_') name++;
	} else if (*name == '_') {
		for (p = name + 1; *p; p++)
			if (*p >= 'a' && *p <= 'z') break;
		if (*p) name++;
	}
	if (*name == '@')
		if (UNMANGLE(name, plain, sizeof(plain) - 1, 0, 0, 1)) {
			name = plain;
			result = 2;
		}
	for (; *name; name++)
		if (tableHeader.flags & DF_CASE) putChar(*name);
		else putChar(TOLOWER(*name));
	if (offset) {
		putChar('+');
		putUnsigned(offset);
	}
	return result;
}

/* the global symbol at AT, behind the character BEFORE if that is not 0. Returns 0 when there is none */
static int near showNearest(void far *at, char before)
{
	symbol nearest;
	unsigned number;

	number = nearestAt(1, tableHeader.symbols, FP_SEG(at), FP_OFF(at), 0, &nearest);
	if (!number) return 0;
	if (before) putChar(before);
	return showSymbol(&nearest, number, FP_OFF(at));
}

static struct area { unsigned start; char far *name; } areas[] = {
	{ 0, " Interrupt vector table" },
	{ 0x40, " BIOS Data area" },
	{ 0x50, " MSDOS / TSR's" },
#ifdef TC101
	{ 0, " Turbo C" },		/* these three are filled in by showArea() */
#else
	{ 0, " Borland C++" },		/* these three are filled in by showArea() */
#endif
	{ 0, " User Process PSP" },
	{ 0, 0 },
	{ 0xA000, " EGA Video RAM" },
	{ 0xB000, " Monochrome Display RAM" },
	{ 0xB800, " Color Display RAM" },
	{ 0xC000, " EMS Pages / Adaptor BIOS ROM's" },
	{ 0xF000, " BIOS ROM's" },
	{ 0xFFFF, 0 }
};

/* what lies at AT: the part of the memory, or in the program the nearest symbol */
static void near showArea(void far *at)
{
	struct area far *a;
	unsigned paragraph;

	if (showFlags & SHOW_AREA) {
		paragraph = (unsigned)((unsigned long)at >> 16) + (FP_OFF(at) >> 4);
		areas[3].start = PSP_OF_IDE;
		if (DEBUG_PROGRAM_STATE) {
			areas[4].start = debuggedPsp;
			areas[5].start = debuggedPsp + 0x10;
		} else {
			areas[4].start = 0xA000;
			areas[5].start = 0xA000;
		}
		for (a = areas; a->start != 0xFFFF; a++)
			if (a->start > paragraph) break;
		a--;
		if (a->name) putText(a->name);
		else showNearest(at, ' ');
	}
}

/* The value of TYPE at AT as text, SIZE bytes. INIDE: it lies in the IDE's own memory, not in the program (only BCX.OVY needs to know).
   Returns 1 for a plain value; 0 when it has parts, or is text. bug (read, not run): with SHOW_MEMORY, BCX.OVY takes the bytes from the
   program without a selector for their paragraph */
int showValueAt(TYPE type, char far *at, int inIde, unsigned size)
{
	long value;
	unsigned offset;		/* also the size of an element */
	extended x;
#ifdef REAL_MODE_PROGRAM
	union { float f; double d; extended x; } copy;	/* of what is in the program */
#endif
	char near *prefix;
	char far *pointer;
	typeRecord far *record;
	char text[SYMBOL_ROOM];
	unsigned n;			/* match: the kind, the segment and the number of elements have one register */

	if (showFlags & SHOW_MEMORY) {
		if (showFlags & (SHOW_CHARS | SHOW_TEXT)) {
			literalString(at, size);
			return 0;
		}
		for (;;) {
#ifdef BC30
			if (showFlags & SHOW_DECIMAL) putDecimal(loadByte(at));
			else showDigits(loadByte(at), 2);
#else
			if (showFlags & SHOW_DECIMAL) putDecimal((int)*(unsigned char far *)at);
			else showDigits((int)*(unsigned char far *)at, 2);
#endif
			at++;
			size--;
			if (size == 0) break;
			putChar(' ');
		}
		return 0;
	}
	n = GET_TYPE_KIND_HOOK(type);
	if (KIND_IS(n, INTEGER_KIND)) {
		READ_VALUE(&value, at, inIde, SIZE_OF_KIND(n));
		value = TOKEN_CONVERT(value, n);
	}
	switch (TYPE_KIND_OF(type)) {
	case TK_CHAR:
	case TK_UCHAR:
		if (showFlags & (SHOW_CHARS | SHOW_TEXT)) literalChar(value);
		else if (showFlags & SHOW_HEX) putHex(value, n);
		else if (showFlags & SHOW_DECIMAL) putDecimal(value);
		else literalChar(value);
		break;
	case TK_SHORT:
	case TK_INT:
	case TK_LONG:
		if (showFlags & SHOW_HEX) putHex(value, n);
		else if (showFlags & SHOW_DECIMAL) putDecimal(value);
		else if (showFlags & (SHOW_CHARS | SHOW_TEXT) && value >= -128 && value <= 255) literalChar(value);
		else putDecimal(value);
		break;
	case TK_USHORT:
	case TK_UINT:
	case TK_ULONG:
		if (showFlags & SHOW_HEX) putHex(value, n);
		else if (showFlags & SHOW_DECIMAL) putUnsigned(value);
		else if (showFlags & (SHOW_CHARS | SHOW_TEXT) && (unsigned long)value <= 255) literalChar(value);
		else putUnsigned(value);
		break;
#ifdef BC30
	case TK_MEMBER_PTR:
		memberPointerAsText(at, DEBUG_TYPE_OF(type));
		return 1;
	case TK_NEAR_PTR:
#else
	case TK_NEAR_PTR:
		if (isMemberPointer(type)) {
			memberPointerAsText(at, debugType(type));
			return 1;
		}
#endif
		switch (GET_TYPE_FLAGS_ALT_HOOK(type)) {
		case 4: prefix = "DS:"; n = savedRegisters.ds; break;
		case 1: prefix = "ES:"; n = savedRegisters.es; break;
		case 3: prefix = "SS:"; n = savedRegisters.ss; break;
		case 2: prefix = "CS:"; n = savedRegisters.cs; break;
		}
		offset = loadWord(at);
		if (GET_TYPE_KIND_HOOK(TYPE_TARGET_OF(type)) <= TK_UCHAR && showFlags & (SHOW_CHARS | SHOW_TEXT)) {
			if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) {
				putText("unknown");
				break;
			}
			literalString(FAR_POINTER(n, offset), textSize(FAR_POINTER(n, offset)));
			return 0;
		}
		if ((showFlags & (SHOW_HEX | SHOW_AREA)) == SHOW_HEX) {
			putHex(offset, TK_INT);
			return 1;
		}
		if (GET_TYPE_FLAGS_ALT_HOOK(type) == 4 && offset == 0) {
			putText("NULL");
			return 1;
		}
		if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) {
			putText(prefix);
			showDigits(offset, 4);
			break;
		}
		if ((showFlags & SHOW_AREA) == 0) {
			if (GET_TYPE_KIND_HOOK(TYPE_TARGET_OF(type)) <= TK_UCHAR) {
				literalString(FAR_POINTER(n, offset), textSize(FAR_POINTER(n, offset)));
				return 0;
			} else if (showNearest(FAR_POINTER(n, offset), 0))
				break;
		}
		putText(prefix);
		showDigits(offset, 4);
		showArea(FAR_POINTER(n, offset));
		return 1;
	case TK_FAR_PTR:
	case TK_HUGE_PTR:
		pointer = (char far *)loadLong(at);
		if (GET_TYPE_KIND_HOOK(TYPE_TARGET_OF(type)) <= TK_UCHAR && showFlags & (SHOW_CHARS | SHOW_TEXT)) {
			if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) {
				putText("unknown");
				break;
			}
			literalString(pointer, textSize(pointer));
			return 0;
		}
		if ((showFlags & (SHOW_HEX | SHOW_AREA)) == SHOW_HEX) {
			putHex((long)pointer, TK_LONG);
			return 1;
		}
		if (pointer == 0) {
			putText("NULL");
			return 1;
		}
		if ((showFlags & SHOW_AREA) == 0) {
			if (GET_TYPE_KIND_HOOK(TYPE_TARGET_OF(type)) <= TK_UCHAR) {
				literalString(pointer, textSize(pointer));
				return 0;
			} else if (showNearest(pointer, 0))
				break;
		}
#ifdef BC30
	showPointer:
#endif
		n = FP_SEG(pointer);
		showDigits(n, 4);
		if (showFlags & SHOW_AREA && DEBUG_PROGRAM_STATE == PROGRAM_LOADED) {
			if (n == savedRegisters.ds) putText("(DS)");
			else if (n == savedRegisters.ss) putText("(SS)");
			else if (n == savedRegisters.cs) putText("(CS)");
		}
		putChar(':');
		showDigits(FP_OFF(pointer), 4);
		showArea(pointer);
		return 1;
	case TK_ENUM: {
		memberRecord far *member;
		unsigned number;
		int constant;

#ifdef REAL_MODE_PROGRAM
		if (GET_TYPE_KIND_HOOK(type) == TK_CHAR)
			if (inIde) constant = *at;
			else constant = loadByte(at);
		else if (inIde) constant = *(int far *)at;
		else constant = loadWord(at);
#else
		if (GET_TYPE_KIND_HOOK(type) == TK_CHAR) constant = loadByte(at);
		else constant = loadWord(at);
#endif
		showValueAt(MODE_HOOK(TK_SHORT), (char far *)&constant, 1, sizeof(constant));
		record = readEntry(T_TYPES, DEBUG_TYPE_OF(type), 0);
		number = ((classRecord far *)(record + 1))->members;
		for (;;) {
			member = readEntry(T_MEMBERS, number, 0);
			if (member->type == constant) {
				putText(" /* ");
				putText(STRING_COPY(text, loadName(member->name)));
				putText(" */");
				break;
			} else if (member->flags.last)
				break;
			number++;
		}
		break;
	}
	case TK_FLOAT:
#ifdef REAL_MODE_PROGRAM
		readProgram(&copy.f, at, sizeof(copy.f));
		floatToExtended(&copy.f, &x);
#else
		floatToExtended(at, &x);
#endif
		putFloat(&x, 7);
		break;
	case TK_DOUBLE:
#ifdef REAL_MODE_PROGRAM
		readProgram(&copy.d, at, sizeof(copy.d));
		doubleToExtended(&copy.d, &x);
#else
		doubleToExtended(at, &x);
#endif
		putFloat(&x, 15);
		break;
	case TK_LDOUBLE:
#ifdef REAL_MODE_PROGRAM
		readProgram(&copy.x, at, sizeof(copy.x));
		putFloat(&copy.x, 18);
#else
		putFloat((extended far *)at, 18);
#endif
		break;
	case TK_ARRAY:
#ifdef BC30
		if (showFlags & SHOW_AREA) {		/* new: with the format P, where the array lies */
			pointer = at;
			goto showPointer;
		}
#endif
		n = ARRAY_COUNT_OF(type);
		type = ELEMENT_TYPE_OF(type);
		offset = SIZE_OF_TYPE_CHECKED_HOOK(type);
		if (GET_TYPE_KIND_HOOK(type) <= TK_UCHAR
		    && ((showFlags & (SHOW_HEX | SHOW_DECIMAL)) == 0 || showFlags & (SHOW_CHARS | SHOW_TEXT))) {
			literalString(at, textSize(at));
			return 0;
		}
		putText("{ ");
		for (;;) {
			showValueAt(type, at, 0, offset);
			at += offset;
			n--;
			if (n <= 0) break;
			putText(", ");
		}
		putText(" }");
		return 0;
	case TK_STRUCT:
#ifndef BC30
	case TK_UNION:
#endif
	{
		TYPE memberType;
		memberRecord member;
		unsigned id;
		unsigned place;		/* of the member in the struct */
		int bit;
		unsigned number;
		char comma;

		comma = 0;
		record = readEntry(T_TYPES, DEBUG_TYPE_OF(type), 0);
		id = record->id;
		if (id == TID_CLASS) {
			record = readEntry(T_CLASSES, record->to, 0);
			number = ((classRecord far *)record)->members;
		} else
			number = record->to;
		readEntry(T_MEMBERS, number, &member);
		place = 0;
		bit = 0;
		putText("{ ");
		for (;;) {
			if (member.flags.isPlace) {
				if (!member.flags.width) {
					bit = 0;
					place = member.name;
				}
			} else if (member.type && member.name) {
				if (comma) putText(", ");
				if (showFlags & SHOW_NAMES) {
					putText(STRING_COPY(text, loadName(member.name)));
					putChar(':');
				}
				memberType = compilerType(member.type);
				if (member.flags.width) {
					int bits;

					bits = PROGRAM_WORD(at + place);
					if (EXPR_FLAGS[GET_TYPE_KIND_HOOK(memberType)] & UNSIGNED_KIND) {
						bits >>= bit;
						bits &= (1 << member.flags.width) - 1;
					} else {
						bits <<= 16 - (bit + member.flags.width);
						bits >>= 16 - member.flags.width;
					}
					showValueAt(memberType, (char far *)&bits, 1, 1);
				} else
					showValueAt(memberType, at + place, 0, 1);
				comma = 1;
			}
			if (member.flags.last) break;
			if (id != TID_UNION && !member.flags.isPlace) {
				if (member.flags.width) {
					bit += member.flags.width;
					while (bit >= 8) {
						bit -= 8;
						place++;
					}
				} else {
					record = readEntry(T_TYPES, member.type, 0);
					place += record->size;
				}
			}
			number++;
			readEntry(T_MEMBERS, number, &member);
		}
		putText(" }");
		return 0;
	}
	}
	return 1;
}

/* *VALUE with DIGITS digits, or digitsWanted when that is 2 to 18.
   bug (seen by running): an infinity in a long double shows as NAN, because its top bit of the mantissa is set and .m3 is therefore
   not 0. One from a float or double shows as INF: floatToExtended() and doubleToExtended() leave that bit out */
void putFloat(extended far *value, int digits)
{
	int n, wanted, negative;
	int point;
	char near *p;

	if (digitsWanted >= 2 && digitsWanted <= 18) wanted = digitsWanted;
	else wanted = digits;
	point = extendedToDigits(value, wanted, &negative, TOKEN_TEXT_BUFFER);
	if (negative) putChar('-');
	if (point == SPECIAL) {
		if (!negative) putChar('+');
		if (value->m0 == 0 && value->m1 == 0 && value->m2 == 0 && value->m3 == 0) putText("INF");
		else putText("NAN");
		return;
	}
	for (p = TOKEN_TEXT_BUFFER + STRING_LENGTH(TOKEN_TEXT_BUFFER) - 1; p > TOKEN_TEXT_BUFFER && *p == '0'; p--)
		;
	p[1] = 0;
	if (point < -4 || point >= wanted) {
		putChar(TOKEN_TEXT_BUFFER[0]);
		putChar('.');
		putText(TOKEN_TEXT_BUFFER + 1);
		putChar('e');
		putDecimal(point - 1);
	} else {
		if (point <= 0) {
			putChar('0');
			putChar('.');
			while (point < 0) {
				point++;
				putChar('0');
			}
		} else {
			p = TOKEN_TEXT_BUFFER;
			for (n = point; n != 0; n--)
				if (*p) putChar(*p++);
				else {
					point = p - TOKEN_TEXT_BUFFER;
					putChar('0');
				}
			putChar('.');
		}
		if (TOKEN_TEXT_BUFFER[point]) putText(TOKEN_TEXT_BUFFER + point);
		else putChar('0');
	}
}

/* N as a constant of C, cut to the size of KIND */
void putHex(long n, int kind)
{
	putText("0x");
	if (kind <= TK_UCHAR) n &= 0xFF;
	else if (kind <= TK_UINT) n &= 0xFFFF;
	showDigits(n, 1);
}

/* N in hexadecimal, with DIGITS digits or more */
void showDigits(long n, unsigned digits)
{
	unsigned digit;
	unsigned left;

	left = 8;
	while (!(n & 0xF0000000) && left > digits) {
		n <<= 4;
		left--;
	}
	while (left) {
		digit = (unsigned long)n >> 28;
		if (digit < 10) _AL = digit + '0';	/* match: only an assignment to a register adds 'A' and subtracts 10 one after the other */
		else _AL = digit + 'A' - 10;
		putChar(_AL);
		left--;
		n <<= 4;
	}
}

void putUnsigned(unsigned long n)
{
	RTL_ULTOA10(n, TOKEN_TEXT_BUFFER);
	putText(TOKEN_TEXT_BUFFER);
}

void putDecimal(long n)
{
	RTL_LTOA10(n, TOKEN_TEXT_BUFFER);
	putText(TOKEN_TEXT_BUFFER);
}

void putText(char far *text)
{
	while (*text) putChar(*text++);
}
