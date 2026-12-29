/* target: ovr144 */
/* opts: -mm -O -d -Y -Z */
/* VALTEXT.C: the value of a variable as text, and small questions about types and scopes */
#include "TD.H"
#include "E1.H"
#include "A2.H"
#include "E8.H"
#include "E3.H"
char *strchr(char *s, int c);
int far pascal insideWidth(window *w);			/* seg020_0FAE */

/* ---- tables and texts in DGROUP */
extern char escapeLetters[];		/* 4D4Ch: what C writes behind the \ for each of specialCharacters */
extern char *hexMarks[];		/* 5348h: by language, from 1 on, what is before a hexadecimal number */
/* by the base: hexadecimal, decimal, or decimal with the hexadecimal number behind it */
extern char *characterFormats[], *shortFormats[], *integerFormats[], *longFormats[];	/* 5352h, 5358h, 535Eh, 5364h */
extern char *unsignedFormats[], *unsignedLongFormats[];	/* 536Ah, 5370h */
extern char *numberEnds[];		/* 5376h: what is behind a number; the later ones for assembler */
extern char segmentLetters[];		/* 537Ch */
extern char threeTexts[];		/* 5455h: "%s%s%s" */
extern char longNumberText[];		/* 54E7h: "%ld" */
extern char longEnd[];			/* 54EDh: "L" */
extern char realFormat[];		/* 54EFh: "%.*Lg" */
extern char openSymbol[];		/* 54F5h: " [" */
extern char inlineText[], atAddress[];	/* 54F8h, 54FFh: "@%.4X:%.4X" */
extern char apostrophe[];		/* 5446h: "'" */
extern char nilText[], questionMarks[];	/* 5BBEh, 5BC2h */
extern unsigned char integerFormat;	/* 2D44h, the configuration: */
#define BASE		0x7F		/* 0 hexadecimal, 1 decimal, 2 both */
#define NUMBER_ONLY	0x80		/* a character as its number alone */
extern unsigned char realDigits;	/* 2D47h, the same */
extern char arrowCharacter;		/* 9E5h: marks a text that was cut */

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
		sprintf(to + 1, numberText, (unsigned char)c);
		return 0;
	} else {
		to[0] = '\\';
		if (c == 0) {
			to[1] = '0';
			to[2] = 0;
		} else {
			to[1] = 'x';
			seg022_01E2(to + 2, c);
			to[4] = 0;
		}
	}
	return 1;
}

static char * near pascal characterConstant(char c)
{
	static char text[7];

	text[0] = '\'';
	if (characterText(c, text + 1))
		strcat(text, apostrophe);
	else
		movmem(text + 1, text, strlen(text + 1) + 1);
	return text;
}

static void near pascal putOffset(register char *to, register unsigned offset)
{
	*to++ = ':';
	seg022_0214(to, offset);
}

/* add WHAT to the line TO, with a comma if COMMA; 0 if it did not fit */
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

/* the first five characters at AT could be text */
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
		copyDataOut(&c, at, where, 1);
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
		sprintf(to, longNumberText, n);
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
void far pascal hexBytesHere(register char *to, char *prefix, register char *from, int n)
{
	strcpy(to, prefix);
	to += strlen(to);
	from += n - 1;
	while (n--) {
		seg022_01E2(to, *from--);
		to += 2;
	}
}

/* T is an array or a pointer, and its elements of TYPE are the characters of a string */
static int near pascal holdsString(typeRecord far *t, register int type)
{
	long first, count;
	register int id;

	id = t->id;
	if ((language == LANGUAGE_C || language == LANGUAGE_ASM || language == LANGUAGE_CPP) && (type == TYPE_CHAR || type == TYPE_UCHAR))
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
		copyDataOut(&v, &place, where && where != AT_BITS ? 1 : 0, sizeof v);
	id = t.type.id;
	switch (id) {
	case TID_PSTR: {
		char length;

		copyDataOut(&length, &place, where, 1);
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
		seg022_01E2(hex, v.c);
		if (base)
			if (id == TID_SCHAR)
				sprintf(decimal, numberText, v.c);
			else
				sprintf(decimal, unsignedText, (unsigned char)v.c);
		if (integerFormat & NUMBER_ONLY)
			sprintf(to, threeTexts, firstMark, base ? decimal : hex, end[0]);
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
			language == LANGUAGE_C || language == LANGUAGE_CPP ? longEnd : noText, end[0], secondMark, v.l, end[1]);
		break;
	case TID_UINT:
		sprintf(to, unsignedFormats[base], firstMark, v.i, end[0], secondMark, v.i, end[1]);
		break;
	case TID_ULONG:
	case TID_NEAR386:
		sprintf(to, unsignedLongFormats[base], firstMark, v.l,
			language == LANGUAGE_C || language == LANGUAGE_CPP ? longEnd : noText, end[0], secondMark, v.l, end[1]);
		break;
	case TID_SQUAD:
	case TID_UQUAD:
		if (id == TID_UQUAD || language != LANGUAGE_PASCAL) {
			hexBytesHere(to, firstMark, (char *)&v, 8);
			break;
		}
	case TID_FLOAT:
	case TID_REAL48:
	case TID_DOUBLE:
	case TID_EXTENDED: {
		extended x;

		toLongDouble(&v, &x, id);
		sprintf(to, realFormat, realDigits, x);
		break;
	}
	case TID_TBYTE:
		hexBytesHere(to, firstMark, (char *)&v, 10);
		break;
	case TID_FAR386:
	case TID_PWORD:
		hexBytesHere(to, firstMark, (char *)&v, 6);
		break;
	case TID_NEAR:
	case TID_FAR:
	case TID_SEG:
		start = to;
		offset = v.at.offset;
		if (id == TID_NEAR) {
			*to++ = segmentLetters[t.type.info];
			*to++ = 's';
			segment = usualRegisterBase(t.type.info);
		} else {
			segment = v.at.segment;
			if (!segment && !offset && language == LANGUAGE_PASCAL) {
				strcpy(to, nilText);
				break;
			}
			seg022_0214(to, segment);
			to += 4;
		}
		putOffset(to, offset);
		if (!brief) {
			int found;
			int length;

			place.offset = offset;
			place.segment = segment;
			if ((found = nameAddress(&place, part, NAME_ANY)) == NAME_GLOBAL || found == NAME_IN_MODULE) {
				appendIfFits(to, openSymbol, 0);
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
		if (!at->segment && !at->offset && debugInfo.flags & DF_CPP) {
			strcpy(to, inlineText);
			break;
		}
	case TID_FUNCTION:
	case TID_LABEL:
	case TID_PROTOTYPE:
		*to++ = '@';
		seg022_0214(to, at->segment);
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
		sprintf(to, atAddress, at->segment, at->offset);
	}
done:
	switchToPage(page);
}

static void near pascal symbolText(symbol far *s, register char *to, register int brief)
{
	address at;

	putValue(symbolPlace(s, &at), to, &at, brief, AT_MEMORY);
}

void far pascal showAllText(int type, register char *to, register address *at, int where)
{
	putValue(type, to, at, 0, where);
}

void far pascal showShortLine(int type, register char *to, register address *at, int where)
{
	putValue(type, to, at, 1, where);
}

/* ---- what lineOf() calls for the value */
void far showTextValue(register int number, register char *to)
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

	s = segmentHoldingAddress(at);
	if (s)
		return searchScopeOfAddress(at, s);
	return 0;
}

/* 0 when the scope NUMBER is one of S, for findFirst() */
int far pascal notInSegment(register unsigned number, segmentRecord far *s)
{
	return s->scopes > number || s->scopes + s->scopeCount <= number;
}

static segmentRecord far * near pascal segmentOfScope(register int number)
{
	return findFirst((void *)number, (char far *)codeSegmentNumber(1), debugInfo.segments, sizeof(segmentRecord),
		(comparison)notInSegment);
}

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
char * far pascal symbolAndAddressType(address *to, register int n, int module, register int *type)
{
	char *name;

	if (!module) {
		if (symbolTable->globalCount)
			n = *(int far *)recordAt(n, T_GLOBALS_BY_NAME);
		name = symbolNumberName(n);
		*type = addressOfNumbered(n, to);
	} else {
		name = nameInModule(n, module);
		*type = addressInModule(n, to, module);
	}
	return name;
}

int far pascal innerScopeOf(register address *at)
{
	segmentRecord far *s;
	register int number;

	s = segmentHoldingAddress(at);
	if (s && (number = searchScopeOfAddress(at, s)) != 0)
		return innerScopeAt(number, s->scopes + s->scopeCount - 1, at->offset);
	return 0;
}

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
char * far pascal twoColumnsHere(int width, char *left, char *right)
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

char * far pascal paneText(window *w, register char *left, register char *right)
{
	return twoColumnsHere(insideWidth(w), left, right);
}

/* ---- pointers */

/* go through the pointer *TYPE at AT, unless its elements from FIRST on are wanted: AT, *TYPE and *WHERE become those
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

	if (lookRecordType(*type, &t) == TC_POINTER && t && (id = t->id) != TID_TO_MEMBER) {
		page = holdPageOrMark();
		isValue = id != TID_TO_MEMBER && id != TID_NEAR_REF && id != TID_FAR_REF;
		*type = partOf(at, *type, 2, text, where, 0);
		*where = AT_MEMORY;
		if ((class = lookRecordType(*type, &next)) == TC_STRUCT && first <= 1) {
			if (tablesOnDisk)
				forgetMark(page);
			t = next;
		} else
			switchToPage(page);
		id = t->id;
		if (to && isValue && class != TC_FUNCTION) {
			strcat(to, spacedColon);
			strncat(to, text, LONGEST_TEXT - strlen(to) - 1);
		}
	} else if (to && t && id == TID_PSTR) {
		strcat(to, blankText);
		showAllText(*type, text, at, *where);
		strncat(to, text, LONGEST_TEXT - strlen(to) - 1);
	}
	return t;
}

/* where a near pointer with INFO points to */
unsigned far pascal usualRegisterBase(register char info)
{
	switch (info) {
	case 1:
		return programEs;
	case 2:
		return programAt.segment;
	case 3:
		return programStack;
	default:
		return programDs;
	}
}

/* AT becomes what the pointer or reference T that is there points to */
void far pascal getPointer(typeRecord far *t, register address *at, int where)
{
	unsigned offset, segment;
	register int id;

	id = t->id;
	copyDataOut(&offset, at, where, 2);
	if (id == TID_NEAR || id == TID_NEAR_REF)
		at->segment = usualRegisterBase(t->info);
	else if (t->id == TID_SEG) {
		at->segment = offset;
		offset = 0;
	} else {
		at->offset += 2;
		copyDataOut(&segment, at, where, 2);
		at->segment = segment;
	}
	at->offset = offset;
}

/* the pointers to data that the module of AT uses: 0 near, 1 far, 2 huge */
int far pascal modelDataKind(address *at)
{
	moduleRecord far *m;
	register int kind = 1;
	register int page;

	page = holdPageOrMark();
	if ((m = moduleRecordOf(at)) != 0)
		switch (m->model & 7) {
		case 0:			/* tiny, small and medium */
		case 1:
		case 2:
			kind = 0;
			break;
		case 5:			/* huge */
			kind = 2;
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

char * far pascal lineForGlobalSymbol(register int n, register window *w)
{
	return lineOf(w, symbolNumberName, showTextValue, *(int far *)recordAt(n, T_GLOBALS_BY_NAME), 0);
}

char * far pascal lineOfModuleName(int n, register int module, register window *w)
{
	return lineOf(w, nameInModule, moduleSymbolValue, n, module);
}

/* symbol N of all units */
char * far pascal unitVariableColumns(int n, register window *w)
{
	char text[LONGEST_TEXT];
	char name[LONGEST_TEXT];
	register int number;

	number = symbolNumberInUnit(0, (unsigned *)&n);
	showTextValue(number, text);
	strcpy(name, moduleNameAt(n));
	strcat(name, dotText);
	strncat(name, symbolNumberName(number), LONGEST_TEXT - strlen(name) - 1);
	return paneText(w, name, text);
}

char * far pascal lineForVariableEntry(window *w, int n, register pairs *l)
{
	address at;
	char text[LONGEST_TEXT];
	register value *v;

	v = secondOf(l, n);
	at = v->at;
	showAllText(v->type, text, &at, v->where);
	return paneText(w, firstOfPair(l, n), text);
}

int far compareName(register pair *item, register char *name)
{
	return strcmp(item->first, name);
}

void far pascal followFarPointer(register address *at)
{
	address place;

	place = *at;
	at->offset = readWord(&place);
	place.offset += 2;
	at->segment = readWord(&place);
}

/* fill L with the variables that the function to which SCOPE belongs can see, the innermost first. BP is that of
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
			     s = tablesOnDisk ? symbolEntryAt(block.symbols + block.symbolCount - count) : s + 1) {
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
			if ((s->flags & 8) == 0)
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

int far pascal isPascalType(register int type)
{
	char convention;

	convention = infoOf(type) & CONVENTION;
	return convention == NEAR_PASCAL || convention == FAR_PASCAL;
}

int far pointerForSegment(typeRecord far *t)
{
	if (t->id == TID_FAR || t->id == TID_FAR_REF)
		return -1;
	if (t->id == TID_NEAR || t->id == TID_NEAR_REF)
		return usualRegisterBase(t->info);
	if (t->id == TID_SEG)
		return -1;
	return 0;
}

int far pascal pointerSegmentOfType(register int type)
{
	if (!type || type == UNKNOWN_TYPE)
		return 0;
	return pointerForSegment(typeNumbered(type));
}

int far pascal lookRecordType(register int type, register typeRecord far **t)
{
	*t = typeNumbered(type);
	if (type && type != UNKNOWN_TYPE)
		return typeClasses[(*t)->id];
	return TC_NONE;
}

int far pascal getClassKind(register int type)
{
	typeRecord far *t;

	return lookRecordType(type, &t);
}

/* TYPE is a class; *CLASS gets its TC_ */
int far pascal checkClass(register int type, register int *class)
{
	typeRecord far *t;

	*class = lookRecordType(type, &t);
	return t && t->id == TID_CLASS;
}

int far pascal isReference(register int type)
{
	register int id;

	id = typeKind(type);
	return id == TID_NEAR_REF || id == TID_FAR_REF;
}

int far pascal isOrdinaryKindPointer(register int type)
{
	register int id;

	id = typeKind(type);
	return id == TID_NEAR || id == TID_FAR;
}
