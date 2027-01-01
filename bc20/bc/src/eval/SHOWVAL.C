/* target: ovr201 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* in 3.0: 181 at 0000 */
/* cc in 3.0: BC30 */
/* SHOWVAL.C: the debugger: works out the tree of an expression, whose nodes the compiler part has made, and shows values and addresses
   as text */
#include "RTL.H"
#include "DATA.H"
#include "IDE.H"
#include "POOL.H"
#include "EXPROP.H"
#include "KIND.H"
#include "MSG.H"
#include "HEAPPOOL.H"
#include "LOADPROG.H"
#include "DEBUGTAB.H"
#include "EVALUATE.H"
#include "SHOWVAL.H"
#include "INSPITEM.H"
#include "VERSION.H"

#define FAILED		1		/* for ERROR_JUMP_BUFFER */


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
extern void RTL_LDOUBLE_TO_FLOAT(extended far *from, float far *to);
extern void RTL_LDOUBLE_TO_DOUBLE(extended far *from, double far *to);
#ifdef BCX
extern char far *far pascal longToText(long number, char far *to);		/* LONGTEXT.C */
extern char far *far pascal unsignedToText(unsigned long number, char far *to);
#define RTL_LTOA10	longToText
#define RTL_ULTOA10	unsignedToText
#else
extern void RTL_LTOA10(long n, char far *to);
extern void RTL_ULTOA10(unsigned long n, char far *to);
#endif
extern int UNMANGLE(char far *name, char far *buffer, int size, char far *classname, char far *member, int arguments);
extern unsigned far BCC_MESSAGE_IMAGE[];		/* the compiler part's messages: a table of offsets, then the texts */

#define END_TEXT()	(*((char _seg *)*outputSegment + outputAt) = 0)

/* ---- the variables, in the order in which they lie in _BSS: SHOWVAL.H has what they are for */
unsigned numberOfValues;
unsigned dsOfIde;
unsigned unusedWord;		/* not used */
int (far *growOutput)(void);
unsigned far *outputSegment;
char far *endOfOutput;
char near *outputAt;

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
void far *findAddress(unsigned node)
{
	symbol far *s;
	void far *at;
	int segment;

	switch (EXPR_W(node, EXPR_OP)) {
	case EOP_COMMA:
		valueNode(EXPR_W(node, EXPR_LEFT));
		return findAddress(EXPR_W(node, EXPR_RIGHT));
	case EOP_BOTH:
		at = findAddress(EXPR_W(node, EXPR_LEFT));
		valueNode(EXPR_W(node, EXPR_RIGHT));
		return at;
	case EOP_SYMBOL:
		s = readEntry(T_SYMBOLS, EXPR_W(node, EXPR_LEFT), 0);
		switch (s->flags.class) {
		case SC_STATIC:
		case SC_ABSOLUTE:
			return FAR_POINTER(s->segment, s->offset + EXPR_W(node, EXPR_RIGHT));
		case SC_AUTO:
			return FAR_POINTER(savedRegisters.ss, s->offset + savedRegisters.bp + EXPR_W(node, EXPR_RIGHT));
		case SC_REGISTER:
#ifdef BCX
			if (haveExtended) return (char far *)serverRegisters + registerPlaces[(unsigned char)s->offset];
#endif
			return (char far *)programRegisters + registerPlaces[(unsigned char)s->offset];
		}
		break;
	case EOP_DEREF:
		node = EXPR_W(node, EXPR_LEFT) = valueNode(EXPR_W(node, EXPR_LEFT));
		if (EXPR_W(node, EXPR_OP) != EOP_CONST) break;
		if (EXPR_W(node, EXPR_KIND) == TK_NEAR_PTR) {
			switch (GET_TYPE_FLAGS_ALT_HOOK(EXPR_W(node, EXPR_TYPE))) {
			case 2: segment = savedRegisters.cs; break;
			case 1: segment = savedRegisters.es; break;
			case 3: segment = savedRegisters.ss; break;
			case 4: segment = savedRegisters.ds; break;
			}
			return FAR_POINTER(segment, EXPR_W(node, EXPR_VALUE));
		}
		if (EXPR_W(node, EXPR_KIND) == TK_SEG_PTR)
			return (void _seg *)EXPR_W(node, EXPR_VALUE);
		return (void far *)EXPR_L(node, EXPR_VALUE);
	case EOP_REGISTER:
#ifdef BCX
		if (haveExtended) return (char far *)serverRegisters + EXPR_W(node, EXPR_RIGHT);
#endif
		return (char far *)programRegisters + EXPR_W(node, EXPR_RIGHT);
	}
	_REPORT_ERROR(MSG_IRREDUCIBLE_EXPRESSION);
}

/* stores the low bits of the constant VALUE into the bit field FIELD of the program */
static void near storeBits(unsigned field, unsigned value)
{
	unsigned bits, mask;
	unsigned far *at;
#ifdef BCX
	unsigned word;
#endif

	mask = (1 << EXPR_B(field, EXPR_BIT_WIDTH)) - 1;
	bits = EXPR_W(value, EXPR_VALUE) & mask;
	at = findAddress(EXPR_W(field, EXPR_LEFT));
#ifdef BCX
	word = loadWord(at);
	word &= ~(mask << EXPR_B(field, EXPR_BIT_SHIFT));
	word |= bits << EXPR_B(field, EXPR_BIT_SHIFT);
	storeWord(at, word);
#else
	*at &= ~(mask << EXPR_B(field, EXPR_BIT_SHIFT));
	*at |= bits << EXPR_B(field, EXPR_BIT_SHIFT);
#endif
}

/* Stores the value of the constant NODE at TO in the program, in the size of its kind; a struct is copied from its address.
   bug (seen by running): a union is not stored: after u2 = u1 the result shows u1, and u2 is as before.
   bug (read, not run): in BCX.OVY a struct is copied from its address in the program without a selector for it */
void storeValue(void far *to, unsigned node)
{
	long value;
	extended x;

	value = EXPR_L(node, EXPR_VALUE);
	switch (EXPR_W(node, EXPR_KIND)) {
	case TK_STRUCT:
		storeInProgram(to, (void far *)value, SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(node, EXPR_TYPE)));
		EXPR_L(node, EXPR_VALUE) = (long)to;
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
		storeInProgram(to, &value, KIND_SIZE_TABLE[EXPR_W(node, EXPR_KIND) * 4]);
		break;
	case TK_CHAR: case TK_UCHAR: case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_LONG: case TK_ULONG:
	case TK_NEAR_PTR: case TK_SEG_PTR: case TK_FAR_PTR: case TK_HUGE_PTR:
		storeInProgram(to, &value, KIND_SIZE_TABLE[EXPR_W(node, EXPR_KIND) * 4]);
		break;
	}
}

/* Works NODE out, with its assignments: gives the node of the value. A struct has its address as value */
unsigned valueNode(unsigned node)
{
	unsigned other;
	extended x;
	long value, segment;		/* segment: also the value of a bit field */
	void far *at;
#ifdef BCX
	union { float f; double d; extended x; } copy;	/* of what is in the program */
#endif
	int word;
	unsigned left;

	switch (EXPR_W(node, EXPR_OP)) {
	default:
		if (EXPR_W(node, EXPR_RIGHT))
			EXPR_W(node, EXPR_RIGHT) = valueNode(EXPR_W(node, EXPR_RIGHT));
		EXPR_W(node, EXPR_LEFT) = valueNode(EXPR_W(node, EXPR_LEFT));
		break;
	case EOP_ADDR:
		return NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), (long)findAddress(EXPR_W(node, EXPR_LEFT)));
	case EOP_CONST:
	case EOP_REAL:
		return node;
	case EOP_SYMBOL:
	case EOP_REGISTER:
	case EOP_DEREF:
		if (EXPR_W(node, EXPR_OP) == EOP_DEREF) {
			if (EXPR_W(EXPR_W(node, EXPR_LEFT), EXPR_KIND) == TK_NEAR_PTR && DEBUG_PROGRAM_STATE != PROGRAM_LOADED)
				_REPORT_ERROR(MSG_INVALID_INDIRECTION);
			at = findAddress(node);
		} else
			at = findAddress(node);
		switch (EXPR_W(node, EXPR_KIND)) {
		default:
			return NEW_CONST_NODE_HOOK(MODE_HOOK(TK_INT), 0);
		case TK_STRUCT:
		case TK_UNION:
			return NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), (long)at);
		case TK_FLOAT:
#ifdef BCX
			readProgram(&copy.f, at, sizeof(copy.f));
			floatToExtended(&copy.f, &x);
#else
			floatToExtended(at, &x);
#endif
			return BCC_NODE_REAL(&x, MODE_HOOK(TK_FLOAT));
		case TK_DOUBLE:
#ifdef BCX
			readProgram(&copy.d, at, sizeof(copy.d));
			doubleToExtended(&copy.d, &x);
#else
			doubleToExtended(at, &x);
#endif
			return BCC_NODE_REAL(&x, MODE_HOOK(TK_DOUBLE));
		case TK_LDOUBLE:
#ifdef BCX
			readProgram(&copy.x, at, sizeof(copy.x));
			return BCC_NODE_REAL(&copy.x, MODE_HOOK(TK_LDOUBLE));
#else
			return BCC_NODE_REAL(at, MODE_HOOK(TK_LDOUBLE));
#endif
		case TK_SHORT:
		case TK_INT:
		case TK_ENUM:
			if (EXPR_W(node, EXPR_KIND) == TK_ENUM && GET_TYPE_KIND_HOOK(EXPR_W(node, EXPR_TYPE)) == TK_CHAR)
				value = loadByte(at);
			else
				value = (int)loadWord(at);
			return NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), value);
		case TK_NEAR_PTR:
			if (isMemberPointer(EXPR_W(node, EXPR_TYPE))) {
				left = NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), (long)at);
				EXPR_W(left, EXPR_KIND) = TK_NEAR_PTR;
				return left;
			}
			value = loadWord(at);
			if (isFunctionPointer(EXPR_W(node, EXPR_TYPE))) segment = savedRegisters.cs;
			else segment = savedRegisters.ds;
			return NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), segment << 16 | value);
		case TK_USHORT:
		case TK_UINT:
		case TK_SEG_PTR:
			value = loadWord(at);
			return NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), value);
		case TK_UCHAR:
			value = (unsigned char)loadByte(at);
			return NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), value);
		case TK_CHAR:
			value = loadByte(at);
			return NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), value);
		case TK_LONG:
		case TK_ULONG:
		case TK_FAR_PTR:
		case TK_HUGE_PTR:
			value = loadLong(at);
			return NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), value);
		}
	case EOP_ASSIGN:
		other = valueNode(EXPR_W(node, EXPR_RIGHT));
		node = EXPR_W(node, EXPR_LEFT);
		if (EXPR_W(node, EXPR_OP) == EOP_BITS) {
			storeBits(node, other);
			return other;
		}
		at = findAddress(node);
		storeValue(at, other);
		return other;
	case EOP_BITS:
		at = findAddress(EXPR_W(node, EXPR_LEFT));
		word = PROGRAM_WORD(at);
		if (EXPR_FLAGS[EXPR_W(node, EXPR_KIND)] & UNSIGNED_KIND) {
			word >>= EXPR_B(node, EXPR_BIT_SHIFT);
			word &= (1 << EXPR_B(node, EXPR_BIT_WIDTH)) - 1;
			segment = (unsigned)word;
		} else {
			word <<= 16 - (EXPR_B(node, EXPR_BIT_SHIFT) + EXPR_B(node, EXPR_BIT_WIDTH));
			word >>= 16 - EXPR_B(node, EXPR_BIT_WIDTH);
			segment = word;
		}
		return NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), segment);
	case EOP_POSTINC:
	case EOP_POSTDEC:
		left = valueNode(EXPR_W(node, EXPR_LEFT));
		other = NEW_EXPR_NODE_HOOK(EXPR_W(node, EXPR_OP) + (EOP_ADD - EOP_POSTINC), EXPR_W(node, EXPR_TYPE), EXPR_W(node, EXPR_LEFT),
			EXPR_W(node, EXPR_RIGHT));
		valueNode(NEW_EXPR_NODE_HOOK(EOP_ASSIGN, EXPR_W(node, EXPR_TYPE), EXPR_W(node, EXPR_LEFT), other));
		return left;
	case EOP_ADD_ASSIGN: case EOP_SUB_ASSIGN: case EOP_MUL_ASSIGN: case EOP_DIV_ASSIGN: case EOP_MOD_ASSIGN:
	case EOP_SHL_ASSIGN: case EOP_SHR_ASSIGN: case EOP_AND_ASSIGN: case EOP_OR_ASSIGN: case EOP_XOR_ASSIGN:
		other = NEW_EXPR_NODE_HOOK(EXPR_W(node, EXPR_OP) + (EOP_ADD - EOP_ADD_ASSIGN), EXPR_W(node, EXPR_TYPE),
			EXPR_W(node, EXPR_LEFT), EXPR_W(node, EXPR_RIGHT));
		return valueNode(NEW_EXPR_NODE_HOOK(EOP_ASSIGN, EXPR_W(node, EXPR_TYPE), EXPR_W(node, EXPR_LEFT), other));
	case EOP_QUESTION:
		left = valueNode(EXPR_W(node, EXPR_LEFT));
		other = EXPR_W(node, EXPR_RIGHT);
		if (EXPR_L(left, EXPR_VALUE))
			return valueNode(EXPR_W(other, EXPR_LEFT));
		else
			return valueNode(EXPR_W(other, EXPR_RIGHT));
	case EOP_ANDAND:
		left = valueNode(EXPR_W(node, EXPR_LEFT));
		if (EXPR_L(left, EXPR_VALUE)) {
			left = valueNode(EXPR_W(node, EXPR_RIGHT));
			if (EXPR_L(left, EXPR_VALUE))
				EXPR_L(left, EXPR_VALUE) = 1;
		}
		return left;
	case EOP_OROR:
		left = valueNode(EXPR_W(node, EXPR_LEFT));
		if (!EXPR_L(left, EXPR_VALUE))
			left = valueNode(EXPR_W(node, EXPR_RIGHT));
		if (EXPR_L(left, EXPR_VALUE))
			EXPR_L(left, EXPR_VALUE) = 1;
		return left;
	case EOP_CAST:
		left = valueNode(EXPR_W(node, EXPR_LEFT));
		if (EXPR_W(left, EXPR_OP) == EOP_CONST && EXPR_W(left, EXPR_KIND) == TK_NEAR_PTR && isMemberPointer(EXPR_W(left, EXPR_TYPE)))
			EXPR_L(left, EXPR_VALUE) = PROGRAM_WORD((void far *)EXPR_L(left, EXPR_VALUE));
		return BCC_NODE_TO_TYPE(left, EXPR_W(node, EXPR_TYPE));
	case EOP_BOTH:
		left = valueNode(EXPR_W(node, EXPR_LEFT));
		valueNode(EXPR_W(node, EXPR_RIGHT));
		return left;
	case EOP_COMMA:
		valueNode(EXPR_W(node, EXPR_LEFT));
		return valueNode(EXPR_W(node, EXPR_RIGHT));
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
	char *p;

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
void showExpression(register unsigned node, char far *to, int far *simple)
{
	char far *at;
	unsigned size;
	union { float f; double d; } real;
	extended x;
	REGISTER_20 unsigned type;
	REGISTER_101 unsigned count;
	long value;
	unsigned segment;

	segment = FP_SEG(to);
	outputSegment = &segment;
	outputAt = (char near *)to;
	endOfOutput = MK_FP(*outputSegment, outputAt + sizeof(valueText) - 1);
	growOutput = 0;
	type = EXPR_W(node, EXPR_TYPE);
	if (EXPR_W(node, EXPR_OP) == EOP_ADDR && EXPR_W(EXPR_W(node, EXPR_LEFT), EXPR_KIND) == TK_ARRAY) {
		node = EXPR_W(node, EXPR_LEFT);
		type = EXPR_W(node, EXPR_TYPE);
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
		if (EXPR_W(node, EXPR_KIND) == TK_UNDEFINED) {
			STRING_COPY(to, "unknown");
			return;
		}
		switch (EXPR_W(node, EXPR_OP)) {
		case EOP_CONST:
			if (EXPR_W(node, EXPR_KIND) == TK_STRUCT || EXPR_W(node, EXPR_KIND) == TK_UNION || isMemberPointer(EXPR_W(node, EXPR_TYPE)))
				at = (char far *)EXPR_L(node, EXPR_VALUE);
#ifdef BCX
			else if (haveExtended) {	/* showValueAt() is to find the value in the program */
				at = serverBlock;
				storeInProgram(at, VALUE_AT(node), sizeof(long));
			}
#endif
			else {
				value = EXPR_L(node, EXPR_VALUE);
				at = (char far *)&value;
			}
			break;
		case EOP_REAL:
			RTL_MEMMOVE(&x, VALUE_AT(node), sizeof(x));
			switch (EXPR_W(node, EXPR_KIND)) {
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
#ifdef BCX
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
		areas[3].start = PROGRAM_PSP;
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
int showValueAt(unsigned type, char far *at, int inIde, unsigned size)
{
	long value;
	unsigned offset;		/* also the size of an element */
	extended x;
#ifdef BCX
	union { float f; double d; extended x; } copy;	/* of what is in the program */
#endif
	char *prefix;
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
			if (showFlags & SHOW_DECIMAL) putDecimal((int)*(unsigned char far *)at);
			else showDigits((int)*(unsigned char far *)at, 2);
			at++;
			size--;
			if (size == 0) break;
			putChar(' ');
		}
		return 0;
	}
	n = GET_TYPE_KIND_HOOK(type);
	if ((EXPR_FLAGS + 1)[n - 1] & INTEGER_KIND) {
		READ_VALUE(&value, at, inIde, KIND_SIZE_TABLE[n * 4]);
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
	case TK_NEAR_PTR:
		if (isMemberPointer(type)) {
			memberPointerAsText(at, debugType(type));
			return 1;
		}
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

#ifdef BCX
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
		record = readEntry(T_TYPES, debugType(type), 0);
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
#ifdef BCX
		readProgram(&copy.f, at, sizeof(copy.f));
		floatToExtended(&copy.f, &x);
#else
		floatToExtended(at, &x);
#endif
		putFloat(&x, 7);
		break;
	case TK_DOUBLE:
#ifdef BCX
		readProgram(&copy.d, at, sizeof(copy.d));
		doubleToExtended(&copy.d, &x);
#else
		doubleToExtended(at, &x);
#endif
		putFloat(&x, 15);
		break;
	case TK_LDOUBLE:
#ifdef BCX
		readProgram(&copy.x, at, sizeof(copy.x));
		putFloat(&copy.x, 18);
#else
		putFloat((extended far *)at, 18);
#endif
		break;
	case TK_ARRAY:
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
	case TK_UNION: {
		unsigned memberType;
		memberRecord member;
		unsigned id;
		unsigned place;		/* of the member in the struct */
		int bit;
		unsigned number;
		char comma;

		comma = 0;
		record = readEntry(T_TYPES, debugType(type), 0);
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
	char *p;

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

	for (left = 8; !(n & 0xF0000000) && left > digits; left--)
		n <<= 4;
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
