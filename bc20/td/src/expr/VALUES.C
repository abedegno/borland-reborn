/* target: ovr144 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr145 ovr146 ovr147 ovr148 ovr149 */
/* VALUES.C: values and types as text: variables, the arguments of functions, members, enumerations, the lines of an Inspector.

   This one source fills six overlays; #pragma codeseg says which one the functions behind it go to:
     1  the value of a variable as text, scopes, lines of panes, questions about types
     2  the arguments of functions, the list of the active functions, and what a function gives back
     3  the members of structures, unions and classes
     4  the names of an enumeration's values
     5  the parts of a value, as an Inspector window shows them
     6  a type as text */
#include "EXPR.H"
#include "PASUNITS.H"
#include "TOOLS.H"
#include "TEXTS.H"
#include "DISASM.H"
#include "OVERLAYS.H"
#include "STACKWIN.H"
#include "ASK.H"

/* ---- names of the simple types */
typedef struct {
	int id;
	char *names[5];			/* one for each language */
} typeName;
typedef struct {
	int id;
	char *name;
} otherName;
typedef struct {			/* a type with this range is shown by its name, with any other as a range */
	int id;
	long low, high;
} usualRange;

static char unsignedCharText[] = "unsigned char";
static char plainIntegerText[] = "integer";
static char unsignedIntText[] = "unsigned int";
static char unsignedLongText[] = "unsigned long";
static char longDoubleText[] = "long double";

/* the names by LANGUAGE_. The last one has none */
typeName typeNames[] = {
	{ TID_SCHAR, { charText, shortintText, charText, byteText, charText } },
	{ TID_UCHAR, { unsignedCharText, byteText, unsignedCharText, byteText, unsignedCharText } },
	{ TID_SINT, { intText, plainIntegerText, plainIntegerText, wordText, intText } },
	{ TID_UINT, { unsignedIntText, wordText, unsignedIntText, wordText, unsignedIntText } },
	{ TID_SLONG, { longText, longintText, "long integer", dwordText, longText } },
	{ TID_ULONG, { unsignedLongText, unsignedLongText, unsignedLongText, dwordText, unsignedLongText } },
	{ TID_SQUAD, { qwordText, compText, compText, qwordText, qwordText } },
	{ TID_FLOAT, { floatText, singleText, singleText, floatText, floatText } },
	{ TID_EXTENDED, { longDoubleText, extendedText, extendedText, longDoubleText, longDoubleText } },
	{ TID_VOID, { voidText, "UNTYPED", voidText, voidText, voidText } },
	{ 0 }
};

/* those that are the same in all languages */
otherName otherNames[] = {
	{ TID_PCHAR, charText },
	{ TID_BOOL, booleanText },
	{ TID_UQUAD, qwordText },
	{ TID_TBYTE, tbyteText },
	{ TID_PWORD, pwordText },
	{ TID_REAL48, realText },
	{ TID_DOUBLE, doubleText },
	{ TID_WORD_BOOL, "WORD BOOLEAN" },
	{ TID_LONG_BOOL, "LONG BOOLEAN" },
	{ 0 }
};

char *truthTexts[] = { "False", "True" };

int passedByReference;
int foundMember;

/* the text of a type grows from the inside out: see joinTexts() */
char *joinSpace;			/* the free space behind the text */
char *joinResult;
unsigned char typeLength;

/* ---- overlay 1: the value of a variable as text */

/* parts of integerFormat */
#define BASE		0x7F		/* 0 hexadecimal, 1 decimal, 2 both */
#define NUMBER_ONLY	0x80		/* a character as its number alone */

/* C as it stands in a string or character constant; 0 if it is a number, which Pascal writes outside the quotes */
static int near pascal characterText(char c, register char *to)
{
	if (language == LANGUAGE_ASM) {
		to[0] = c == 0 ? ' ' : c;
		to[1] = 0;
	} else if (c >= ' ' && c < 0x7F) {
		to[0] = c;
		if (language == LANGUAGE_PASCAL && c == '\'') {
			to[1] = '\'';
			to[2] = 0;
		} else
			to[1] = 0;
	} else if (language == LANGUAGE_PASCAL) {
		to[0] = '#';
		sprintf(to + 1, "%d", (unsigned char)c);
		return 0;
	} else {
		to[0] = '\\';
		if (c == 0) {
			to[1] = '0';
			to[2] = 0;
		} else {
			to[1] = 'x';
			hexByte(to + 2, c);
			to[4] = 0;
		}
	}
	return 1;
}

/* C with quotes round it; when Pascal writes it as a number, #7, without them */
static char * near pascal characterConstant(char c)
{
	static char text[7];

	text[0] = '\'';
	if (characterText(c, text + 1))
		strcat(text, "'");
	else
		movmem(text + 1, text, strlen(text + 1) + 1);
	return text;
}

/* by language: C, Pascal */
char *openObject[] = { "{", openText };
char *closeObject[] = { "}", closeText };
char quotes[] = "\"'";

/* by language, from 1 on: what is before a hexadecimal number */
char *hexMarks[] = { "0x", dollarText, "&H", noText, "0x" };

/* by the base: hexadecimal, decimal, or decimal with the hexadecimal number behind it */
char *characterFormats[] = { "%s %s%s%s", "%s %s%s%s", "%s %s%s%s (%s%s%s)" };
char *shortFormats[] = { "%s%s%s", "%s%s%s", "%s%s%s (%s%s%s)" };
char *integerFormats[] = { "%s%X%s", "%s%d", "%s%d%s (%s%X%s)" };
char *longFormats[] = { "%s%lX%s%s", "%s%ld%s", "%s%ld%s%s (%s%lX%s)" };
char *unsignedFormats[] = { "%s%X%s", "%s%u", "%s%u%s (%s%X%s)" };
char *unsignedLongFormats[] = { "%s%lX%s%s", "%s%lu%s", "%s%lu%s%s (%s%lX%s)" };

#ifndef TDW
#pragma codeseg VALUES2_TEXT
#endif
/* ---- overlay 2: the arguments of functions, the list of the active functions, and what a function gives back */

/* ---- what eachArgument() calls. They give back 0 to end it */

/* without N counts the arguments in the int at TO; else puts name and type of the Nth in TO */
int far putTypeName(symbol far *s, register void *to, int n, register char *counter, int context)
{
	char name[LONGEST_TEXT];

	if (!n)
		++*(int *)to;
	else if ((*counter)++ == n) {
		nameText(s->name, name);
		typeText(s->type, to, name, LONGEST_TEXT - 1);
		return 0;
	}
	return 1;
}

/* adds the value of an argument to TO, when it is on the stack at BP. CURRENT: of the function where the program stands */
int far putArgument(symbol far *s, register char *to, unsigned bp, register char *first, int current)
{
	address at;
	address place;
	char text[LONGEST_TEXT];

	if (current && s->segment) {
		place.segment = programStack;
		place.offset = programBp + s->segment;
		readBlock(&at, &place, sizeof(address));
	} else {
		at.segment = programStack;
		at.offset = s->offset + bp;
	}
	if (!*first)
		strcat(to, commaText);
	else
		*first = 0;
	if (classOf(s) == SC_PASCAL_VAR)
		followFarPointer(&at);
	shortValueText(s->type, text, &at, AT_MEMORY);
	strncat(to, text, LONGEST_TEXT - 2 - strlen(to));
	return strlen(to) < LONGEST_TEXT - 2;
}

/* 1 when S is an argument, and not a variable of the function */
static int near pascal isArgument(symbol far *s)
{
	register char class;

	class = classOf(s);
	return (class == SC_AUTO || class == SC_PASCAL_VAR || class == SC_REGISTER) && s->flags & SC_PARAMETER;
}

/* calls VISIT for each argument among the COUNT symbols from S on. In C the last one comes first in the table: WRITTENIN
   is the language of the module */
static void near pascal eachArgument(symbol far *s, int count, argumentVisitor visit, void *to, int n, int context, char writtenIn)
{
	char i;
	char counter = 1;
	register int number;
	register int arguments;

	if (tablesInFile)
		number = numberOfRecord(s, T_SYMBOLS);
	if (writtenIn != LANGUAGE_C && language != LANGUAGE_CPP) {
		for (i = 0; i < count; i++) {
			if (isArgument(s))
				if (!visit(s, to, n, &counter, context))
					return;
			s = nextSymbol(s, number);
		}
	} else {
		arguments = 0;
		for (i = 0; i < count; i++) {
			if (isArgument(s))
				arguments++;
			else if (arguments)
				break;
			s = nextSymbol(s, number);
		}
		if (tablesInFile)
			number = numberOfRecord(s, T_SYMBOLS);
		while (arguments--) {
			s = tablesInFile ? symbolEntryAt(--number) : s - 1;
			if (!visit(s, to, n, &counter, context))
				break;
		}
	}
}

/* fills L with the active functions, the latest first: as text with their arguments, and an activation for each.
   The program is at AT with BP */
#define END	((char *)i)
int far pascal activeCalls(pairs *l, address *at, unsigned bp)
{
	int before;			/* the function has not made its frame yet */
	address place;
	address stack;
	int number;
	char text[LONGEST_TEXT];
	scope block;
	register unsigned next;		/* the caller's BP */
	register int i;			/* match: also the end of the text, as END. Two variables do not both get DI */

	place = *at;
	stack.segment = programStack;
	dropHistory();
	next = bp;
	if ((before = beforeFrame(&place, &bp)) == 0)
		if (bp != 0xFFFF) {
			stack.offset = bp;
			next = readWord(&stack);
			if (withOverlays && !symbolTable->units || isWindows())
				next &= ~1;
		} else
			next = 0;
	while (l->count < MOST_CALLS && enoughMemory(0x800)) {
		if ((number = scopeOfAddress(&place)) != 0) {
			symbol function;
			address entry;
			int kind;
			activation call;

			block = *scopeRecordAt(number);
			entry.segment = place.segment;
			entry.offset = block.offset;
			if ((kind = nameAddress(&entry, text, NAME_ANY)) == 0)
				return 0;
			i = (int)(text + strlen(text));
			/* bug (read, not run): without a symbol FUNCTION keeps what was on the stack, or the function before;
			   its flags are used below */
			if (foundSymbol)
				function = *foundSymbol;
			call.scope = number;
			call.at = place;
			if (before || at->offset != entry.offset)
				call.bp = bp;
			else {
				call.bp = 0;
				before = 1;
			}
			if (kind != NAME_LINE) {
				char writtenIn;
				int current;

				writtenIn = moduleOfAddress(&entry)->language;
				current = !memcmp(&entry, &programAt, sizeof(address));
				strcat(text, openText);
				eachArgument(symbolEntryAt(block.symbols), block.symbolCount, (argumentVisitor)putArgument, text, bp,
					current, writtenIn);
				i = (int)(text + strlen(text) - 1);
				if (*END != '(' || language != LANGUAGE_PASCAL)
					strcpy(END + 1, closeText);
				else
					*END = 0;
			} else
				nameText(moduleOfAddress(&entry)->name, text);
			if (!addPair(l, copyText(text), cloneBlock(&call, sizeof(activation))))
				return 0;
			if (kind == NAME_LINE)
				return 0;
			if (function.flags & SC_HAS_FRAME) {
				char isFar = 0;

				if (next < bp)
					return 0;
				stack.offset = bp + (function.flags >> 4 << 1);	/* the return address */
				if ((typeNumbered(function.type)->info & CONVENTION) >= FAR_C) {
					stack.offset += 2;
					place.segment = readWord(&stack);
					isFar = 1;
					stack.offset -= 2;
				}
				place.offset = readWord(&stack);
				if (withOverlays && isFar) {
					codeToStubSegment(&place);
					if (!place.offset)
						stubCodeOffset(&place);
				}
				stack.offset = bp = next;
				next = readWord(&stack);
				if (withOverlays && !symbolTable->units || isWindows())
					next &= ~1;
			} else {		/* it has no frame: look for the return address */
				address caller;

				for (i = 0; i < 8; i++)
					if (findCaller(&caller, bp + i * 2, &entry)) {
						caller.offset += disassemble(&caller, 0, 0);
						break;
					}
				if (i == 8)
					return 0;
				if (beforeFrame(&entry, &bp)) {
					if (next < bp)
						return 0;
					stack.offset = bp = next;
					next = readWord(&stack);
				}
				place = caller;
			}
		} else {
			activation call;

			if (!isWindows())
				return 0;
			if (next < bp)
				return 0;
			if (!bp)
				return 0;
			symbolicAddress(&place, text, NAME_ANY);
			call.scope = 0;
			call.at = place;
			call.bp = bp;
			stack.offset = bp + 2;
			place.offset = readWord(&stack);
			stack.offset -= 2;
			if (readWord(&stack) & 1) {		/* the mark of a far function in Windows */
				stack.offset += 4;
				place.segment = readWord(&stack);
			}
			if (!addPair(l, copyText(text), cloneBlock(&call, sizeof(activation))))
				break;
			stack.offset = bp = next;
			next = readWord(&stack);
			next &= ~1;
		}
	}
	return 0;
}

/* the function at AT: how many arguments it has, or with N name and type of the Nth in TO */
int far pascal functionArguments(address *at, char *to, register int n)
{
	char writtenIn;
	scope far *s;
	int total;
	int count;
	symbol far *first;
	int number;

	if ((number = scopeOfAddress(at)) != 0) {
		writtenIn = moduleOfAddress(at)->language;
		s = scopeRecordAt(number);
		total = 0;
		count = s->symbolCount;
		first = symbolEntryAt(s->symbols);
		eachArgument(first, count, putTypeName, n ? to : (char *)&total, n, 0, writtenIn);
		if (!n)
			return total;
	}
	return 0;
}

/* 1 when AT is the first instruction of a function that makes itself a frame. *BP is then what BP is going to be */
int far pascal beforeFrame(address *at, register unsigned *bp)
{
	address place;
	unsigned code;

	place = *at;
	if (adjustSegment(&place.segment)) {
		if (withOverlays && readByte(&place) == 0x45)		/* inc bp */
			place.offset++;
		if ((code = (unsigned char)readByte(&place)) == 0x55) {		/* push bp */
			place.offset++;
			if ((code = readWord(&place)) == 0xEC8B || code == 0xE589) {	/* mov bp, sp */
				*bp = programSp - 2;
				return 1;
			}
		} else if (code == 0xC8) {					/* enter */
			*bp = programSp - 2;
			return 1;
		}
	}
	return 0;
}

/* the BP of the function that has come to AT, also when it has not made its frame yet */
unsigned far pascal frameNow(register address *at)
{
	unsigned bp;

	bp = programBp;
	beforeFrame(at, &bp);
	return bp;
}

/* what a function that is about to return gives back, as a value of TYPE in TO; 0 if it is not in registers */
int far pascal functionResultValue(register void *to, int type)
{
	int segment;
	typeRecord far *t;
	int page;
	int class;
	int known = 1;
	extended top;
	register int size;

	if (!type)
		return 0;
	page = holdPageOrMark();
	class = classAndRecord(type, &t);
	size = t->size;
	if (class == TC_INTEGER && !isUnsignedType(type)) {
		if (size == 1)
			*(long *)to = *(char *)&programAx;
		else
			*(long *)to = programAx;
	} else {
		if (size == 1)
			*(long *)to = *(unsigned char *)&programAx;
		else
			*(long *)to = *(unsigned *)&programAx;
	}
	if (class != TC_REAL) {
		if (size == 4)
			((unsigned *)to)[1] = programDx;
		else if (class == TC_POINTER && (segment = pointerSegment(t)) != SEGMENT_IN_POINTER)
			((unsigned *)to)[1] = segment;
		else if (!size || size > 4)
			known = 0;
	} else if (size == 6) {
		((unsigned *)to)[1] = programBx;
		((unsigned *)to)[2] = programDx;
	} else {
		top = programTop;
		storeReal(&top, to, t->id);
	}
	switchToPage(page);
	return known;
}

/* for eachArgument(): the type of argument N in the int at TO */
int far getArgumentType(symbol far *s, register int *to, register int n, register char *counter, int context)
{
	*to = 0;
	if ((*counter)++ == n) {
		passedByReference = classOf(s) == SC_PASCAL_VAR;
		*to = s->type;
		return 0;
	}
	return 1;
}

/* the type of argument N of the function at AT; 0 if it has fewer, UNKNOWN_TYPE without symbols */
int far pascal argumentType(address *at, int n)
{
	int type = UNKNOWN_TYPE;
	scope far *s;
	symbol far *first;
	register int number, count;

	number = scopeOfAddress(at);
	passedByReference = 0;
	if (number) {
		s = scopeRecordAt(number);
		count = s->symbolCount;
		first = symbolEntryAt(s->symbols);
		eachArgument(first, count, (argumentVisitor)getArgumentType, &type, n, 0, LANGUAGE_C);
		return type;
	}
	return type;
}

/* how a value of TYPE can be passed for PARAMETER: FITS_, or 0 when it cannot */
int far pascal typeMatchesType(int type, int parameter)
{
	typeRecord far *given;
	typeRecord far *wanted;
	register int size, wantedSize;

	if (parameter) {
		if (classAndRecord(type, &given) == classAndRecord(parameter, &wanted)) {
			size = given->size;
			wantedSize = wanted->size;
			if (size != wantedSize && (size != 2 || wantedSize != 1) && (size != 1 || wantedSize != 2))
				return 0;
		} else {
			if (wanted->id == TID_NEAR_REF || wanted->id == TID_FAR_REF)
				return typeMatchesType(type, wanted->to) ? FITS_BY_ADDRESS : 0;
			if ((wanted->id == TID_NEAR || wanted->id == TID_FAR) && isSubroutine(given->id))
				return typeMatchesType(type, wanted->to);
			return 0;
		}
		if (wanted->id == TID_PSTR)
			passedByReference = 1;
		return passedByReference + FITS_AS_VALUE;
	}
	return 0;
}

#ifndef TDW
#pragma codeseg VALUES3_TEXT
#endif
/* ---- overlay 3: the members of structures, unions and classes */

/* the member after M; I is the number of M */
#define following(m, i)	(tablesInFile ? memberAt(++i) : (m) + 1)

/* the member with this number */
member far * far pascal memberAt(register int number)
{
	return recordAt(number, T_MEMBERS);
}

/* not 0 when the name with the number NAME, made readable, is another one than that in scratch. For forEach() */
int far virtualUnequal(register int name)
{
	char text[NAME_SIZE];

	nameText(name, text);
	plainNameInPlace(text);
	return strcmp(text, scratch);
}

/* goes on over the member M: BIT and OFFSET are the place in the structure, SLOT that in the virtual table */
void far pascal skipOverMember(member far *m, unsigned *bit, register unsigned *offset, int *slot)
{
	int page, name, size;
	register int bits;

	bits = m->bits;
	if ((bits & ~LAST_MEMBER) == IS_FLAGGED) {
		*bit = 0;
		*offset = m->name;
	} else if (!(bits & IS_FLAGGED) && (bits = bits & WIDTH_MASK) != 0) {
		*offset += (*bit += bits) >> 3;
		*bit &= 7;
	} else if (has(bits, MB_FUNCTION)) {
		if (symbolTable->units && headerOfSymbols.version < 0x300 && has(bits, MB_VIRTUAL)) {
			page = holdPageOrMark();
			name = m->name;
			size = vtableSlotSize(m->value);
			if (knownVirtuals) {
				nameText(name, scratch);
				plainNameInPlace(scratch);
				if (forEach(knownVirtuals, (visitor)virtualUnequal, 0)) {
					*slot += size;
					addItem(knownVirtuals, (void *)name);
				}
			} else
				*slot += size;
			switchToPage(page);
		}
	} else if (!has(bits, MB_STATIC))
		*offset += typeSize(m->value);
}

/* the number of the first member of a structure or union */
int far pascal membersOfType(typeRecord far *type)
{
	register int id;

	id = type->id;
	if (id == TID_BIG_STRUCT || id == TID_BIG_UNION)
		return ((longStruct far *)type)->members;
	else
		return type->to;
}

/* 0 when the entry with these BITS only says where the next member begins */
static int near pascal isMember(register int bits)
{
	return (bits & ~LAST_MEMBER) != IS_FLAGGED;
}

/* not 0 when it is the last one of its structure */
static int near pascal isLast(register unsigned char bits)
{
	return bits & LAST_MEMBER;
}

/* the values of the members from NUMBER on, with commas, are added to TO. TEXT is room for one. AT is the place in the
   program's memory, and is moved on, START the offset there of the whole object. 0 when there was not enough room */
int far pascal memberValues(int number, register char *text, char *to, address *at, int start, int isUnion)
{
	int base = at->offset;
	unsigned offset = 0;
	unsigned bit = 0;
	int slot = 0;
	int count = 0;
	int fits = 1;
	address place;
	member far *m;
	int type, page;
	int bits;

	if (!number || !(m = memberAt(number))) {
		*text = 0;
		return fits;
	}
	for (;;) {
		bits = m->bits;
		if (isMember(bits) && !has(bits, MB_FUNCTION)) {
			type = typeOfMember(m);
			*text = 0;
			place = *at;
			if (has(bits, MB_STATIC)) {
				page = holdPageOrMark();
				placeStaticMember(m, &place);
				switchToPage(page);
			}
			if ((bits & IS_FLAGGED) || (bits = bits & WIDTH_MASK) == 0)
				putValue(type, text, &place, 1, 0);
			else if (m->name)
				sprintf(text, "%d", readBitField(bits, bit, at, type));
			if (*text) {
				if (!appendIfFits(to, text, count)) {
					fits = 0;
					break;
				}
				count++;
			}
		}
		if (isUnion != 1) {
			skipOverMember(m, &bit, &offset, &slot);
			if (!isMember(m->bits))
				offset -= base - start;
			at->offset = base + offset;
		}
		if (isLast(m->bits))
			break;
		m = following(m, number);
	}
	return fits;
}

#ifndef TDW
#pragma codeseg VALUES4_TEXT
#endif
/* ---- overlay 4: names for values of types */

/* the name of VALUE of the enumeration TYPE, with the number behind it, in TO */
void far pascal enumerationName(register char *to, int value, typeRecord far *type)
{
	register int n;
	member far *m;

	n = type->members;
	for (m = memberAt(n); ; m = tablesInFile ? memberAt(++n) : m + 1) {
		if (m->value == value) {
			nameText(m->name, to);
			strcat(to, blankText);
			to += strlen(to);
			break;
		}
		if (m->bits == LAST_MEMBER)
			break;
	}
	sprintf(to, "(%d)", value);
}

/* what a typedef's TYPE is in the end */
typeRecord far * far plainType(typeRecord far *type)
{
	typeRecord far *next;

	while (type->to) {
		if ((next = typeNumbered(type->to))->id != TID_TYPEDEF)
			break;
		type = next;
	}
	return type;
}

#ifndef TDW
#pragma codeseg
#endif
/* ---- overlay 1 goes on */

/* adds ":" and OFFSET */
static void near pascal putOffset(register char *to, register unsigned offset)
{
	*to++ = ':';
	hexWord(to, offset);
}

/* adds WHAT to the line TO, with a comma if COMMA; 0 if it did not fit */
int far pascal appendIfFits(char *to, register char *what, int comma)
{
	register int n;

	if ((n = strlen(to)) < LONGEST_TEXT - 3) {
		if (comma)
			to[n++] = commaText[0];
		while (n < LONGEST_TEXT - 2 && *what)
			to[n++] = *what++;
		to[n] = 0;
		return *what == 0;
	}
	return 0;
}

/* how many of the first five characters at AT belong to a string, with its 0; 0 when one of them cannot be text */
int far pascal hasText(register address *at)
{
	address place;
	char c;
	register int i;

	place = *at;
	for (i = 0; i < 5; i++, place.offset++) {
		if ((c = readByte(&place)) == 0) {
			i++;
			break;
		}
		if (c < ' ' && !strchr(specialCharacters, c))
			return 0;
	}
	return i;
}

/* characters from AT on as a string constant, in at most ROOM characters: LIMIT of them, or if that is 0 all
   up to the end of the string. AT moves on */
void far pascal charactersText(address *at, char *to, register int room, int limit, int where, int isPart)
{
	char c;
	char text[6];
	int n;
	int isPascal;
	int inQuotes;
	char *special;
	register char *end = to;

	isPascal = language == LANGUAGE_PASCAL ? 1 : 0;
	*to = 0;
	inQuotes = !isPascal || !isPart;
	if (inQuotes || !limit) {
		*end++ = quotes[isPascal];
		*end = 0;
		room--;
	}
	n = 0;
	while (room - 1 > n && (!limit || n < limit)) {
		readMemoryOrRegisters(&c, at, where, 1);
		if (c && (language == LANGUAGE_C || language == LANGUAGE_CPP) && (special = strchr(specialCharacters, c)) != 0) {
			text[0] = '\\';
			text[1] = escapeLetters[special - specialCharacters];
			text[2] = 0;
		} else if (c < ' ') {
			if (!limit)
				break;
			if (!characterText(c, text) && inQuotes) {
				*end++ = quotes[isPascal];
				*end = 0;
				room--;
				inQuotes = 0;
			}
		} else {
			text[0] = c;
			text[1] = 0;
			if (language == LANGUAGE_PASCAL && c == '\'') {
				text[1] = c;
				text[2] = 0;
			}
			if (!inQuotes) {
				*end++ = quotes[isPascal];
				*end = 0;
				room--;
				inQuotes = 1;
			}
		}
		if ((c = strlen(text)) >= room || !appendIfFits(to, text, 0))
			break;
		end += c;
		room -= c - 1;
		n++;
		at->offset++;
	}
	if (inQuotes || !limit)
		*end++ = quotes[isPascal];
	*end = 0;
}

/* N as a value of the type T: a truth value, a character, the name of an enumeration's value, or a number */
void far pascal scalarTypeText(register char *to, long n, typeRecord far *t)
{
	int page;
	int id;

	page = holdPageOrMark();
	id = t->id;
	switch (id) {
	case TID_BOOL:
	case TID_WORD_BOOL:
	case TID_LONG_BOOL:
		strcpy(to, truthTexts[n ? 1 : 0]);
		break;
	case TID_ENUM:
	case TID_TYPEDEF:
		if (t->size == 1)
			n = (char)n;
		if (id == TID_TYPEDEF)
			t = plainType(t);
		enumerationName(to, n, t);
		break;
	case TID_PCHAR:
		strcpy(to, characterConstant(n));
		break;
	default:
		sprintf(to, "%ld", n);
	}
	switchToPage(page);
}

/* how many elements of SIZE the array T has */
unsigned far pascal elementCount(typeRecord far *t, register unsigned size)
{
	long first, count;

	if (t->id == TID_ARRAY)
		return size ? t->size / size : 1;
	rangeValues(INDEX_TYPE(t), &first, &count);
	return count;
}

/* N bytes as one hexadecimal number behind PREFIX, the last one first */
void far pascal hexBytes(register char *to, char *prefix, register char *from, int n)
{
	strcpy(to, prefix);
	to += strlen(to);
	from += n - 1;
	while (n--) {
		hexByte(to, *from--);
		to += 2;
	}
}

/* T is an array or a pointer, and its elements of TYPE are the characters of a string */
static int near pascal holdsString(typeRecord far *t, register int type)
{
	long first, count;
	register int id;

	id = t->id;
	if ((language == LANGUAGE_C || language == LANGUAGE_ASM || language == LANGUAGE_CPP)
	    && (type == TYPE_CHAR || type == TYPE_UCHAR))
		return 1;
	if (language == LANGUAGE_PASCAL)
		if (id == TID_PARRAY && t->to == TYPE_PCHAR) {
			rangeValues(INDEX_TYPE(t), &first, &count);
			if (!first)
				return 1;
		} else if ((id == TID_NEAR || id == TID_FAR) && type == TYPE_PCHAR && t->info & TO_CHARACTERS)
			return 1;
	return 0;
}

/* what is behind a number; the later ones for assembler */
char *numberEnds[] = { noText, noText, "h" };
char segmentLetters[] = { 'd', 'e', 'c', 's', 'd', 'f', 'g' };
usualRange usualRanges[7] = {
	{ TID_SCHAR, -128L, 127L },
	{ TID_SINT, -32768L, 32767L },
	{ TID_SLONG, 0x80000000L, 2147483647L },
	{ TID_UCHAR, 0L, 255L },
	{ TID_UINT, 0L, 65535L },
	{ TID_PCHAR, 0L, 255L },
	{ TID_TYPEDEF, 0L, 0L }
};
/* by TID_ */
char typeClasses[] = {
/* 00 */	TC_OTHER, TC_OTHER, TC_OTHER, TC_ARRAY, TC_INTEGER, TC_INTEGER, TC_INTEGER, TC_REAL,
/* 08 */	TC_INTEGER, TC_INTEGER, TC_INTEGER, TC_REAL, TC_CHOICE, TC_REAL, TC_REAL, TC_REAL,
/* 10 */	TC_REAL, TC_OTHER, TC_OTHER, TC_OTHER, TC_OTHER, TC_POINTER, TC_POINTER, TC_POINTER,
/* 18 */	TC_INTEGER, TC_INTEGER, TC_ARRAY, TC_ARRAY, TC_ARRAY, TC_ARRAY, TC_STRUCT, TC_STRUCT,
/* 20 */	TC_STRUCT, TC_STRUCT, TC_INTEGER, TC_FUNCTION, TC_FUNCTION, TC_SET, TC_OTHER, TC_OTHER,
/* 28 */	TC_CHOICE, TC_CHOICE, TC_INTEGER, TC_INTEGER, TC_FUNCTION, TC_FUNCTION, TC_STRUCT, TC_OTHER,
/* 30 */	TC_OTHER, TC_REAL, TC_ARRAY, TC_POINTER, TC_POINTER, TC_POINTER, TC_CHOICE, TC_CHOICE,
/* 38 */	TC_OTHER, TC_OTHER, TC_OTHER, TC_OTHER, TC_OTHER, TC_OTHER, TC_POINTER, TC_POINTER
};

/* the value of TYPE at AT, in the line TO. BRIEF is for the parts of another value: only one base, no names of symbols */
void far pascal putValue(int type, register char *to, address *at, int brief, char where)
{
	int isPascal;
	address place;
	int page;
	int base;
	char id;
	char *firstMark, *secondMark;
	char hex[4];
	char decimal[6];
	char *start;
	union {
		char c;
		int i;
		long l;
		address at;
		extended x;
	} v;
	unsigned offset, segment;
	typeBuffer t;
	char part[LONGEST_TEXT];
	register char **end;

	isPascal = language == LANGUAGE_PASCAL ? 1 : 0;
	page = holdPageOrMark();
	base = integerFormat & BASE;
	firstMark = secondMark = hexMarks[LANGUAGE_ASM - 1];
	if (!to)
		goto done;
	*to = 0;
	if (!type) {
		strcpy(to, questionMarks);
		goto done;
	}
	place = *at;
	if (base && brief)
		base = 1;
	else {
		register char *mark;

		mark = hexMarks[language - 1];
		if (!base)
			firstMark = mark;
		else
			secondMark = mark;
	}
	end = numberEnds;
	if (language == LANGUAGE_ASM) {
		end++;
		if (!base)
			end++;
	}
	t = *(typeBuffer far *)typeNumbered(type);
	if (t.type.id != TID_VOID && t.type.id != TID_LABEL && t.type.id != TID_FUNCTION && t.type.id != TID_PROTOTYPE
	    && t.type.id != TID_SPECIAL)
		readMemoryOrRegisters(&v, &place, where && where != AT_BITS ? 1 : 0, sizeof v);
	id = t.type.id;
	switch (id) {
	case TID_PSTR: {
		char length;

		readMemoryOrRegisters(&length, &place, where, 1);
		place.offset++;
		if (length)
			charactersText(&place, to, LONGEST_TEXT - 3, (unsigned char)length, where, 1);
		else {
			to[0] = to[1] = quotes[language == LANGUAGE_PASCAL ? 1 : 0];
			to[2] = 0;
		}
		break;
	}
	case TID_PCHAR:
		strcpy(to, characterConstant(v.c));
		break;
	case TID_SCHAR:
	case TID_UCHAR:
		hexByte(hex, v.c);
		if (base)
			if (id == TID_SCHAR)
				sprintf(decimal, "%d", v.c);
			else
				sprintf(decimal, "%u", (unsigned char)v.c);
		if (integerFormat & NUMBER_ONLY)
			sprintf(to, "%s%s%s", firstMark, base ? decimal : hex, end[0]);
		else if (language == LANGUAGE_PASCAL)
			sprintf(to, shortFormats[base], firstMark, base ? decimal : hex, end[0], secondMark, hex, end[1]);
		else if (brief)
			strcpy(to, characterConstant(v.c));
		else
			sprintf(to, characterFormats[base], characterConstant(v.c), firstMark, base ? decimal : hex, end[0],
				secondMark, hex, end[1]);
		break;
	case TID_SINT:
		sprintf(to, integerFormats[base], firstMark, v.i, end[0], secondMark, v.i, end[1]);
		break;
	case TID_SLONG:
		sprintf(to, longFormats[base], firstMark, v.l,
			language == LANGUAGE_C || language == LANGUAGE_CPP ? "L" : noText, end[0], secondMark, v.l, end[1]);
		break;
	case TID_UINT:
		sprintf(to, unsignedFormats[base], firstMark, v.i, end[0], secondMark, v.i, end[1]);
		break;
	case TID_ULONG:
	case TID_NEAR386:
		sprintf(to, unsignedLongFormats[base], firstMark, v.l,
			language == LANGUAGE_C || language == LANGUAGE_CPP ? "L" : noText, end[0], secondMark, v.l, end[1]);
		break;
	case TID_SQUAD:
	case TID_UQUAD:
		if (id == TID_UQUAD || language != LANGUAGE_PASCAL) {
			hexBytes(to, firstMark, (char *)&v, 8);
			break;
		}
		/* fall through */
	case TID_FLOAT:
	case TID_REAL48:
	case TID_DOUBLE:
	case TID_EXTENDED: {
		extended x;

		toLongDouble(&v, &x, id);
		sprintf(to, "%.*Lg", realDigits, x);
		break;
	}
	case TID_TBYTE:
		hexBytes(to, firstMark, (char *)&v, 10);
		break;
	case TID_FAR386:
	case TID_PWORD:
		hexBytes(to, firstMark, (char *)&v, 6);
		break;
	case TID_NEAR:
	case TID_FAR:
	case TID_SEG:
		start = to;
		offset = v.at.offset;
		if (id == TID_NEAR) {
			*to++ = segmentLetters[t.type.info];
			*to++ = 's';
			segment = usualSegment(t.type.info);
		} else {
			segment = v.at.segment;
			if (!segment && !offset && language == LANGUAGE_PASCAL) {
				strcpy(to, nilText);
				break;
			}
			hexWord(to, segment);
			to += 4;
		}
		putOffset(to, offset);
		if (!brief) {
			int found;
			int length;

			place.offset = offset;
			place.segment = segment;
			if ((found = nameAddress(&place, part, NAME_ANY)) == NAME_GLOBAL || found == NAME_IN_MODULE) {
				appendIfFits(to, " [", 0);
				appendIfFits(to, part, 0);
				appendIfFits(to, closeIndex, 0);
			}
			if (holdsString(&t.type, t.type.to) && hasText(&place)) {
				appendIfFits(to, blankText, 0);
				length = strlen(start);
				charactersText(&place, start + length, LONGEST_TEXT - length - 3, 0, 0, 0);
			}
		}
		break;
	case TID_ARRAY:
	case TID_PARRAY: {
		int element;
		unsigned i;
		char complete = 1;
		int size;
		unsigned count;

		element = t.type.to;
		size = typeSize(element);
		count = elementCount(&t.type, size);
		if (holdsString(&t.type, element)) {
			charactersText(&place, to, LONGEST_TEXT - 3, count, 0, 0);
			break;
		}
		strcpy(to, openObject[isPascal]);
		for (i = 0; i < count; i++, place.offset += size) {
			address elementAt;

			elementAt = place;
			putValue(element, part, &elementAt, 1, AT_MEMORY);
			if (!appendIfFits(to, part, i)) {
				complete = 0;
				break;
			}
		}
		if (complete == 0)
			break;
		strcat(to, closeObject[isPascal]);
		break;
	}
	case TID_STRUCT:
	case TID_UNION:
	case TID_BIG_STRUCT:
	case TID_BIG_UNION:
		strcpy(to, openObject[isPascal]);
		if (!memberValues(membersOfType(&t.type), part, to, at, at->offset, id != TID_STRUCT && id != TID_BIG_STRUCT))
			break;
		strcat(to, closeObject[isPascal]);
		break;
	case TID_CLASS:
		textOfObject(at, type, to);
		break;
	case TID_SPECIAL:
		if (!at->segment && !at->offset && headerOfSymbols.flags & DF_CPP) {
			strcpy(to, "Inline");
			break;
		}
		/* fall through */
	case TID_FUNCTION:
	case TID_LABEL:
	case TID_PROTOTYPE:
		*to++ = '@';
		hexWord(to, at->segment);
		putOffset(to += 4, at->offset);
		break;
	case TID_ENUM:
	case TID_TYPEDEF: {
		int n;

		if (t.type.size == 1)
			n = (unsigned char)v.c;
		else
			n = v.i;
		enumerationName(to, n, &t.type);
		break;
	}
	case TID_BOOL:
		strcpy(to, truthTexts[v.c ? 1 : 0]);
		break;
	case TID_WORD_BOOL:
		strcpy(to, truthTexts[v.i ? 1 : 0]);
		break;
	case TID_LONG_BOOL:
		strcpy(to, truthTexts[v.l ? 1 : 0]);
		break;
	case TID_SET:
		putValueAsSet(at, to, type, t.type.to);
		break;
	case TID_TEXT_FILE:
	case TID_FILE:
		fileVariableAsText(at, to);
		break;
	case TID_NEAR_REF:
	case TID_FAR_REF:
		getPointer(&t.type, &place, where);
		putValue(t.type.to, to, &place, brief, AT_MEMORY);
		break;
	case TID_TO_MEMBER:
		writePointerValue(at, &t.type, to);
		break;
	case TID_VOID:
		sprintf(to, "@%.4X:%.4X", at->segment, at->offset);
	}
done:
	switchToPage(page);
}

/* the value of the symbol S in TO */
static void near pascal symbolText(symbol far *s, register char *to, register int brief)
{
	address at;

	putValue(symbolPlace(s, &at), to, &at, brief, AT_MEMORY);
}

/* the value of TYPE at AT in the line TO, with all that putValue() can say about it */
void far pascal valueText(int type, register char *to, register address *at, int where)
{
	putValue(type, to, at, 0, where);
}

/* and BRIEF, as for a part of another value */
void far pascal shortValueText(int type, register char *to, register address *at, int where)
{
	putValue(type, to, at, 1, where);
}

/* ---- what lineOf() calls for the value: of a symbol by its number, or by its place among those of a module */
void far symbolValueText(register int number, register char *to)
{
	symbolText(symbolEntryAt(number), to, 0);
}

void far moduleSymbolValue(int number, register char *to, register int module)
{
	symbolText(symbolByAddress(number, module), to, 0);
}

/* ---- scopes */

/* the outermost scope that holds AT, or 0 */
int far pascal scopeOfAddress(register address *at)
{
	segmentRecord far *s;

	s = whichSegment(at);
	if (s)
		return searchScopeOfAddress(at, s);
	return 0;
}

/* 0 when the scope NUMBER is one of those in the segment S. For findFirst() */
int far pascal notInSegment(register unsigned number, segmentRecord far *s)
{
	return s->scopes > number || s->scopes + s->scopeCount <= number;
}

/* the segment that the scope is in, or 0 */
static segmentRecord far * near pascal segmentOfScope(register int number)
{
	return findFirst((void *)number, (char far *)codeSegmentNumber(1), headerOfSymbols.segments, sizeof(segmentRecord),
		(comparison)notInSegment);
}

/* TO becomes the address where the scope begins, or 0:0 */
void far pascal scopeAddress(register address *to, register int number)
{
	segmentRecord far *segment;
	scope far *s;

	to->offset = to->segment = 0;
	if ((segment = segmentOfScope(number)) != 0) {
		to->segment = windowsProgram ? selectors[segment->segment] : segment->segment;
		if ((s = scopeRecordAt(number)) != 0)
			to->offset = s->offset;
	}
}

/* the name, address and type of symbol N of MODULE by address, or with MODULE 0 of the Nth global symbol by name */
char * far pascal symbolAddressAndType(address *to, register int n, int module, register int *type)
{
	char *name;

	if (!module) {
		if (symbolTable->globalCount)
			n = *(int far *)recordAt(n, T_GLOBALS_BY_NAME);
		name = fullNameOfNumber(n);
		*type = addressOfNumbered(n, to);
	} else {
		name = nameInModule(n, module);
		*type = addressInModule(n, to, module);
	}
	return name;
}

/* the innermost scope that holds AT, or 0 */
int far pascal innerScopeOf(register address *at)
{
	segmentRecord far *s;
	register int number;

	s = whichSegment(at);
	if (s && (number = searchScopeOfAddress(at, s)) != 0)
		return innerScopeAt(number, s->scopes + s->scopeCount - 1, at->offset);
	return 0;
}

/* the bytes that a value of TYPE has; 0 when the type is not known */
int far pascal typeSize(register int type)
{
	int page;
	int size;

	page = holdPageOrMark();
	size = 0;
	if (type && type != UNKNOWN_TYPE)
		size = typeNumbered(type)->size;
	switchToPage(page);
	return size;
}

/* ---- lines of panes, with a name at the left and a value at the right */

/* LEFT and RIGHT in a line of WIDTH characters. When there is no room for all of LEFT, it is cut and an arrow follows it */
char * far pascal twoColumns(int width, char *left, char *right)
{
	static char line[LONGEST_TEXT];
	char fill = ' ';
	int n;
	int rightLength;
	int leftLength;
	register char *end = line;
	register int room;

	room = ((rightLength = strlen(right)) != 0 ? width - rightLength : LONGEST_TEXT) - 1;
	if ((leftLength = strlen(left)) != 0) {
		if (room < leftLength) {
			if ((room = smaller(++leftLength, larger(room, 16))) < leftLength) {
				fill = arrowCharacter;
				leftLength = room;
			}
		}
		strncpy(line, left, room);
		line[room] = 0;
		end += n = strlen(line);
		n = larger(1, smaller(29, room) - n);
		while (n--)
			*end++ = fill;
	}
	if ((n = LONGEST_TEXT - 1 - (end - line)) > 0)
		strncpy(end, right, n);
	line[LONGEST_TEXT - 1] = 0;
	return line;
}

/* the same for a line of the pane W */
char * far pascal paneText(window *w, register char *left, register char *right)
{
	return twoColumns(insideWidth(w), left, right);
}

#ifndef TDW
#pragma codeseg VALUES5_TEXT
#endif
/* ---- overlay 5: the lines of an Inspector window: the elements of an array, the members of a structure, what a pointer leads to.
   Parts are numbered from 2 on, and part 1 is the value itself */

/* asks for the first element and how many, with LOW as the proposal; the answer goes to rangeStart and rangeCount */
static int near pascal askFrom(int low, register int indexType)
{
	char answered = 0;
	address at;
	char text[LONGEST_TEXT];
	register char *answer;

	at.segment = _DS;
	at.offset = (unsigned)&low;
	putValue(indexType, text, &at, 1, AT_CONSTANT);
	sprintf(text + strlen(text), ", %d", usualLength);
	if ((answer = askLine(&headings[ENTER_RANGE], text)) != 0) {
		answered = twoNumbers(answer, &rangeStart, &rangeCount);
		clamp(&rangeCount, 0, MOST_PARTS);
		rangeStart -= low;
		dispose(answer);
	}
	return answered;
}

/* the same for a value of TYPE, if it has elements */
int far pascal askElements(register int type)
{
	char where = AT_MEMORY;
	address at;
	typeRecord far *t;
	int low;
	int indexType;
	long first, count;
	register int class;

	type = partOf(&at, type, 1, 0, &where, 0);
	class = classAndRecord(type, &t);
	if (class == TC_ARRAY || class == TC_POINTER) {
		indexType = TYPE_INT;
		if (t->id == TID_PARRAY) {
			rangeValues(INDEX_TYPE(t), &first, &count);
			indexType = INDEX_TYPE(t);
			low = first;
		} else
			low = language == LANGUAGE_PASCAL ? 1 : 0;
		if ((class != TC_POINTER || typeSize(t->to)) && askFrom(low, indexType))
			return 1;
	}
	rangeStart = rangeCount = 0;
	return 0;
}

#ifndef TDW
#pragma codeseg VALUES6_TEXT
#endif
/* ---- overlay 6: a type as text, in the language of the current module */

/* ---- the text grows from the inside out: joinTexts() puts more before and behind it. It lies in a local array of
   typeText(), with the space where it is put together behind it */
#define LONGEST_TYPE	128
#define DEEPEST_TYPE	16

/* the name of the type T, which leads to no other */
static void near pascal nameOfType(register char *to, typeRecord far *t)
{
	int named;
	typeName *n;
	otherName *o;
	int column;
	usualRange *r;
	register int id;

	id = t->id;
	named = 0;
	column = language - 1;
	if (id == TID_NEAR386)
		id = TID_SLONG;
	else if (id == TID_FAR386)
		id = TID_PWORD;
	else if (id == TID_ENUM) {
		strcpy(to, enumText);
		to += 5;
	}
	if (t->name)
		nameText(t->name, to);
	else {
		r = usualRanges;
		for (r = usualRanges; r < usualRanges + COUNT(usualRanges); r++)
			if (r->id == id) {
				if (id == TID_TYPEDEF && t->to || r->low != RANGE(t)->low || r->high != RANGE(t)->high) {
					scalarTypeText(to, id == TID_TYPEDEF ? LOW(t) : RANGE(t)->low, t);
					strcat(to, "..");
					scalarTypeText(to + strlen(to), id == TID_TYPEDEF ? HIGH(t) : RANGE(t)->high, t);
					return;
				}
				break;
			}
	}
	for (n = typeNames; n->names[0]; n++)
		if (n->id == id) {
			strcpy(to, n->names[column]);
			named = 1;
		}
	if (!named)
		for (o = otherNames; o->name; o++)
			if (o->id == id) {
				strcpy(to, o->name);
				named = 1;
			}
	if (!named)
		if (id == TID_LABEL) {
			if (t->info)
				strcpy(to, "far ");
			strcat(to, "label");
		} else if (id != TID_ENUM && id != TID_TYPEDEF)
			strcpy(to, questionText);
	if (language == LANGUAGE_PASCAL)
		toCapitals(to);
}

/* a type of the CLASS with ID is not built on another one */
static int near pascal isLastType(register int class, register int id)
{
	return class == TC_INTEGER || class == TC_REAL || class == TC_CHOICE || class == TC_STRUCT || id == TID_LABEL
		|| class == TC_OTHER && id != TID_FILE || id == TID_PSTR;
}

/* makes joinResult out of the texts given, of which it can be one. A 0 ends them */
static void near joinTexts(char *text, ...)
{
	int room = LONGEST_TYPE - typeLength - 1;
	register char *to = joinSpace;
	register char **next = &text;

	typeLength = 0;
	while (*next) {
		while (**next && typeLength < room) {
			*to++ = *(*next)++;
			typeLength++;
		}
		next++;
	}
	*to = 0;
	movmem(joinSpace, joinResult, typeLength + 1);
	joinSpace = joinResult + typeLength + 1;
}

#ifndef TDW
#pragma codeseg
#endif
/* ---- overlay 1 goes on: pointers */

/* goes through the pointer *TYPE at AT, unless its elements from FIRST on are wanted: AT, *TYPE and *WHERE become those
   of what it points to, and TO gets the value behind it. For a string of Pascal only the last. Gives back the type of
   which the parts are to be shown */
typeRecord far * far pascal followToPointer(address *at, register int *type, unsigned first, register char *to, char *where)
{
	int id = 0;
	typeRecord far *t = 0;
	typeRecord far *next;
	int class;
	int page;
	int isValue;			/* not a reference */
	char text[LONGEST_TEXT];

	if (classAndRecord(*type, &t) == TC_POINTER && t && (id = t->id) != TID_TO_MEMBER) {
		page = holdPageOrMark();
		isValue = id != TID_TO_MEMBER && id != TID_NEAR_REF && id != TID_FAR_REF;
		*type = partOf(at, *type, 2, text, where, 0);
		*where = AT_MEMORY;
		if ((class = classAndRecord(*type, &next)) == TC_STRUCT && first <= 1) {
			if (tablesInFile)
				forgetMark(page);
			t = next;
		} else
			switchToPage(page);
		id = t->id;
		if (to && isValue && class != TC_FUNCTION) {
			strcat(to, " : ");
			strncat(to, text, LONGEST_TEXT - strlen(to) - 1);
		}
	} else if (to && t && id == TID_PSTR) {
		strcat(to, blankText);
		valueText(*type, text, at, *where);
		strncat(to, text, LONGEST_TEXT - strlen(to) - 1);
	}
	return t;
}

/* the segment that a near pointer with INFO points into */
unsigned far pascal usualSegment(register char info)
{
	switch (info) {
	case 1:
		return programEs;
	case 2:
		return programAt.segment;	/* CS */
	case 3:
		return programStack;
	default:				/* also 5 and 6, for which segmentLetters[] has fs and gs */
		return programDs;
	}
}

/* AT becomes what the pointer or reference T that is there points to */
void far pascal getPointer(typeRecord far *t, register address *at, int where)
{
	unsigned offset, segment;
	register int id;

	id = t->id;
	readMemoryOrRegisters(&offset, at, where, 2);
	if (id == TID_NEAR || id == TID_NEAR_REF)
		at->segment = usualSegment(t->info);
	else if (t->id == TID_SEG) {
		at->segment = offset;
		offset = 0;
	} else {
		at->offset += 2;
		readMemoryOrRegisters(&segment, at, where, 2);
		at->segment = segment;
	}
	at->offset = offset;
}

/* the pointers to data that the module of AT uses: DATA_ */
int far pascal modelDataKind(address *at)
{
	moduleRecord far *m;
	register int kind = DATA_FAR;
	register int page;

	page = holdPageOrMark();
	if ((m = moduleOfAddress(at)) != 0)
		switch (m->model & 7) {
		case 0:			/* tiny, small and medium */
		case 1:
		case 2:
			kind = DATA_NEAR;
			break;
		case 5:			/* huge */
			kind = DATA_HUGE;
		}
	switchToPage(page);
	return kind;
}

/* ---- lines for symbols */

/* NAME gets N and MODULE; PUT gets N, where to write the value, and MODULE. Those for global symbols do not declare MODULE */
static char * near pascal lineOf(window *w, char * (far *name)(), void (far *put)(),
	register int n, register int module)
{
	char text[LONGEST_TEXT];

	put(n, text, module);
	return paneText(w, name(n, module), text);
}

/* the Nth global symbol, by name */
char * far pascal lineForGlobalSymbol(register int n, register window *w)
{
	return lineOf(w, fullNameOfNumber, symbolValueText, *(int far *)recordAt(n, T_GLOBALS_BY_NAME), 0);
}

/* symbol N of MODULE */
char * far pascal lineForModuleSymbol(int n, register int module, register window *w)
{
	return lineOf(w, nameInModule, moduleSymbolValue, n, module);
}

/* symbol N of all units, with the name of its unit */
char * far pascal lineForUnitSymbol(int n, register window *w)
{
	char text[LONGEST_TEXT];
	char name[LONGEST_TEXT];
	register int number;

	number = symbolNumberInUnit(0, (unsigned *)&n);
	symbolValueText(number, text);
	strcpy(name, moduleNameAt(n));
	strcat(name, dotText);
	strncat(name, fullNameOfNumber(number), LONGEST_TEXT - strlen(name) - 1);
	return paneText(w, name, text);
}

/* entry N of a list with names and values */
char * far pascal lineForVariableEntry(window *w, int n, register pairs *l)
{
	address at;
	char text[LONGEST_TEXT];
	register value *v;

	v = secondOf(l, n);
	at = v->at;
	valueText(v->type, text, &at, v->where);
	return paneText(w, firstOfPair(l, n), text);
}

/* 0 when the ITEM of a list has this NAME. For visitPairs() */
int far compareName(register pair *item, register char *name)
{
	return strcmp(item->first, name);
}

/* AT becomes the far pointer that is there in the program's memory */
void far pascal followFarPointer(register address *at)
{
	address place;

	place = *at;
	at->offset = readWord(&place);
	place.offset += 2;
	at->segment = readWord(&place);
}

/* fills L with the variables that the function to which scope NUMBER belongs can see, the innermost first. BP is that of
   its call, or 0 for the latest one. What was in a register is only known for the function where the program stands */
void far pascal localsOfFunction(pairs *l, int number, register unsigned bp)
{
	char isCurrent;
	symbol far *s;
	scope block;
	char name[40];
	register int count;

	if (!bp)
		bp = frameForScope(number);
	emptyPairList(l);
	if (!bp)
		return;
	isCurrent = inCurrentScope(number);
	for (;;) {
		block = *scopeRecordAt(number);
		count = block.symbolCount;
		if (isNotFunction(&block))
			return;
		if (count)
			for (s = symbolEntryAt(block.symbols); count--;
			     s = tablesInFile ? symbolEntryAt(block.symbols + block.symbolCount - count) : s + 1) {
				value v;
				char kind;
				int flags = 0;

				resolveSymbol(s, &v.at, &flags);
				v.where = AT_MEMORY;
				kind = classOf(s);
				if (kind == SC_AUTO || kind == SC_PASCAL_VAR) {
					unsigned frame = bp;
					address place;

					if (s->segment) {
						if (s->flags & SC_PARAMETER && isCurrent && block.offset == programAt.offset) {
							place.segment = programStack;
							place.offset = programBp + s->segment;
							readBlock(&v.at, &place, sizeof(address));
						} else {
							place = *(address far *)&symbolEntryAt(s->segment)->offset;
							v.at.offset += frameForScope(innerScopeOf(&place));
						}
					} else
						v.at.offset += frame;
					if (kind == SC_PASCAL_VAR)
						followFarPointer(&v.at);
				} else if (kind == SC_REGISTER)
					v.where = AT_CONSTANT;
				if (flags) {
					if (!isCurrent && v.where)
						v.type = 0;
					else
						v.type = s->type;
					nameText(s->name, name);
					if (visitPairs(l, (pairVisitor)compareName, name)
					    && !addPair(l, copyText(name), cloneBlock(&v, sizeof(value))))
						break;
				}
			}
		if (!block.parent)
			return;
		if (block.function) {
			address stack;

			s = symbolEntryAt(block.function);
			if ((s->flags & SC_HAS_FRAME) == 0)
				return;
			stack.segment = programStack;
			stack.offset = bp;
			bp = bp < programBp ? programBp : readWord(&stack);
		}
		number = block.parent;
	}
}

/* ---- questions about types */

/* the type to which TYPE points, or of which it has elements; 0 for others. AT goes through a pointer */
int far pascal findTarget(int type, register address *at, int where)
{
	typeRecord far *t;

	t = typeNumbered(type);
	if (!t)
		return 0;
	switch (t->id) {
	case TID_NEAR:
	case TID_FAR:
	case TID_SEG:
	case TID_NEAR_REF:
	case TID_FAR_REF:
		if (at)
			getPointer(t, at, where);
		return t->to;
	case TID_ARRAY:
		return t->to;
	case TID_PARRAY:
		return t->to;
	case TID_PSTR:
		return TYPE_PCHAR;
	}
	return 0;
}

/* the info in the record of TYPE */
static int near pascal infoOf(register int type)
{
	return typeNumbered(type)->info;
}

/* how the function TYPE returns: RK_, with NESTED. *RESULT gets the type of what it gives back */
int far pascal returnKind(int type, register int *result)
{
	typeRecord far *t;
	char nested;

	t = typeNumbered(type);
	if (t) {
		register int kind;
		register char convention;

		convention = t->info;
		nested = convention & NESTED;
		kind = RK_NEAR;
		convention &= CONVENTION;
		*result = t->to;
		if (convention == FAR_C || convention == FAR_PASCAL)
			kind = RK_FAR;
		else if (convention == INTERRUPT)
			kind = RK_INTERRUPT;
		return kind | nested;
	}
	return 0;
}

/* the top bit of a function's info; its meaning is not known */
int far pascal checkTopBit(register int type)
{
	return infoOf(type) & 0x80;
}

/* 1 when functions of TYPE are called in Pascal's way */
int far pascal isPascalType(register int type)
{
	char convention;

	convention = infoOf(type) & CONVENTION;
	return convention == NEAR_PASCAL || convention == FAR_PASCAL;
}

/* the segment that the pointer or reference T points into, SEGMENT_IN_POINTER, or 0 for other types */
int far pointerSegment(typeRecord far *t)
{
	if (t->id == TID_FAR || t->id == TID_FAR_REF)
		return SEGMENT_IN_POINTER;
	if (t->id == TID_NEAR || t->id == TID_NEAR_REF)
		return usualSegment(t->info);
	if (t->id == TID_SEG)
		return SEGMENT_IN_POINTER;
	return 0;
}

/* the same for the number of a type */
int far pascal pointerSegmentOfType(register int type)
{
	if (!type || type == UNKNOWN_TYPE)
		return 0;
	return pointerSegment(typeNumbered(type));
}

/* the TC_ of TYPE; *T gets its record */
int far pascal classAndRecord(register int type, register typeRecord far **t)
{
	*t = typeNumbered(type);
	if (type && type != UNKNOWN_TYPE)
		return typeClasses[(*t)->id];
	return TC_NONE;
}

/* only the TC_ */
int far pascal classOfType(register int type)
{
	typeRecord far *t;

	return classAndRecord(type, &t);
}

/* 1 when TYPE is a class of C++ or an object of Pascal; *CLASS gets its TC_ */
int far pascal isClassType(register int type, register int *class)
{
	typeRecord far *t;

	*class = classAndRecord(type, &t);
	return t && t->id == TID_CLASS;
}

/* 1 when TYPE is a reference of C++ */
int far pascal isReference(register int type)
{
	register int id;

	id = typeKind(type);
	return id == TID_NEAR_REF || id == TID_FAR_REF;
}

/* 1 when TYPE is a near or far pointer, but not for _seg pointers and references */
int far pascal isPointerType(register int type)
{
	register int id;

	id = typeKind(type);
	return id == TID_NEAR || id == TID_FAR;
}

#ifndef TDW
#pragma codeseg VALUES3_TEXT
#endif
/* ---- overlay 3 goes on */

/* the name of the Nth of the members from NUMBER on that isAccepted() takes, into TO, with the width of a bit field.
   0, or how many are missing when there are fewer */
int far pascal putNthMemberName(int number, char *to, register int n, int which)
{
	member far *m;
	register int bits;

	if (!number || !(m = memberAt(number))) {
		*to = 0;
		return n;
	}
	for (;;) {
		bits = m->bits;
		if (m->name && isMember(bits) && isAccepted(which, bits))
			n--;
		if (n <= 0)
			break;
		if (isLast(m->bits))
			return n;
		m = following(m, number);
	}
	foundMember = numberOfRecord(m, T_MEMBERS);
	bits = m->bits;
	nameText(m->name, to);
	if (!(bits & IS_FLAGGED) && (bits = m->bits & WIDTH_MASK) != 0)
		sprintf(to + strlen(to), " : %d", bits);
	return 0;
}

/* the same for the members of the structure TYPE, all of them */
int far pascal putNameOfMember(typeRecord far *type, register char *to, register int n)
{
	return putNthMemberName(membersOfType(type), to, n, ANY_MEMBER);
}

/* how many of the members from NUMBER on isAccepted() takes */
int far pascal countMembersFrom(register int number, int which)
{
	int bits;
	member far *m;
	int count = 0;

	if (number) {
		m = memberAt(number);
		for (;;) {
			bits = m->bits;
			if (m->name && isMember(bits) && isAccepted(which, bits))
				count++;
			if (isLast(bits))
				break;
			m = following(m, number);
		}
	}
	return count;
}

/* where the virtual function with TYPE is in the virtual table, into SLOT; nothing for other members */
void far pascal virtualSlotOf(register int *slot, register int bits, int type)
{
	int page;

	if (has(bits, MB_FUNCTION) && has(bits, MB_VIRTUAL) && (!symbolTable->units || headerOfSymbols.version >= 0x300)) {
		page = holdPageOrMark();
		*slot = ((functionType far *)typeNumbered(type))->slot;
		switchToPage(page);
	}
}

/* the type of the Nth of the members from NUMBER on that isAccepted() takes, or 0; N is counted down. OFFSET, SLOT and BIT
   say where it is, and WIDTH how wide a bit field is */
int far pascal nthMember(register int number, register int *n, unsigned *offset, int *slot,
	unsigned *bit, int *width, int which)
{
	int bits;
	member far *m;

	*offset = 0;
	if (!number || !(m = memberAt(number)))
		return 0;
	for (;;) {
		bits = m->bits;
		if (isMember(bits) && m->name && isAccepted(which, bits))
			(*n)--;
		if (*n <= 0)
			break;
		skipOverMember(m, bit, offset, slot);
		if (isLast(bits))
			return foundMember = 0;
		m = following(m, number);
	}
	if (!(bits & IS_FLAGGED))
		*width = bits & WIDTH_MASK;
	foundMember = numberOfRecord(m, T_MEMBERS);
	virtualSlotOf(slot, bits, m->value);
	return typeOfMember(m);
}

/* a mask with WIDTH bits, from SHIFT on */
void far pascal bitFieldMask(register int width, int shift, register unsigned *mask)
{
	register unsigned bits = 0;

	if (width) {
		bits = 1;
		while (--width)
			bits = (bits << 1) + 1;
		bits <<= shift;
	}
	*mask = bits;
}

/* looks for NAME, in the way of searchKind, among the members from NUMBER on of a type of the kind KIND. The type of the
   member found, or 0; 1 when some were added to matchingNames. AT is moved on to the member, MASK gets the mask of a bit
   field, and BITS those of a function or static member */
int far pascal lookAmong(register int number, char *name, unsigned *at, int *slot, unsigned *mask, char *bits,
	char kind)
{
	unsigned bit = 0;
	int its;
	unsigned offset, base;
	int first;
	member far *m;
	char text[NAME_SIZE];
	int found = 0;

	*mask = 0;
	if (number) {
		offset = 0;
		base = 0;
		first = 1;
		m = memberAt(number);
		offset = base = 0;
		for (;;) {
			its = m->bits;
			if (first && !isMember(its)) {
				offset = m->name;
				base = isLast(its) ? *at : offset;
				first = 0;
			}
			if (isMember(its)) {
				if (searchKind != SEARCH_NUMBER)
					nameText(m->name, text);
				if (searchKind == SEARCH_PREFIX) {
					if (charsToCompare ? !differsPrefixes(name, text) : !strcmp(text, name)) {
						addItem(matchingNames, (void *)number);
						found = 1;
					}
				} else if ((searchKind == SEARCH_NUMBER && number == (int)name)
						|| (searchKind != SEARCH_NUMBER && !strcmp(text, name))) {
					if (!(its & IS_FLAGGED) && (its = its & WIDTH_MASK) != 0)
						bitFieldMask(its, bit, mask);
					foundMember = number;
					if (bits && (has(its, MB_FUNCTION) || has(its, MB_STATIC_FUNCTION)
							|| has(its, MB_STATIC))) {
						*bits = its;
						found = typeOfMember(m);
					} else
						found = m->value;
					break;
				}
				if (!(its & ~(IS_FLAGGED | LAST_MEMBER)))
					first = 0;
			}
			if (kind == TID_STRUCT || kind == TID_BIG_STRUCT || kind == TID_CLASS)
				skipOverMember(m, &bit, &offset, slot);
			if (isLast(its))
				break;
			number++;
			m = tablesInFile ? memberAt(number) : m + 1;
		}
		*at += offset - base;
	}
	if (found)
		virtualSlotOf(slot, its, found);
	return found;
}

/* the same for a structure, union or class TYPE */
int far pascal findMemberByName(int type, char *name, register unsigned *offset, unsigned *mask,
	register char *bits)
{
	typeRecord far *t;
	char kind;

	t = typeNumbered(type);
	kind = t->id;
	*bits = 0;
	*offset = 0;
	if (kind == TID_CLASS)
		return findClassMember(t->to, name, offset, mask, bits);
	else
		return lookAmong(membersOfType(t), name, offset, 0, mask, bits, kind);
}

#ifndef TDW
#pragma codeseg VALUES5_TEXT
#endif
/* ---- overlay 5 goes on */

/* line N in the window W for the value of TYPE at AT: the name of the part at the left, its value at the right.
   FROM is the first element shown. With a MASK it is a bit field */
char * far pascal partLine(window *w, int type, address *at, register int from, unsigned first, register int n, char where,
	unsigned mask)
{
	address place;
	unsigned char id;
	typeRecord far *t;
	int partType;
	int bits;
	int base;
	char text[LONGEST_TEXT + 1];
	char left[LONGEST_TEXT + 1];

	place = *at;
	partType = type;
	text[0] = '@';
	partOf(&place, type, 1, text + 1, &where, 0);
	t = followToPointer(&place, &partType, first, text, &where);
	if (n == 1)
		return twoColumns(LONGEST_TEXT - 1, text, noText);
	id = type ? t->id : TID_NONE;
	if (isElementaryValue(id))
		typeText(partType, left, 0, LONGEST_TEXT - 1);
	else {
		base = 2;
		switch (id) {
		case TID_CLASS:
			putNameText(partType, left, n - 1, WANT_DATA);
			break;
		case TID_STRUCT:
		case TID_UNION:
		case TID_BIG_STRUCT:
		case TID_BIG_UNION:
			putNameOfMember(t, left, n - 1);
			break;
		case TID_PARRAY:
			type = t->to;
			place.offset += from * typeSize(type);
			elementBrackets(t, text, left, from, n);
			break;
		case TID_NEAR:
		case TID_FAR:
		case TID_SEG:
			if (language == LANGUAGE_PASCAL && !(t->info & TO_CHARACTERS))
				base = 1;		/* what a pointer of Pascal points to counts from 1 on */
			/* fall through */
		case TID_PSTR:
		case TID_ARRAY:
			sprintf(left, "[%d]", from + n - base);
			if (id == TID_ARRAY)
				place.offset += typeSize(t->to) * from;
			else {
				if (id == TID_PSTR)
					if (from + n == 2)
						partType = TYPE_UCHAR;	/* the length */
					else
						partType = TYPE_PCHAR;
				place.offset += typeSize(partType) * (from + n - 2);
				valueText(partType, text, &place, where);
				return paneText(w, left, text);
			}
			break;
		case TID_FUNCTION:
		case TID_PROTOTYPE:
		case TID_SPECIAL:
			functionArguments(at, left, n - 1);
			text[0] = 0;
			return paneText(w, left, text);
		case TID_SET:
		case TID_TEXT_FILE:
		case TID_FILE:
		case TID_TO_MEMBER:
			left[0] = 0;
			break;
		case TID_NEAR_REF:
		case TID_FAR_REF:
			typeText(t->to, left, 0, LONGEST_TEXT - 1);
			break;
		default:
			return "*** UNKNOWN ***";
		}
	}
	if (mask) {
		bits = extractBitFieldValue(mask, readWord(at), partType);
		place.offset = (unsigned)&bits;
		place.segment = _DS;
		where = AT_CONSTANT;
	}
	partOf(&place, partType, n, text, &where, 0);
	return paneText(w, left, text);
}

/* how many lines there are for the value of TYPE at AT, at most MOST_PARTS */
unsigned far pascal numberOfParts(int type, address *at, int inBytes, register unsigned first, char where)
{
	address place;
	typeRecord far *t;
	int partType;
	register unsigned n;

	place = *at;
	n = 1;
	if ((partType = type) == 0)
		return 1;
	t = followToPointer(&place, &partType, first, 0, &where);
	switch (t->id) {
	case TID_PSTR:
		n += first;
		if (!inBytes && !first)
			n += (unsigned char)readByte(&place) + 1;
		break;
	case TID_CLASS:
		n += countMembers(partType, WANT_DATA);
		break;
	case TID_STRUCT:
	case TID_UNION:
	case TID_BIG_STRUCT:
	case TID_BIG_UNION:
		n += countMembersFrom(membersOfType(t), ANY_MEMBER);
		break;
	case TID_FUNCTION:
	case TID_PROTOTYPE:
	case TID_SPECIAL:
		n += functionArguments(at, 0, 0);
		break;
	case TID_ARRAY:
	case TID_PARRAY:
		if (!inBytes && !first) {
			unsigned elements;

			if ((elements = elementCount(t, typeSize(t->to))) == 0xFFFF)
				n = 0xFFFF;
			else
				n += elements;
		} else
			n += first;
		break;
	case TID_NEAR:
	case TID_FAR:
	case TID_SEG:
		if (!first) {
			char c;

			if ((partType == TYPE_CHAR || partType == TYPE_UCHAR || partType == TYPE_PCHAR) && hasText(&place))
				while (((c = readByte(&place)) >= ' ' || strchr(specialCharacters, c)) && c && first < MOST_PARTS) {
					first++;
					place.offset++;
				}
			first++;
		}
		n += first;
		break;
	case TID_LABEL:
		break;
	default:
		n++;
	}
	if (n > MOST_PARTS)
		return MOST_PARTS;
	return n;
}

/* part N of the value of TYPE at AT. AT becomes the address of the part, *WHERE says where that is, TO gets the value
   as text (if N is 1, the address), and *MASK the bits of a bit field. Gives back the type of the part */
int far pascal partOf(register address *at, int type, int n, char *to, char *where, unsigned *mask)
{
	address place;
	int partType = type;

	if (mask)
		*mask = 0;
	if (n == 1) {
		if (to) {
			if (*where == AT_CONSTANT)
				strcpy(--to, "Constant");
			else if (*where == AT_REGISTER)
				strcpy(--to, registerText);
			else if (*where == AT_BITS)
				strcpy(--to, "Bit Field");
			else
				sprintf(to, "%.4X:%.4X", at->segment, at->offset);
		}
	} else {
		typeRecord far *t;
		int id;
		unsigned offset;
		int slot;
		unsigned shift;
		int width;
		typeBuffer copy;

		if ((t = typeNumbered(partType)) == 0)
			return partType;
		copy = *(typeBuffer far *)t;
		id = copy.type.id;
		if (!isElementaryValue(id) && id != TID_SET && id != TID_TEXT_FILE && id != TID_FILE && id != TID_TO_MEMBER)
			switch (id) {
			case TID_PSTR:
				at->offset += n - 2;
				partType = TYPE_PCHAR;
				break;
			case TID_NEAR:
			case TID_FAR:
			case TID_SEG:
			case TID_NEAR_REF:
			case TID_FAR_REF:
				getPointer(&copy.type, at, *where);
				partType = copy.type.to;
				at->offset += (n - 2) * typeSize(partType);
				place.offset = (unsigned)at;
				place.segment = _DS;
				valueText(type, to, &place, AT_CONSTANT);
				return partType;
			case TID_STRUCT:
			case TID_UNION:
			case TID_BIG_STRUCT:
			case TID_BIG_UNION:
			case TID_CLASS:
				shift = 0;
				n--;
				partType = nthMember(membersOfType(&copy.type), &n, &offset, &slot, &shift, &width, ANY_MEMBER);
				if (id == TID_STRUCT || id == TID_BIG_STRUCT)
					at->offset += offset;
				else
					shift = 0;
				if (width) {
					*where = AT_BITS;
					if (mask)
						bitFieldMask(width, shift, mask);
					if (to)
						sprintf(to, "%d", readBitField(width, shift, at, partType));
					return partType;
				}
				break;
			case TID_ARRAY:
			case TID_PARRAY:
				at->offset += typeSize(partType = copy.type.to) * (n - 2);
				break;
			default:
				return partType;
			}
		valueText(partType, to, at, *where);
	}
	return partType;
}

#ifndef TDW
#pragma codeseg VALUES6_TEXT
#endif
/* ---- overlay 6 goes on */

/* the declaration of NAME (or 0) with TYPE, in TO: at most SIZE characters */
void far pascal typeText(int type, register char *to, char *name, register int size)
{
	char savedLength = typeLength;
	unsigned char convention;
	typeRecord far *t;
	char id;
	char isFunction = 0;
	char *savedLine = joinResult;
	int *end;
	int *next;
	int before = 0;			/* the id of the type around this one */
	int fullSize = size;
	char line[LONGEST_TYPE];
	int types[DEEPEST_TYPE];	/* from the outside in */

	*to = to[size] = 0;
	joinResult = line;
	if (!type || type == UNKNOWN_TYPE) {
		joinSpace = joinResult;
		strcpy(joinResult, "Type unknown");
	} else {
		int page;

		page = holdPageOrMark();
		end = types;
		while (type && end < types + DEEPEST_TYPE) {
			int class;

			class = classAndRecord(type, &t);
			id = t->id;
			if (t->name && class != TC_STRUCT && (class != TC_CHOICE || language == LANGUAGE_PASCAL)) {
				nameText(t->name, to);
				strcat(to, blankText);
				break;
			}
			if (isLastType(class, id))
				break;
			*end = type;
			type = t->to;
			end++;
		}
		before = id;
		if (*to == 0) {
			switch (id) {
			case TID_PSTR:
				strcpy(to, stringText);
				if (t->info != 0xFF)
					sprintf(to + strlen(to), "[%u]", t->info);
				break;
			case TID_STRUCT:
			case TID_UNION:
			case TID_BIG_STRUCT:
			case TID_BIG_UNION:
			case TID_CLASS:
				if (id == TID_CLASS && !isStructKeyword(t->to)) {
					if (language != LANGUAGE_PASCAL)
						strcpy(to, "class ");
				} else if (language == LANGUAGE_ASM)
					strcpy(to, "struc ");
				else if (language != LANGUAGE_PASCAL)
					strcpy(to, id == TID_STRUCT || id == TID_BIG_STRUCT || id == TID_CLASS ? "struct " : "union ");
				nameText(t->name, to + strlen(to));
				if (!*to && language == LANGUAGE_PASCAL)
					strcpy(to, id == TID_CLASS && !isStructKeyword(t->to) ? "OBJECT" : "RECORD");
				strcat(to, blankText);
				break;
			case TID_TEXT_FILE:
				strcpy(to, "TEXT FILE");
				break;
			default:
				nameOfType(to, t);
				strcat(to, blankText);
			}
			size -= strlen(to);
		}
		typeLength = 0;
		joinSpace = joinResult;
		if (language != LANGUAGE_PASCAL && name)
			strcpy(joinSpace, name);
		else
			*joinSpace = 0;
		typeLength = strlen(joinSpace);
		joinSpace += typeLength + 1;
		for (next = types; next < end; next++) {
			typeRecord far *t;
			unsigned count;
			char number[6];
			char *between;

			if ((t = typeNumbered(*next)) == 0)
				continue;
			switch (t->id) {
			case TID_FUNCTION:
			case TID_PROTOTYPE:
			case TID_SPECIAL:
				convention = t->info & CONVENTION;
				if (language == LANGUAGE_C || language == LANGUAGE_ASM || language == LANGUAGE_CPP) {
					if (before == TID_NEAR || before == TID_FAR || before == TID_TO_MEMBER || before == TID_SEG)
						joinTexts(openText, joinResult, closeText, 0);
					joinTexts(joinResult, "()", 0);
					switch (convention) {
					case NEAR_PASCAL:
					case FAR_PASCAL:
						joinTexts("pascal ", joinResult, 0);
						if (convention == NEAR_PASCAL)
							break;
						/* fall through */
					case FAR_C:
						joinTexts("far ", joinResult, 0);
						break;
					case INTERRUPT:
						joinTexts("interrupt ", joinResult, 0);
					}
				} else {
					if (convention == INTERRUPT)
						joinTexts(joinResult, " interrupt", 0);
					else if (t->to == TYPE_VOID) {
						joinTexts("PROCEDURE", name ? blankText : 0, name, 0);
						*to = 0;
					} else {
						if (name)
							joinTexts(blankText, name, 0);
						joinTexts("FUNCTION", joinResult, " : ", 0);
					}
					isFunction = 1;
				}
				break;
			case TID_ARRAY:
				if ((before == TID_NEAR || before == TID_FAR || before == TID_SEG) && language != LANGUAGE_PASCAL)
					joinTexts(openText, joinResult, closeText, 0);
				number[0] = 0;
				if ((count = elementCount(t, typeSize(t->to))) > 0)
					sprintf(number, "%u", count);
				joinTexts(joinResult, openIndex, number, closeIndex, 0);
				break;
			case TID_PARRAY:
				typeText(INDEX_TYPE(t), scratch, 0, size);
				if (language == LANGUAGE_PASCAL)
					joinTexts("ARRAY ", openIndex, scratch, closeIndex, " OF ", 0);
				else
					joinTexts(joinResult, " ARRAY ", openIndex, scratch, closeIndex, " OF ", 0);
				typeText(t->to, scratch, 0, size);
				joinTexts(joinResult, scratch, 0);
				next = end;
				*to = 0;
				break;
			case TID_NEAR:
			case TID_FAR:
			case TID_SEG:
				if (language == LANGUAGE_PASCAL) {
					if (t->to == TYPE_VOID) {
						next++;
						size += strlen(to);
						strcpy(to, "POINTER");
						size -= strlen(to);
					} else if (t->info & TO_CHARACTERS) {
						next++;
						size += strlen(to);
						strcpy(to, "PCHAR");
						size -= strlen(to);
					} else {
						movmem(to, to + 1, strlen(to) + 1);
						*to = '^';
						size--;
					}
				} else {
					between = language == LANGUAGE_ASM ? "ptr " : starText;
					if (t->id == TID_NEAR)
						joinTexts(between, joinResult, 0);
					else if (t->id == TID_SEG)
						joinTexts("_seg ", between, joinResult, 0);
					else if (t->info == HUGE_POINTER)
						joinTexts("huge ", between, joinResult, 0);
					else
						joinTexts("far ", between, joinResult, 0);
				}
				break;
			case TID_TO_MEMBER:
				classNameTo(CLASS_OF(t), scratch);
				joinTexts(scratch, colonsText, starText, joinResult, 0);
				break;
			case TID_NEAR_REF:
			case TID_FAR_REF:
				if (t->id == TID_NEAR_REF)
					joinTexts(referenceText, joinResult, 0);
				else
					joinTexts(t->info == HUGE_POINTER ? "huge " : "far ", referenceText, joinResult, 0);
				break;
			case TID_SET:
				joinTexts(joinResult, "SET OF ", to, 0);
				*to = 0;
				break;
			case TID_FILE:
				if (t->to == TYPE_VOID)
					between = 0;
				else {
					between = " OF ";
					typeText(t->to, to, 0, size);
				}
				joinTexts(joinResult, "FILE", between, to, 0);
				*to = 0;
			}
			before = t->id;
		}
		switchToPage(page);
	}
	if (language == LANGUAGE_PASCAL) {
		if (!isFunction) {
			joinTexts(!name || !*name ? noText : " : ", joinResult, 0);
			if (!name)
				name = noText;
			joinTexts(name, joinResult, to, 0);
		} else
			joinTexts(joinResult, to, 0);
		size = fullSize;
		*to = 0;
	}
	strncat(to, joinResult, size);
	/* bug (read, not run): with an empty text this looks at the character before TO */
	if (to[(size = strlen(to)) - 1] == ' ')
		*(to + size - 1) = 0;
	joinResult = savedLine;
	typeLength = savedLength;
}
