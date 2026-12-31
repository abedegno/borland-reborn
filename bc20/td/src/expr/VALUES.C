/* target: ovr144 */
/* tdw: seg010_0000 */
/* td286: seg035 */
/* td286 bc30: seg037 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr145 ovr146 ovr147 ovr148 ovr149 */
/* tdw bc30: seg011_0000 */
/* td bc30: ovr151 ovr152 ovr153 ovr154 ovr155 ovr156 */
/* VALUES.C: values and types as text: variables, the arguments of functions, members, enumerations, the lines of an Inspector.

   This one source fills six overlays; #pragma codeseg says which one the functions behind it go to:
     1  the value of a variable as text, scopes, lines of panes, questions about types
     2  the arguments of functions, the list of the active functions, and what a function gives back
     3  the members of structures, unions and classes
     4  the names of an enumeration's values
     5  the parts of a value, as an Inspector window shows them
     6  a type as text */
#if defined(BC30) && defined(TDW) && !defined(PROFILER)
#include "SYMBOLS.H"
extern list *knownVirtuals;	/* CLASSES.H. match: before VALUETXT.H, for the order of the variables */
#endif
#include "EXPR.H"
#include "PASUNITS.H"
#include "TOOLS.H"
#ifdef BC30
#include "NAMEHASH.H"
#include "UNMANGLE.H"
#endif
#include "TEXTS.H"
#include "DISASM.H"
#include "OVERLAYS.H"
#include "LISTPANE.H"
#include "STACKWIN.H"
#if defined(BC30) && !defined(TD286)
#include "LOADPROG.H"
extern list *knownVirtuals;	/* of CLASSES.C: the names of the virtual functions that have a slot already */
#endif
#include "ASK.H"

/* the overlays, in the order that the linker gives them */
#ifndef TDW
#pragma codeseg VALUES2_TEXT
#pragma codeseg VALUES3_TEXT
#pragma codeseg VALUES4_TEXT
#pragma codeseg VALUES5_TEXT
#pragma codeseg VALUES6_TEXT
#pragma codeseg
#endif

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
#ifndef TD286			/* it knows only the truth values of one byte */
	{ TID_WORD_BOOL, "WORD BOOLEAN" },
	{ TID_LONG_BOOL, "LONG BOOLEAN" },
#endif
	{ 0 }
};

char *truthTexts[] = { "False", "True" };

int foundMember;

/* the text of a type grows from the inside out: see joinTexts() */
static char *joinResult;
static char *joinSpace;			/* the free space behind the text */
#ifdef TD286
#define typeLength	lengthSoFar	/* match: for the order of the variables, see SYMTAB.H */
#endif
static unsigned char typeLength;
static int passedByReference;			/* the argument asked for last is a var parameter, or a string of Pascal */

/* ---- overlay 1: the value of a variable as text */

/* parts of integerFormat */
#define BASE		0x7F		/* 0 hexadecimal, 1 decimal, 2 both */
#define NUMBER_ONLY	0x80		/* a character as its number alone */

/* C as it stands in a string or character constant; 0 if it is a number, which Pascal writes outside the quotes */
static int near pascal characterText(char c, char *to)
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

/* adds ":" and OFFSET */
static void near pascal putOffset(char *to, unsigned offset)
{
	*to++ = ':';
	hexWord(to, offset);
}

#ifndef TDW
#pragma codeseg VALUES3_TEXT
#endif
/* the member after M; I is the number of M */
#define following(m, i)	(tablesInFile ? memberAt(++i) : (m) + 1)

/* the member with this number */
member far * far pascal memberAt(int number)
{
	return recordAt(number, T_MEMBERS);
}

#ifndef TDW
#pragma codeseg
#endif
/* adds WHAT to the line TO, with a comma if COMMA; 0 if it did not fit */
int far pascal appendIfFits(char *to, char *what, int comma)
{
	int n;

	n = strlen(to);
	if (n < LONGEST_TEXT - 3) {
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
int far pascal hasText(address *at)
{
	address place;
	int i;

	place = *at;
	for (i = 0; i < 5; i++, place.offset++) {
		char c;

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
   up to the end of the string. AT moves on. ISPART: the first quote of Pascal comes only when a character needs it, so that #7 can
   stand in front */
void far pascal charactersText(address *at, char *to, int room, int limit, int where, int isPart)
{
	char c;
	char text[7];
	int n;
	int isPascal;
	int inQuotes;
	char *end = to;

	isPascal = language == LANGUAGE_PASCAL ? 1 : 0;
	*to = 0;
	if ((inQuotes = !isPascal || !isPart) != 0 || !limit) {
		*end++ = quotes[isPascal];
		*end = 0;
		room--;
	}
	n = 0;
	while (room - 1 > n && (!limit || n < limit)) {
		char *special;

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
#if defined(BC30) && !defined(TD286)
		if ((c = strlen(text)) < room && appendIfFits(to, text, 0)) {
			end += c;
			room -= c - 1;
		} else
			break;
#else
		if ((c = strlen(text)) >= room || !appendIfFits(to, text, 0))
			break;
		end += c;
		room -= c - 1;
#endif
		n++;
		at->offset++;
	}
	if (inQuotes || !limit)
		*end++ = quotes[isPascal];
	*end = 0;
}

#ifndef TDW
#pragma codeseg VALUES4_TEXT
#endif
/* the name of VALUE of the enumeration TYPE, with the number behind it, in TO */
void far pascal enumerationName(char *to, int value, typeRecord far *type)
{
	int n;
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
/* N as a value of the type T: a truth value, a character, the name of an enumeration's value, or a number */
void far pascal scalarTypeText(char *to, long n, typeRecord far *t)
{
	int page;
	int id;

	page = holdPageOrMark();
	id = t->id;
	switch (id) {
	case TID_BOOL:
#ifndef TD286
	case TID_WORD_BOOL:
	case TID_LONG_BOOL:
#endif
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

#ifndef TDW
#pragma codeseg VALUES3_TEXT
#endif
/* not 0 when the name with the number NAME, made readable, is another one than that in scratch. For forEach() */
int far virtualUnequal(int name)
{
	char text[NAME_SIZE];

	nameText(name, text);
#ifdef BC30
	plainNameInPlace(text, 0);
#else
	plainNameInPlace(text);
#endif
	return strcmp(text, scratch);
}

/* the units of Turbo Pascal say nothing about the place in the virtual table before version 3, which the 286 version does not
   know */
#ifdef TD286
#define SLOTS_UNKNOWN	(symbolTable->units)
#else
#define SLOTS_UNKNOWN	(symbolTable->units && headerOfSymbols.version < VERSION_3_00)
#endif

/* goes on over the member M: BIT and OFFSET are the place in the structure, SLOT that in the virtual table */
void far pascal skipOverMember(member far *m, unsigned *bit, unsigned *offset, int *slot)
{
	int page, name, size;
	int bits;

	bits = m->bits;
	if ((bits & ~LAST_MEMBER) == IS_FLAGGED) {
		*bit = 0;
#ifdef BC30
		if (!(anyVirtuals && bits & LAST_MEMBER))	/* behind virtual parents the place comes from the object */
#endif
			*offset = m->name;
	} else if (!(bits & IS_FLAGGED) && (bits = bits & WIDTH_MASK) != 0) {
		*offset += (*bit += bits) >> 3;
		*bit &= 7;
	} else if (has(bits, MB_FUNCTION)) {
		if (SLOTS_UNKNOWN && has(bits, MB_VIRTUAL)) {
			page = holdPageOrMark();
			name = m->name;
			size = vtableSlotSize(m->value);
			if (knownVirtuals) {
				nameText(name, scratch);
#ifdef BC30
				plainNameInPlace(scratch, 0);
#else
				plainNameInPlace(scratch);
#endif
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

#ifndef TDW
#pragma codeseg
#endif
/* how many elements of SIZE the array T has */
unsigned far pascal elementCount(typeRecord far *t, unsigned size)
{
	long first, count;

	if (t->id == TID_ARRAY)
		return size ? t->size / size : 1;
	rangeValues(INDEX_TYPE(t), &first, &count);
	return count;
}

/* N bytes as one hexadecimal number behind PREFIX, the last one first */
void far pascal hexBytes(char *to, char *prefix, char *from, int n)
{
	strcpy(to, prefix);
	to += strlen(to);
	from += n - 1;
	while (n--) {
		hexByte(to, *from--);
		to += 2;
	}
}

#ifndef TDW
#pragma codeseg VALUES3_TEXT
#endif
/* the number of the first member of a structure or union */
int far pascal membersOfType(typeRecord far *type)
{
	int id;

	id = type->id;
	if (id == TID_BIG_STRUCT || id == TID_BIG_UNION)
		return ((longStruct far *)type)->members;
	else
		return type->to;
}

#ifdef BC30
/* not 0 when the entry with these BITS only says where the next member begins */
static int near pascal isOffset(int bits)
{
	return (bits & ~LAST_MEMBER) == IS_FLAGGED;
}

/* 0 when the entry is an offset, or a type that was declared in the class */
static int near pascal isMember(int bits)
{
	return (bits & ~LAST_MEMBER) != IS_FLAGGED && !has(bits, MB_TYPE);
}
#else
/* 0 when the entry with these BITS only says where the next member begins */
static int near pascal isMember(int bits)
{
	return (bits & ~LAST_MEMBER) != IS_FLAGGED;
}

#define isOffset(bits)	(!isMember(bits))
#endif

/* not 0 when it is the last one of its structure */
static int near pascal isLast(unsigned char bits)
{
	return bits & LAST_MEMBER;
}

/* the values of the members from NUMBER on, with commas, are added to TO. TEXT is room for one. AT is the place in the
   program's memory, and is moved on, START the offset there of the whole object. 0 when there was not enough room */
int far pascal memberValues(int number, char *text, char *to, address *at, int start, int isUnion)
{
	int base = at->offset;
	unsigned offset = 0;
	unsigned bit = 0;
	int slot = 0;
	int count = 0;
	int fits = 1;
	address place;
	member far *m;
	int bits;

	if (!number || !(m = memberAt(number))) {
		*text = 0;
		return fits;
	}
	for (;;) {
		bits = m->bits;
		if (isMember(bits) && !has(bits, MB_FUNCTION)) {
			int type;

			type = typeOfMember(m);
			*text = 0;
			place = *at;
			if (has(bits, MB_STATIC)) {
				int page;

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
			if (isOffset(m->bits))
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
#pragma codeseg
#endif
#ifndef TD286
/* 1 when T is an array or a pointer, and its elements of TYPE are the characters of a string */
static int near pascal holdsString(typeRecord far *t, int type)
{
	long first, count;
	int id;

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
#else
/* 1 when the elements of T, which are of TYPE, are the characters of a string */
static int near pascal holdsString(typeRecord far *t, int type)
{
	if ((language == LANGUAGE_C || language == LANGUAGE_ASM || language == LANGUAGE_CPP)
	    && (type == TYPE_CHAR || type == TYPE_UCHAR))
		return 1;
	return 0;
}
#endif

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
/* 30 */	TC_OTHER, TC_REAL, TC_ARRAY, TC_POINTER, TC_POINTER, TC_POINTER,
#ifndef TD286
	TC_CHOICE, TC_CHOICE,
#ifdef BC30
/* 38 */	TC_POINTER, TC_OTHER, TC_OTHER, TC_OTHER, TC_OTHER, TC_OTHER, TC_POINTER, TC_POINTER
#else
/* 38 */	TC_OTHER, TC_OTHER, TC_OTHER, TC_OTHER, TC_OTHER, TC_OTHER, TC_POINTER, TC_POINTER
#endif
#endif
};

/* the value of TYPE at AT, in the line TO. BRIEF is for the parts of another value: only one base, no names of symbols */
void far pascal putValue(int type, char *to, address *at, int brief, char where)
{
	int isPascal;
	typeBuffer t;
	address place;
	int page;
	int base;
	char id;
	char *firstMark, *secondMark;
	char hex[4];
	char decimal[6];
	char part[LONGEST_TEXT];
	char *start;
	union {
		char c;
		int i;
		long l;
		address at;
		extended x;
	} v;
	char **end;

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
		char *mark;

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
	switch (id = t.type.id) {
		unsigned offset, segment;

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
	}
		break;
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

			place.offset = offset;
			place.segment = segment;
			if ((found = nameAddress(&place, part, NAME_ANY)) == NAME_GLOBAL || found == NAME_IN_MODULE) {
				appendIfFits(to, " [", 0);
				appendIfFits(to, part, 0);
				appendIfFits(to, closeIndex, 0);
			}
			if (holdsString(&t.type, t.type.to) && hasText(&place)) {
				int length;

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
#ifdef TD286
		goto close;		/* match: from two calls of strcat() that compiler would keep the first, and not the second */
#else
		else
			strcat(to, closeObject[isPascal]);
#endif
	}
		break;
	case TID_STRUCT:
	case TID_UNION:
	case TID_BIG_STRUCT:
	case TID_BIG_UNION:
		strcpy(to, openObject[isPascal]);
		if (memberValues(membersOfType(&t.type), part, to, at, at->offset, id != TID_STRUCT && id != TID_BIG_STRUCT))
#ifdef TD286
close:
#endif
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
	}
		break;
	case TID_BOOL:
		strcpy(to, truthTexts[v.c ? 1 : 0]);
		break;
#ifndef TD286
	case TID_WORD_BOOL:
		strcpy(to, truthTexts[v.i ? 1 : 0]);
		break;
	case TID_LONG_BOOL:
		strcpy(to, truthTexts[v.l ? 1 : 0]);
		break;
#endif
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
#ifdef BC30
	case TID_MEMBER_POINTER:
		writeMemberPointer(at, &t.type, to);
		break;
#endif
	case TID_VOID:
		sprintf(to, "@%.4X:%.4X", at->segment, at->offset);
	}
done:
	switchToPage(page);
}

/* the value of the symbol S in TO */
static void near pascal symbolText(symbol far *s, char *to, int brief)
{
	address at;

	putValue(symbolPlace(s, &at), to, &at, brief, AT_MEMORY);
}

/* the value of TYPE at AT in the line TO, with all that putValue() can say about it */
void far pascal valueText(int type, char *to, address *at, int where)
{
	putValue(type, to, at, 0, where);
}

/* and BRIEF, as for a part of another value */
void far pascal shortValueText(int type, char *to, address *at, int where)
{
	putValue(type, to, at, 1, where);
}

/* ---- what lineOf() calls for the value: of a symbol by its number, or by its place among those of a module */
void far symbolValueText(int number, char *to)
{
	symbolText(symbolEntryAt(number), to, 0);
}

void far moduleSymbolValue(int number, char *to, int module)
{
	symbolText(symbolByAddress(number, module), to, 0);
}

/* ---- scopes */

/* the outermost scope that holds AT, or 0 */
int far pascal scopeOfAddress(address *at)
{
	segmentRecord far *s;

	s = whichSegment(at);
	if (s)
		return searchScopeOfAddress(at, s);
	return 0;
}

#ifndef TDW
#pragma codeseg VALUES2_TEXT
#endif
/* ---- what eachArgument() calls. They give back 0 to end it */

/* without N counts the arguments in the int at TO; else puts name and type of the Nth in TO */
int far putTypeName(symbol far *s, void *to, int n, char *counter, int context)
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
int far putArgument(symbol far *s, char *to, unsigned bp, char *first, int current)
{
	char text[LONGEST_TEXT];
	address at;

	if (current && s->segment) {
		address place;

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
	char class;

	class = classOf(s);
	return (class == SC_AUTO || class == SC_PASCAL_VAR || class == SC_REGISTER) && s->flags & SC_PARAMETER;
}

/* calls VISIT for each argument among the COUNT symbols from S on. In C the last one comes first in the table: WRITTENIN
   is the language of the module */
static void near pascal eachArgument(symbol far *s, int count, argumentVisitor visit, void *to, int n, int context, char writtenIn)
{
	char i;				/* bug (read, not run): with more than 127 symbols in the scope it never gets to COUNT,
					   and only VISIT or, in C, the end of the arguments can end the loop */
	char counter = 1;
	int number;
	int arguments;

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

#define END	((char *)i)
/* overlays and Windows mark the BP of a far function's frame with an odd number */
#ifdef TD286
#define ODD_FRAMES	(withOverlays && !symbolTable->units)
#else
#define ODD_FRAMES	(withOverlays && !symbolTable->units || isWindows())
#endif
/* fills L with the active functions, the latest first: as text with their arguments, and an activation for each.
   The program is at AT with BP. The result is always 0 */
int far pascal activeCalls(pairs *l, address *at, unsigned bp)
{
	int before;			/* the function has not made its frame yet */
	address place;
	address stack;
	unsigned next;		/* the caller's BP */
	int i;			/* match: also the end of the text, as END. Two variables do not both get DI */
#if defined(BC30) && !defined(TD286)
	savedTable TABLE_FAR *table;	/* the symbols of now: modules of Windows have their own */
#endif

	place = *at;
#if defined(BC30) && !defined(TD286)
	table = currentTable;
#endif
	stack.segment = programStack;
	dropHistory();
	next = bp;
	if ((before = beforeFrame(&place, &bp)) == 0)
		if (bp != 0xFFFF) {
			stack.offset = bp;
			next = readWord(&stack);
			if (ODD_FRAMES)
				next &= ~1;
		} else
			next = 0;
	while (l->count < MOST_CALLS && enoughMemory(0x800)) {
		int number;

#if defined(BC30) && !defined(TD286)
		useTableFor(place.segment);
		number = scopeOfAddress(&place);
		if (number) {
#else
		if ((number = scopeOfAddress(&place)) != 0) {
#endif
			char text[LONGEST_TEXT];
			scope block;
			symbol function;
			address entry;
			int kind;
			activation call;

			block = *scopeRecordAt(number);
			entry.segment = place.segment;
			entry.offset = block.offset;
			if ((kind = nameAddress(&entry, text, NAME_ANY)) == 0)
				break;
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
#if defined(BC30) && !defined(TD286)
			if (addPair(l, copyText(text), cloneBlock(&call, sizeof(activation)))) {
				if (kind == NAME_LINE)
					break;
			} else
				break;
#else
			if (!addPair(l, copyText(text), cloneBlock(&call, sizeof(activation))))
				return 0;
			if (kind == NAME_LINE)
				return 0;
#endif
			if (function.flags & SC_HAS_FRAME) {
				char isFar = 0;

				if (next < bp)
					break;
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
				if (ODD_FRAMES)
					next &= ~1;
			} else {		/* it has no frame: look for the return address */
				address caller;

				for (i = 0; i < 8; i++)
					if (findCaller(&caller, bp + i * 2, &entry)) {
						caller.offset += disassemble(&caller, 0, 0);
						break;
					}
				if (i == 8)
					break;
				if (beforeFrame(&entry, &bp)) {
					if (next < bp)
						break;
					stack.offset = bp = next;
					next = readWord(&stack);
				}
				place = caller;
			}
#ifndef TD286
		} else {
			char text[LONGEST_TEXT];
			activation call;

			if (!isWindows())
				break;
			if (next < bp)
				break;
			if (!bp)
				break;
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
#if defined(BC30) && !defined(TD286)
			if (addPair(l, copyText(text), cloneBlock(&call, sizeof(activation)))) {
				stack.offset = bp = next;
				next = readWord(&stack);
				next &= ~1;
			} else
				break;
#else
			if (!addPair(l, copyText(text), cloneBlock(&call, sizeof(activation))))
				break;
			stack.offset = bp = next;
			next = readWord(&stack);
			next &= ~1;
#endif
		}
#else
		} else
			break;
#endif
	}
#if defined(BC30) && !defined(TD286)
	if (isWindows())
		useSavedTable(table);
#endif
	return 0;
}

/* the function at AT: how many arguments it has, or with N name and type of the Nth in TO */
int far pascal functionArguments(address *at, char *to, int n)
{
	int number;

	number = scopeOfAddress(at);
	if (number) {
		char writtenIn;
		scope far *s;
		int total;
		int count;
		symbol far *first;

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

#ifndef TDW
#pragma codeseg
#endif
/* 0 when the scope NUMBER is one of those in the segment S. For findFirst() */
int far pascal notInSegment(unsigned number, segmentRecord far *s)
{
	return s->scopes > number || s->scopes + s->scopeCount <= number;
}

/* the segment that the scope is in, or 0 */
static segmentRecord far * near pascal segmentOfScope(int number)
{
	return findFirst((void *)number, (char far *)codeSegmentNumber(1), headerOfSymbols.segments, sizeof(segmentRecord),
		(comparison)notInSegment);
}

/* TO becomes the address where the scope begins, or 0:0 */
void far pascal scopeAddress(address *to, int number)
{
	segmentRecord far *segment;

	to->offset = to->segment = 0;
	if ((segment = segmentOfScope(number)) != 0) {
		scope far *s;

#ifdef TD286
		to->segment = segment->segment;
#else
		to->segment = windowsProgram ? selectors[segment->segment] : segment->segment;
#endif
		if ((s = scopeRecordAt(number)) != 0)
			to->offset = s->offset;
	}
}

#ifndef TDW
#pragma codeseg VALUES5_TEXT
#endif
/* Parts are numbered from 2 on, and part 1 is the value itself */

/* asks for the first element and how many, with LOW as the proposal. The answer goes to rangeStart, which counts from
   LOW, and rangeCount. 0 when there was none */
static int near pascal askFrom(int low, int indexType)
{
	char answered = 0;
	char text[LONGEST_TEXT];
	address at;
	char *answer;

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

/* the same for a value of TYPE. Without elements, or an answer, both become 0, and so does the result */
int far pascal askElements(int type)
{
	char where = AT_MEMORY;
	address at;
	typeRecord far *t;
	int class;

	type = partOf(&at, type, 1, 0, &where, 0);
	class = classAndRecord(type, &t);
	if (class == TC_ARRAY || class == TC_POINTER) {
		int low;
		int indexType;

		indexType = TYPE_INT;
		if (t->id == TID_PARRAY) {
			long first, count;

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
#pragma codeseg
#endif
/* the name, address and type of symbol N of MODULE by address, or with MODULE 0 of the Nth global symbol by name */
char * far pascal symbolAddressAndType(address *to, int n, int module, int *type)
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
int far pascal innerScopeOf(address *at)
{
	segmentRecord far *s;

	s = whichSegment(at);
	if (s) {
		int number;

		number = searchScopeOfAddress(at, s);
		if (number)
			return innerScopeAt(number, s->scopes + s->scopeCount - 1, at->offset);
	}
	return 0;
}

/* the bytes that a value of TYPE has; 0 when the type is not known */
int far pascal typeSize(int type)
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

#ifndef TDW
#pragma codeseg VALUES6_TEXT
#endif
/* ---- the text grows from the inside out: joinTexts() puts more before and behind it. It lies in a local array of
   typeText(), with the space where it is put together behind it */
#define LONGEST_TYPE	128
#define DEEPEST_TYPE	16

/* the name of the type T, which leads to no other */
static void near pascal nameOfType(char *to, typeRecord far *t)
{
	int named;
	typeName *n;
	otherName *o;
	int column;
	int id;

	id = t->id;
	named = 0;
	column = language - 1;
	if (id == TID_NEAR386)
		id = TID_SLONG;
	else if (id == TID_FAR386)
		id = TID_PWORD;
	else if (id == TID_ENUM) {
		strcpy(to, enumText);		/* bug (read, not run): the text ends before the place where the name would go. But
						   typeText() comes here only for an enumeration without a name */
		to += 5;
	}
	if (t->name)
		nameText(t->name, to);
	else {
		usualRange *r;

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

#ifndef TDW
#pragma codeseg
#endif
/* ---- lines of panes, with a name at the left and a value at the right */
#define VALUE_COLUMN	29		/* where the value begins when there is room */
#define SHORTEST_NAME	16		/* a name is not cut below this */

/* LEFT and RIGHT in a line of WIDTH characters. When there is no room for all of LEFT, it is cut and an arrow follows it */
char * far pascal twoColumns(int width, char *left, char *right)
{
	static char line[LONGEST_TEXT];
	char fill = ' ';
	char *end = line;
	int room;
	int n;
	int rightLength;
	int leftLength;

#if defined(BC30) && !defined(TD286)
	rightLength = strlen(right);
	room = (rightLength ? width - rightLength : LONGEST_TEXT) - 1;
#else
	room = ((rightLength = strlen(right)) != 0 ? width - rightLength : LONGEST_TEXT) - 1;
#endif
#ifndef TD286
	leftLength = strlen(left);
	if (leftLength) {
#else
	if ((leftLength = strlen(left)) != 0) {
#endif
		if (room < leftLength) {
			room = smaller(++leftLength, larger(room, SHORTEST_NAME));
			if (room < leftLength) {
				fill = arrowCharacter;
				leftLength = room;
			}
		}
		strncpy(line, left, room);
		line[room] = 0;
		end += n = strlen(line);
		n = larger(1, smaller(VALUE_COLUMN, room) - n);
		while (n--)
			*end++ = fill;
	}
	if ((n = LONGEST_TEXT - 1 - (end - line)) > 0)
		strncpy(end, right, n);
	line[LONGEST_TEXT - 1] = 0;
	return line;
}

/* the same for a line of the pane W */
char * far pascal paneText(window *w, char *left, char *right)
{
#ifdef BC30
	return twoColumns(w ? insideWidth(w) : LONGEST_TEXT - 1, left, right);
#else
	return twoColumns(insideWidth(w), left, right);
#endif
}

/* when *TYPE is a pointer or a reference, goes through it: AT, *TYPE and *WHERE become those of what it points to, and the
   value of the pointer is added to TO, if there is one, but not that of a reference. For a string of Pascal only its text is
   added. Gives back the record of the type whose parts are to be shown: that of the pointer, or of the structure to which it
   points, unless more than one of these was asked for (COUNT) */
typeRecord far * far pascal followToPointer(address *at, int *type, unsigned count, char *to, char *where)
{
	int id = 0;
	typeRecord far *t = 0;
	char text[LONGEST_TEXT];

#ifdef BC30
	if (classAndRecord(*type, &t) == TC_POINTER && t && (id = t->id) != TID_TO_MEMBER && id != TID_MEMBER_POINTER) {
#else
	if (classAndRecord(*type, &t) == TC_POINTER && t && (id = t->id) != TID_TO_MEMBER) {
#endif
		typeRecord far *next;
		int class;
		int page;
		int isValue;		/* not a reference */

		page = holdPageOrMark();
#ifdef BC30
		isValue = id != TID_NEAR_REF && id != TID_FAR_REF;
#else
		isValue = id != TID_TO_MEMBER && id != TID_NEAR_REF && id != TID_FAR_REF;
#endif
		*type = partOf(at, *type, 2, text, where, 0);
		*where = AT_MEMORY;
		if ((class = classAndRecord(*type, &next)) == TC_STRUCT && count <= 1) {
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

#ifndef TDW
#pragma codeseg VALUES3_TEXT
#endif
/* the name of the Nth of the members from NUMBER on that isAccepted() takes, into TO, with the width of a bit field.
   0, or how many are missing when there are fewer */
int far pascal putNthMemberName(int number, char *to, int n, int which)
{
	member far *m;
	int bits;

	if (!number || !(m = memberAt(number))) {
		*to = 0;
		return n;
	}
	for (;;) {
		bits = m->bits;
		if (m->name && isMember(bits) && isAccepted(which, bits))
			n--;
#if defined(BC30) && !defined(TD286)
		if (n > 0) {
			if (isLast(m->bits))
				return n;
			m = following(m, number);
		} else
			break;
#else
		if (n <= 0)
			break;
		if (isLast(m->bits))
			return n;
		m = following(m, number);
#endif
	}
	foundMember = numberOfRecord(m, T_MEMBERS);
	bits = m->bits;
	nameText(m->name, to);
	if (!(bits & IS_FLAGGED) && (bits = m->bits & WIDTH_MASK) != 0)
		sprintf(to + strlen(to), " : %d", bits);
	return 0;
}

/* the same for the members of the structure TYPE, all of them */
int far pascal putNameOfMember(typeRecord far *type, char *to, int n)
{
	return putNthMemberName(membersOfType(type), to, n, ANY_MEMBER);
}

/* how many of the members from NUMBER on isAccepted() takes */
int far pascal countMembersFrom(int number, int which)
{
	int bits;
	int count = 0;

	if (number) {
		member far *m = memberAt(number);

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

#ifndef TDW
#pragma codeseg VALUES5_TEXT
#endif
/* line N in the window W for the value of TYPE at AT: the name of the part at the left, its value at the right.
   FROM is the first element shown, and COUNT how many were asked for, or 0. With a MASK it is a bit field */
char * far pascal partLine(window *w, int type, address *at, int from, unsigned count, int n, char where,
	unsigned mask)
{
	address place;
	char text[LONGEST_TEXT + 1];
	char left[LONGEST_TEXT];
	unsigned char id;
	typeRecord far *t;
	int partType;
	int bits;

	place = *at;
	partType = type;
	text[0] = '@';
	partOf(&place, type, 1, text + 1, &where, 0);
	t = followToPointer(&place, &partType, count, text, &where);
	if (n == 1)
		return twoColumns(LONGEST_TEXT - 1, text, noText);
	id = type ? t->id : TID_NONE;
	if (isElementaryValue(id))
		typeText(partType, left, 0, LONGEST_TEXT - 1);
	else {
		int base;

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
#ifdef BC30
			sprintf(left, "[%ld]", (long)from + n - base);
#else
			sprintf(left, "[%d]", from + n - base);
#endif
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
#ifdef BC30
		case TID_MEMBER_POINTER:
#endif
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

/* how many lines there are for the value of TYPE at AT, at most MOST_PARTS. FROM and COUNT are the elements that were asked for;
   both are 0 when nothing was said, and then an array has all of its own */
unsigned far pascal numberOfParts(int type, address *at, int from, unsigned count, char where)
{
	address place;
	typeRecord far *t;
	int partType;
	unsigned n;

	place = *at;
	n = 1;
#if defined(TD286) || defined(BC30)
	if ((partType = type) == 0)
#else
	partType = type;
	if (!partType)
#endif
		return 1;
	t = followToPointer(&place, &partType, count, 0, &where);
	switch (t->id) {
	case TID_PSTR:
		n += count;
		if (!from && !count)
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
#ifdef BC30
	case TID_LABEL:
		break;
#endif
	case TID_ARRAY:
	case TID_PARRAY:
		if (!from && !count) {
			unsigned elements;

#if defined(BC30) && !defined(TD286)
			elements = elementCount(t, typeSize(t->to));
			if (elements == 0xFFFF)
#else
			if ((elements = elementCount(t, typeSize(t->to))) == 0xFFFF)
#endif
				n = 0xFFFF;
			else
				n += elements;
		} else
			n += count;
		break;
	case TID_NEAR:
	case TID_FAR:
	case TID_SEG:
		if (!count) {
			char c;

			if ((partType == TYPE_CHAR || partType == TYPE_UCHAR || partType == TYPE_PCHAR) && hasText(&place))
				while (((c = readByte(&place)) >= ' ' || strchr(specialCharacters, c)) && c && count < MOST_PARTS) {
					count++;
					place.offset++;
				}
			count++;
		}
		n += count;
		break;
#ifndef BC30
	case TID_LABEL:
		break;
#endif
	default:
		n++;
	}
	if (n > MOST_PARTS)
		return MOST_PARTS;
	return n;
}

#ifndef TDW
#pragma codeseg
#endif
/* the segment that a near pointer with INFO points into: what segmentLetters[] has for it */
unsigned far pascal usualSegment(char info)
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
void far pascal getPointer(typeRecord far *t, address *at, int where)
{
	unsigned offset;
	int id;

	id = t->id;
	readMemoryOrRegisters(&offset, at, where, 2);
	if (id == TID_NEAR || id == TID_NEAR_REF)
		at->segment = usualSegment(t->info);
	else if (t->id == TID_SEG) {
		at->segment = offset;
		offset = 0;
	} else {
		unsigned segment;

		at->offset += 2;
		readMemoryOrRegisters(&segment, at, where, 2);
		at->segment = segment;
	}
	at->offset = offset;
}

#ifndef TDW
#pragma codeseg VALUES3_TEXT
#endif
/* where the virtual function with TYPE is in the virtual table, into SLOT; nothing for other members */
void far pascal virtualSlotOf(int *slot, int bits, int type)
{
	int page;

	if (has(bits, MB_FUNCTION) && has(bits, MB_VIRTUAL) && !SLOTS_UNKNOWN) {
		page = holdPageOrMark();
		*slot = ((functionType far *)typeNumbered(type))->slot;
		switchToPage(page);
	}
}

/* the type of the Nth of the members from NUMBER on that isAccepted() takes, or 0; N is counted down. OFFSET, SLOT and BIT
   say where it is, and WIDTH how wide a bit field is */
int far pascal nthMember(int number, int *n, unsigned *offset, int *slot,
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
#if defined(BC30) && !defined(TD286)
		if (*n > 0)
			skipOverMember(m, bit, offset, slot);
		else
			break;
		if (isLast(bits))
			return foundMember = 0;
		m = following(m, number);
#else
		if (*n <= 0)
			break;
		skipOverMember(m, bit, offset, slot);
		if (isLast(bits))
			return foundMember = 0;
		m = following(m, number);
#endif
	}
	if (!(bits & IS_FLAGGED))
		*width = bits & WIDTH_MASK;
	foundMember = numberOfRecord(m, T_MEMBERS);
	virtualSlotOf(slot, bits, m->value);
	return typeOfMember(m);
}

#ifndef TDW
#pragma codeseg VALUES5_TEXT
#endif
/* part N of the value of TYPE at AT. AT becomes the address of the part, *WHERE says where that is, TO gets the value
   as text, and *MASK the bits of a bit field. If N is 1, TO gets the address; or where else the value is, and then that begins one
   character before TO, over the @ of partLine(). Gives back the type of the part */
int far pascal partOf(address *at, int type, int n, char *to, char *where, unsigned *mask)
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
		typeBuffer copy;
		typeRecord far *t;
		int id;

		if ((t = typeNumbered(partType)) == 0)
			return partType;
		copy = *(typeBuffer far *)t;
		id = copy.type.id;
#ifdef BC30
		if (!isElementaryValue(id) && id != TID_SET && id != TID_TEXT_FILE && id != TID_FILE && id != TID_TO_MEMBER
		    && id != TID_MEMBER_POINTER)
#else
		if (!isElementaryValue(id) && id != TID_SET && id != TID_TEXT_FILE && id != TID_FILE && id != TID_TO_MEMBER)
#endif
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
			case TID_CLASS: {
				unsigned offset;
				int slot;
				unsigned shift;
				int width;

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
			}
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
#pragma codeseg
#endif
/* the pointers to data that the module of AT uses: DATA_ */
int far pascal modelDataKind(address *at)
{
#ifndef TD286
	int page;
	moduleRecord far *m;
	int kind = DATA_FAR;
#else
	moduleRecord far *m;
	int kind = DATA_FAR;
	int page;
#endif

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

#ifndef TDW
#pragma codeseg VALUES6_TEXT
#endif
/* a type of the CLASS with ID is not built on another one */
static int near pascal isLastType(int class, int id)
{
	return class == TC_INTEGER || class == TC_REAL || class == TC_CHOICE || class == TC_STRUCT || id == TID_LABEL
		|| class == TC_OTHER && id != TID_FILE || id == TID_PSTR;
}

/* makes joinResult out of the texts given, of which it can be one. A 0 ends them */
static void near joinTexts(char *text, ...)
{
	int room = LONGEST_TYPE - typeLength - 1;
	char *to = joinSpace;
	char **next = &text;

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

/* the declaration of NAME (or 0) with TYPE, in TO: at most SIZE characters */
void far pascal typeText(int type, char *to, char *name, int size)
{
	char savedLength = typeLength;
	unsigned char convention;
	typeRecord far *t;
	char id;
	char isFunction = 0;
	char line[LONGEST_TYPE];
	char *savedLine = joinResult;
#ifdef BC30
	char *structName;
#endif
	int types[DEEPEST_TYPE];	/* from the outside in */
	int *end;
	int *next;
	int before = 0;			/* the id of the type around this one */
	int fullSize = size;
#ifdef BC30
	int used;
#endif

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
				else if (language != LANGUAGE_PASCAL) {
					if (id == TID_STRUCT || id == TID_BIG_STRUCT || id == TID_CLASS)
						strcpy(to, "struct ");
					else
						strcpy(to, "union ");
				}
#ifdef BC30
				nameText(t->name, structName = to + (used = strlen(to)));
				if (*structName == '@' && (debugExtra.classes || headerOfSymbols.flags & DF_CPP)) {
					char mangled[LONGEST_TEXT];

					strcpy(mangled, structName);
					readableName(mangled, structName, LONGEST_TEXT - used - 1, 0, 0, NAME_OF_CLASS);
				}
#else
				nameText(t->name, to + strlen(to));
#endif
				if (!*to && language == LANGUAGE_PASCAL) {
					if (id == TID_CLASS && !isStructKeyword(t->to))
						strcpy(to, "OBJECT");
					else
						strcpy(to, "RECORD");
				}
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
		joinSpace += (typeLength = strlen(joinSpace)) + 1;
		for (next = types; next < end; next++) {
			typeRecord far *t;
			unsigned count;
			char number[6];

			if ((t = typeNumbered(*next)) == 0)
				continue;
			switch (t->id) {
			case TID_FUNCTION:
			case TID_PROTOTYPE:
			case TID_SPECIAL:
				convention = t->info & CONVENTION;
				if (language == LANGUAGE_C || language == LANGUAGE_ASM || language == LANGUAGE_CPP) {
#ifdef BC30
					if (before == TID_NEAR || before == TID_FAR || before == TID_TO_MEMBER
					    || before == TID_MEMBER_POINTER || before == TID_SEG)
#else
					if (before == TID_NEAR || before == TID_FAR || before == TID_TO_MEMBER || before == TID_SEG)
#endif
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
						break;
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
			{
				char *between;

				if (language == LANGUAGE_PASCAL) {
					if (t->to == TYPE_VOID) {
						next++;
						size += strlen(to);
						strcpy(to, "POINTER");
						size -= strlen(to);
#ifndef TD286
					} else if (t->info & TO_CHARACTERS) {
						next++;
						size += strlen(to);
						strcpy(to, "PCHAR");
						size -= strlen(to);
#endif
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
			}
			case TID_TO_MEMBER:
#ifdef BC30
			case TID_MEMBER_POINTER:
#endif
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
			case TID_FILE: {
				char *between;

				if (t->to == TYPE_VOID)
					between = 0;
				else {
					between = " OF ";
					typeText(t->to, to, 0, size);
				}
				joinTexts(joinResult, "FILE", between, to, 0);
				*to = 0;
			}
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

#ifndef TDW
#pragma codeseg
#endif
/* ---- lines for symbols */

/* NAME gets N and MODULE; PUT gets N, where to write the value, and MODULE. Those for global symbols do not declare MODULE */
static char * near pascal lineOf(window *w, char * (far *name)(), void (far *put)(),
	int n, int module)
{
	char text[LONGEST_TEXT];

	put(n, text, module);
	return paneText(w, name(n, module), text);
}

/* the Nth global symbol, by name */
char * far pascal lineForGlobalSymbol(int n, window *w)
{
	return lineOf(w, fullNameOfNumber, symbolValueText, *(int far *)recordAt(n, T_GLOBALS_BY_NAME), 0);
}

/* symbol N of MODULE */
char * far pascal lineForModuleSymbol(int n, int module, window *w)
{
	return lineOf(w, nameInModule, moduleSymbolValue, n, module);
}

/* symbol N of all units, with the name of its unit */
char * far pascal lineForUnitSymbol(int n, window *w)
{
	char text[LONGEST_TEXT];
	char name[LONGEST_TEXT];
	int number;

	number = symbolNumberInUnit(0, (unsigned *)&n);
	symbolValueText(number, text);
	strcpy(name, moduleNameAt(n));
	strcat(name, dotText);
	strncat(name, fullNameOfNumber(number), LONGEST_TEXT - strlen(name) - 1);
	return paneText(w, name, text);
}

/* entry N of a list with names and values */
char * far pascal lineForVariableEntry(window *w, int n, pairs *l)
{
	address at;
	char text[LONGEST_TEXT];
	value *v;

	v = secondOf(l, n);
	at = v->at;
	valueText(v->type, text, &at, v->where);
	return paneText(w, firstOfPair(l, n), text);
}

/* 0 when the ITEM of a list has this NAME. For visitPairs() */
int far compareName(pair *item, char *name)
{
	return strcmp(item->first, name);
}

/* AT becomes the far pointer that is there in the program's memory */
void far pascal followFarPointer(address *at)
{
	address place;

	place = *at;
	at->offset = readWord(&place);
	place.offset += 2;
	at->segment = readWord(&place);
}

#ifdef BC30
#define VARIABLE	(&variable)
#else
#define NO_FRAME	0
#define VARIABLE	s
#endif

/* fills L with the variables that the function to which scope NUMBER belongs can see, the innermost first. BP is that of
   its call, or 0 for the latest one. What was in a register is only known for the function where the program stands */
#ifdef BC30
void far pascal localsOfFunction(pairs *l, int number, unsigned bp, address *at)
#else
void far pascal localsOfFunction(pairs *l, int number, unsigned bp)
#endif
{
	char isCurrent;

	if (bp == NO_FRAME)
		bp = frameForScope(number);
	emptyPairList(l);
	if (bp == NO_FRAME)
		return;
	isCurrent = inCurrentScope(number);
	for (;;) {
#ifndef BC30
		symbol far *s;
#endif
		scope block;
		int count;

		block = *scopeRecordAt(number);
		count = block.symbolCount;
		if (isNotFunction(&block))
			return;
		if (count)
#ifdef BC30
			while (count) {
				symbol variable = *symbolEntryAt(block.symbols + block.symbolCount - count--);
#else
			for (s = symbolEntryAt(block.symbols); count--;
			     s = tablesInFile ? symbolEntryAt(block.symbols + block.symbolCount - count) : s + 1) {
#endif
				value v;
				char name[40];		/* bug (read, not run): nameText() copies all of a name: a longer one, as Pascal
							   allows, runs over the end */
				char kind;
				int flags = 0;

#ifdef BC30
				if (!findOptimized(&variable, at))
					continue;
#endif
				resolveSymbol(VARIABLE, &v.at, &flags);
				v.where = AT_MEMORY;
				if ((kind = classOf(VARIABLE)) == SC_AUTO || kind == SC_PASCAL_VAR) {
					unsigned frame = bp;

					if (VARIABLE->segment) {
						address place;

						if (VARIABLE->flags & SC_PARAMETER && isCurrent && block.offset == programAt.offset) {
							place.segment = programStack;
							place.offset = programBp + VARIABLE->segment;
							readBlock(&v.at, &place, sizeof(address));
						} else {
							place = *(address far *)&symbolEntryAt(VARIABLE->segment)->offset;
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
						v.type = VARIABLE->type;
					nameText(VARIABLE->name, name);
					if (visitPairs(l, (pairVisitor)compareName, name)
					    && !addPair(l, copyText(name), cloneBlock(&v, sizeof(value))))
						break;
				}
			}
		if (!block.parent)
			return;
		if (block.function) {
#if defined(BC30) && !defined(TD286)
			symbol far *s;
#endif
			address stack;
#if defined(BC30) && defined(TD286)
			symbol far *s;
#endif

			s = symbolEntryAt(block.function);
#if defined(BC30) && !defined(TD286)
			if (s->flags & SC_HAS_FRAME) {
				stack.segment = programStack;
				stack.offset = bp;
				bp = bp < programBp ? programBp : readWord(&stack);
			} else
				return;
#else
			if ((s->flags & SC_HAS_FRAME) == 0)
				return;
			stack.segment = programStack;
			stack.offset = bp;
			bp = bp < programBp ? programBp : readWord(&stack);
#endif
		}
		number = block.parent;
	}
}

/* ---- questions about types */

/* the type to which TYPE points, or of which it has elements; 0 for others. AT goes through a pointer */
int far pascal findTarget(int type, address *at, int where)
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
static int near pascal infoOf(int type)
{
	return typeNumbered(type)->info;
}

/* how the function TYPE returns: RK_, with NESTED. *RESULT gets the type of what it gives back */
int far pascal returnKind(int type, int *result)
{
	typeRecord far *t;

	t = typeNumbered(type);
	if (t) {
		int kind;
#ifdef TD286
		char convention, nested;	/* match: that compiler places the last one first */
#else
		char nested, convention;
#endif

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
int far pascal checkTopBit(int type)
{
	return infoOf(type) & 0x80;
}

/* 1 when functions of TYPE are called in Pascal's way */
int far pascal isPascalType(int type)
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
int far pascal pointerSegmentOfType(int type)
{
	if (!type || type == UNKNOWN_TYPE)
		return 0;
	return pointerSegment(typeNumbered(type));
}

#ifndef TDW
#pragma codeseg VALUES3_TEXT
#endif
/* a mask with WIDTH bits, from SHIFT on */
void far pascal bitFieldMask(int width, int shift, unsigned *mask)
{
	unsigned bits = 0;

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
int far pascal lookAmong(int number, char *name, unsigned *at, int *slot, unsigned *mask, char *bits,
	char kind)
{
	unsigned bit = 0;
	int memberBits;
	int found = 0;

	*mask = 0;
	if (number) {
#if defined(BC30) && !defined(TD286)
		unsigned offset, base;
		int first;
		int isName;			/* 0 when nothing in the symbol table has this name */
		member far *m;
		char *text;
		char room[NAME_SIZE];
#else
#ifdef BC30
		char room[NAME_SIZE];
		char *text;
#else
		char text[NAME_SIZE];
#endif
		unsigned offset, base;
		int first;
#ifdef BC30
		int isName;			/* 0 when nothing in the symbol table has this name */
#endif
		member far *m;
#endif

#ifndef BC30
		offset = 0;
		base = 0;
#endif
		first = 1;
		m = memberAt(number);
#ifdef BC30
		if (searchKind != SEARCH_NUMBER)
			isName = nameNumbered(name);
#endif
		offset = base = 0;
		for (;;) {
#ifdef BC30
			text = room;
#endif
			memberBits = m->bits;
			if (first && isOffset(memberBits)) {
#ifdef BC30
				if (isLast(memberBits))
					base = *at;
				first = 0;
			}
			if (isMember(memberBits)) {
				if (searchKind != SEARCH_NUMBER && isName)
					nameText(m->name, room);
				/* bug (read, not run): members are only found by the beginning of their names when that is a name, too */
				if (searchKind == SEARCH_PREFIX && isName) {
#else
				offset = m->name;
				if (isLast(memberBits))
					base = *at;
				else
					base = offset;
				first = 0;
			}
			if (isMember(memberBits)) {
				if (searchKind != SEARCH_NUMBER)
					nameText(m->name, text);
				if (searchKind == SEARCH_PREFIX) {
#endif
					if (charsToCompare ? !differsPrefixes(name, text) : !strcmp(text, name)) {
						addItem(matchingNames, (void *)number);
						found = 1;
					}
				} else if ((searchKind == SEARCH_NUMBER && number == (int)name)
#ifdef BC30
						|| (searchKind != SEARCH_NUMBER && isName && !strcmp(text, name))) {
#else
						|| (searchKind != SEARCH_NUMBER && !strcmp(text, name))) {
#endif
					if (!(memberBits & IS_FLAGGED) && (memberBits = memberBits & WIDTH_MASK) != 0)
						bitFieldMask(memberBits, bit, mask);
					foundMember = number;
					if (bits && (has(memberBits, MB_FUNCTION) || has(memberBits, MB_STATIC_FUNCTION)
							|| has(memberBits, MB_STATIC))) {
						*bits = memberBits;
						found = typeOfMember(m);
					} else
						found = m->value;
					break;
				}
				if (!(memberBits & ~(IS_FLAGGED | LAST_MEMBER)))
					first = 0;
			}
			if (kind == TID_STRUCT || kind == TID_BIG_STRUCT || kind == TID_CLASS)
				skipOverMember(m, &bit, &offset, slot);
			if (isLast(memberBits))
				break;
			number++;
			m = tablesInFile ? memberAt(number) : m + 1;
		}
		*at += offset - base;
	}
	if (found)
		virtualSlotOf(slot, memberBits, found);
	return found;
}

/* the same for a structure, union or class TYPE */
int far pascal findMemberByName(int type, char *name, unsigned *offset, unsigned *mask,
	char *bits)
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
#pragma codeseg VALUES2_TEXT
#endif
/* 1 when AT is the first instruction of a function that makes itself a frame. *BP is then what BP is going to be */
int far pascal beforeFrame(address *at, unsigned *bp)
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
#ifdef TDW
		else if (code == 0x8C) {
#ifdef BC30
			unsigned next;

			place.offset++;
			if ((next = readWord(&place)) == 0x90D0 || next == 0x90D8) {	/* mov ax, ss or mov ax, ds; nop */
#else
			place.offset++;
			if (readWord(&place) == 0x90D0) {			/* mov ax, ss; nop: a function that Windows calls */
#endif
				*bp = programSp - 2;
				return 1;
			}
		}
#endif
	}
	return 0;
}

/* the BP of the function that has come to AT, also when it has not made its frame yet */
unsigned far pascal frameNow(address *at)
{
	unsigned bp;

	bp = programBp;
	beforeFrame(at, &bp);
	return bp;
}

#ifndef TDW
#pragma codeseg
#endif
/* the TC_ of TYPE; *T gets its record */
int far pascal classAndRecord(int type, typeRecord far **t)
{
	*t = typeNumbered(type);
	if (type && type != UNKNOWN_TYPE)
		return typeClasses[(*t)->id];
	return TC_NONE;
}

/* only the TC_ */
int far pascal classOfType(int type)
{
	typeRecord far *t;

	return classAndRecord(type, &t);
}

/* 1 when TYPE is a class of C++ or an object of Pascal; *CLASS gets its TC_ */
int far pascal isClassType(int type, int *class)
{
	typeRecord far *t;

	*class = classAndRecord(type, &t);
	return t && t->id == TID_CLASS;
}

#ifndef TDW
#pragma codeseg VALUES2_TEXT
#endif
/* what a function that is about to return gives back, as a value of TYPE in TO; 0 if it is not in registers */
int far pascal functionResultValue(void *to, int type)
{
	int segment;
	typeRecord far *t;
	int page;
	int class;
	int known = 1;
	int size;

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
		extended top;

		top = programTop;
		storeReal(&top, to, t->id);
	}
	switchToPage(page);
	return known;
}

/* for eachArgument(): the type of argument N in the int at TO */
int far getArgumentType(symbol far *s, int *to, int n, char *counter, int context)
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
	int number;

	number = scopeOfAddress(at);
	passedByReference = 0;
	if (number) {
		scope far *s;
#ifndef TD286
		int count;
		symbol far *first;
#else
		symbol far *first;
		int count;
#endif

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
#ifndef TD286
	int size, wantedSize;
	typeRecord far *given;
	typeRecord far *wanted;
#else
	typeRecord far *given;
	typeRecord far *wanted;
	int size, wantedSize;
#endif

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
#pragma codeseg
#endif
/* 1 when TYPE is a reference of C++ */
int far pascal isReference(int type)
{
	int id;

	id = typeKind(type);
	return id == TID_NEAR_REF || id == TID_FAR_REF;
}

/* 1 when TYPE is a near or far pointer, but not for _seg pointers and references */
int far pascal isPointerType(int type)
{
	int id;

	id = typeKind(type);
	return id == TID_NEAR || id == TID_FAR;
}
