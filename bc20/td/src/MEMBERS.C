/* target: ovr146 */
/* opts: -mm -O -d -Y -Z */
/* MEMBERS.C: the members of structures, unions and classes */
#include "CLASSES.H"
#include "VALUETXT.H"
#include "TEXTS.H"

/* the member after M; I is the number of M */
#define following(m, i)	(tablesInFile ? memberAt(++i) : (m) + 1)

member far * far pascal memberAt(register int number)
{
	return recordAt(number, T_MEMBERS);
}

/* is the name with the number NAME, made readable, another one than that in scratch? For forEach() */
int far virtualUnequal(register int name)
{
	char text[NAME_SIZE];

	nameText(name, text);
	plainNameInPlace(text);
	return strcmp(text, scratch);
}

/* go on over the member M: BIT and OFFSET are the place in the structure, SLOT that in the virtual table */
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
			size = functionBytes(m->value);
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

static int near pascal isMember(register int bits)
{
	return (bits & ~LAST_MEMBER) != IS_FLAGGED;
}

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
			type = typeOfMemberOf(m);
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
				sprintf(text, numberText, readBitField(bits, bit, at, type));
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

/* the name of the Nth of the members from NUMBER on that isAccepted() takes, into TO, with the width of a bit field.
   0, or how many are missing when there are fewer */
int far pascal putNthNameFrom(int number, char *to, register int n, int which)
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
		sprintf(to + strlen(to), widthText, bits);
	return 0;
}

int far pascal putNameOfType(typeRecord far *type, register char *to, register int n)
{
	return putNthNameFrom(membersOfType(type), to, n, 0);
}

int far pascal countAllWantedInList(register int number, int which)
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
int far pascal locateNthInStructure(register int number, register int *n, unsigned *offset, int *slot,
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
	return typeOfMemberOf(m);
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

/* look for NAME, in the way of searchKind, among the members from NUMBER on of a type of the kind KIND. The type of the
   member found, or 0; 1 when some were added to matches. AT is moved on to the member, MASK gets the mask of a bit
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
					if (bits && (has(its, MB_FUNCTION) || has(its,
							MB_STATIC_FUNCTION) || has(its, MB_STATIC))) {
						*bits = its;
						found = typeOfMemberOf(m);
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
int far pascal matchMemberByNameInStructure(int type, char *name, register unsigned *offset, unsigned *mask,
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
