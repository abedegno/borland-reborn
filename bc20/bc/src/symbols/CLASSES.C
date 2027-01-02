/* target: ovr197 */
/* opts: -mm -p -Y -Z -d -y */
/* in 3.0: 180 at 0000 */
/* cc in 3.0: BC30 */
/* opts in 3.0: -K -d -b- */
/* CLASSES.C: the debugger: the members of the program's classes, with those of the base classes: lists for the Inspector windows, the
   search for a name, objects and pointers to members as text */
#include "NAMES30.H"
#include "RTL.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "DEBUGTAB.H"
#include "EVALUATE.H"
#include "SHOWVAL.H"
#include "INSPITEM.H"
#include "VERSION.H"

#ifdef BC30
extern char UNMANGLE(char far *name, char far *buffer, int size, char far *class, char far *member, int arguments);
#else
extern int UNMANGLE(char far *name, char far *buffer, int size, char far *class, char far *member, int arguments);
#endif

/* ---- the variables, in the order in which 3.0 has them in _BSS, from its end. DEBUGTAB.H says why some names stand for longer ones */
#define seenLimit		seenLimitStore
#define currentClass		currentClassItem
#define hasFarTable		hasFarTableValue
#define seenStart		seenStartVariable
#define foundMember		ourFoundMemberItem
#define seenEnd		ourSeenEndCurrent
#define pointsToFunction	idePointsToFunctionNow

void far *objectAt;
classMember near *spareMembers;	/* to be used again; nothing puts any there */
unsigned currentClass;
unsigned membersFound;	/* for the lists of members */
unsigned functionsTotal;
#ifndef TC101			/* 1.01 knows only virtual tables in DGROUP */
unsigned hasFarTable;	/* of the class in question */
#endif
unsigned _ss *seenStart;	/* the virtual base classes that have been visited: they are in an object only once */
unsigned _ss *seenEnd;
unsigned _ss *seenLimit;
char far *memberSearchedFor;	/* the name that is searched */
void far *foundPlace;	/* what the search for a name has found */
unsigned foundType;
bitPlace foundBits;	/* width is the whole kind of the member */
int notVirtual;	/* Class::function(): the function of this class itself */
#ifdef BC30
/* what a pointer to a member points to */
void far *pointedFunction;
struct {
	unsigned offset;		/* of data: the place + 1; of a function: what is added to `this' */
	unsigned base;			/* where an object has the pointer to the virtual base class that the member is from, + 1; or 0 */
} pointedMember;
#else
struct {			/* what a pointer to a member points to */
	unsigned offset;		/* of data: the place + 1; of a function: what is added to `this' */
	unsigned slot;			/* a virtual function: its place in the virtual table + 1; or 0 */
	void far *function;		/* or where an object has the address of the virtual table */
} pointedMember;
#endif
unsigned char isNear;	/* a pointer to a member: to a near function */
unsigned char pointsToFunction;
unsigned foundInClass;
unsigned foundMember;
#ifdef BC30
unsigned pointedSlot;		/* of a virtual function: its place in the virtual table + 1; or 0 */
unsigned pointedTable;		/* and where an object has the address of that table, + 1 */
unsigned partOfObject;		/* how many bytes findPointed() has passed */
#endif

#ifdef BC30
/* whether the pointers to virtual bases in an object are far */
#define HAS_FAR_BASES(c)	((c).flags & CLASS_FAR_THIS && ((c).flags & CLASS_NEAR_BASES) == 0)
#endif

#define SEEN		64
#define LISTS		16		/* the most base classes of one class */
#define PARENT(c, i)	(((int _seg *)parentTable)[(c).parents + (i) - 1])
#define MEMBER(p, field)	(((classMember _seg *)*itemBlock + (p))->field)
#define MEMBER_OF(block, p, field)	(((classMember _seg *)*(block) + (p))->field)

/* machine code */
#define MOV_BX_SP	0xDC8B		/* a word */
#define SS_PREFIX	0x36
#define BYTE_VALUE	2		/* in the code of ADD: a byte and not a word to add */
#define JMP_NEAR	0xE9
#define JMP_FAR		0xEA
#ifdef BC30
#define ES_PREFIX	0x26
#define MOV_BX		0x8B		/* mov bx, .. */
#define LES_BX		0xC4
#define BX_DIRECT	0x1F		/* their operand: [bx], [bx + byte], [bx + word] */
#define BX_BYTE		0x5F
#define BX_WORD		0x9F
#define GROUP_FF	0xFF		/* jmp [..] */
#define JMP_DIRECT	0x27		/* near and far */
#define JMPF_DIRECT	0x2F
#define JMP_BYTE	0x67
#define JMPF_BYTE	0x6F
#define JMP_WORD	0xA7
#define JMPF_WORD	0xAF
#endif

/* the bytes that a class without its virtual base classes takes in an object: where the last MEMBER_PLACE is */
#ifdef BC30
/* In 3.0 their bytes are in it, too; the compiler's record of the class, TYPE, may be 0, and gets the size with them and without */
static unsigned near sizeOfClass(unsigned class, TYPE type)
#else
static unsigned sizeOfClass(unsigned class)
#endif
{
	unsigned size;
	memberEntry far *m;
	register unsigned member;

	member = ((classRecord far *)readEntry(T_CLASSES, class, 0))->members;
	do {
		m = readEntry(T_MEMBERS, member++, 0);
		if ((m->flags & 0x7F) == MEMBER_PLACE) size = m->name;
	} while (!(m->flags & MEMBER_LAST));
#ifdef BC30
	if (type) {
		unsigned ownSize;
		struct BaseClass far *base;

		ownSize = size;
		if (AS_CLASS(type)->flags & HAS_VIRTUAL_BASES)
			for (base = AS_CLASS(type)->virtual_bases; base; base = base->next)
				ownSize -= AS_CLASS(base->type)->own_size;
		AS_CLASS(type)->size = size;
		AS_CLASS(type)->own_size = ownSize;
	}
#endif
	return size;
}

/* Takes a compiler's name apart, as UNMANGLE; another one is copied */
#ifdef BC30
char
#else
int
#endif
unmangleName(char far *name, char far *buffer, int size, char far *member, char far *class, int arguments)
{
	char text[SYMBOL_ROOM];

	if (*name != '@') {
		if (buffer) STRING_COPY(buffer, name);
		if (member) STRING_COPY(member, name);
		if (class) *class = 0;
		return 0;
	} else {
		STRING_COPY(text, name);
		return UNMANGLE(text, buffer, size, class, member, arguments);
	}
}

/* In a virtual table there may be a piece of code instead of a function: it corrects `this' and jumps to the function.
   1: there is, and *TARGET is the function */
int targetOfThunk(char far *code, int far *adjust, void far * far *target)
{
	unsigned segment;
	register int instruction;
	register unsigned offset;

	if (PROGRAM_WORD(code) != MOV_BX_SP) {
notThunk:
		*adjust = 0;
		*target = code;
		return 0;
	}
	code++;
	code++;
	if (PROGRAM_BYTE(code) == SS_PREFIX) code++;
	instruction = PROGRAM_WORD(code);
	code++;
	code++;
	if (instruction < 0) code++;		/* a word to add to BX, and not a byte */
	code++;
	if (instruction & BYTE_VALUE)
		*adjust = (char)PROGRAM_BYTE(code);
	else {
		*adjust = PROGRAM_WORD(code);
		code++;
	}
	code++;
	instruction = PROGRAM_BYTE(code);
	code++;
	offset = PROGRAM_WORD(code);
	if (instruction == JMP_NEAR) {
		offset += (unsigned)code + 2;
		segment = FP_SEG(code);
	} else if (instruction == JMP_FAR) {
		code++;
		code++;
		segment = PROGRAM_WORD(code);
	} else
		goto notThunk;
	*target = FAR_POINTER(segment, offset);
	return 1;
}

/* Puts the own members of currentClass, from MEMBER on, into a list in the item's block; the class begins at START in the object. *SIZE:
   its size */
static classMember near * near listOwnMembers(unsigned member, int inherited, unsigned start, unsigned tablePointer, unsigned _ss *size)
{
	memberEntry m;
	unsigned membersHere, functionsHere;
	classMember near *first, near *last;
	void far *at;
	unsigned bit;
	unsigned kind;
	unsigned flags;
	register classMember near *item;

	first = last = 0;
	membersHere = functionsHere = 0;
	SEGMENT_OF(at) = SEGMENT_OF(objectAt);
	OFFSET_OF(at) = start;
	bit = 0;
	do {
		readEntry(T_MEMBERS, member++, &m);
		kind = MEMBER_KIND(m);
		if (kind == MEMBER_PLACE) {
			OFFSET_OF(at) = m.name + start;
			bit = 0;
			continue;
		}
		if (IS_FUNCTION(kind)) {
			if (inherited && unmangleName(loadName(m.name), 0, 0, 0, 0, 0) != 1) continue;
			functionsHere++;
			flags = CM_FUNCTION;
		} else {
			if (m.name == 0) goto advance;
#ifndef TC101
			if (kind == MEMBER_STATIC && m.type == 0) continue;
#endif
			membersHere++;
			flags = 0;
		}
		if (spareMembers) {
			item = spareMembers;
			spareMembers = MEMBER(item, next);
		} else
			item = (classMember near *)reserveRoom(sizeof(classMember));
		if (last) MEMBER(last, next) = item;
		else first = item;
		last = item;
		if (inherited) flags |= CM_INHERITED;
		MEMBER(item, next) = 0;
		MEMBER(item, flags) = flags;
		MEMBER(item, name) = m.name;
		MEMBER(item, number) = member - 1;
		MEMBER(item, class) = currentClass;
		if (flags & CM_FUNCTION) {
			functionType t;
			void far *address;

			readEntry(T_TYPES, m.type, &t);
			if (!(kind & MEMBER_VIRTUAL) || inherited) {
				symbol found;
				symbol *s;
				moduleRecord near *module;
				char name[SYMBOL_ROOM];

				if (t.symbolNumber && t.symbolNumber != 0xFFFF) {
					s = &found;
					readEntry(T_SYMBOLS, t.symbolNumber, s);
				} else {
					STRING_COPY(name, loadName(m.name));
					s = searchScope(1, tableHeader.globals, name, 0, 0, 0);
					if (!s && placeFlags.hasModule) {
						module = currentModule;
						s = searchScope(FIELD(allModules, module, symbols), FIELD(allModules, module, symbolCount), name, 0, 0, 0);
					}
				}
				if (!s || t.kind & MF_DYNAMIC && !(t.kind & MF_KNOWN))
					OFFSET_OF(address) = SEGMENT_OF(address) = 0;
				else {
					OFFSET_OF(address) = s->offset;
					SEGMENT_OF(address) = s->segment;
				}
			} else {
				void far *table;
				int adjust;

				SEGMENT_OF(address) = SEGMENT_OF(objectAt);
				OFFSET_OF(address) = tablePointer;
#ifndef TC101
				if (hasFarTable)
					table = (void far *)PROGRAM_LONG(address);
				else
#endif
				{
					SEGMENT_OF(table) = errnoIsIn;
					OFFSET_OF(table) = PROGRAM_WORD(address);
				}
				OFFSET_OF(table) += t.slot;
				readProgram(&address, table, sizeof(address));
				if (!farCalls()) SEGMENT_OF(address) = codeOfMain;
				targetOfThunk(address, &adjust, &address);
			}
			MEMBER(item, at.function) = address;
			continue;
		}
		if (kind == MEMBER_STATIC) {
			foundNumber = m.type;
			if (foundNumber == 0) {		/* never: such ones have been left out */
				char name[SYMBOL_ROOM];

				STRING_COPY(name, loadName(m.name));
				searchScope(1, tableHeader.globals, name, 0, 0, 0);
			}
			MEMBER(item, flags) |= CM_STATIC;
			MEMBER(item, at.symbolNumber) = foundNumber;
			continue;
		}
		MEMBER(item, at.data.offset) = OFFSET_OF(at) - OFFSET_OF(objectAt);
		MEMBER(item, at.data.bit) = bit;
		MEMBER(item, at.data.kind) = kind;
advance:
		kind &= 0x3F;
		if (kind != 0) {
			bit += kind;
			OFFSET_OF(at) += bit >> 3;
			bit &= 7;
		} else {
			OFFSET_OF(at) += sizeOfTypeNumber(m.type);
			bit = 0;
		}
	} while (!(m.flags & MEMBER_LAST));
	membersFound += membersHere;
	functionsTotal += functionsHere;
	*size = OFFSET_OF(at) - start;
	return first;
}

/* The members of CLASS, whose part of the object begins at START: first those of its base classes, from the last one on */
static classMember near * near listMembers(unsigned class, int inherited, unsigned start, unsigned _ss *size)
{
	classMember near *item;
	classMember near *own;
	unsigned i;
	unsigned n;
	unsigned parentCount;
	unsigned ownSize;
#ifdef BC30
	unsigned virtualSize;
#endif
	void far *at;
	classRecord c;
	classMember near *lists[LISTS];

#ifdef BC30
	virtualSize = 0;
#endif
	readEntry(T_CLASSES, class, &c);
#ifndef TC101
	hasFarTable = c.flags & CLASS_FAR_TABLES;
#endif
	SEGMENT_OF(at) = SEGMENT_OF(objectAt);
	OFFSET_OF(at) = start;
	parentCount = n = c.parentCount;
	if (parentCount) {
		classMember near * _ss *next;
		unsigned partSize;
		int parent;
		classMember near *part;
		unsigned place;
		unsigned _ss *seen;

		n = 0;
		next = lists;
		for (i = 0; i < parentCount; i++) {
			part = 0;
			parent = PARENT(c, i);
			if (parent < 0) {
				parent &= CLASS_NUMBER;
#ifdef BC30
				virtualSize += sizeOfClass(parent, 0);
#endif
				for (seen = seenStart; seen < seenEnd; seen++)
					if (*seen == parent) goto visited;
				if (seenEnd < seenLimit) {
					*seenEnd = parent;
					seenEnd++;
				}
				readProgram(&place, at, sizeof(place));
				part = listMembers(parent, 1, place, &partSize);
visited:
				OFFSET_OF(at) += 2;
#ifdef BC30
				if (HAS_FAR_BASES(c)) OFFSET_OF(at) += 2;
#endif
			} else {
				part = listMembers(parent, 1, i ? OFFSET_OF(at) : start, &partSize);
				OFFSET_OF(at) += partSize;
			}
			if (part && n < LISTS) {
				*next = part;
				next++;
				n++;
			}
		}
	}
	currentClass = class;
	own = listOwnMembers(c.members, inherited, start, start + c.virtualPointer, &ownSize);
#ifdef BC30
	*size = ownSize - virtualSize;
#else
	*size = ownSize;
#endif
	if (n == 0) return own;
	for (i = 1; i <= n; i++) {
		classMember near *head, near *last;

		item = head = *(classMember near * _ss *)&lists[n - i];
		if (!item) continue;
		do {
			last = item;
			item = MEMBER(item, next);
		} while (item);
		MEMBER(last, next) = own;
		own = head;
	}
	return own;
}

/* Makes the list for the item in itemBlock; OBJECT is an object of CLASS */
classMember near *listClass(unsigned class, void far *object, REGISTER_20 unsigned _ss *members, REGISTER_20 unsigned _ss *functions)
{
	classMember near *list;
	unsigned size;
	unsigned seen[SEEN];

	membersFound = 0;
	functionsTotal = 0;
	seenStart = seenEnd = seen;
	seenLimit = seen + SEEN;
	objectAt = object;
	spareMembers = 0;
	list = listMembers(class, 0, OFFSET_OF(object), &size);
	*members = membersFound;
	*functions = functionsTotal;
	return list;
}

/* how many of the item's members the window shows */
void countMembersShown(unsigned far *block, unsigned _ss *members, unsigned _ss *functions)
{
	inspectedItem near *item;
	unsigned dataCount;
	unsigned flags;
	register classMember near *m;
	register unsigned functionCount;

	item = 0;
	dataCount = functionCount = 0;
	for (m = ((inspectedItem _seg *)*block + item)->members; m; m = MEMBER_OF(block, m, next)) {
		flags = MEMBER_OF(block, m, flags);
		if (!(flags & CM_HIDDEN) && (showInherited || !(flags & CM_INHERITED)))
			if (MEMBER_OF(block, m, flags) & CM_FUNCTION) functionCount++;
			else dataCount++;
	}
	if (!showFunctions) functionCount = 0;
	*members = dataCount;
	*functions = functionCount;
}

/* Finds what line LINE of an item shows; *BASE: the name of the base class it is from, or 0. The place is only valid with ISPLACE */
memberPlace dataMemberAt(unsigned far *block, unsigned line, unsigned class, int isPlace, memberEntry _ss *to, REGISTER_20 unsigned _ss *base)
{
	inspectedItem near *item;
	memberPlace place;
	classRecord far *c;
	register classMember near *m;

	item = 0;
	m = ((inspectedItem _seg *)*block + item)->members;
	for (;;) {
		unsigned flags;

		flags = MEMBER_OF(block, m, flags);
		if ((showInherited || !(flags & CM_INHERITED)) && !(flags & CM_FUNCTION)) {
			if (line == 0) break;
			line--;
		}
		m = MEMBER_OF(block, m, next);
	}
	if (MEMBER_OF(block, m, flags) & CM_INHERITED) {
		c = readEntry(T_CLASSES, MEMBER_OF(block, m, class), 0);
		*base = c->name;
	} else
		*base = 0;
	readEntry(T_MEMBERS, MEMBER_OF(block, m, number), to);
	if (isPlace) {
		place.offset = MEMBER_OF(block, m, at.data.offset);
		place.bit = MEMBER_OF(block, m, at.data.bit);
	}
	return place;
}

/* the same for a line of the functions; gives the flags of its memberEntry */
char getMethod(unsigned far *block, REGISTER_20 unsigned line, unsigned class, int isPlace, unsigned _ss *name, void far * _ss *at,
	unsigned _ss *type, unsigned _ss *inherited)
{
	memberEntry m;
	inspectedItem near *item;
	register classMember near *p;

	item = 0;
	p = ((inspectedItem _seg *)*block + item)->members;
	for (;;) {
		unsigned flags;

		flags = MEMBER_OF(block, p, flags);
		if ((showInherited || !(flags & CM_INHERITED)) && flags & CM_FUNCTION && !(flags & CM_HIDDEN)) {
			if (line == 0) break;
			line--;
		}
		p = MEMBER_OF(block, p, next);
	}
	readEntry(T_MEMBERS, MEMBER_OF(block, p, number), &m);
	*name = m.name;
	*type = m.type;
	*inherited = MEMBER_OF(block, p, flags) & CM_INHERITED;
	if (isPlace) *at = MEMBER_OF(block, p, at.function);
	return m.flags;
}

/* The texts of line LINE of an item's functions, as getPart() */
int itemMethod(unsigned far *block, unsigned line, char near * far *name, char near * far *typeText, char near * far *valueText, signed char far *how)
{
	unsigned itsName, type;
	void far *at;
	unsigned inherited;
	char near *prefix;
	unsigned prefixLength;
	char _ss *plain;
	inspectedItem near *item;
	wholeType t;
	char text[TEXT_LINE + 2], words[TEXT_LINE + 2];

	itemBlock = block;
	item = 0;
	USE_STATE = 1;
	if (SET_JUMP(EVALUATION_JUMP_BUFFER)) return ITEM_NO_ROOM;
	itemUsed = ITEM(used);
	itemRoom = HEAPBLOCKSIZE(block);
	*how = PART_CAN_ENTER;
	objectAt = ITEM(at);
	readEntry(T_TYPES, ITEM(type), &t);
	if (typeKinds[t.id] == KIND_POINTER) {
		if (!(ITEM(flags) & IF_CONSTANT)) objectAt = whatItPointsTo(objectAt, &t);
		readEntry(T_TYPES, t.to, &t);
	}
	if (getMethod(block, line, t.to, !(ITEM(flags) & IF_CONSTANT), &itsName, &at, &type, &inherited) & MEMBER_VIRTUAL) {
		prefix = "virtual ";
		prefixLength = 8;
	} else {
		prefix = "";
		prefixLength = 0;
	}
	plain = text;
	unmangleName(loadName(itsName), plain, TEXT_LINE, 0, 0, 1);
	if (!inherited) {
		while (*plain != 0 && *plain != ':') plain++;
		if (*plain == ':') {
			plain += 2;
		} else
			plain = text;
	}
	if (ITEM(flags) & IF_CONSTANT) {
		declaration(type, words, plain, TEXT_LINE);
		*name = (char near *)reserveRoom(STRING_LENGTH(words) + prefixLength + 1);
		STRING_COPY(IN_ITEM(*name), prefix);
		STRING_APPEND(IN_ITEM(*name), words);
		*typeText = *valueText = ITEM(noText);
	} else {
		*name = (char near *)reserveRoom(STRING_LENGTH(plain) + 1);
		STRING_COPY(IN_ITEM(*name), plain);
		declaration(type, text, 0, TEXT_LINE);
		*typeText = (char near *)reserveRoom(STRING_LENGTH(text) + prefixLength + 1);
		STRING_COPY(IN_ITEM(*typeText), prefix);
		STRING_APPEND(IN_ITEM(*typeText), text);
		if (SEGMENT_OF(at) || OFFSET_OF(at)) formatInto(text, "%04X:%04X", FP_SEG(at), FP_OFF(at));
		else STRING_COPY(text, "*inline* ");
		*valueText = (char near *)reserveRoom(STRING_LENGTH(text) + 1);
		STRING_COPY(IN_ITEM(*valueText), text);
	}
	USE_STATE = 0;
	return ITEM_GOOD;
}

/* gives the compiler's class TYPE the base classes of CLASS, and them theirs */
void copyBases(unsigned class, TYPE type)
{
	unsigned i;
	TYPE base;
	classRecord c;
	register int parent;
	register unsigned offset;

	readEntry(T_CLASSES, class, &c);
	offset = 0;
	for (i = 0; i < c.parentCount; i++) {
		parent = PARENT(c, i);
		if (parent < 0) {
			parent &= CLASS_NUMBER;
			base = addBaseClass(type, parent, offset, 1);
#ifdef BC30
			sizeOfClass(parent, base);
			offset += 2;
			if (HAS_FAR_BASES(c)) offset += 2;
#else
			copyBases(parent, base);
			offset += 2;
#endif
		} else {
			base = addBaseClass(type, parent, offset, 0);
			copyBases(parent, base);
#ifdef BC30
			sizeOfClass(parent, base);
			offset += AS_CLASS(base)->own_size;
#else
			offset += sizeOfClass(parent);
#endif
		}
#ifdef BC30
		copyBases(parent, base);	/* (sic) for a base class that is not virtual the second time */
#endif
	}
}

/* Looks for memberSearchedFor among the own members of C, whose part of the object begins at START. *SIZE: its size; SIZE may be 0.
   bug (seen by running): a member without a name counts as found, so Evaluate says "No type information" for each member behind `int :4;'.
   bug (read, not run): a function that has no symbol is taken from offset 0 of DGROUP when
   there is no current module */
static int near findOwnMember(REGISTER_20 classRecord _ss *c, unsigned start, unsigned _ss *size)
{
	int found;
	unsigned member;
	unsigned bit;
	void far *at;
	memberEntry m;
	unsigned kind;
	int isFunction;

	SEGMENT_OF(at) = SEGMENT_OF(objectAt);
	OFFSET_OF(at) = start;
#ifndef TC101
	hasFarTable = c->flags & CLASS_FAR_TABLES;
#endif
	member = c->members;
	bit = 0;
	found = 0;
	do {
		readEntry(T_MEMBERS, member++, &m);
		kind = MEMBER_KIND(m);
		if (kind == MEMBER_PLACE) {
			OFFSET_OF(at) = m.name + start;
			bit = 0;
			continue;
		}
		isFunction = IS_FUNCTION(kind);
		if (m.name) {
			char name[SYMBOL_ROOM];

			switch (unmangleName(loadName(m.name), 0, 0, name, 0, 0)) {
			case 0:
			case 1:
			case 6:
				if (STRING_COMPARE(memberSearchedFor, name) == 0) break;
			case 2:
			case 3:
			case 4:
			case 5:
				goto another;
			}
		}
		if (found++) {
another:
			if (isFunction || kind == MEMBER_STATIC) continue;
			else goto advance;
		}
		foundType = m.type;
		if (isFunction) {
			void far *address;
			functionType t;

			readEntry(T_TYPES, m.type, &t);
			if (notVirtual || !(kind & MEMBER_VIRTUAL)) {
				symbol itsSymbol;
				moduleRecord near *module;
				char name[SYMBOL_ROOM];
				register symbol *s;

				if (t.symbolNumber) {
					s = &itsSymbol;
					readEntry(T_SYMBOLS, t.symbolNumber, s);
				} else {
					STRING_COPY(name, loadName(m.name));
					s = searchScope(1, tableHeader.globals, name, 0, 0, 0);
					if (!s && placeFlags.hasModule) {
						module = currentModule;
						s = searchScope(FIELD(allModules, module, symbols), FIELD(allModules, module, symbolCount), name, 0, 0, 0);
						if (!s) continue;
					}
				}
				OFFSET_OF(address) = s->offset;
				SEGMENT_OF(address) = s->segment;
			} else {
				void far *table;
				int adjust;

				SEGMENT_OF(address) = SEGMENT_OF(objectAt);
				OFFSET_OF(address) = start + c->virtualPointer;
#ifndef TC101
				if (hasFarTable)
					table = (void far *)PROGRAM_LONG(address);
				else
#endif
				{
					SEGMENT_OF(table) = errnoIsIn;
					OFFSET_OF(table) = PROGRAM_WORD(address);
				}
				OFFSET_OF(table) += t.slot;
				readProgram(&address, table, sizeof(address));
				if (!farCalls()) SEGMENT_OF(address) = codeOfMain;
				targetOfThunk(address, &adjust, &address);
			}
			foundPlace = address;
			continue;
		}
		if (kind == MEMBER_STATIC) {
			symbol far *s;

			foundNumber = m.type;
			if (foundNumber == 0) {
				char name[SYMBOL_ROOM];

				STRING_COPY(name, loadName(m.name));
				searchScope(1, tableHeader.globals, name, 0, 0, 0);
#ifdef BC30
				if (foundNumber == 0) goto advance;
#endif
			}
			s = readEntry(T_SYMBOLS, foundNumber, 0);
			OFFSET_OF(foundPlace) = s->offset;
			SEGMENT_OF(foundPlace) = s->segment;
			foundType = s->type;
			continue;
		} else
			foundPlace = at;
		foundBits.shift = bit;
		foundBits.width = kind;
advance:
		kind &= 0x3F;
		if (kind != 0) {
			bit += kind;
			OFFSET_OF(at) += bit >> 3;
			bit &= 7;
		} else {
			OFFSET_OF(at) += sizeOfTypeNumber(m.type);
			bit = 0;
		}
	} while (!(m.flags & MEMBER_LAST));
	if (size) *size = OFFSET_OF(at) - start;
	return found;
}

typedef enum { MEMBER_FOUND, NO_MEMBER, AMBIGUOUS } foundKind;

#ifdef BC30
/* the bytes of the virtual base classes that CLASS itself has (new in 3.0) */
static unsigned near sizeOfVirtualBases(unsigned class)
{
	unsigned size;
	classRecord c;
	unsigned i;
	int parent;

	readEntry(T_CLASSES, class, &c);
	size = 0;
	for (i = 0; i < c.parentCount; i++) {
		parent = PARENT(c, i);
		if (parent < 0) size += sizeOfClass(parent & CLASS_NUMBER, 0);
	}
	return size;
}
#endif

/* Looks for memberSearchedFor in CLASS and its base classes */
static foundKind near findInClass(int class, unsigned start, unsigned _ss *size)
{
	unsigned i;
	unsigned found;
	unsigned parentCount;
	unsigned partSize;
	unsigned _ss *seen;
	unsigned place;
	classRecord c, parentClass;		/* the second is only read */
	int parent;

	for (;;) {
		readEntry(T_CLASSES, class, &c);
		if (findOwnMember(&c, start, size)) return MEMBER_FOUND;
		size = 0;
		parentCount = c.parentCount;
		if (parentCount == 0) return NO_MEMBER;
		if (parentCount > 1) break;
		class = PARENT(c, 0);
		if (class < 0) break;
	}
	found = 0;
	for (i = 0; i < parentCount; i++) {
		parent = PARENT(c, i);
		readEntry(T_CLASSES, parent & CLASS_NUMBER, &parentClass);
		if (parent < 0) {
			parent &= CLASS_NUMBER;
			for (seen = seenStart; seen < seenEnd; seen++)
				if (*seen == parent) goto visited;
			if (seenEnd < seenLimit) {
				*seenEnd = parent;
				seenEnd++;
			}
			readProgram(&place, FAR_POINTER(SEGMENT_OF(objectAt), start), sizeof(place));
			switch (findInClass(parent, place, 0)) {
			case AMBIGUOUS:
				return AMBIGUOUS;
			case MEMBER_FOUND:
				if (found++) return AMBIGUOUS;
			default:
				break;
			}
visited:
			partSize = 2;
#ifdef BC30
			if (HAS_FAR_BASES(c)) partSize = 4;
#endif
		} else {
			switch (findInClass(parent, start, &partSize)) {
			case AMBIGUOUS:
				return AMBIGUOUS;
			case MEMBER_FOUND:
				if (found++) return AMBIGUOUS;
			default:
				break;
			}
#ifdef BC30
			partSize -= sizeOfVirtualBases(parent);
#endif
		}
		start += partSize;
	}
	return found ? MEMBER_FOUND : NO_MEMBER;
}

/* Finds the member NAME of an object. CLASS less than 0: -CLASS, and a virtual function is that of the class itself. Gives 0, or 1: there
   is none, 2: there are several */
int memberOfClass(register int class, char far *name, void far *object, void far * far *at, unsigned far *type, bitPlace far *bits)
{
	foundKind answer;
	unsigned seen[SEEN];

	seenStart = seenEnd = seen;
	seenLimit = seen + SEEN;
	objectAt = object;
	memberSearchedFor = name;
	notVirtual = 0;
	if (class < 0) {
		class = -class;
		notVirtual++;
	}
	answer = findInClass(class, OFFSET_OF(objectAt), 0);
	*at = foundPlace;
	*type = foundType;
	*bits = foundBits;
	return answer;
}

/* Shows the object of CLASS at AT, with its base classes. bug (seen by running): the word in the object for a virtual base class is taken
   for a distance from itself; listMembers() and findInClass() take it for the address, as it is */
void objectAsText(unsigned class, void far *at)
{
	REGISTER_20 unsigned n;
#ifndef TC101
	REGISTER_20 unsigned i;
#endif
	void far *start;
	REGISTER_101 int parent;
	void far *base;
	classRecord c;
#ifdef TC101
	unsigned i;
#endif

	start = at;
	putChar('{');
	readEntry(T_CLASSES, class, &c);
	i = c.parents;
	for (n = c.parentCount; n != 0; i++, n--) {
		parent = ((int _seg *)parentTable)[i - 1];
		if (parent < 0) {
			readProgram(&base, at, 2);
			OFFSET_OF(base) += OFFSET_OF(at);
			SEGMENT_OF(base) = SEGMENT_OF(at);
			objectAsText(parent & CLASS_NUMBER, base);
			OFFSET_OF(at) += 2;
#ifdef BC30
			if (HAS_FAR_BASES(c)) OFFSET_OF(at) += 2;
#endif
		} else {
			objectAsText(parent, at);
			OFFSET_OF(at) += shownSize;
#ifdef BC30
			OFFSET_OF(at) -= sizeOfVirtualBases(parent);
#endif
		}
		putChar(' ');
	}
	showParts(c.members, start, 0, 0);
	shownSize += OFFSET_OF(at) - OFFSET_OF(start);
	putChar('}');
}

#if !defined(TC101) && !defined(BC30)
int farTables(unsigned class)
{
	return ((classRecord far *)readEntry(T_CLASSES, class, 0))->flags & CLASS_FAR_TABLES;
}
#endif

#ifdef BC30
/* A pointer to a virtual function points to a piece of code that gets the address of the virtual table from the object and jumps to the
   function (new in 3.0). *SLOT: the function's place in the table + 1, or 0 when CODE is something else; *TABLE: where the object has the
   table's address, + 1 */
void slotOfCode(char far *code, unsigned far *slot, unsigned far *table)
{
	int instruction;
	int tableAt;
	int slotAt;

	*slot = *table = 0;
	if (PROGRAM_WORD(code) != MOV_BX_SP) return;
	code += 2;
	instruction = PROGRAM_BYTE(code);
	if (instruction == SS_PREFIX) {
		code++;
		instruction = PROGRAM_BYTE(code);
	}
	if (instruction != MOV_BX && instruction != LES_BX) return;
	code++;
	instruction = PROGRAM_BYTE(code);
	if (instruction == BX_BYTE) code++;
	else if (instruction == BX_WORD) code += 2;
	else if (instruction != BX_DIRECT) return;
	code++;
	instruction = PROGRAM_BYTE(code);
	if (instruction == ES_PREFIX) {
		code++;
		instruction = PROGRAM_BYTE(code);
	}
	if (instruction != MOV_BX && instruction != LES_BX) return;
	code++;
	instruction = PROGRAM_BYTE(code);
	code++;
	if (instruction == BX_BYTE) {
		tableAt = PROGRAM_BYTE(code);
		code++;
	} else if (instruction == BX_WORD) {
		tableAt = PROGRAM_WORD(code);
		code += 2;
	} else if (instruction == BX_DIRECT)
		tableAt = 0;
	else
		return;
	instruction = PROGRAM_BYTE(code);
	if (instruction == ES_PREFIX) {
		code++;
		instruction = PROGRAM_BYTE(code);
	}
	if (instruction != GROUP_FF) return;
	code++;
	instruction = PROGRAM_BYTE(code);
	code++;
	if (instruction == JMP_BYTE || instruction == JMPF_BYTE) slotAt = PROGRAM_BYTE(code);
	else if (instruction == JMP_WORD || instruction == JMPF_WORD) slotAt = PROGRAM_WORD(code);
	else if (instruction == JMP_DIRECT || instruction == JMPF_DIRECT) slotAt = 0;
	else return;
	*slot = slotAt + 1;
	*table = tableAt + 1;
}

/* Looks among the own members of C for what `pointedMember' points to: foundMember, or 0; gives the size of the class */
static int near findPointedAmongOwn(classRecord _ss *c, unsigned start)
{
	unsigned at;
	unsigned bit;
	memberEntry m;
	unsigned member;
	symbol far *s;
	moduleRecord near *module;
	unsigned kind;
	functionType t;
	char name[SYMBOL_ROOM];

	at = start;
	bit = 0;
	member = c->members;
	do {
		readEntry(T_MEMBERS, member++, &m);
		kind = MEMBER_KIND(m);
		if (kind == MEMBER_PLACE) {
			at = m.name + start;
			bit = 0;
			continue;
		}
		if (IS_FUNCTION(kind)) {
			if (!pointsToFunction) continue;
			if (pointedMember.base) continue;
			readEntry(T_TYPES, m.type, &t);
			if (!(kind & MEMBER_VIRTUAL)) {
				if (pointedSlot) continue;
				if (t.symbolNumber)
					s = readEntry(T_SYMBOLS, t.symbolNumber, 0);
				else {
					STRING_COPY(name, loadName(m.name));
					s = searchScope(1, tableHeader.globals, name, 0, 0, 0);
					if (OFFSET_OF(s) == 0 && placeFlags.hasModule) {
						module = currentModule;
						s = searchScope(FIELD(allModules, module, symbols), FIELD(allModules, module, symbolCount), name, 0, 0, 0);
						if (OFFSET_OF(s) == 0) continue;
					}
				}
				if (s->offset == OFFSET_OF(pointedFunction) && s->segment == SEGMENT_OF(pointedFunction)) {
					foundMember = member - 1;
					return 0;
				}
			} else {
				if (!pointedSlot) continue;
				if (start != pointedMember.offset) continue;
				if (c->virtualPointer != pointedTable - 1) continue;
				if (pointedSlot - 1 != t.slot) continue;
				foundMember = member - 1;
				return 0;
			}
		} else if (kind != MEMBER_STATIC) {
			if (!pointsToFunction && bit == 0 && !pointedMember.base && at + 1 == pointedMember.offset) {
				foundMember = member - 1;
				return 0;
			}
			kind &= 0x3F;
			if (kind != 0) {
				bit += kind;
				at += bit >> 3;
				bit &= 7;
			} else {
				at += sizeOfTypeNumber(m.type);
				bit = 0;
			}
		}
	} while (!(m.flags & MEMBER_LAST));
	foundMember = 0;
	return at - start;
}

/* the same in CLASS and all its base classes; the member's number, or 0, and foundInClass */
static unsigned near findPointed(unsigned class, unsigned start)
{
	unsigned i;
	unsigned size;
	int parent;
	classRecord c, parentClass;		/* the second is only read */
	unsigned found;

	readEntry(T_CLASSES, class, &c);
	size = findPointedAmongOwn(&c, start);
	if (foundMember) {
		foundInClass = class;
		return foundMember;
	}
	for (i = 0; i < c.parentCount; i++) {
		parent = PARENT(c, i);
		readEntry(T_CLASSES, parent & CLASS_NUMBER, &parentClass);
		if (parent < 0) {
			if (pointedMember.base && start + 1 == pointedMember.base) {
				pointedMember.base = 0;
				found = findPointed(parent & CLASS_NUMBER, 0);
				pointedMember.base = start + 1;
				if (found) return found;
			}
			partOfObject = 2;
			if (HAS_FAR_BASES(c)) partOfObject = 4;
		} else {
			found = findPointed(parent, start);
			if (found) return found;
		}
		start += partOfObject;
	}
	partOfObject = start + size;
	return 0;
}

/* Shows the pointer to a member at AT as "&class::member", or as numbers */
void memberPointerAsText(void far *at, unsigned type)
{
	memberPointerKind represents;
	wholeType far *to;
	memberEntry far *m;
	classRecord far *c;
	wholeType t;
	char text[TEXT_LINE + 2], name[SYMBOL_ROOM];
	unsigned member;

	readEntry(T_TYPES, type, &t);
	represents = t.info & 7;
	to = readEntry(T_TYPES, t.to, 0);
	pointsToFunction = 0;
	if (to->id == TID_FUNCTION || to->id == TID_SPECIAL) {
		pointsToFunction = 1;
		readProgram(&pointedFunction, at, sizeof(pointedFunction));
		if (((functionType far *)to)->call < FAR_CALL) {
			if (OFFSET_OF(pointedFunction) == 0) {
				putText("NULL");
				return;
			}
			SEGMENT_OF(pointedFunction) = codeOfMain;
			isNear = 1;
			OFFSET_OF(at) += 2;
		} else {
			if (pointedFunction == 0) {
				putText("NULL");
				return;
			}
			isNear = 0;
			OFFSET_OF(at) += 4;
		}
		slotOfCode(pointedFunction, &pointedSlot, &pointedTable);
	}
	readProgram(&pointedMember, at, sizeof(pointedMember));
	if (!pointsToFunction && pointedMember.offset == 0) {
		putText("NULL");
		return;
	}
	if (represents < MP_ANY_BASE) {
		if (represents < MP_MORE_BASES) pointedMember.offset = 0;
		pointedMember.base = 0;
	}
	member = findPointed(t.more[0], 0);
	if (member) {
		putText("&");
		m = readEntry(T_MEMBERS, member, 0);
		c = readEntry(T_CLASSES, foundInClass, 0);
		if (!unmangleName(loadName(m->name), text, TEXT_LINE, 0, 0, 1)) {
			STRING_COPY(name, loadName(c->name));
			putText(name);
			putText("::");
		}
		putText(text);
		return;
	}
	putText("{");
	if (pointsToFunction) {
		putText("&");
		if (SEGMENT_OF(pointedFunction) == codeOfMain) putText("CS");
		else showDigits(SEGMENT_OF(pointedFunction), 4);
		putText(":");
		showDigits(OFFSET_OF(pointedFunction), 4);
		if (represents == MP_ONE_BASE) goto shown;
		putText(",");
	}
	putUnsigned(pointedMember.offset);
	if (represents == MP_ANY_BASE) {
		putText(",");
		putUnsigned(pointedMember.base);
	}
shown:
	putText("}");
}
#else
/* Looks among the own members of C for what `pointedMember' points to: foundMember, or 0; gives the size of the class */
static int near findPointedAmongOwn(classRecord _ss *c, REGISTER_20 unsigned at)
{
	unsigned start;
	unsigned bit;
	memberEntry m;
	unsigned member;
	symbol far *s;
	void far *address;
	moduleRecord near *module;
	register unsigned kind;
	functionType t;
	char name[SYMBOL_ROOM];

	start = at;
	bit = 0;
	member = c->members;
	do {
		readEntry(T_MEMBERS, member++, &m);
		kind = MEMBER_KIND(m);
		if (kind == MEMBER_PLACE) {
			at = m.name + start;
			bit = 0;
			continue;
		}
		if (IS_FUNCTION(kind)) {
			if (!pointsToFunction) continue;
			readEntry(T_TYPES, m.type, &t);
			if (!(kind & MEMBER_VIRTUAL)) {
				if (pointedMember.slot) continue;
				if (t.symbolNumber)
					s = readEntry(T_SYMBOLS, t.symbolNumber, 0);
				else {
					STRING_COPY(name, loadName(m.name));
					s = searchScope(1, tableHeader.globals, name, 0, 0, 0);
					if (OFFSET_OF(s) == 0 && placeFlags.hasModule) {
						module = currentModule;
						s = searchScope(FIELD(allModules, module, symbols), FIELD(allModules, module, symbolCount), name, 0, 0, 0);
						if (OFFSET_OF(s) == 0) continue;
					}
				}
				OFFSET_OF(address) = s->offset;
				SEGMENT_OF(address) = s->segment;
				if (OFFSET_OF(pointedMember.function) == OFFSET_OF(address)
					&& (isNear || SEGMENT_OF(pointedMember.function) == SEGMENT_OF(address))) {
					foundMember = member - 1;
					return 0;
				}
			} else {
				if (!pointedMember.slot) continue;
				if (start + c->virtualPointer != OFFSET_OF(pointedMember.function) + pointedMember.offset) continue;
				if (pointedMember.slot - 1 != t.slot) continue;
				foundMember = member - 1;
				return 0;
			}
		} else if (kind != MEMBER_STATIC) {
			if (!pointsToFunction && bit == 0 && at == pointedMember.offset) {
				foundMember = member - 1;
				return 0;
			}
			kind &= 0x3F;
			if (kind != 0) {
				bit += kind;
				at += bit >> 3;
				bit &= 7;
			} else {
				at += sizeOfTypeNumber(m.type);
				bit = 0;
			}
		}
	} while (!(m.flags & MEMBER_LAST));
	foundMember = 0;
	return at - start;
}

/* the same in CLASS and its base classes, but not in theirs; the member's number, or 0, and foundInClass */
static unsigned near findPointed(unsigned class, REGISTER_20 unsigned start)
{
	int parent;
	unsigned size;
	classRecord c, parentClass;
	register unsigned i;

	readEntry(T_CLASSES, class, &c);
	findPointedAmongOwn(&c, 0);
	if (foundMember) {
		foundInClass = class;
		return foundMember;
	}
	for (i = 0; i < c.parentCount; i++) {
		parent = PARENT(c, i);
		readEntry(T_CLASSES, parent & CLASS_NUMBER, &parentClass);
		if (parent < 0)
			size = 2;
		else {
			size = findPointedAmongOwn(&parentClass, start);
			if (foundMember) {
				foundInClass = parent;
				return foundMember;
			}
		}
		start += size;
	}
	return 0;
}

/* Shows the pointer to a member at AT as "&class::member", or as numbers */
void memberPointerAsText(void far *at, unsigned type)
{
	wholeType far *to;
	memberEntry far *m;
	classRecord far *c;
	wholeType t;
	char text[TEXT_LINE + 2], name[SYMBOL_ROOM];
	register unsigned member;

	readProgram(&pointedMember, at, sizeof(pointedMember));
	readEntry(T_TYPES, type, &t);
	to = readEntry(T_TYPES, t.to, 0);
	if (to->id == TID_FUNCTION || to->id == TID_SPECIAL) {
		pointsToFunction = 1;
		isNear = ((typeRecord far *)to)->info < FAR_CALL;
	} else {
		pointsToFunction = 0;
		pointedMember.offset--;
	}
	member = findPointed(t.more[0], 0);
	if (member) {
		putText("&");
		m = readEntry(T_MEMBERS, member, 0);
		if (m->flags == MEMBER_STATIC) {	/* never: findPointed() does not find those */
			unmangleName(loadName(m->name), text, TEXT_LINE, 0, 0, 0);
			putText(text);
		} else {
			c = readEntry(T_CLASSES, foundInClass, 0);
			if (!unmangleName(loadName(m->name), text, TEXT_LINE, 0, 0, 1)) {
				STRING_COPY(name, loadName(c->name));
				putText(name);
				putText("::");
			}
			putText(text);
		}
	} else {
		putText("{");
		if (pointsToFunction) {
			showDigits(pointedMember.offset, 4);
			putText(",");
			showDigits(pointedMember.slot, 4);
			putText(",{");
			if (!isNear) {
				showDigits(SEGMENT_OF(pointedMember.function), 4);
				putText(":");
			}
			showDigits(OFFSET_OF(pointedMember.function), 4);
			putText(",");
			showDigits(OFFSET_OF(pointedMember.function), 4);
			putText("}");
		} else
			putUnsigned(pointedMember.offset);
		putText("}");
	}
}
#endif
