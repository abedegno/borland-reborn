/* target: ovr201 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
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

#define EOP_SYMBOL	1		/* EXPR_LEFT is its number, EXPR_RIGHT a distance from it */
#define EOP_REAL	3		/* a constant of 80 bits */
#define EOP_REGISTER	4		/* EXPR_RIGHT is the register's place in `registers' */
#define EOP_BOTH	0x29		/* works out both and has the value of the left one */
#define EOP_BITS	0x33		/* a bit field; EXPR_LEFT is the word */
#define EOP_CAST	0x35
#define FAILED		1		/* for ERROR_JUMP_BUFFER */
#define UNSIGNED_KIND	0x20		/* in EXPR_FLAGS */
#define INTEGER_KIND	1

#define SPECIAL		0x7FFF		/* an infinity or no number */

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
extern void floatToExtended(void far *from, extended far *to);		/* seg097_0009 */
extern void doubleToExtended(void far *from, extended far *to);		/* seg097_0076 */
extern int extendedToDigits(extended far *from, int digits, int far *sign, char far *to);	/* seg101_0001 */
extern void RTL_LTOA10(long n, char far *to);
extern void RTL_ULTOA10(unsigned long n, char far *to);
extern void C45_LONGJUMP(void far *frame, int value);
extern int UNMANGLE(char far *name, char far *buffer, int size, char far *classname, char far *member, int arguments);
extern void copyProgram(void far *to, void far *from, unsigned n);	/* seg104_0014 */
extern unsigned far BCC_MESSAGE_IMAGE[];		/* 1435:0000 */

extern void showMemberFunction(void far *at, unsigned type);	/* 1314:1627 */
extern unsigned debugType(unsigned type);			/* 131A:25F0: its number in the program's symbol table */
extern int isMemberPointer(unsigned type);			/* 131A:2601 */
extern int isFunctionPointer(unsigned type);			/* 131A:262B */

extern char registerPlaces[];		/* DS:31EE: for a symbol in a register, the register's place in `registers' */

typedef struct {
	struct { unsigned width:6, isPlace:1, last:1; } flags;	/* isPlace: no member; the next one lies at .name, if width is 0 */
	unsigned name;
	unsigned type;			/* of an enum: the value */
} memberRecord;
typedef struct { char unused[4]; unsigned members; } classRecord;

#define VALUE_AT(node)	MK_FP(EXPR_POOL_SEG, (node) + EXPR_VALUE)
#define END_TEXT()	(*((char _seg *)*outputSegment + outputAt) = 0)

/* writes a character, and a 0 behind it */
void putChar(char c)
{
	int more;

	if (outputAt >= (char near *)outputEnd) {
		if (*outputSegment == _DS || *outputSegment == _SS || !moreRoom) {
			END_TEXT();
			C45_LONGJUMP(ERROR_JUMP_BUFFER, FAILED);
		}
		more = moreRoom();
		if (!more) {
			END_TEXT();
			C45_LONGJUMP(ERROR_JUMP_BUFFER, FAILED);
		}
		outputEnd += more;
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
		return (char far *)programRegisters + EXPR_W(node, EXPR_RIGHT);
	}
	_REPORT_ERROR(MSG_IRREDUCIBLE_EXPRESSION);
}

static void near storeBits(unsigned field, unsigned value)
{
	unsigned bits, mask;
	unsigned far *at;

	mask = (1 << EXPR_B(field, EXPR_BIT_WIDTH)) - 1;
	bits = EXPR_W(value, EXPR_VALUE) & mask;
	at = findAddress(EXPR_W(field, EXPR_LEFT));
	*at &= ~(mask << EXPR_B(field, EXPR_BIT_SHIFT));
	*at |= bits << EXPR_B(field, EXPR_BIT_SHIFT);
}

/* bug (read, not run): a union is not stored */
void storeValue(void far *to, unsigned node)
{
	long value;
	extended x;

	value = EXPR_L(node, EXPR_VALUE);
	switch (EXPR_W(node, EXPR_KIND)) {
	case TK_STRUCT:
		copyProgram(to, (void far *)value, SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(node, EXPR_TYPE)));
		EXPR_L(node, EXPR_VALUE) = (long)to;
		break;
	case TK_FLOAT: {
		float f;

		RTL_MEMMOVE(&x, VALUE_AT(node), sizeof(x));
		RTL_LDOUBLE_TO_FLOAT(&x, &f);
		copyProgram(to, &f, sizeof(f));
		break;
	}
	case TK_DOUBLE: {
		double d;

		RTL_MEMMOVE(&x, VALUE_AT(node), sizeof(x));
		RTL_LDOUBLE_TO_DOUBLE(&x, &d);
		copyProgram(to, &d, sizeof(d));
		break;
	}
	case TK_LDOUBLE:
		copyProgram(to, VALUE_AT(node), sizeof(x));
		break;
	case TK_ENUM:
		copyProgram(to, &value, KIND_SIZE_TABLE[EXPR_W(node, EXPR_KIND) * 4]);
		break;
	case TK_CHAR: case TK_UCHAR: case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_LONG: case TK_ULONG:
	case TK_NEAR_PTR: case TK_SEG_PTR: case TK_FAR_PTR: case TK_HUGE_PTR:
		copyProgram(to, &value, KIND_SIZE_TABLE[EXPR_W(node, EXPR_KIND) * 4]);
		break;
	}
}

/* Works NODE out, with its assignments: gives the node of the value. A struct has its address as value */
unsigned valueNode(unsigned node)
{
	unsigned other;
	extended x;
	long value, segment;
	void far *at;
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
			floatToExtended(at, &x);
			return BCC_NODE_REAL(&x, MODE_HOOK(TK_FLOAT));
		case TK_DOUBLE:
			doubleToExtended(at, &x);
			return BCC_NODE_REAL(&x, MODE_HOOK(TK_DOUBLE));
		case TK_LDOUBLE:
			return BCC_NODE_REAL(at, MODE_HOOK(TK_LDOUBLE));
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
		word = *(int far *)at;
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
			EXPR_L(left, EXPR_VALUE) = *(unsigned far *)EXPR_L(left, EXPR_VALUE);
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
	moreRoom = 0;
	outputEnd = MK_FP(*outputSegment, outputAt + sizeof(valueText) - 1);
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
	C45_LONGJUMP(ERROR_JUMP_BUFFER, FAILED);
}

/* The value of the expression NODE as text at TO; with repeatCount, so many values from its address on. *simple becomes 0 when one has
   parts, or is text */
void showExpression(register unsigned node, char far *to, int far *simple)
{
	char far *at;
	unsigned size;
	union { float f; double d; } real;
	extended x;
	unsigned count;
	long value;
	unsigned segment;
	register unsigned type;

	segment = FP_SEG(to);
	outputSegment = &segment;
	outputAt = (char near *)to;
	outputEnd = MK_FP(*outputSegment, outputAt + sizeof(valueText) - 1);
	moreRoom = 0;
	type = EXPR_W(node, EXPR_TYPE);
	if (EXPR_W(node, EXPR_OP) == EOP_ADDR && EXPR_W(EXPR_W(node, EXPR_LEFT), EXPR_KIND) == TK_ARRAY) {
		node = EXPR_W(node, EXPR_LEFT);
		type = EXPR_W(node, EXPR_TYPE);
	}
	if (repeatCount > 0) {
		count = repeatCount;
		if (showFlags & SHOW_MEMORY) {
			count = 1;
			size = repeatCount;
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
			break;
		}
		count = 1;
		size = SIZE_OF_TYPE_CHECKED_HOOK(type);
	}
	for (;;) {
		if (!showValueAt(type, at, size)) *simple = 0;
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
	char text[66];
	char plain[80];
	char module[66];
	moduleRecord *m;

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
	if (number > headerOfSymbols.globals) {
		m = 0;
		for (n = headerOfSymbols.modules; n > 0; n--, m++)
			if ((modules + m)->symbols <= number && (modules + m)->symbols + (modules + m)->symbolCount > number) break;
		if (n) {
			putChar('.');
			p = STRING_COPY(module, loadName((modules + m)->name));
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
		if (headerOfSymbols.flags & DF_CASE) putChar(*name);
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

	number = nearestAt(1, headerOfSymbols.symbols, FP_SEG(at), FP_OFF(at), 0, &nearest);
	if (!number) return 0;
	if (before) putChar(before);
	return showSymbol(&nearest, number, FP_OFF(at));
}

static struct area { unsigned start; char far *name; } areas[] = {
	{ 0, " Interrupt vector table" },
	{ 0x40, " BIOS Data area" },
	{ 0x50, " MSDOS / TSR's" },
	{ 0, " Borland C++" },		/* these three are filled in by showArea() */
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

/* The value of TYPE at AT as text, SIZE bytes. Returns 1 for a plain value; 0 when it has parts, or is text */
int showValueAt(unsigned type, char far *at, unsigned size)
{
	long value;
	unsigned offset;		/* also the size of an element */
	extended x;
	char *prefix;
	char far *pointer;
	typeRecord far *record;
	char text[66];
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
		copyProgram(&value, at, KIND_SIZE_TABLE[n * 4]);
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
			showMemberFunction(at, debugType(type));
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

		if (GET_TYPE_KIND_HOOK(type) == TK_CHAR) constant = loadByte(at);
		else constant = loadWord(at);
		showValueAt(MODE_HOOK(TK_SHORT), (char far *)&constant, sizeof(constant));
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
		floatToExtended(at, &x);
		putFloat(&x, 7);
		break;
	case TK_DOUBLE:
		doubleToExtended(at, &x);
		putFloat(&x, 15);
		break;
	case TK_LDOUBLE:
		putFloat((extended far *)at, 18);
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
			showValueAt(type, at, offset);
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
		int bits;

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
					bits = *(int far *)(at + place);
					if (EXPR_FLAGS[GET_TYPE_KIND_HOOK(memberType)] & UNSIGNED_KIND) {
						bits >>= bit;
						bits &= (1 << member.flags.width) - 1;
					} else {
						bits <<= 16 - (bit + member.flags.width);
						bits >>= 16 - member.flags.width;
					}
					showValueAt(memberType, (char far *)&bits, 1);
				} else
					showValueAt(memberType, at + place, 1);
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
   bug (read, not run): an infinity shows as NAN, because its top bit of the mantissa is set and .m3 is therefore not 0 */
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
