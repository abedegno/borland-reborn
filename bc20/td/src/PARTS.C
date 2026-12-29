/* target: ovr148 */
/* opts: -mm -O -d -Y -Z */
/* PARTS.C: the lines of an Inspector window: the elements of an array, the members of a structure, what a pointer leads to.
   Parts are numbered from 2 on, and part 1 is the value itself */
#include "ASK.H"
#include "CLASSES.H"
#include "VALUETXT.H"
#include "PASUNITS.H"
#include "TOOLS.H"
#include "TEXTS.H"

/* ask for the first element and how many, with LOW as the proposal; the answer goes to rangeStart and rangeCount */
static int near pascal askFrom(int low, register int indexType)
{
	char answered = 0;
	address at;
	char text[LONGEST_TEXT];
	register char *answer;

	at.segment = _DS;
	at.offset = (unsigned)&low;
	putValue(indexType, text, &at, 1, AT_CONSTANT);
	sprintf(text + strlen(text), commaNumber, usualLength);
	if ((answer = askLine(&headings[ENTER_RANGE], text)) != 0) {
		answered = twoNumbers(answer, &rangeStart, &rangeCount);
		clamp(&rangeCount, 0, 0x7FFF);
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
	class = lookRecordType(type, &t);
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

/* line N for the value of TYPE at AT: the name of the part at the left, its value at the right.
   FROM is the first element shown. With a MASK it is a bit field */
char * far pascal partLine(window *w, int type, address *at, register int from, unsigned first, register int n, char where, unsigned mask)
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
		return twoColumnsHere(80, text, noText);
	id = type ? t->id : TID_NONE;
	if (isElementaryValue(id))
		typeText(partType, left, 0, 80);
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
			putNameOfType(t, left, n - 1);
			break;
		case TID_PARRAY:
			type = t->to;
			place.offset += typeSize(type) * from;
			elementBrackets(t, text, left, from, n);
			break;
		case TID_NEAR:
		case TID_FAR:
		case TID_SEG:
			if (language == LANGUAGE_PASCAL && !(t->info & TO_CHARACTERS))
				base = 1;
		case TID_PSTR:
		case TID_ARRAY:
			sprintf(left, inBrackets, from + n - base);
			if (id == TID_ARRAY)
				place.offset += typeSize(t->to) * from;
			else {
				if (id == TID_PSTR)
					if (from + n == 2)
						partType = TYPE_UCHAR;	/* the length */
					else
						partType = TYPE_PCHAR;
				place.offset += typeSize(partType) * (from + n - 2);
				showAllText(partType, text, &place, where);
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
			typeText(t->to, left, 0, 80);
			break;
		default:
			return unknownPart;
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

/* how many lines there are for the value of TYPE at AT, at most 7FFFh */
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
		n += countMembersType(partType, WANT_DATA);
		break;
	case TID_STRUCT:
	case TID_UNION:
	case TID_BIG_STRUCT:
	case TID_BIG_UNION:
		n += countAllWantedInList(membersOfType(t), ANY_MEMBER);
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
				while (((c = readByte(&place)) >= ' ' || strchr(specialCharacters, c)) && c && first < 0x7FFF) {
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
	if (n > 0x7FFF)
		return 0x7FFF;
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
				strcpy(--to, constantText);
			else if (*where == AT_REGISTER)
				strcpy(--to, registerText);
			else if (*where == AT_BITS)
				strcpy(--to, bitFieldText);
			else
				sprintf(to, pairOfHex, at->segment, at->offset);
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
			at->offset += typeSize(partType) * (n - 2);
			place.offset = (unsigned)at;
			place.segment = _DS;
			showAllText(type, to, &place, AT_CONSTANT);
			return partType;
		case TID_STRUCT:
		case TID_UNION:
		case TID_BIG_STRUCT:
		case TID_BIG_UNION:
		case TID_CLASS:
			shift = 0;
			n--;
			partType = locateNthInStructure(membersOfType(&copy.type), &n, &offset, &slot, &shift, &width, ANY_MEMBER);
			if (id == TID_STRUCT || id == TID_BIG_STRUCT)
				at->offset += offset;
			else
				shift = 0;
			if (width) {
				*where = AT_BITS;
				if (mask)
					bitFieldMask(width, shift, mask);
				if (to)
					sprintf(to, numberText, readBitField(width, shift, at, partType));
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
	showAllText(partType, to, at, *where);
	}
	return partType;
}
