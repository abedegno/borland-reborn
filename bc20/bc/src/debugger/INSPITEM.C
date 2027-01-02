/* target: ovr196 */
/* opts: -mm -p -Y -Z -d -y */
/* in 3.0: 179 at 0000 */
/* cc in 3.0: BC30 */
/* opts in 3.0: -K -d -b- */
/* INSPITEM.C: the debugger: what an Inspector window shows. A value is a block of memory with a record (inspectedItem), its texts and,
   for a class, a list of its members; the texts of a line are put behind them when the window asks for them. The declaration of a
   type as text is here, too */
/* shared with bcc/src: the capitals and small letters matter for the place in _BSS, not for the public name */
#define EVALUATION_JUMP_BUFFER	Evaluation_jump_buffEr
#include "NAMES30.H"
#include "RTL.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "LOADPROG.H"
#include "DEBUGTAB.H"
#include "EVALUATE.H"
#include "SHOWVAL.H"
#include "VERSION.H"

/* ---- the variables. 2.0 places them by their names (DEBUGTAB.H says why some names stand for longer ones), 3.0 the last one first */
#define nextName		nextFoundPlace
#define dataSegment		dataSegmentSet
#define stackSegment		stackSegmentData
#define savedNames		savedNamesShared
#define declarationLength	declarationLengthVariable
#define declarationEnd		ownDeclarationEnd

unsigned dataSegment;		/* places for a segment, for outputSegment */
unsigned stackSegment;
#include "INSPITEM.H"
char namesAreSaved;
char namesAreRepeated;
unsigned shownSize;
unsigned far *itemBlock;
unsigned itemUsed;
unsigned itemRoom;
unsigned errnoIsIn;
unsigned codeOfMain;
unsigned EVALUATION_JUMP_BUFFER[sizeof(catchFrame) / sizeof(unsigned)];
unsigned savedNames;
foundName near *nextName;	/* for foundBefore() */
int roomForValue;		/* how much longer the text of a value may become */
char _ss *typeBuffer;
char _ss *declarationEnd;
unsigned declarationLength;
char near *valueStart;

#define FIRST_OWN_TYPE	0x18		/* the numbers below are types that every program has */
#define BLOCK_STEP	0x100
#define VALUE_STEP	0x40
#define VALUE_LENGTH	0xFA		/* the most characters */
#define NEW_TEXT	0xFFFF		/* showValue(): in the item's block */
/* how showValue() shows a value */
typedef enum {
	VALUE_INSIDE,			/* an element, or what a pointer leads to; a pointer is followed */
	VALUE_LINE,			/* a line of its own: a number decimal and hexadecimal, a pointer with the text it leads to */
	VALUE_MEMBER			/* a member of a struct: a pointer is only an address */
} valueWay;
#define DECLARED	80
/* the memory model in a module's options, numbered as the compiler's MM_ */
#define MODEL_MEDIUM	2
#define MODEL_COMPACT	3
#define MODEL_LARGE	4
#define MODEL_HUGE	5

char showInherited = 1, showFunctions = 1, showDecimal = 1, showHex = 1;
unsigned USE_STATE = 0;
static int (far *growText)(void) = getTextRoom;

#ifdef BC30
#define KIND_20_TO_MEMBER	KIND_UNKNOWN
#else
#define KIND_20_TO_MEMBER	KIND_TO_MEMBER
#endif
char typeKinds[] = {		/* by TID_ */
	KIND_UNKNOWN, KIND_UNKNOWN, KIND_UNKNOWN, KIND_ARRAY,	/* 0x00 */
	KIND_NUMBER, KIND_NUMBER, KIND_NUMBER, KIND_FLOAT,	/* 0x04 */
	KIND_NUMBER, KIND_NUMBER, KIND_NUMBER, KIND_FLOAT,	/* 0x08 */
	KIND_UNKNOWN, KIND_FLOAT, KIND_FLOAT, KIND_FLOAT,	/* 0x0C */
	KIND_FLOAT, KIND_UNKNOWN, KIND_UNKNOWN, KIND_UNKNOWN,	/* 0x10 */
	KIND_UNKNOWN, KIND_POINTER, KIND_POINTER, KIND_POINTER,	/* 0x14 */
	KIND_POINTER, KIND_POINTER, KIND_ARRAY, KIND_ARRAY,	/* 0x18 */
	KIND_ARRAY, KIND_ARRAY, KIND_STRUCT, KIND_STRUCT,	/* 0x1C */
	KIND_STRUCT, KIND_STRUCT, KIND_NUMBER, KIND_FUNCTION,	/* 0x20 */
	KIND_FUNCTION, KIND_UNKNOWN, KIND_UNKNOWN, KIND_UNKNOWN,	/* 0x24 */
	KIND_LEADS_ON, KIND_LEADS_ON, KIND_NUMBER, KIND_NUMBER,	/* 0x28 */
	KIND_FUNCTION, KIND_FUNCTION, KIND_STRUCT, KIND_UNKNOWN,	/* 0x2C */
	KIND_POINTER, KIND_FLOAT, KIND_ARRAY, KIND_20_TO_MEMBER,	/* 0x30 */
#ifdef BC30
	KIND_POINTER, KIND_POINTER, KIND_UNKNOWN, KIND_UNKNOWN,	/* 0x34 */
	KIND_TO_MEMBER	/* 0x38 */
#else
	KIND_POINTER, KIND_POINTER	/* 0x34 */
#endif
};
static char segmentLetters[] = { 'd', 'e', 'c', 's', 'd', 'f', 'g' };	/* by the register of a near pointer */

static int near countMembers(unsigned member);
/* INIDE: the value lies in the IDE's own memory, not in the program. Only BCX.OVY needs to know: see DEBUGTAB.H */
#ifdef REAL_MODE_PROGRAM
#define NOTE_PLACE(inside)	inIde = inside
#else
#define NOTE_PLACE(inside)
#define tryShowValue(type, place, inIde, how, index, text, segment, size)	tryShowValue(type, place, how, index, text, segment, size)
#define showValue(type, place, inIde, how, index, text, segment, size)	showValue(type, place, how, index, text, segment, size)
#endif
static void near tryShowValue(unsigned type, void far * far *place, int inIde, valueWay how, int index, char near *text, unsigned far *segment, unsigned size);
static void near showValue(unsigned type, void far * far *place, int inIde, valueWay how, int index, char near *text, unsigned far *segment, unsigned size);

/* SIZE bytes more in the item's block: their offset. Without memory the program goes to the last SETJUMP(EVALUATION_JUMP_BUFFER) */
unsigned reserveRoom(unsigned size)
{
	register unsigned at;

	at = itemUsed;
	itemUsed += size;
	if (itemUsed < at) C0_TERMINATE(2);
	if (itemUsed > itemRoom) {
		itemRoom = itemUsed + BLOCK_STEP - 1 & ~(BLOCK_STEP - 1);
		if (!itemRoom) C0_TERMINATE(2);
		if (RESIZE_POOL_BLOCK(itemBlock, itemRoom)) {
			USE_STATE = 0;
			LONG_JUMP(EVALUATION_JUMP_BUFFER, -1);
		}
	}
	return at;
}

/* for growOutput of SHOWVAL.C */
int getTextRoom(void)
{
	register int n;

	if (roomForValue) {
		n = roomForValue > VALUE_STEP ? VALUE_STEP : roomForValue;
		roomForValue = roomForValue - n;
		reserveRoom(n);
		return n;
	}
	return 0;
}

/* takes a bit field out of VALUE; ID says whether it has a sign */
static unsigned near bitsOf(unsigned value, int shift, int width, int id)
{
	unsigned n, limit;

	if (width == 16) return value;
	limit = 1 << width;
	n = value >> shift & limit - 1;
	if (id == TID_SCHAR || id == TID_SINT)
		if (n & limit >> 1) n -= limit;
	return n;
}

/* Does the item belong to a program that is no longer loaded? */
int isOld(unsigned far *block)
{
	register inspectedItem near *item;

	itemBlock = block;
	item = 0;
	dataSegment = _DS;
	stackSegment = _SS;
	if (!symbolsLoaded && ITEM(type) >= FIRST_OWN_TYPE) {
old:
		ITEM(flags) |= IF_OLD;
		return 1;
	}
	if (ITEM(timeOfProgram) != timeOfProgram && (ITEM(nameCount) || ITEM(type) >= FIRST_OWN_TYPE))
		goto old;
	ITEM(flags) &= ~IF_OLD;
	return 0;
}

/* Makes an item in BLOCK of the expression TEXT, whose names are looked up at PLACE */
int inspect(char far *text, unsigned far *block, textPlace place, int unused)
{
	inspectedItem near *item;
	unsigned type;
	void far *at;
	int isPlace, hasAddress;
	unsigned registerNumber;
	bitPlace bits;
#ifndef BC30
	unsigned segment;
#endif

	dataSegment = _DS;
	stackSegment = _SS;
	itemBlock = block;
	item = 0;
	itemUsed = itemRoom = sizeof(inspectedItem);
	if (RESIZE_POOL_BLOCK(block, itemRoom)) return ITEM_NO_ROOM;
	USE_STATE = 1;
	if (SET_JUMP(EVALUATION_JUMP_BUFFER)) return ITEM_NO_ROOM;
	ITEM(noText) = itemRoom - 1;
	*((char _seg *)*itemBlock + ITEM(noText)) = 0;
	setEvaluationPlace(place);
	ITEM(place) = inspectedPlace;
	resultText = valueText;
	namesAreSaved = 1;
	namesAreRepeated = 0;
	savedNames = 0;
	ITEM(names) = (foundName near *)HEAPBLOCKSIZE(block);
#ifdef BC30
	if (itemFromExpression(text, &at, &bits, &type, &registerNumber, &isPlace, &hasAddress)) {
#else
	segment = FP_SEG(text);
	if (itemFromExpression(&segment, (char *)text, &at, &bits, &type, &registerNumber, &isPlace, &hasAddress)) {
#endif
failed:
		STRING_COPY(TOKEN_TEXT_BUFFER, resultText);
		USE_STATE = 0;
		namesAreSaved = 0;
		return ITEM_WRONG;
	}
	if (!type) {
		STRING_COPY(resultText, "Cannot inspect: type not available");
		goto failed;
	}
	if (symbolsLoaded) {
		if (type > tableHeader.types) {
corrupted:
			STRING_COPY(resultText, "Internal error: debug info corrupted");
			goto failed;
		}
	} else if (type >= FIRST_OWN_TYPE)
		goto corrupted;
	namesAreSaved = 0;
	ITEM(nameCount) = savedNames;
	return describeInspected(text, text, at, registerNumber + 1, bits, type, isPlace, hasAddress, 0);
}

/* gives the memory back that the texts of the lines have taken */
void trim(unsigned far *block)
{
	register inspectedItem near *item;

	itemBlock = block;
	item = 0;
	RESIZE_POOL_BLOCK(block, ITEM(used));
}

/* does nothing, and nothing calls it */
void doneItem(unsigned far *block)
{
}

/* how the next items are shown: with inherited members, with functions, numbers decimal and hexadecimal */
void setFormat(int inherited, int functions, int decimal, int hex)
{
	showInherited = inherited;
	showFunctions = functions;
	showDecimal = decimal;
	showHex = hex;
}

/* whether functions are far where the current module does not say it */
int farCalls(void)
{
	register int model;

	model = FIELD(allModules, currentModule, options).model;
	return model == MODEL_MEDIUM || model == MODEL_LARGE || model == MODEL_HUGE;
}

/* was the current module compiled in the compact or large model.
   bug (read, not run): the huge model is not asked for, so the pointers of a module compiled with it are declared as
   in a model with near data: `far *' where the source has `*' */
int hasFarData(void)
{
	register int model;

	model = FIELD(allModules, currentModule, options).model;
	return model == MODEL_COMPACT || model == MODEL_LARGE;
}

unsigned sizeOfTypeNumber(unsigned type)
{
	return ((wholeType far *)readEntry(T_TYPES, type, 0))->size;
}

/* the program's segment for a near pointer; KIND is that of the pointer's type */
unsigned segmentRegister(char kind)
{
	switch (kind) {
	default:
	case 4:
		return programRegisters->ds;
	case 1:
		return programRegisters->es;
	case 2:
		return programRegisters->cs;
	case 3:
		return programRegisters->ss;
	}
}

static char near *distances[] = { "near ", "far ", "" };
static struct plainType { unsigned id; char near *name; } plainTypes[] = {
	{ TID_SCHAR, "char" },
	{ TID_UCHAR, "unsigned char" },
	{ TID_SINT, "int" },
	{ TID_UINT, "unsigned int" },
	{ TID_SLONG, "long" },
	{ TID_ULONG, "unsigned long" },
	{ TID_FLOAT, "float" },
	{ TID_DOUBLE, "double" },
	{ TID_EXTENDED, "long double" },
	{ TID_VOID, "void" },
	{ 0, 0 }		/* the name is the 0 at the start of DGROUP */
};

/* the name of a type that is not made of others */
static void near typeName(wholeType far *type, char far *to)
{
	register struct plainType near *p;
	register int id;

	id = type->id;
	if (id == TID_ENUM) {
		STRING_COPY(to, "enum ");
		to += 5;
	}
	if (type->name)
		STRING_COPY(to, loadName(type->name));
	else {
		for (p = plainTypes; *p->name; p++)
			if (p->id == id) {
				STRING_COPY(to, p->name);
				return;
			}
		if (type->id == TID_LABEL) {
			if (type->info) STRING_COPY(to, "far ");
			STRING_APPEND(to, "label");
		} else if (type->id != TID_ENUM)
			STRING_COPY(to, "**UNKNOWN**");
	}
}

#define PART(text)	((char far *)(text))
#define SO_FAR	0x10001L		/* for addParts(): what typeBuffer holds now */

/* Puts texts in front of the declaration or behind it; the last argument is 0L */
static void near cdecl addParts(int inFront, char far *part, ...)
{
	char far * _ss *next;
	char _ss *before;
	char far *text;
	register unsigned n;
	register int room;

	room = DECLARED - declarationLength - 1;
	if (room <= 0) return;
	next = &part;
	if (inFront) {
		declarationLength = 0;
		before = declarationEnd;
	}
	while ((text = *next++) != 0) {
		if (text == (char far *)SO_FAR) {
			text = typeBuffer;
			n = before - (char _ss *)text;
		} else
			n = STRING_LENGTH(text);
		if (n > room) n = room;
		RTL_MEMMOVE(declarationEnd, text, n);
		declarationEnd += n;
		declarationLength += n;
	}
	*declarationEnd = 0;
	if (inFront) {
		RTL_MEMMOVE(typeBuffer, before, declarationLength + 1);
		declarationEnd = typeBuffer + declarationLength;
	}
}

/* bug (3.0, read, not run): the number of a pointer to a member is the old one in these two places */
#define NEEDS_BRACKETS(id) \
	((id) == TID_NEAR || (id) == TID_FAR || (id) == TID_NAMED_SEG || (id) == TID_TO_MEMBER_20 || (id) == TID_SEG)

/* The declaration of NAME, or only the type when NAME is 0, in at most SIZE characters */
void declaration(unsigned type, register char _ss *to, char far *name, unsigned size)
{
	unsigned _ss *next;
	unsigned _ss *each;
	unsigned id;
	int first;
	wholeType t;
	char text[DECLARED];
	unsigned chain[16];

	*to = 0;
	/* match: the far pointer keeps the order of the comparison */
	for (next = chain; next < (unsigned far *)&chain[16]; next++) {
		register int kind;

		readEntry(T_TYPES, type, &t);
		id = t.id;
		kind = typeKinds[id];
		if (t.name && kind != KIND_STRUCT) {
			STRING_COPY(to, loadName(t.name));
			STRING_APPEND(to, " ");
			break;
		}
		if (kind != KIND_POINTER && kind != KIND_FUNCTION && kind != KIND_TO_MEMBER && kind != KIND_ARRAY) break;
		*next = type;
		type = t.to;
	}
	if (*to == 0) {
		switch (id) {
		case TID_CLASS: {
			classRecord far *c;

			c = readEntry(T_CLASSES, t.to, 0);
			STRING_COPY(to, c->flags & CLASS_IS_STRUCT ? (char near *)"struct " : (char near *)"class ");
#ifdef BC30
			if (t.name) {
				char itsName[SYMBOL_ROOM];

				unmangleName(loadName(t.name), itsName, SYMBOL_ROOM - 2, 0, 0, 2);
				STRING_APPEND(to, itsName);
			}
#else
			if (t.name) STRING_APPEND(to, loadName(t.name));
#endif
			break;
		}
		case TID_STRUCT:
		case TID_BIG_STRUCT:
			STRING_COPY(to, "struct ");
			if (t.name) STRING_APPEND(to, loadName(t.name));
			break;
		case TID_UNION:
		case TID_BIG_UNION:
			STRING_COPY(to, "union ");
			if (t.name) STRING_APPEND(to, loadName(t.name));
			break;
		default:
			typeName(&t, to);
			break;
		}
		STRING_APPEND(to, " ");
	}
	size -= STRING_LENGTH(to);
	typeBuffer = text;
	if (name) STRING_COPY(typeBuffer, name);
	else *typeBuffer = 0;
	declarationLength = STRING_LENGTH(typeBuffer);
	declarationEnd = typeBuffer + declarationLength;
	first = 1;
	for (each = chain; each < next; each++) {
		unsigned count;
		char number[6];
		int distance;
		classRecord far *c;
		char near *words;
		wholeType t2, target;

		readEntry(T_TYPES, *each, &t2);
		switch (t2.id) {
		case TID_FUNCTION:
		case TID_PROTOTYPE:
		case TID_SPECIAL:
			if (NEEDS_BRACKETS(id)) addParts(1, PART("("), SO_FAR, PART(")"), 0L);
			if (!first || declarationEnd[-1] != ')') addParts(0, PART("()"), 0L);
			distance = 0;
			switch (((typeRecord near *)&t2)->info) {
			case 5:
				distance = 1;
			case 1:
				words = "pascal ";
				break;
			case 4:
				distance = 1;
			case 0:
				words = "";
				break;
			case 7:
				words = "interrupt ";
				distance = farCalls();
				break;
			}
			if (farCalls() == distance) distance = 2;
			addParts(1, PART(words), PART(distances[distance]), SO_FAR, 0L);
			break;
		case TID_ARRAY:
			if (NEEDS_BRACKETS(id)) addParts(1, PART("("), SO_FAR, PART(")"), 0L);
			number[0] = 0;
			count = t2.size / sizeOfTypeNumber(t2.to);
			if (count) formatInto(number, "%u", count);
			addParts(0, PART("["), PART(number), PART("]"), 0L);
			break;
		case TID_NEAR_REF:
			words = hasFarData() ? "near " : "";
			addParts(1, PART(words), PART("&"), SO_FAR, 0L);
			break;
		case TID_FAR_REF:
			words = hasFarData() ? "" : "far ";
			addParts(1, PART(words), PART("&"), SO_FAR, 0L);
			break;
		case TID_FAR:
			if (t2.info == 1) words = "huge *";
			else words = hasFarData() ? "*" : "far *";
			addParts(1, PART(words), SO_FAR, 0L);
			break;
		case TID_NEAR: {
			char letter;

			readEntry(T_TYPES, t2.to, &target);
			if (typeKinds[target.id] == KIND_FUNCTION) letter = 'c';
			else letter = 'd';
			if (segmentLetters[t2.info] == letter)
				words = hasFarData() ? "near *" : "*";
			else {
				words = "_Xs *";
				words[1] = segmentLetters[t2.info];
			}
			addParts(1, PART(words), SO_FAR, 0L);
		}
			break;
		case TID_NAMED_SEG:
			addParts(1, PART("* \""), loadName(t2.more[0]), PART("\" "), SO_FAR, 0L);
			break;
		case TID_SEG:
			addParts(1, PART("_seg *"), SO_FAR, 0L);
			break;
		case TID_TO_MEMBER:
			c = readEntry(T_CLASSES, t2.more[0], 0);
			addParts(1, loadName(c->name), PART("::*"), SO_FAR, 0L);
			break;
		}
		id = t2.id;
		first = 0;
	}
	STRING_APPEND_N(to, text, size);
	size = STRING_LENGTH(to);
	if (to[size - 1] == ' ') to[size - 1] = 0;
}

/* the segment of a pointer into a segment with a name; not finished, the number stands for it.
   bug (seen by running): the Inspector of such a pointer shows what lies at ABCD: */
static unsigned near namedSegment(unsigned name)
{
	return 0xABCD;
}

static void near putDigit(int n)
{
	putChar(n > 9 ? n + 'A' - 10 : n + '0');
}

static void near putByte(unsigned char n)
{
	putDigit(n >> 4);
	putDigit(n & 0x0F);
}

static void near putWord(unsigned n)
{
	putByte(n >> 8);
	putByte(n);
}

/* the name that VALUE has in an enum, as a remark */
static void near showEnumName(unsigned value, register unsigned member)
{
	memberRecord far *m;
	char name[SYMBOL_ROOM];

	for (;; member++) {
		m = readEntry(T_MEMBERS, member, 0);
		if (m->type == value) {
			STRING_COPY(name, loadName(m->name));
			putText(" /* ");
			putText(name);
			putText(" */");
			break;
		} else if (m->flags.last)
			break;
	}
}

/* 1: the text at AT, up to its 0, has only characters of ASCII that show */
static int near isPrintable(char far *at)
{
	register int c;

	while ((c = (unsigned char)loadByte(at)) != 0) {
		at++;
		if (c < ' ' || c >= 0x7F) return 0;
	}
	return 1;
}

static char near *registerNames[] = {
	"AX", "CX", "DX", "BX", "SP", "BP", "SI", "DI", "AL", "CL", "DL", "BL", "AH", "CH", "DH", "BH", "ES", "CS", "SS", "DS", "*error*"
};
#define REGISTERS	20

/* the name of the register at PLACE of `registers' */
static char near *registerName(int place, int isByte)
{
	register unsigned i;

	for (i = 0; i < REGISTERS; i++)
		if (registerPlaces[i] == place) break;
	if (isByte && i < 4) i += 8;
	return registerNames[i];
}

/* Fills the item in itemBlock with what is known of a value; AGAIN: only the address and the value, for a refresh */
int describeInspected(char far *expression, char far *title, void far *at, unsigned registerNumber, bitPlace bits, unsigned type,
	int isPlace, int hasAddress, int again)
{
	unsigned shown;
	int kind;
	char far *value;
#ifdef REAL_MODE_PROGRAM
	int inIde;			/* the value is in N, not in the program */
#endif
	unsigned n, functions;
	void far *start;
	unsigned length;
	segmentRecord far *segment;
	register inspectedItem near *item;
	register char _ss *end;
	wholeType t;
	char text[VALUE_LENGTH];

	item = 0;
	shown = type;
	if (!again) {
		if (expression) {
			ITEM(expression) = (char near *)reserveRoom(STRING_LENGTH(expression) + 1);
			STRING_COPY(IN_ITEM(ITEM(expression)), expression);
		}
		ITEM(title) = (char near *)reserveRoom(STRING_LENGTH(title) + 1);
		STRING_COPY(IN_ITEM(ITEM(title)), title);
		ITEM(flags) = hasAddress ? 0 : IF_CONSTANT;
		ITEM(registerNumber) = registerNumber;
		ITEM(lines) = ITEM(functions) = 0;
		ITEM(typeText) = ITEM(valueText) = ITEM(expression) + STRING_LENGTH(IN_ITEM(ITEM(expression)));
	}
	ITEM(timeOfProgram) = timeOfProgram;
	readEntry(T_TYPES, type, &t);
	kind = typeKinds[t.id];
	if (kind == KIND_FUNCTION) isPlace = 1;
	text[0] = 0;
	end = text;
	if (hasAddress) {
		if (isPlace) {
			if (registerNumber)
				formatInto(end, "Register (%s)", (char far *)registerName(registerNumber - 1, type == PLAIN_UCHAR));
			else if (!at && t.id == TID_SPECIAL) {
				STRING_COPY(end, "**inline**");
				isPlace = 0;
			} else {
				formatInto(end, "%04X:%04X", FP_SEG(at), FP_OFF(at));
				if (bits.width) {
					char where[20];

					formatInto(where, " [bits %u..%u]", bits.shift, bits.shift + bits.width - 1);
					STRING_APPEND(end, where);
				}
			}
		} else
			STRING_COPY(end, "Constant");
		end += STRING_LENGTH(end);
	}
	ITEM(type) = type;
	ITEM(typeId) = t.id;
	ITEM(at) = at;
	ITEM(bits) = bits;
	if (!again) {
		char words[DECLARED];

		declaration(shown, words, 0, DECLARED);
		ITEM(typeText) = (char near *)reserveRoom(STRING_LENGTH(words) + 1);
		STRING_COPY(IN_ITEM(ITEM(typeText)), words);
		ITEM(usedWithoutValue) = itemUsed;
	}
	value = at;
	if (kind == KIND_POINTER && hasAddress) {
		*end++ = ' ';
		*end++ = 0xAF;			/* a double arrow */
		*end++ = ' ';
		tryShowValue(type, &value, 0, VALUE_LINE, 0, (char *)end, &stackSegment, VALUE_LENGTH - STRING_LENGTH(text) - 1);
	}
	ITEM(addressText) = (char near *)reserveRoom(STRING_LENGTH(text) + 1);
	STRING_COPY(IN_ITEM(ITEM(addressText)), text);
	if (again) {
		/* the parts stay as they are */
	} else {
		if (kind != KIND_POINTER) ITEM(usedWithoutValue) = itemUsed;
		if (kind == KIND_POINTER || kind == KIND_ARRAY) ITEM(flags) |= IF_POINTER;
		ITEM(lines) = ITEM(functions) = 0;
		ITEM(kind) = ITEM_VALUE;
	}
	NOTE_PLACE(0);
	if (bits.width) {
		readProgram(&n, at, sizeof(n));
		n = bitsOf(n, bits.shift, bits.width, t.id);
		at = &n;
		NOTE_PLACE(1);
	}
	switch (kind) {
	case KIND_FUNCTION: {
		unsigned number;
		scope locals;

		ITEM(kind) = ITEM_FUNCTION;
		segment = findSegment(FP_SEG(value), FP_OFF(value));
		if (segment) {
			number = blockWithOffset(segment, FP_OFF(value), &locals);
			if (number) {
				ITEM(scopeNumber) = number;
				ITEM(lines) = locals.symbolCount;
			}
		}
		ITEM(line) = lookUpLine(at, &start, &length);
		break;
	}
	case KIND_NUMBER:
	case KIND_FLOAT:
	case KIND_LEADS_ON:
	case KIND_TO_MEMBER:
		if (hasAddress) {
			tryShowValue(type, &at, inIde, VALUE_LINE, 0, 0, itemBlock, NEW_TEXT);
			ITEM(valueText) = valueStart;
			if (isPlace && t.id != TID_TO_MEMBER_20) ITEM(flags) |= IF_CHANGEABLE;
		}
		break;
	case KIND_POINTER:
		ITEM(kind) = ITEM_PARTS;
		type = t.to;
		if ((type == PLAIN_CHAR || type == PLAIN_UCHAR) && t.id != TID_NEAR_REF && t.id != TID_FAR_REF) {
			if (hasAddress) {
				char c;

				for (;;) {
					c = loadByte(value);
					if (c == 0) break;
					if (++ITEM(lines) == 0xFFFF) break;
					value++;
				}
			}
			if (ITEM(lines) == 0) ITEM(lines)++;
			break;
		}
		readEntry(T_TYPES, type, &t);
		if (t.id == TID_VOID) {
			ITEM(flags) &= ~IF_POINTER;
			break;
		}
		if (typeKinds[t.id] != KIND_STRUCT) {
			ITEM(lines) = 1;
			break;
		}
	case KIND_STRUCT: {
		unsigned allFunctions, all;

		if (again) break;
		n = functions = 0;
		if (t.id == TID_CLASS) {
			ITEM(members) = listClass(t.to, value, &all, &allFunctions);
			ITEM(allFunctions) = allFunctions;
			ITEM(allMembers) = all;
			ITEM(withFunctions) = showFunctions;
			ITEM(withInherited) = showInherited;
			countMembersShown(itemBlock, &n, &functions);
			ITEM(usedWithoutValue) = itemUsed;
		} else
			n = countMembers(t.to);
		ITEM(kind) = ITEM_PARTS;
		ITEM(lines) = n;
		ITEM(functions) = functions;
		break;
	}
	case KIND_ARRAY:
		if (again) break;
		ITEM(lines) = t.size / sizeOfTypeNumber(t.to);
		ITEM(kind) = ITEM_PARTS;
		break;
	default:
		ITEM(valueText) = (char near *)reserveRoom(STRING_LENGTH("**UNKNOWN**") + 1);
		STRING_COPY(IN_ITEM(ITEM(valueText)), "**UNKNOWN**");
		break;
	}
	ITEM(used) = itemUsed;
	ITEM(size) = itemRoom;
	USE_STATE = 0;
	return ITEM_GOOD;
}

/* The pointer at AT, whose type is TYPE. bug (seen by running): for a _seg pointer the segment is whatever lies behind the pointer; its own
   word, the segment, is cleared like an offset */
void far *whatItPointsTo(void far *at, wholeType far *type)
{
	void far *to;

	readProgram(&to, at, sizeof(to));
	switch (type->id) {
	case TID_NEAR:
		SEGMENT_OF(to) = segmentRegister(type->info);
		break;
	case TID_FAR:
	case TID_FAR_REF:
		break;
	case TID_NEAR_REF:
		SEGMENT_OF(to) = segmentRegister(0);
		break;
	case TID_SEG:
		OFFSET_OF(to) = 0;
		break;
	case TID_NAMED_SEG:
		SEGMENT_OF(to) = namedSegment(type->more[0]);
		break;
	}
	return to;
}

/* showValue(); an error ends the text */
static void near tryShowValue(unsigned type, void far * far *place, int inIde, valueWay how, int index, char near *text, unsigned far *segment, unsigned size)
{
	if (!SET_JUMP(ERROR_JUMP_BUFFER)) showValue(type, place, inIde, how, index, text, segment, size);
}

/* Shows the value of the type TYPE at *PLACE; for a pointer, that of element INDEX, and *PLACE becomes what it points to. HOW is
   VALUE_. The text goes to TEXT in *SEGMENT, SIZE bytes; NEW_TEXT: to valueStart in the item's block;
   0: it goes on with the last one */
static void near showValue(register unsigned type, void far * far *place, int inIde, valueWay how, int index, char near *text, unsigned far *segment, unsigned size)
{
	char far *at;
	char near *start;
	union {
		char c;
		unsigned char byte;
		int i;
		unsigned u;
		long l;
		unsigned long ul;
		unsigned words[5];
	} value;
	unsigned offset, itsSegment;
	REGISTER_BEFORE_30 int id;
	wholeType t;

	if (size) {
		outputSegment = segment;
		if (size == NEW_TEXT) {
			outputAt = valueStart = (char near *)reserveRoom(VALUE_STEP);
			size = VALUE_STEP;
			roomForValue = VALUE_LENGTH - VALUE_STEP;
			growOutput = growText;
		} else {
			outputAt = text;
			growOutput = 0;
		}
		endOfOutput = MK_FP(*outputSegment, outputAt + size - 1);
	}
	at = *place;
	READ_VALUE(&value, at, inIde, sizeof(value));
	readEntry(T_TYPES, type, &t);
	id = t.id;
	switch (id) {
	case TID_SCHAR:
	case TID_UCHAR:
		if (value.byte < 0x80) {
			literalChar(value.c);
			putText(" ");
		}
		if (!showDecimal) goto hexByte;
		if (id == TID_SCHAR) putDecimal(value.c);
		else putUnsigned(value.byte);
		if (showHex && how == VALUE_LINE) {
			putText(" (");
hexByte:
			putText("0x");
			putByte(value.c);
			if (showDecimal) putChar(')');
		}
		break;
	case TID_SINT:
		if (!showDecimal) goto hexInt;
		putDecimal(value.i);
		if (showHex && how == VALUE_LINE) {
			putText(" (");
hexInt:
			putText("0x");
			putWord(value.u);
			if (showDecimal) putChar(')');
		}
		break;
	case TID_UINT:
		if (!showDecimal) goto hexUnsigned;
		putUnsigned(value.u);
		if (showHex && how == VALUE_LINE) {
			putText(" (");
hexUnsigned:
			putText("0x");
			putWord(value.u);
			if (showDecimal) putChar(')');
		}
		break;
	case TID_SLONG:
		if (!showDecimal) goto hexLong;
		putDecimal(value.l);
		putChar('L');
		if (showHex && how == VALUE_LINE) {
			putText(" (");
hexLong:
			putText("0x");
			putWord(value.l >> 16);
			putWord(value.l);
			if (showDecimal) putChar(')');
		}
		break;
	case TID_ULONG:
		if (!showDecimal) goto hexUnsignedLong;
		putUnsigned(value.ul);
		putChar('L');
		if (showHex && how == VALUE_LINE) {
			putText(" (");
hexUnsignedLong:
			putText("0x");
			putWord(value.ul >> 16);
			putWord(value.ul);
			if (showDecimal) putChar(')');
		}
		break;
	case TID_FLOAT: {
		extended x;
		float f;

		READ_VALUE(&f, at, inIde, sizeof(f));
		floatToExtended(&f, &x);
		putFloat(&x, 7);
	}
		break;
	case TID_DOUBLE: {
		extended x;
		double d;

		READ_VALUE(&d, at, inIde, sizeof(d));
		doubleToExtended(&d, &x);
		putFloat(&x, 15);
	}
		break;
	case TID_EXTENDED: {
		extended x;

		READ_VALUE(&x, at, inIde, sizeof(x));
		putFloat(&x, 18);
	}
		break;
	case TID_NEAR:
	case TID_FAR:
	case TID_SEG:
	case TID_NAMED_SEG:
	case TID_NEAR_REF:
	case TID_FAR_REF:
		start = outputAt;
		offset = value.u;
		if (id == TID_NEAR) {
			if (offset == 0) {
				putText("NULL");
				break;
			}
			putChar(segmentLetters[t.info]);
			putChar('s');
			itsSegment = segmentRegister(t.info);
		} else if (id == TID_NEAR_REF) {
			putText("ds");
			itsSegment = segmentRegister(0);
		} else {
			if (id == TID_SEG) {
				itsSegment = offset;
				offset = 0;
			} else if (id == TID_NAMED_SEG)
				itsSegment = namedSegment(t.more[0]);
			else
				itsSegment = value.words[1];
			if (!(itsSegment | offset)) {
				putText("NULL");
				break;
			}
			putWord(itsSegment);
		}
		type = t.to;
		readEntry(T_TYPES, type, &t);
		offset += index * t.size;
		putChar(':');
		putWord(offset);
		OFFSET_OF(at) = offset;
		SEGMENT_OF(at) = itsSegment;
		*place = at;
		if (how == VALUE_LINE) {
			if ((type == PLAIN_CHAR || type == PLAIN_UCHAR) && isPrintable(at)) {
				putText(" ");
				literalString(at, textSize(at));
			}
		} else if (how != VALUE_MEMBER && typeKinds[id] != KIND_FUNCTION) {
			outputAt = start;
			*((char _seg *)*outputSegment + outputAt) = 0;
			showValue(type, &at, inIde, VALUE_INSIDE, 0, 0, 0, 0);
			break;
		}
		break;
	case TID_TO_MEMBER:
		memberPointerAsText(at, type);
		break;
	case TID_ARRAY: {
		unsigned each, count, n;
		void far *element;

		type = t.to;
		each = sizeOfTypeNumber(type);
		count = t.size / each;
		if (type == PLAIN_CHAR || type == PLAIN_UCHAR)
			literalString(at, count);
		else {
			putChar('{');
			n = count;
			for (;;) {
				element = at;
				showValue(type, &element, inIde, VALUE_INSIDE, 0, 0, 0, 0);
				at += each;
				if (--n) putChar(',');
				else break;
			}
			putChar('}');
		}
		break;
	}
	case TID_STRUCT:
	case TID_UNION:
		showParts(t.to, at, id == TID_UNION, 1);
		break;
	case TID_BIG_STRUCT:
	case TID_BIG_UNION:
		showParts(BIG_MEMBERS(t), at, id == TID_BIG_UNION, 1);
		break;
	case TID_CLASS:
		objectAsText(t.to, at);
		break;
	case TID_VOID:
	case TID_FUNCTION:
	case TID_LABEL:
	case TID_PROTOTYPE:
	case TID_SPECIAL:
		putWord(SEGMENT_OF(at));
		putChar(':');
		putWord(OFFSET_OF(at));
		break;
	case TID_ENUM: {
		unsigned n;

#ifdef TC101
		putUnsigned(value.u);		/* n is not used */
#else
		n = value.u;
		if (t.size == 1) n &= 0xFF;
		putUnsigned(n);
#endif
		/* bug (seen by running): the name is looked up with the byte behind an enum of one byte, and is missing unless that is 0 */
		showEnumName(value.u, t.more[2]);
	}
		break;
	}
}

/* how many members with a name a struct has, whose first one is MEMBER */
static int near countMembers(REGISTER_20 unsigned member)
{
	memberEntry far *m;
	unsigned kind;
	register int n;

	n = 0;
	do {
		m = readEntry(T_MEMBERS, member++, 0);
		kind = MEMBER_KIND(*m);
		if (m->name && kind != MEMBER_PLACE) n++;
	} while (!(m->flags & MEMBER_LAST));
	return n;
}

/* Finds the member number *LINE, from 0, of those with a name, and gives its place in the struct */
static memberPlace near partAt(REGISTER_20 unsigned _ss *line, unsigned member, memberEntry _ss *to, int isUnion)
{
	memberEntry far *m;
	unsigned n;
	memberPlace place;
	register unsigned kind;

	place.offset = place.bit = 0;
	n = *line;
	do {
		if (isUnion) place.offset = place.bit = 0;
		m = readEntry(T_MEMBERS, member++, 0);
		kind = MEMBER_KIND(*m);
		if (m->name && kind != MEMBER_PLACE && n-- == 0) {
			RTL_MEMMOVE(to, m, sizeof(memberEntry));
			return place;
		}
		if (kind == MEMBER_PLACE) {
			place.offset = m->name;
			place.bit = 0;
		} else if (kind) {
			place.bit += m->flags & 0x3F;
			place.offset += place.bit >> 3;
			place.bit &= 7;
		} else {
			place.offset += sizeOfTypeNumber(m->type);
			place.bit = 0;
		}
	} while (!(m->flags & MEMBER_LAST));
	return place;
}

/* The texts of line LINE of an item, and in *HOW what can be done with it, PART_CAN_. The texts hold until the block changes or is trimmed.
   The result is ITEM_ */
int getPart(unsigned far *block, unsigned line, char near * far *name, char near * far *typeText, char near * far *valueText, signed char far *how)
{
	unsigned type;
	unsigned id;
	int kind;
	void far *at;
	memberPlace place;
	REGISTER_BEFORE_30 inspectedItem near *item;
	memberEntry m;
	unsigned partType;
	symbol far *s;
	register char _ss *end;
	unsigned memberKind;
	wholeType t;
	char text[TEXT_LINE + 2];
	wholeType target;
	char words[SYMBOL_ROOM];

	itemBlock = block;
	item = 0;
	USE_STATE = 1;
	if (SET_JUMP(EVALUATION_JUMP_BUFFER)) return ITEM_NO_ROOM;
	if (ITEM(flags) & IF_RANGE) line += ITEM(firstLine);
	itemUsed = ITEM(used);
	itemRoom = HEAPBLOCKSIZE(block);
	at = ITEM(at);
	type = ITEM(type);
	readEntry(T_TYPES, type, &t);
	id = t.id;
	kind = typeKinds[id];
	if (kind == KIND_FUNCTION) {
		scope far *locals;

		locals = readEntry(T_SCOPES, ITEM(scopeNumber), 0);
		s = readEntry(T_SYMBOLS, locals->symbols + locals->symbolCount - line - 1, 0);
		STRING_COPY(text, loadName(s->name));
		declaration(s->type, words, text, DECLARED);
		*name = (char near *)reserveRoom(STRING_LENGTH(words) + 1);
		STRING_COPY(IN_ITEM(*name), words);
		*valueText = *name + STRING_LENGTH(words);
		*typeText = ITEM(typeText);
		*how = 0;
		USE_STATE = 0;
		return ITEM_GOOD;
	}
	*how = PART_CAN_ENTER;
	if (kind == KIND_POINTER || kind == KIND_ARRAY) {
		if (kind == KIND_POINTER) {
			at = whatItPointsTo(at, &t);
			type = t.to;
		} else
			type = t.to;
		readEntry(T_TYPES, type, &target);
		if (kind != KIND_POINTER || typeKinds[target.id] != KIND_STRUCT || ITEM(flags) & IF_RANGE) {
			OFFSET_OF(at) += line * target.size;
			tryShowValue(type, &at, 0, VALUE_LINE, 0, 0, itemBlock, NEW_TEXT);
			*valueText = valueStart;
			if (id == TID_NEAR_REF || id == TID_FAR_REF) text[0] = 0;
			else formatInto(text, "[%d]", line);
			*name = (char near *)reserveRoom(STRING_LENGTH(text) + 1);
			STRING_COPY(IN_ITEM(*name), text);
			declaration(type, text, 0, DECLARED);
			*typeText = (char near *)reserveRoom(STRING_LENGTH(text) + 1);
			STRING_COPY(IN_ITEM(*typeText), text);
			kind = typeKinds[target.id];
			if (kind != KIND_ARRAY && kind != KIND_STRUCT) *how |= PART_CAN_CHANGE;
			USE_STATE = 0;
			return ITEM_GOOD;
		}
		t = target;
		id = t.id;
		kind = typeKinds[id];
	}
	end = text;
	if (id == TID_CLASS) {
		unsigned base;

		objectAt = at;
		place = dataMemberAt(block, line, t.to, !(ITEM(flags) & IF_CONSTANT), &m, &base);
		if (base) {
			STRING_COPY(end, loadName(base));
			end += STRING_LENGTH(end);
			*end++ = ':';
			*end++ = ':';
		}
	} else
		place = partAt(&line, t.to, &m, id == TID_UNION);
	memberKind = MEMBER_KIND(m);
	if (memberKind == MEMBER_STATIC
#ifdef BC30
		|| memberKind == MEMBER_TAG || memberKind == MEMBER_TYPEDEF
#endif
		)
		unmangleName(loadName(m.name), 0, 0, end, 0, 0);
	else {
		STRING_COPY(end, loadName(m.name));
		if (IS_BIT_FIELD(memberKind)) {
			char width[6];

			formatInto(width, " : %u", memberKind);
			STRING_APPEND(text, width);
		}
	}
	if (memberKind == MEMBER_STATIC) {
		s = readEntry(T_SYMBOLS, m.type, 0);
		partType = s->type;
	} else
		partType = m.type;
	if (ITEM(flags) & IF_CONSTANT) {
		declaration(partType, words, text, DECLARED);
		*name = (char near *)reserveRoom(STRING_LENGTH(words) + 1);
		STRING_COPY(IN_ITEM(*name), words);
		*typeText = *valueText = ITEM(noText);
		USE_STATE = 0;
		return ITEM_GOOD;
	}
	*name = (char near *)reserveRoom(STRING_LENGTH(text) + 1);
	STRING_COPY(IN_ITEM(*name), text);
	declaration(partType, text, 0, DECLARED);
	*typeText = (char near *)reserveRoom(STRING_LENGTH(text) + 1);
	STRING_COPY(IN_ITEM(*typeText), text);
	readEntry(T_TYPES, partType, &t);
	kind = typeKinds[t.id];
	if (kind != KIND_ARRAY && kind != KIND_STRUCT) *how |= PART_CAN_CHANGE;
#ifdef BC30
	if (memberKind == MEMBER_TAG || memberKind == MEMBER_TYPEDEF) {
		*valueText = ITEM(noText);
		*how = 0;
		USE_STATE = 0;
		return ITEM_GOOD;
	}
#endif
	if (memberKind == MEMBER_STATIC) {
		SEGMENT_OF(at) = s->segment;
		OFFSET_OF(at) = s->offset;
		tryShowValue(partType, &at, 0, VALUE_LINE, 0, 0, itemBlock, NEW_TEXT);
		*valueText = valueStart;
		USE_STATE = 0;
		return ITEM_GOOD;
	}
	OFFSET_OF(at) += place.offset;
	if (IS_BIT_FIELD(memberKind)) {
		unsigned word;

		readProgram(&word, at, sizeof(word));
		at = &word;
		word = bitsOf(word, place.bit, memberKind, t.id);
		tryShowValue(partType, &at, 1, VALUE_INSIDE, 0, 0, itemBlock, NEW_TEXT);
		*valueText = valueStart;
		USE_STATE = 0;
		return ITEM_GOOD;
	}
	tryShowValue(partType, &at, 0, VALUE_LINE, 0, 0, itemBlock, NEW_TEXT);
	*valueText = valueStart;
	USE_STATE = 0;
	return ITEM_GOOD;
}

#define FIELD_IN(block, p, field)	(((inspectedItem _seg *)*(block) + (p))->field)

/* The expression for a part: FRONT, that of the whole, BEHIND, and NAME, which may be 0: the offset 0 of DGROUP, where a 0 is */
static void near joinExpression(char _ss *front, char _ss *behind, char _ss *name, unsigned far *old, unsigned far *block)
{
	unsigned size;
	char far *to;
	register inspectedItem near *whole;
	register inspectedItem near *item;

	whole = 0;
	item = 0;
	size = STRING_LENGTH(front) + STRING_LENGTH(MK_FP(*old, FIELD_IN(old, whole, expression))) + STRING_LENGTH(behind)
		+ STRING_LENGTH(name) + 1;
	FIELD_IN(block, item, expression) = (char near *)reserveRoom(size);
	to = MK_FP(*block, FIELD_IN(block, item, expression));
	STRING_COPY(to, front);
	STRING_APPEND(to, MK_FP(*old, FIELD_IN(old, whole, expression)));
	STRING_APPEND(to, behind);
	STRING_APPEND(to, name);
}

/* Makes an item in BLOCK of line LINE, or of function number LINE, of the item in OLD. The result is ITEM_ */
int itemFromLine(unsigned far *old, unsigned far *block, int isFunction, unsigned line)
{
	bitPlace bits;
	unsigned type;
	unsigned id;
	int kind;
	void far *at;
	memberPlace place;
	memberEntry m;
	REGISTER_BEFORE_30 inspectedItem near *whole;
	REGISTER_BEFORE_30 inspectedItem near *item;
	char front[4];
	char behind[8];			/* bug (seen by running): too short for a line over 9999: the Inspector of element 10000 is
					out of scope after the next step, that of 9999 is not */
	unsigned far *from;
	wholeType t;
	char text[TEXT_LINE + 2];

	itemUsed = itemRoom = sizeof(inspectedItem);
	if (RESIZE_POOL_BLOCK(block, itemRoom)) return ITEM_NO_ROOM;
	USE_STATE = 1;
	if (SET_JUMP(EVALUATION_JUMP_BUFFER)) return ITEM_NO_ROOM;
	from = old;
	whole = 0;
	itemBlock = block;
	item = 0;
	ITEM(noText) = itemRoom - 1;
	*((char _seg *)*itemBlock + ITEM(noText)) = 0;
	{
		int size;

		size = FIELD_IN(from, whole, nameCount) * 14;	/* bug (read, not run): a foundName is smaller */
		ITEM(names) = (foundName near *)reserveRoom(size);
		RTL_MEMMOVE(IN_ITEM(ITEM(names)), MK_FP(*from, FIELD_IN(from, whole, names)), size);
	}
	ITEM(nameCount) = FIELD_IN(from, whole, nameCount);
	ITEM(place) = FIELD_IN(from, whole, place);
	objectAt = at = FIELD_IN(from, whole, at);
	type = FIELD_IN(from, whole, type);
	readEntry(T_TYPES, type, &t);
	id = t.id;
	kind = typeKinds[id];
	bits.width = 0;
	front[0] = '(';
	front[1] = 0;
	behind[0] = ')';
	behind[1] = 0;
	if (kind == KIND_POINTER || kind == KIND_ARRAY) {
		wholeType target;

		if (kind == KIND_POINTER) {
			at = whatItPointsTo(at, &t);
			type = t.to;
		} else
			type = t.to;
		readEntry(T_TYPES, type, &target);
		if (kind != KIND_POINTER || typeKinds[target.id] != KIND_STRUCT || FIELD_IN(from, whole, flags) & IF_RANGE) {
			OFFSET_OF(at) += line * target.size;
			if (kind == KIND_POINTER && line == 0) {
				STRING_COPY(front, "*(");
				STRING_COPY(text, "*");
				STRING_APPEND_N(text, TEXT_AT((char _seg *)*from, FIELD_IN(from, whole, title)), TEXT_LINE);
			} else {
				formatInto(behind, ")[%d]", line);
				RTL_STRNCPY(text, TEXT_AT((char _seg *)*from, FIELD_IN(from, whole, title)), TEXT_LINE);
				STRING_APPEND_N(text, behind + 1, TEXT_LINE);
			}
			joinExpression(front, behind, 0, old, block);
			return describeInspected(0, text, at, 0, bits, type, 1, !(FIELD_IN(from, whole, flags) & IF_CONSTANT), 0);
		}
		t = target;
		id = t.id;
		kind = typeKinds[id];
		STRING_APPEND(behind, "->");
	} else
		STRING_APPEND(behind, ".");
	if (isFunction) {
		unsigned name, functionType;
		void far *function;
		unsigned inherited;

		getMethod(old, line, t.to, 1, &name, &function, &functionType, &inherited);
		unmangleName(loadName(name), 0, 0, text, 0, 0);
		joinExpression(front, behind, text, old, block);
		return describeInspected(0, text, function, 0, bits, functionType, 0, !(FIELD_IN(from, whole, flags) & IF_CONSTANT), 0);
	} else {
		unsigned memberKind;

		if (id == TID_CLASS) {
			unsigned base;

			place = dataMemberAt(old, line, t.to, 1, &m, &base);
		} else
			place = partAt(&line, t.to, &m, id == TID_UNION);
		memberKind = MEMBER_KIND(m);
		if (memberKind == MEMBER_STATIC) {
			symbol far *s;

			s = readEntry(T_SYMBOLS, place.offset, 0);
			SEGMENT_OF(at) = s->segment;
			OFFSET_OF(at) = s->offset;
			m.type = s->type;
			unmangleName(loadName(m.name), text, TEXT_LINE, 0, 0, 0);
		} else {
			OFFSET_OF(at) += place.offset;
			if (IS_BIT_FIELD(memberKind)) {
				bits.shift = place.bit;
				bits.width = memberKind;
			}
			RTL_STRNCPY(text, loadName(m.name), TEXT_LINE);
		}
		joinExpression(front, behind, text, old, block);
		return describeInspected(0, text, at, 0, bits, m.type, 1, !(FIELD_IN(from, whole, flags) & IF_CONSTANT), 0);
	}
}

/* Gives line LINE the value of the expression TEXT. ITEM_WRONG: the message is in TOKEN_TEXT_BUFFER.
   bug (seen by running): with a range (IF_RANGE) firstLine is not added to LINE, as getPart() does; so with a starting index of 5 a new value
   for element 5 goes to element 0 */
int setPartValue(unsigned far *block, unsigned line, char far *text)
{
	register inspectedItem near *item;
	REGISTER_20 unsigned type;
	REGISTER_101 unsigned id;
	int kind;
	void far *at;
	memberPlace place;
	memberEntry m;
	unsigned memberKind;
	bitPlace bits;
	wholeType t, target;

	itemBlock = block;
	item = 0;
	at = ITEM(at);
	type = ITEM(type);
	readEntry(T_TYPES, type, &t);
	id = t.id;
	kind = typeKinds[id];
	if (ITEM(kind) == ITEM_VALUE) {
		bits = ITEM(bits);
		goto assign;
	}
	bits.shift = bits.width = 0;
	if (kind == KIND_POINTER || kind == KIND_ARRAY) {
		if (kind == KIND_POINTER) {
			at = whatItPointsTo(at, &t);
			type = t.to;
		} else
			type = t.to;
		readEntry(T_TYPES, type, &target);
		if (kind != KIND_POINTER || typeKinds[target.id] != KIND_STRUCT) {
			OFFSET_OF(at) += line * target.size;
			goto assign;
		}
		t = target;
		id = t.id;
		kind = typeKinds[id];
	}
	if (id == TID_CLASS) {
		unsigned base;

		objectAt = at;
		place = dataMemberAt(block, line, t.to, !(ITEM(flags) & IF_CONSTANT), &m, &base);
	} else
		place = partAt(&line, t.to, &m, id == TID_UNION);
	memberKind = MEMBER_KIND(m);
	if (memberKind == MEMBER_STATIC) {
		symbol far *s;

		s = readEntry(T_SYMBOLS, m.type, 0);
		type = s->type;
		SEGMENT_OF(at) = s->segment;
		OFFSET_OF(at) = s->offset;
	} else {
		type = m.type;
		OFFSET_OF(at) += place.offset;
		if (IS_BIT_FIELD(memberKind)) {
			bits.shift = place.bit;
			bits.width = memberKind & 0x3F;
		}
	}
assign:
	resultText = valueText;
	if (assignThePart(at, bits, type, text, resultText)) {
		STRING_COPY(TOKEN_TEXT_BUFFER, resultText);
		return ITEM_WRONG;
	}
	return ITEM_GOOD;
}

/* Works the item out again, after the program has run or the range has been set. A value that cannot be found is only marked, IF_LOST */
int evaluateItemAgain(unsigned far *block)
{
	register inspectedItem near *item;
	void far *at;
	unsigned registerNumber;
	bitPlace bits;
	unsigned type;
	int isPlace, hasAddress;
#ifdef BC30
	char far *text;
#else
	unsigned text;
#endif
	REGISTER_20 unsigned size;
	REGISTER_101 unsigned flags;
	unsigned lines;
	int result;

	itemBlock = block;
	item = 0;
	dataSegment = _DS;
	stackSegment = _SS;
	if (!symbolsLoaded && (ITEM(type) >= FIRST_OWN_TYPE || ITEM(nameCount))) {
		ITEM(flags) |= IF_LOST;
		return ITEM_GOOD;
	}
	if (ITEM(timeOfProgram) != timeOfProgram && (ITEM(nameCount) || ITEM(type) >= FIRST_OWN_TYPE)) {
		ITEM(flags) |= IF_LOST;
		return ITEM_GOOD;
	}
	flags = ITEM(flags);
	if (flags & IF_RANGE) {
		lines = ITEM(lines);
		ITEM(functions) = 0;
	} else if (ITEM(kind) == ITEM_PARTS && ITEM(typeId) == TID_CLASS
		&& (ITEM(withFunctions) != showFunctions || ITEM(withInherited) != showInherited)) {
		unsigned count, functions;

		ITEM(withFunctions) = showFunctions;
		ITEM(withInherited) = showInherited;
		countMembersShown(block, &count, &functions);
		ITEM(lines) = count;
		ITEM(functions) = functions;
	}
	if (ITEM(flags) & IF_CONSTANT) {
		ITEM(flags) &= ~IF_LOST;
		return ITEM_GOOD;
	}
	itemUsed = ITEM(used);
	itemRoom = HEAPBLOCKSIZE(block);
	namesAreSaved = 0;
	namesAreRepeated = 1;
	nextName = ITEM(names);
	inspectedPlace = ITEM(place);
	placeFlags.inFrame = 0;
	if (scopeFunction) {
		firstFrame();
		while (nextFrame())
			if (functionNumber == scopeFunction) {
				placeFlags.inFrame = 1;
				break;
			}
	}
	size = STRING_LENGTH(IN_ITEM(ITEM(expression))) + 1;
#ifdef BC30
	text = EXPRESSION_ALLOC(size);
	RTL_MEMMOVE(text, IN_ITEM(ITEM(expression)), size);
	resultText = valueText;
	if (itemFromExpression(text, &at, &bits, &type, &registerNumber, &isPlace, &hasAddress)) {
failed:
#else
	POOL_INIT(&text, size);
	RTL_MEMMOVE(MK_FP(text, 0), IN_ITEM(ITEM(expression)), size);
	resultText = valueText;
	if (itemFromExpression(&text, 0, &at, &bits, &type, &registerNumber, &isPlace, &hasAddress)) {
failed:
		FREE_HANDLE_BLOCK(&text);
#endif
		ITEM(flags) |= IF_LOST;
		namesAreRepeated = 0;
		return ITEM_GOOD;
	}
	if (ITEM(type) != type) goto failed;
#ifndef BC30
	FREE_HANDLE_BLOCK(&text);
#endif
	namesAreRepeated = 0;
	ITEM(flags) &= ~IF_LOST;
	result = describeInspected(0, 0, at, registerNumber + 1, bits, type, isPlace, hasAddress, 1);
	if (flags & IF_RANGE) {
		ITEM(flags) |= IF_RANGE;
		ITEM(lines) = lines;
		ITEM(functions) = 0;
	}
	return result;
}

/* shows the values of the members from MEMBER on, of the struct at AT */
void showParts(unsigned member, void far *at, int isUnion, int braces)
{
	memberEntry m;
	unsigned start;
	int notFirst;
	void far *value;
	unsigned word;
	register unsigned bit;
	register unsigned kind;
	wholeType t;

	if (braces) putChar('{');
	notFirst = bit = 0;
	start = OFFSET_OF(at);
	do {
		readEntry(T_MEMBERS, member++, &m);
		kind = MEMBER_KIND(m);
		if (kind == MEMBER_STATIC) continue;
		if (kind == MEMBER_PLACE) {
			OFFSET_OF(at) = start + m.name;
			bit = 0;
			if (m.flags & MEMBER_LAST) break;
			else continue;
		}
		if (IS_FUNCTION(kind)) continue;
		if (isUnion) {
			OFFSET_OF(at) = start;
			bit = 0;
		}
		if (IS_BIT_FIELD(kind)) {
#ifdef BC30
			if (m.type)
#endif
			{
				readEntry(T_TYPES, m.type, &t);
				value = &word;
				readProgram(value, at, sizeof(word));
				word = bitsOf(word, bit, kind, t.id);
			}
			bit += kind;
			OFFSET_OF(at) += bit >> 3;
			bit &= 7;
		} else {
			value = at;
			OFFSET_OF(at) += sizeOfTypeNumber(m.type);
			bit = 0;
		}
		if (m.name) {
			if (notFirst) putChar(',');
			notFirst = 1;
			/* bug (read, not run): BCX.OVY is told that a bit field's value is in the program, too, but it is in WORD */
			showValue(m.type, &value, 0, VALUE_MEMBER, 0, 0, 0, 0);
		}
	} while (!(m.flags & MEMBER_LAST));
	shownSize = OFFSET_OF(at) - start;
	if (braces) putChar('}');
}

/* keeps the name that has just been looked up, foundNumber */
void noteFound(void)
{
	symbol far *s;
	register foundName near *n;

	savedNames++;
	n = (foundName near *)reserveRoom(sizeof(foundName));
	((foundName _seg *)*itemBlock + n)->symbolNumber = foundNumber;
	((foundName _seg *)*itemBlock + n)->scopeNumber = foundScope;
	if (outOfScope)
		((foundName _seg *)*itemBlock + n)->kind = FOUND_NOWHERE;
	else {
		s = readEntry(T_SYMBOLS, foundNumber, 0);
		if (s->flags.class == SC_STATIC || s->flags.class == SC_ABSOLUTE)
			((foundName _seg *)*itemBlock + n)->kind = FOUND_STATIC;
		else
			((foundName _seg *)*itemBlock + n)->kind = FOUND_IN_FRAME;
	}
}

/* The next one of the names that noteFound() has kept, as findSymbol() gives it */
symbol near *foundBefore(void)
{
	static symbol symbolAgain;
#ifndef BC30
	static char unusedText[40];	/* not used */
#endif

	if (!symbolsLoaded) goto lost;
	foundNumber = ((foundName _seg *)*itemBlock + nextName)->symbolNumber;
	if (((foundName _seg *)*itemBlock + nextName)->kind) {
		firstFrame();
		while (nextFrame())
			if (functionNumber == scopeFunction) goto found;
lost:
		outOfScope = 0;
		foundNumber = -1;
		return 0;
	}
found:
	if (((foundName _seg *)*itemBlock + nextName)->kind == FOUND_NOWHERE) {
		outOfScope = 1;
		nextName++;
		return 0;
	}
	nextName++;
	readEntry(T_SYMBOLS, foundNumber, &symbolAgain);
	return &symbolAgain;
}
