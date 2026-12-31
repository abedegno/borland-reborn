/* target: ovr114 */
/* tprof: ovr092 */
/* tdw: seg032_0000 */
/* td286: seg109_0001 */
/* td286 part: 0001-258B */
/* td286 bc30: seg116_000E */
/* td286 bc30 part: 000E-2B4B */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr118 ovr120 */
/* tprof bc30: seg016 */
/* tdw bc30: seg041_0000 */
/* tprofw bc30: seg016_0000 */
/* CLASSES.C: classes of C++ and objects of Turbo Pascal: their parents, members and virtual tables. The list of a class and its
   parents comes from allParents(), the values of members from valueOfMember(), the lines of an Inspector or class window from
   listClass(), and a member by its name from findClassMember() and staticInClass().

   A walk through an object goes from the first parent to the class itself. offsetOfBase and the lists basesSeen and virtualList
   keep where it is; they are made anew for each walk (VIRTBASE.C) */
#include "PRIVATE.H"
#include "ASK.H"
#include "UNMANGLE.H"
#ifdef BC30
#include "NAMEHASH.H"
#endif
#include "EXPR.H"
#include "OVERLAYS.H"
#include "TEXTS.H"

/* variables that the headers declare */
#if defined(BC30) && !defined(TD286)
#ifndef PROFILER
static char memoryRemains;	/* 0 when a list had to stay incomplete */
static int classListed;		/* the class that listClass() was asked for last; only set */
#endif
PRIVATE unsigned offsetOfBase;	/* where the part of the object for the parent begins that is looked at */
PRIVATE list *virtualList;	/* a virtualParent for each of basesSeen */
PRIVATE list *basesSeen;	/* the virtual parents that were visited */
list *knownVirtuals;		/* the names of the virtual functions that have a slot already */
static list *classesFound;	/* the classes that have the name */
#ifndef PROFILER
static list *classesDone;	/* those whose values textOfObject() is writing: an object can have static members of its own class */
#endif
char anyVirtuals;		/* the walk came to a virtual parent */
#else
#ifndef PROFILER
static char memoryRemains;	/* 0 when a list had to stay incomplete */
#endif
PRIVATE unsigned offsetOfBase;
list *knownVirtuals;
#ifndef PROFILER
#ifdef BC30
char anyVirtuals;		/* the walk came to a virtual parent */
static list *classesDone;	/* those whose values textOfObject() is writing: an object can have static members of its own class */
#endif
static int classListed;		/* the class that listClass() was asked for last; only set */
#endif
PRIVATE list *basesSeen;
static list *classesFound;	/* the classes that have the name */
PRIVATE list *virtualList;
#endif
int selfOffset, searchKind, charsToCompare;
unsigned staticsOfProgram;
int namedClass, mayShowList;
list *matchingNames;

char showInherited = 1;
char membersToo = 0;
#ifndef PROFILER
/* the texts of VIRTBASE.C are here too: they lie between those of this file, and at an odd address */
#ifdef BC30				/* they are in the order in which the functions use them */
#ifndef TD286					/* TD286.EXE has no code for dynamic methods */
#define dynamicText		"DYNAMIC "
#endif
#define widthFormat		"%d"
#define widthBehind		" : %d"
#define constructorText		"CONSTRUCTOR "
#define destructorText		"DESTRUCTOR "
#define farPointerFormat	"{%x, %x, %x:%x}"
#define pointerFormat		"{%x, %x, %x}"
#define offsetFormat		"%X"
#else
char widthFormat[] = "%d";
char widthBehind[] = " : %d";
char farPointerFormat[] = "{%x, %x, %x:%x}";
char pointerFormat[] = "{%x, %x, %x}";
char offsetFormat[] = "%X";
#ifndef TD286					/* TD286.EXE has no code for dynamic methods */
char dynamicText[] = "DYNAMIC ";
#endif
char constructorText[] = "CONSTRUCTOR ";
char destructorText[] = "DESTRUCTOR ";
#endif
#endif

/* the records of the class tables by their numbers. The first two give 0 when there is none with that number */
scopeClasses far * far pascal scopeClassesAtNumber(unsigned number)
{
	return number <= debugExtra.scopeClasses ? recordAt(number, T_SCOPE_CLASSES) : 0;
}

moduleClasses far * far pascal moduleClassExtent(unsigned number)
{
	return number <= debugExtra.moduleClasses ? recordAt(number, T_MODULE_CLASSES) : 0;
}

classRecord far * far pascal classRecordAt(int number)
{
	return recordAt(number & CLASS_NUMBER, T_CLASSES);
}

unsigned far * far pascal getParentClassFromTable(unsigned number)
{
	return recordAt(number, T_PARENTS);
}

#ifndef PROFILER
/* the size of the object at AT, whose type is TYPE. In Turbo Pascal it may be an object of a descendant: then the size comes
   from its virtual table, which begins with the size and the same negated; 0 when that is not so */
int far pascal trueSize(int type, address *at)
{
	typeRecord far *t;
	int size;
	unsigned pointer;

	t = typeNumbered(type);
	size = t->size;
	pointer = classRecordAt(t->to)->virtualPointer;
	if (symbolTable->units && pointer != NO_POINTER) {
		address a;

		a = *at;
		a.offset += pointer;
		a.offset = readWord(&a);
		a.segment = staticsOfProgram;
		size = readWord(&a);
		a.offset += 2;
		if (~readWord(&a) + 1 != size)
			size = 0;
	}
	return size;
}

/* put the address of the virtual table of OBJECT, whose class is C or not known (0), into TABLE; 0:0 when it does not look like
   one */
static void far pascal findTable(classRecord far *c, address *object, address *table)
{
	address a;
#ifndef TD286
#ifdef BC30
	int size;
	int negative;
	address start;
#else
	int size;
	address start;
	int negative;
#endif
#endif

	a = *object;
	table->segment = staticsOfProgram;
	if (c) {
		a.offset += c->virtualPointer;
		table->offset = readWord(&a);
#ifdef TD286					/* TD286.EXE does not ask for the version of the table, nor look at the two sizes */
#ifdef BC30
		if (headerOfSymbols.version <= VERSION_3_00)
			table->offset += TABLE_OFFSET(c);
		else
			table->offset += TABLE_OFFSET_31(c);
#else
		table->offset += TABLE_OFFSET(c);
#endif
#else
		if (!symbolTable->units || headerOfSymbols.version < VERSION_3_00) {
#ifdef BC30
			if (headerOfSymbols.version <= VERSION_3_00)
				table->offset += TABLE_OFFSET(c);
			else
				table->offset += TABLE_OFFSET_31(c);
#else
			table->offset += TABLE_OFFSET(c);
#endif
		} else {
			start = *table;
			size = readWord(&start);
			start.offset += 2;
			negative = readWord(&start);
			if (!size || !negative || size + negative) {
				table->offset = table->segment = 0;
				return;
			}
		}
#endif
		if (c->info & CI_FAR_TABLE) {
			a.offset += 2;
			table->segment = readWord(&a);
		}
	} else
		table->offset = readWord(&a);
}
#endif

/* the number of the class that is the type TYPE */
int far pascal classByType(int type)
{
	return typeNumbered(type)->to;
}

/* add the parents of CLASS and theirs to L. A virtual parent that is in it already moves to the end */
static void near pascal addParents(int class, list *l)
{
	classRecord far *c;
	unsigned n;
	int count;

	c = classRecordAt(class);
	count = c->parentCount;
	n = c->parents + count;
	if (count)
		while (count--) {
			unsigned far *parent;

			parent = getParentClassFromTable(--n);
			if ((*parent & VIRTUAL_PARENT) && findItem(l, (void *)*parent))
				removeItem(l, (void *)*parent);
			if (!addItem(l, (void *)*parent))
				break;
			addParents(*parent, l);
		}
}

/* a new list of the numbers of CLASS, which is the first, and all its parents */
list * far pascal allParents(int class)
{
	list *l;

	if ((l = newList(0)) != 0 && addItem(l, (void *)class))
		addParents(class, l);
	return l;
}

/* the number of the first member of the class that comes as number N in L */
static int near pascal membersOfNth(list *l, int n)
{
	return classRecordAt((int)listItem(l, n))->members;
}

#ifndef PROFILER
/* put the values in the object at AT into TO, as { 1, 2 } or, in Pascal, ( 1, 2 ). In C++ only the class's own, without those of
   its parents */
void far pascal textOfObject(address *at, int type, char *to)
{
	int n;
	int fits = 1;
	int isPascal = language == LANGUAGE_PASCAL;
	int class;
	unsigned pointer;
	unsigned start;
	char text[NAME_SIZE];
	list *l;

	start = at->offset;
#ifdef BC30
	l = allParents(class = classByType(type));
	if (!classesDone)
		classesDone = newList(1);
#else
	class = classByType(type);
	l = allParents(class);
#endif
	pointer = classRecordAt(class)->virtualPointer;
	strcpy(to, openObject[isPascal]);
#ifdef BC30
	if (!findItem(classesDone, (void *)class)) {
	addItem(classesDone, (void *)class);
#endif
	for (n = listCount(l); n >= 1 && fits; n--) {
		int members;

		if (headerOfSymbols.flags & DF_CPP)
			n = 1;
		else if (at->offset - start == pointer)
			at->offset += 2;
		members = classRecordAt((int)listItem(l, n))->members;
		if (members) {
			char *end;

			end = to + strlen(to);
			fits = memberValues(members, text, to, at, start, 0);
			if (n > 1 && *end)
				strcat(to, commaText);
		}
	}
#ifdef BC30
	if (listItem(classesDone, 1) == (void *)class) {
		disposeList(classesDone);
		classesDone = 0;
	} else
		removeItem(classesDone, (void *)class);
	}
#endif
	if (fits) {
		char *last;

		last = to + strlen(to) - 1;
		if (*last != ',')
			last++;
		strcpy(last, closeObject[isPascal]);
	}
	disposeList(l);
}

/* put the name of the Nth member of the class TYPE into TO, those of the parents first. WHICH in this and the next functions
   tells which members count: ANY_MEMBER, WANT_DATA or WANT_FUNCTIONS */
void far pascal putNameText(int type, char *to, int n, int which)
{
	int class;
	int i;
	list *l;

	class = classByType(type);
	l = allParents(class);
	if ((i = listCount(l)) != 0) {
		if (!showInherited)
			i = 1;
		for (; i >= 1; i--)
			if ((n = putNthMemberName(membersOfNth(l, i), to, n, which)) == 0)
				break;
	}
	disposeList(l);
}

/* how many members a class has, with those of its parents if showInherited */
int far pascal countAllWithParents(int class, int which)
{
	int count = 0;
	int i;
	list *l;

	l = allParents(class);
	if ((i = listCount(l)) != 0) {
		if (!showInherited)
			i = 1;
		for (; i >= 1; i--)
			count += countMembersFrom(membersOfNth(l, i), which);
	}
	disposeList(l);
	return count;
}

/* the same for the type of a class */
int far pascal countMembers(int type, int which)
{
	return countAllWithParents(classByType(type), which);
}
#endif

#if defined(TDW) || defined(TD286)
#define BASE_PART	1
#include "VIRTBASE.C"
#undef BASE_PART
#endif

/* where a function or a static member is, into TO; 0:0 when it is not known */
void far pascal placeStaticMember(member far *m, address *to)
{
	functionType far *f = 0;
	int name;
	int n;

	n = m->value;
	name = m->name;
	to->offset = to->segment = 0;
	if (has(m->bits, MB_STATIC) || (n && (n = (f = (functionType far *)typeNumbered(n))->symbol) != 0))
		symbolPlace(symbolEntryAt(n), to);
	else if (f) {
		n = typeNumbered(f->class)->to;
		if ((n = moduleOfClass(n)) != 0) {
			charsToCompare = 0;
			nameText(name, spelledName);
			membersToo = 1;
			symbolNamedInModule(to, spelledName, n, 0, 0);
			membersToo = 0;
		}
	}
}

/* 1 when BITS are those of a member function, static or not */
static int far isFunction(int bits)
{
	return has(bits, MB_FUNCTION) || has(bits, MB_STATIC_FUNCTION);
}

#ifndef PROFILER
/* put the address of a function or static member into AT, which has that of the object for a virtual one; 0 for others */
static int near pascal goToMember(int number, int class, int slot, address *at)
{
	member far *m;
	int bits;

	bits = (m = memberAt(number))->bits;
	selfOffset = 0;
	if (has(bits, MB_VIRTUAL)) {
#ifdef TD286					/* nor here */
		if (symbolTable->units)
#else
		if (symbolTable->units && headerOfSymbols.version < VERSION_3_00)
#endif
			findAddressInVirtualTable(class, at, slot, 0);
		else {
#ifdef BC30
#ifdef TD286
			functionType far *f;
			int type;
#else
			int type;
			functionType far *f;
#endif

			type = m->value;
			f = (functionType far *)typeNumbered(type);
			findAddressInVirtualTable(class, at, f->slot, type);
#else
			functionType far *f;

			f = (functionType far *)typeNumbered(m->value);
			findAddressInVirtualTable(class, at, f->slot, m->value);
#endif
		}
	} else if (isFunction(bits) || has(bits, MB_STATIC))
		placeStaticMember(m, at);
	else
		return 0;
	return 1;
}

#define NO_MEMBER	0x7FFF		/* as N: only go through all members */

/* the type of member N, counted from 2 on, of the object at AT, which is moved on to it. TO, when there is one, gets its
   value, and WHERE is set for a bit field, whose mask goes into MASK.
   bug (read, not run): WIDTH has no value when the member is a function or static: nthMember() sets it for data only */
int far pascal valueOfMember(address *at, int class, int n, char *to, char *where, unsigned *mask, int which)
{
	unsigned total = 0;
	int slot;
	unsigned bit = 0;
	int width;
	unsigned i;
	list *l;
	int type;
	unsigned pointer;

	l = allParents(class);
	type = 0;
	pointer = classRecordAt(class)->virtualPointer;
	if (to)
		*to = 0;
	n--;
	for (i = listCount(l); i >= 1; i--) {
		int members;
		unsigned offset;

		members = classRecordAt((int)listItem(l, i))->members;
		offset = 0;
		if (members) {
			if (total == pointer && !(headerOfSymbols.flags & DF_CPP))
				total += 2;
			if (!showInherited && i != 1) {
				int saved;

				saved = n;
				n = NO_MEMBER;
				nthMember(members, &n, &offset, &slot, &bit, &width, which);
				n = saved;
				foundMember = 0;
			} else
				type = nthMember(members, &n, &offset, &slot, &bit, &width, which);
			total += offset;
			if (foundMember) {
				if (!goToMember(foundMember, class, slot, at))
					at->offset += total;
				if (width) {
					*where = AT_BITS;
					if (mask)
						bitFieldMask(width, bit, mask);
					if (to)
						sprintf(to, widthFormat, readBitField(width, bit, at, type));
				} else if (to)
					valueText(type, to, at, AT_MEMORY);
				break;
			}
		}
	}
	disposeList(l);
	return type;
}

/* the same for the type of a class */
int far pascal getNthMember(address *at, int type, int n, char *to, char *where, unsigned *mask,
	int which)
{
	return valueOfMember(at, classByType(type), n, to, where, mask, which);
}

#ifndef TD286					/* TD286.EXE has no code for dynamic methods */
/* look for the number WANTED among COUNT words from A on; TO gets the far address that belongs to it, from ADDRESSES,
   and the result is 0. Otherwise it is PARENT */
static int near pascal searchDynamic(address *to, address *a, unsigned addresses, unsigned count,
	int wanted, int parent)
{
	unsigned i;

	for (i = 0; i < count; i++, a->offset += 2, addresses += 4)
		if (readWord(a) == wanted) {
			a->offset = addresses;
			readBlock(to, a, sizeof(address));
			return 0;
		}
	return parent;
}

/* the same in the table of dynamic functions TABLE. The result is the table of the parent, when WANTED is not there */
static int near pascal findDynamic(address *table, address *to, int wanted)
{
	address a;
	struct {
		int parent;		/* the offset of the parent's table, or 0 */
		int cache[2];		/* where the program's own search keeps what it found last; not used here */
		int count;
	} head;

	a = *table;
	readBlock(&head, table, sizeof(head));
	a.offset += sizeof(head);
	return searchDynamic(to, &a, a.offset + head.count * 2, head.count, wanted, head.parent);
}

/* is TYPE that of a dynamic method of Turbo Pascal for Windows? */
static int far isDynamic(int type)
{
	functionType far *f;

	if (type) {
		f = (functionType far *)typeNumbered(type);
		return f->id == TID_SPECIAL && (f->kind & MF_DYNAMIC);
	}
	return 0;
}
#endif

/* AT is the address of an object: change it to that of its virtual function in SLOT, or of the one with that number when it is
   dynamic. TYPE is the type of the function */
void far pascal findAddressInVirtualTable(int class, address *at, unsigned slot, int type)
{
	address table;

	findTable(class ? classRecordAt(class) : 0, at, &table);
	if (symbolTable->units) {
#ifndef TD286
		if (!table.offset && !table.segment)
			return;
		if (isDynamic(type)) {
			table.offset += 4;		/* behind the two sizes: the offset of the table of dynamic functions */
			table.offset = readWord(&table);
			at->segment = at->offset = 0;
			while (table.offset)
				table.offset = findDynamic(&table, at, slot);
		} else
#endif
		{
			table.offset += slot;
			readBlock(at, &table, sizeof(address));
		}
	} else {
		table.offset += slot;
		if ((typeNumbered(type)->info & CONVENTION) <= NEAR_PASCAL) {
			unsigned offset;

			readBlock(&offset, &table, sizeof(offset));
			at->offset = offset;
			at->segment = programAt.segment;
		} else {
			address function;

			readBlock(&function, &table, sizeof(function));
			at->offset = function.offset;
			at->segment = function.segment;
		}
		passThunk(at, &selfOffset);
	}
	if (withOverlays)
		behindStub(at, 4);
}
#endif

/* the code of a thunk */
#define MOV_BX_SP	0xDC8B
#define SS_PREFIX	0x36
#define BYTE_VALUE	2		/* a bit in the first byte of "add word ptr [bx+n], value": VALUE has one byte */
#define JMP_NEAR	0xE9
#define JMP_FAR		0xEA

#ifndef PROFILER
/* a thunk of C++ adds something to `this` on the stack and jumps to the function. If one is at AT, go on to the function,
   and put into ADDED what is added. 0 when there is none */
int far pascal passThunk(address *at, int *added)
{
	address a;
	unsigned target;
	int value;
	int code;

	a = *at;
	if (readWord(&a) != MOV_BX_SP)
		return 0;
	a.offset += 2;
	if (readByte(&a) == SS_PREFIX)
		a.offset++;
	code = readWord(&a);
	a.offset += 2;
	if (code < 0)			/* a word to add to BX, and not a byte */
		a.offset++;
	a.offset++;
	if (code & BYTE_VALUE)
		value = readByte(&a);
	else {
		value = readWord(&a);
		a.offset++;
	}
	a.offset++;
	code = (unsigned char)readByte(&a);
	a.offset++;
	target = readWord(&a);
	if (code == JMP_NEAR)
		target += a.offset + 2;
	else if (code == JMP_FAR) {
		a.offset += 2;
		at->segment = readWord(&a);
	} else
		return 0;
	at->offset = target;
	*added = value;
	return 1;
}

/* the bytes that a function of TYPE takes in a virtual table */
int far pascal vtableSlotSize(int type)
{
	int size;

	if (symbolTable->units)
		size = 4;
	else if ((typeNumbered(type)->info & CONVENTION) <= NEAR_PASCAL)
		size = 2;
	else
		size = 4;
	return size;
}

#ifndef BC30					/* see memberNameWithClass() */
/* the name of CLASS with :: behind it, or . in Pascal */
void far pascal startClassPrefix(int class, char *to)
{
	classNameTo(class, to);
	strcat(to, language == LANGUAGE_PASCAL ? dotText : colonsText);
}
#endif
#endif

/* the type of the member M. A static one has it in its symbol; a member without a type gets that of the global symbol with
   its name */
#ifdef BC30
int far pascal typeOfMember(member far *m)
{
	int type;

	type = m->value;
	if (!type) {
#ifndef TD286
		int page;
		int *p;
		int count;
		char name[NAME_SIZE];
		symbol far *s;
#else
		symbol far *s;
		int *p;
		int count;
		int page;
		char name[NAME_SIZE];
#endif
		list *symbols;

		page = holdPageOrMark();
		symbols = newList(1);
		charsToCompare = 1;
		nameText(m->name, scratch);
		strcpy(name, scratch);
		cutParameters(scratch);
		if (symbolsNamed(scratch, symbols)) {
			p = (int *)symbols->items;
			count = symbols->count;
			while (count--) {
				s = symbolEntryAt(*p++);
				nameText(s->name, spelledName);
				if (!strcmp(spelledName, name)) {
					type = s->type;
					break;
				}
			}
		}
		disposeList(symbols);
		switchToPage(page);
	} else if (has(m->bits, MB_STATIC))
		return symbolEntryAt(type)->type;
	return type;
}
#else
int far pascal typeOfMember(member far *m)
{
	address unused;
	int type;
	int page;

	type = m->value;
	if (!type) {
		page = holdPageOrMark();
		charsToCompare = 0;
		nameText(m->name, spelledName);
		type = findGlobalSymbolNamed(&unused, spelledName, 0);
		switchToPage(page);
	} else if (has(m->bits, MB_STATIC))
		return symbolEntryAt(type)->type;
	return type;
}
#endif

#ifndef PROFILER
/* the line of a pane for number N in L, a list of listObjectMembersInProgram(); its address goes into TO.
   bug (read, not run): the width for readBitField() still has LAST_MEMBER in it, and the type is that of the object. So the
   last member of a class is shown with all bits from its first one on, when it is a bit field */
char * far pascal formatLineInPane(window *w, address *to, list *l, int n, int type, int which)
{
	char name[NAME_SIZE];
	unsigned bit = 0;
	member far *m;
	classMember *e;
	int bits;

	e = listItem(l, n);
	*to = e->at;
	bit = e->bit;
	*name = 0;
#ifdef BC30
	memberNameWithClass(classByType(typePointerClass(type)) != e->class ? e->class : 0, e->number, name, 0);
#else
	if (classByType(typePointerClass(type)) != e->class)
		startClassPrefix(e->class, name);
	readableNameOfMemberInto(e->number, name + strlen(name));
#endif
	m = memberAt(e->number);
	bits = m->bits;
	if (which == WANT_DATA && !(bits & IS_FLAGGED) && (bits = bits & WIDTH_MASK) != 0) {
		unsigned mask;

		mask = 0;
		sprintf(name + strlen(name), widthBehind, bits);
		bitFieldMask(bits, bit, &mask);
		sprintf(scratch, widthFormat, readBitField(m->bits, bit, to, type));
	} else
		valueText(typeOfMember(m), scratch, to, AT_MEMORY);
	return paneText(w, name, scratch);
}

/* how many member functions the class has that TYPE is or points to */
int far pascal countFunctions(int type)
{
	return countMembers(typePointerClass(type), WANT_FUNCTIONS);
}

/* what TYPE points to, or TYPE itself when it is no pointer */
int far pascal typePointerClass(int type)
{
	typeRecord far *t = 0;

	return classAndRecord(type, &t) == TC_POINTER ? t->to : type;
}
#endif

/* put the name of CLASS into TO */
#ifdef BC30
void far pascal storedClassName(int class, char *to)	/* as the symbol table has it: that of a template class is mangled */
{
	nameText(classRecordAt(class)->name, to);
}

void far pascal classNameTo(int class, char *to)
{
	char copy[NAME_SIZE];

	storedClassName(class, to);
	if (*to == '@') {
		strcpy(copy, to);
		readableName(copy, to, NAME_SIZE - 1, 0, 0, NAME_OF_CLASS);
	}
}
#else
void far pascal classNameTo(int class, char *to)
{
	nameText(classRecordAt(class)->name, to);
}
#endif

/* the class with NAME among COUNT from FIRST on, or 0 */
static int near pascal classAmong(int first, int count, char *name)
{
	while (count--) {
		storedClassName(first, spelledName);
		if (!strcmp(name, spelledName))
			return first;
		first++;
	}
	return 0;
}

/* the class with NAME that belongs to a scope, or 0 */
int far pascal searchForClassNamedInScope(int scope, char *name)
{
	scopeClasses far *s;

	if ((s = scopeClassesAtNumber(scope)) != 0)
		return classAmong(s->classes, s->count, name);
	return 0;
}

/* the same for a module */
int far pascal findClassInModuleWithName(int module, char *name)
{
	moduleClasses far *m;

	if ((m = moduleClassExtent(module)) != 0)
		return classAmong(m->classes, m->classCount, name);
	return 0;
}

/* is the parent CLASS missing in L? In C++ a virtual one counts, too. 0 also without a list, and for Turbo Pascal. For forEach() */
int far lacksParent(register int class, register list *l)
{
	int found;

	if (l && !symbolTable->units) {
		if ((found = findItem(l, (void *)class)) == 0 && (headerOfSymbols.flags & DF_CPP) && !(class & VIRTUAL_PARENT))
			found = findItem(l, (void *)(class | VIRTUAL_PARENT));
		return found ? 0 : 1;
	}
	return 0;
}

/* does one of the classes in L before CLASS have the member NAME, and is it not virtual there?
   bug (read, not run): the list that matchingNames has meanwhile is not disposed of */
static int near pascal hiddenBy(list *l, char *name, int class)
{
	unsigned mask;
	unsigned at;
	int slot;
	int mode = searchKind;
	char bits;
	char *mangled = 0;
#if defined(BC30) && !defined(TD286)
	int i;
#endif
	int found = 0;
	int length = charsToCompare;
	list *saved = matchingNames;
#if !defined(BC30) || defined(TD286)
	register int i;	/* match: register */
#endif

	matchingNames = newList(0);
	if (searchKind == SEARCH_IN_CLASS)
		l = allParents(namedClass);
	for (i = 1; listCount(l) > i; i++) {
		int other;

		other = (int)listItem(l, i);
		if ((other & CLASS_NUMBER) == class)
			break;
		dispose(mangled);
		searchKind = SEARCH_EXACT;
		if ((mangled = buildName(name, other)) != 0)
			charsToCompare = strlen(mangled);
		bits = 0;
		if ((found = lookAmong(membersOfNth(l, i), name, &at, &slot, &mask, &bits, TID_CLASS)) != 0) {
#if defined(BC30) && !defined(TD286)
			if (has(bits, MB_VIRTUAL))
				found = 0;
			else
				break;
#else
			if (!has(bits, MB_VIRTUAL))
				break;
			found = 0;
#endif
		}
		if (mangled) {
			searchKind = SEARCH_PREFIX;
			bits = 0;
			if ((found = lookAmong(membersOfNth(l, i), mangled, &at, &slot, &mask, &bits, TID_CLASS)) != 0)
				break;
		}
	}
	searchKind = mode;
	matchingNames = saved;
	charsToCompare = length;
	dispose(mangled);
	if (searchKind == SEARCH_IN_CLASS)
		disposeList(l);
	return found;
}

#if defined(TDW) || defined(TD286)
#define BASE_PART	2
#include "VIRTBASE.C"
#undef BASE_PART
#endif

/* visitInParent() for C++; Turbo Pascal has no virtual parents */
#ifdef PROFILER
static
#endif
#ifdef BC30
int far pascal visitedAlready(address *at, unsigned *offset, int class, unsigned parentsSize)
{
	return headerOfSymbols.flags & DF_CPP ? visitInParent(at, offset, class, parentsSize) : 0;
}
#else
int far pascal visitedAlreadyVirtualParent(address *at, unsigned *offset, int class)
{
	return headerOfSymbols.flags & DF_CPP ? visitInParent(at, offset, class) : 0;
}
#endif

/* a new string: how the mangled names of the member function NAME of CLASS begin, as "@class@name"; or 0 */
#ifdef BC30
char * far pascal buildName(char *name, int class)
{
	char itsName[NAME_SIZE];
	char *p = scratch;
	int length = 0;

	if (symbolTable->units || searchKind == SEARCH_NUMBER)
		return 0;
	if (class) {
		storedClassName(class, itsName);
		if (*itsName != '@') {
			*p++ = '@';
			length = 1;
		}
		strncpy(p, itsName, NAME_SIZE - length - 1);
		length = strlen(scratch);
		p = scratch + length;
		*p++ = '@';
		length++;
		if (hasFarVirtualTable(class)) {
			*p++ = '0';
			length++;
		}
	} else if (name) {
		*p++ = '@';
		length = 1;
	}
	if (name)
		strncpy(p, name, NAME_SIZE - length - 1);
	else
		*p = 0;
	return copyText(scratch);
}
#else
char * far pascal buildName(char *name, int class)
{
	char *p = scratch;
	int length = 1;

	if (symbolTable->units || searchKind == SEARCH_NUMBER)
		return 0;
	*p++ = '@';
	if (class) {
		classNameTo(class, p);
		length = strlen(scratch);
		p = scratch + length;
		*p++ = '@';
		length++;
		if (hasFarVirtualTable(class)) {
			*p++ = '0';
			length++;
		}
	}
	strncpy(p, name, NAME_SIZE - length - 1);
	return copyText(scratch);
}
#endif

/* line N of the list to choose from, when a name has several meanings */
char * far choiceName(int n)
{
	n = (int)listItem(matchingNames, n);
	nameText(memberAt(n)->name, spelledName);
	readableName(spelledName, scratch, NAME_SIZE, 0, 0, 1);
	return scratch;
}

/* take all out of matchingNames that need an object: the data */
static void near dropData(void)
{
	int bits;
	int *p;
	int i;

	i = matchingNames->count;
	if (i) {
		p = (int *)matchingNames->items + i - 1;
		while (i-- > 0) {
			bits = memberAt(*p)->bits;
			if (!isFunction(bits) && !has(bits, MB_STATIC))
				removeItem(matchingNames, (void *)*p);
			p--;
		}
	}
}

/* the name of a member; of a mangled one without "@class@" */
static void near pascal nameWithoutClass(int number, register char *to)	/* match: register */
{
	char *p;

	nameText(memberAt(number)->name, to);
	if (*to == '@' && (p = strchr(to + 1, '@')) != 0)
		strcpy(to, p + 1);
}

/* leave one of the members in L that have the same name and arguments: the last, or the first */
static void near pascal dropDoubles(list *l, int keepLast)
{
	int j, i;
	int *p, *q;

	p = (int *)l->items;
	for (i = 1; l->count - 1 >= i; i++, p++) {
		nameWithoutClass(*p, spelledName);
		for (q = p + 1, j = i + 1; l->count >= j; j++, q++) {
			nameWithoutClass(*q, scratch);
			if (!strcmp(spelledName, scratch)) {
				if (keepLast) {
					removeItem(l, (void *)*p);
					i--;
					p--;
					break;
				}
				removeItem(l, (void *)*q);
				j--;
				q--;
			}
		}
	}
}

#ifdef BC30
#define ONLY_STATIC(noObject)	((noObject) == 1)
#else
#define ONLY_STATIC(noObject)	(noObject)
#endif

/* look for NAME in CLASS itself, one of those in L. The parameters and the result are those of findWithParents() */
static int near pascal findInOne(list *l, address *place, int class, char *name, unsigned *mask,
	register int *slot, unsigned *offset, char *bits, int noObject)	/* match: register */
{
	int found = 0;
	int startSlot;
	int members;
	int fixed;
	int mode;
	int before;
	char *mangled;

	startSlot = *slot;
	members = classRecordAt(class)->members;
	fixed = -1;
	mode = searchKind;
	before = matchingNames->count;
	if ((mangled = buildName(name, class)) != 0)
		charsToCompare = strlen(mangled);
	found = 0;
	if (members) {
		char *saved = name;

		if (searchKind == SEARCH_IN_CLASS
				&& ((!(headerOfSymbols.flags & DF_CPP) && class != namedClass)
					|| !parentWithin(class, namedClass))) {
			if (mangled) {
				dispose(mangled);
				mangled = 0;
			}
			name = noText;
		}
		found = lookAmong(members, name, offset, slot, mask, bits, TID_CLASS);
		if (mangled && !found && searchKind != SEARCH_NUMBER) {
			unsigned at = 0;
			int itsSlot = 0;

			*slot = startSlot;
			searchKind = SEARCH_PREFIX;
			found = lookAmong(members, mangled, &at, &itsSlot, mask, bits, TID_CLASS);
			if (!found) {
				toCapitals(mangled);
				found = lookAmong(members, mangled, &at, &itsSlot, mask, bits, TID_CLASS);
			}
			searchKind = mode;
		}
		name = saved;
	}
	dispose(mangled);
	charsToCompare = 0;
	if (found) {
		int hidden;
		list *parents = 0;

		if (ONLY_STATIC(noObject))
			dropData();
		hidden = searchKind == SEARCH_EXACT || (searchKind == SEARCH_IN_CLASS && (headerOfSymbols.flags & DF_CPP))
				? hiddenBy(l, name, class) : 0;
		if (hidden || (listCount(classesFound)
				&& forEach(classesFound, (visitor)lacksParent, parents = allParents(class)))) {
			addItem(classesFound, (void *)class);
			if (hidden)
				fixed = *slot;
			else {
				*slot = startSlot;
				fixed = 0;
			}
			found = 0;
			lookAmong(members, noText, offset, slot, mask, bits, TID_CLASS);
		} else if (before && matchingNames->count > 1) {
			int number;
			int isVirtual;

			number = (int)listItem(matchingNames, matchingNames->count);
			isVirtual = has(memberAt(number)->bits, MB_VIRTUAL);
			if (isVirtual && !noObject ? before : matchingNames->count - before)
				dropDoubles(matchingNames, ONLY_STATIC(noObject) || !isVirtual);
#ifdef PROFILER
		} else if (!matchingNames->count)
			place->offset = foundMember;
#else
		} else if (!matchingNames->count) {
			classesFound->count = 0;
			if (has(*bits, MB_VIRTUAL) && !noObject)
				place->offset = fixed != -1 ? fixed : *slot;
			else if (isMethod(found) || has(*bits, MB_STATIC))
				place->offset = foundMember;
			else if (ONLY_STATIC(noObject))
				found = 0;
			else {
				forEach(virtualList, (visitor)noteParentOffset, 0);
				place->offset = *offset + offsetOfBase;
			}
		}
#endif
		disposeList(parents);
	}
	return found;
}

#define mayGoOn()	(!matchingNames->count || classesFound->count)

/* look for NAME in the parents of CLASS and then in CLASS itself; the result is its type, or 0. L has the class where the search
   began and all its parents. OFFSET is the place of CLASS in the object, and is moved behind it. PLACE gets what
   lookUpMember() gives back */
static int near pascal findWithParents(list *l, address *place, int class, char *name, unsigned *mask,
	int *slot, unsigned *offset, char *bits, int noObject)
{
	classRecord far *c;
	int parent;
	int count;
	unsigned n;
	unsigned pointer;
	unsigned saved;
	int found;

	c = classRecordAt(class);
	count = c->parentCount;
	n = c->parents;
	found = 0;
	pointer = classRecordAt(class)->virtualPointer;
	saved = offsetOfBase;
	while (count-- && !found && mayGoOn()) {
		unsigned far *p;

		p = getParentClassFromTable(n++);
		parent = *p;
		if (!visitedAlready(place, offset, parent, 0))
			found = findWithParents(l, place, parent & CLASS_NUMBER, name, mask, slot, offset, bits,
					noObject);
		if (count && !found && mayGoOn()) {
			offsetOfBase += *offset;
			*offset = 0;
		}
	}
#ifdef BC30
	if (!(headerOfSymbols.flags & DF_CPP))
		*offset += offsetOfBase - saved;
	else				/* the members begin with a record that has the offset, see listOwn() */
		*offset = 0;
#else
	*offset += offsetOfBase - saved;
#endif
	offsetOfBase = saved;
	if (!found && mayGoOn() && !visitedAlready(place, offset, class, 0)) {
		if (*offset == pointer && !(headerOfSymbols.flags & DF_CPP))
			*offset += 2;
		found = findInOne(l, place, class, name, mask, slot, offset, bits, noObject);
	}
	return found;
}

#ifndef BC30
/* the offset in the object at which the members from NUMBER on begin */
static int near pascal startOfMembers(int number)
{
	member far *m;
	int bits;

	if (number)
		do {
			m = memberAt(number++);
			bits = m->bits;
			if ((bits & ~LAST_MEMBER) == IS_FLAGGED)
				return m->name;
		} while ((bits & IS_FLAGGED) && !(bits & LAST_MEMBER));
	return 0;
}

#endif
/* the type of the member NAME of CLASS or its parents, or 0. RESULT has the offset of the object, and gets that of the
   member; the slot of a virtual function; or the number of another function or static member. With NOOBJECT it finds
   only what has an address without an object */
static int near pascal lookUpMember(int class, char *name, unsigned *result, unsigned *mask, char *bits, int noObject)
{
	int found = 0;
	address place;
#ifdef BC30
	int n;
	list *l;
#else
	register list *l;	/* match: register */
	int n;
#endif

	l = allParents(class);
	classesFound = newList(0);
	place.offset = *result;
	place.segment = 0;
	if (listCount(l)) {
		basesSeen = newList(0);
		virtualList = newList(0);
		disposeList(matchingNames);
		matchingNames = newList(0);
		if (virtualList && basesSeen && matchingNames) {
			int slot;
			unsigned offset;

			slot = 0;
			offset = 0;
			offsetOfBase = 0;
			if (!classRecordAt((int)listItem(l, 1))->virtualPointer && !(headerOfSymbols.flags & DF_CPP))
				offset = 2;
			if ((headerOfSymbols.flags & DF_CPP)
					&& (searchKind != SEARCH_IN_CLASS || (int)listItem(l, 1) == namedClass)
					&& (found = lookAmong(membersOfNth(l, 1), name, &offset, &slot, mask, bits, TID_CLASS)) != 0
					&& !isMethod(found)) {
				if (has(*bits, MB_STATIC))
					place.offset = foundMember;
				else if (!noObject)
#ifdef BC30
					place.offset = offset;
#else
					place.offset = offset + startOfMembers(membersOfNth(l, 1));
#endif
			} else {
				knownVirtuals = newList(0);
				offsetOfBase = slot = offset = 0;
				found = findWithParents(l, &place, class, name, mask, &slot, &offset, bits, noObject);
			}
		}
		if (listCount(matchingNames) && expressionError != ERROR_SILENT) {
			n = 0;
			if (listCount(matchingNames) == 1)
				n = (int)listItem(matchingNames, 1);
			else if (mayShowList) {
				if ((n = pickFromList(&listTitles[PICK_MEMBER], (lineText)choiceName, WITHOUT_VALUE (lineCounter)matchCount, 0, 0, 0)) != 0) {
#ifndef PROFILER
					askedOnce = 1;
#endif
					n = (int)listItem(matchingNames, n);
				} else
					expressionError = ERROR_SILENT;
				matchingNames->count = 0;
			} else
				nameIsAmbiguous();
			if (n) {
				searchKind = SEARCH_NUMBER;
				disposeList(classesFound);
				disposeList(knownVirtuals);
				disposeList(basesSeen);
				disposeListAndItems(virtualList);
				knownVirtuals = basesSeen = virtualList = classesFound = 0;
				place.offset = 0;
				found = lookUpMember(class, (char *)n, &place.offset, mask, bits, noObject);
			}
		} else if (listCount(classesFound))
			nameIsAmbiguous();
		disposeList(knownVirtuals);
		disposeList(classesFound);
		disposeList(basesSeen);
		disposeListAndItems(virtualList);
		knownVirtuals = basesSeen = virtualList = classesFound = 0;
		disposeList(l);
	}
	*result = place.offset;
	searchKind = SEARCH_EXACT;
	return found;
}

/* the same with an object, whose offset is in OFFSET */
int far pascal findClassMember(int class, char *name, unsigned *offset, unsigned *mask, char *bits)
{
	return lookUpMember(class, name, offset, mask, bits, 0);
}

/* the same without an object */
int far pascal staticInClass(int class, char *name, unsigned *offset)
{
	unsigned mask = 0;
	char bits = 0;

	return lookUpMember(class, name, offset, &mask, &bits, 1);
}

#ifdef BC30
/* the type member NAME among those from NUMBER on, or 0 */
static int near pascal typeMemberAmong(int number, char *name)
{
	member far *m;
	unsigned char bits;
	int page;

	if (number)
		for (;;) {
			m = memberAt(number);
			bits = m->bits;
			if ((bits & ~LAST_MEMBER) == MB_TYPE) {
				page = holdPageOrMark();
				nameText(m->name, spelledName);
				if (!strcmp(spelledName, name))
					return number;
				switchToPage(page);
			}
			if (bits & LAST_MEMBER)
				break;
			number++;
			m = tablesInFile ? memberAt(number) : m + 1;	/* superfluous here: the loop begins with it */
		}
	return 0;
}

/* the class that is called NAME inside CLASS or one of its parents, or 0 */
int far classInClass(int class, char *name)
{
	list *l;
	int number;
	unsigned i;

	l = allParents(class);
	number = 0;
	for (i = 1; listCount(l) >= i; i++)
		if ((number = typeMemberAmong(membersOfNth(l, i), name)) != 0)
			break;
	disposeList(l);
	if (number)
		return classByType(memberAt(number)->value);
	return 0;
}

/* change a mangled name into the one that the source has, without class; without arguments, too, unless WITHARGUMENTS */
void far plainNameInPlace(char *name, int withArguments)
{
	char copy[NAME_SIZE];

	if (*name == '@') {
		strcpy(copy, name);
		readableName(copy, name, NAME_SIZE, 0, 0, withArguments);
	}
}

/* put the name of member NUMBER into TO, behind that of CLASS and :: (or . in Pascal) when CLASS is not 0. A mangled name has its
   class in it */
void far memberNameWithClass(int class, int number, char *to, int withArguments)
{
	char name[NAME_SIZE];
	int length;

	*to = 0;
	nameText(memberAt(number)->name, name);
	if (class && *name != '@') {
		classNameTo(class, to);
		strcat(to, language == LANGUAGE_PASCAL ? dotText : colonsText);
	}
	readableName(name, to + (length = strlen(to)), NAME_SIZE - length, 0, 0, withArguments);
}
#else
/* change a mangled name into the one that the source has, without class and arguments */
void far plainNameInPlace(char *name)
{
	char copy[NAME_SIZE];

	if (*name == '@') {
		strcpy(copy, name);
		readableName(copy, 0, NAME_SIZE, 0, name, 0);
	}
}

/* put the name of member NUMBER into TO, without class and arguments */
void far readableNameOfMemberInto(int number, char *to)
{
	nameText(memberAt(number)->name, to);
	plainNameInPlace(to);
}
#endif

#ifndef PROFILER
/* the type of member NUMBER, and its bits, MB_; 0 for both without a member */
int far typeAndBitsOf(int number, int *bits)
{
#ifndef TD286
	int type = 0;
	member far *m;
#else
	member far *m;
	int type = 0;
#endif

	*bits = 0;
	if (number) {
		m = memberAt(number);
		*bits = m->bits;
		type = typeOfMember(m);
	}
	return type;
}

/* does WHICH, one of ANY_MEMBER, WANT_DATA and WANT_FUNCTIONS, take a member with these bits? */
int far pascal isAccepted(int which, int bits)
{
	if (which) {
		if (isFunction(bits))
			return which & WANT_FUNCTIONS;
		else
			return which & WANT_DATA;
	}
	return 1;
}

/* add the members from NUMBER on, which are CLASS's own, to FUNCTIONS and DATA. OFFSET is where they begin in the object;
   the result is where they end */
static int near pascal listOwn(int number, int class, int *slot, list *functions, list *data,
	address *at, unsigned offset)
{
	address where;
	unsigned end = 0;
	unsigned start = 0;
	unsigned bit = 0;
	int first = 1;
	classMember *e;

	memoryRemains = enoughMemory(0x800);
	if (number) {
		member far *m;

		m = memberAt(number);
		for (;;) {
			int isCode;
			int go;
			int bits;

			go = 1;
			bits = m->bits;
#ifdef BC30
			if (!has(bits, MB_TYPE))
#endif
			{
				if (first && (m->bits & ~LAST_MEMBER) == IS_FLAGGED) {
					end = m->name;
					if (!(m->bits & LAST_MEMBER)) {
#ifdef BC30
						offset = start = end;
#else
						if (!showInherited)
							offset = end;
						start = end;
#endif
					} else
						start = offset;
					first = 0;
				}
				isCode = isFunction(bits);
				virtualSlotOf(slot, bits, m->value);
				if (m->name && (bits & ~LAST_MEMBER) != IS_FLAGGED) {
					int i;
					int newNumber;
					list *to;
					int page;

					newNumber = number;
					to = isCode ? functions : data;
					page = holdPageOrMark();
					if (symbolTable->units && isCode && functions) {	/* it may replace the parent's */
						classMember **p;
						int inner;

						inner = holdPageOrMark();
						PLAIN_MEMBER_NAME(newNumber, spelledName);
						p = (classMember **)functions->items;
						for (i = 1; functions->count >= i; i++, p++) {
							e = *p;
							PLAIN_MEMBER_NAME(e->number, scratch);
							if (!strcmp(spelledName, scratch)) {
								int drop;

								drop = 1;
								if (has(bits, MB_VIRTUAL)) {
									e->number = newNumber;
									e->class = class;
									drop = go = newNumber = 0;
								}
								if (drop) {
									removeItem(functions, e);
									dispose(e);
									i--;
									p--;
								}
								break;
							}
						}
						switchToPage(inner);
					}
					if (memoryRemains && newNumber && to) {
						if (at) {
							if (isCode || has(bits, MB_STATIC)) {
								where.segment = at->segment;
								where.offset = offsetOfBase;
								goToMember(newNumber, class, *slot, &where);
							} else {
								where.segment = at->segment;
								where.offset = offsetOfBase + offset + (end - start);
								first = 0;
							}
						}
						e = newZeroed(sizeof(classMember));
						if (!e)
							break;
						e->number = newNumber;
						e->class = class;
						e->bit = bit;
						e->at = where;
						if (!addItem(to, e))
							break;
					}
					switchToPage(page);
				}
				if (go)
					skipOverMember(m, &bit, &end, slot);
			}
			number++;
			if (bits & LAST_MEMBER)
				break;
			m = tablesInFile ? memberAt(number) : m + 1;
		}
	}
	return end - start + offset;
}

/* the same for the parents and CLASS itself */
#ifdef BC30
static int far pascal listWithParents(int class, list *functions, list *data, address *at,
	int *slot, unsigned offset)
{
	classRecord far *c;
	int count;
	unsigned n;
	int members;
	unsigned pointer;
	unsigned parentsSize;
	address here;
	address *p;

	c = classRecordAt(class);
	count = showInherited || !(headerOfSymbols.flags & DF_CPP) ? c->parentCount : 0;
	n = c->parents;
	members = c->members;
	parentsSize = 0;
	pointer = c->virtualPointer;
	if (at) {
		here = *at;
		p = &here;
	} else {
		p = 0;
		here.offset = 0;
	}
	while (count--) {
		unsigned far *next;
		int parent;

		next = getParentClassFromTable(n++);
		parent = *next;
		if (!visitedAlready(p, &offset, parent, 0))
			offset = listWithParents(parent, showInherited ? functions : 0,
					showInherited ? data : 0, p, slot, offset);
		if (count) {
			here.offset += offset;
			offsetOfBase += offset;
			parentsSize += offset;
			offset = 0;
		}
	}
	offset += parentsSize;
	offsetOfBase -= parentsSize;
	if (class & VIRTUAL_PARENT) {
		class &= CLASS_NUMBER;
		parentsSize = 0;
	}
	if (!visitedAlready(p, &offset, class, parentsSize)) {
		if (offset == pointer && !(headerOfSymbols.flags & DF_CPP))
			offset += 2;
		offset = listOwn(members, class, slot, functions, data, p, offset);
	}
	return offset;
}
#else
static int far pascal listWithParents(int class, list *functions, list *data, address *at,
	int *slot, unsigned offset)
{
	classRecord far *c;
	int count;
	unsigned n;
	int members;
	unsigned pointer;
	address here;
	address *p;

	c = classRecordAt(class);
	count = showInherited || !(headerOfSymbols.flags & DF_CPP) ? c->parentCount : 0;
	n = c->parents;
	members = c->members;
	pointer = classRecordAt(class)->virtualPointer;
	here = *at;			/* also when AT is 0 */
	if (at) {
		here = *at;
		p = &here;
	} else {
		p = 0;
		here.offset = 0;
	}
	while (count--) {
		unsigned far *next;
		int parent;

		next = getParentClassFromTable(n++);
		parent = *next;
		if (!visitedAlreadyVirtualParent(p, &offset, parent))
			offset = listWithParents(parent & CLASS_NUMBER, showInherited ? functions : 0,
					showInherited ? data : 0, p, slot, offset);
		if (count) {
			here.offset += offset;
			offsetOfBase += offset;
			offset = 0;
		}
	}
	offset += here.offset - (at ? at->offset : 0);
	offsetOfBase -= here.offset - (at ? at->offset : 0);
	if (!visitedAlreadyVirtualParent(at, &offset, class)) {
		if (offset == pointer && !(headerOfSymbols.flags & DF_CPP))
			offset += 2;
		offset = listOwn(members, class, slot, functions, data, at, offset);
	}
	return offset;
}
#endif

/* add a classMember for each member of CLASS to FUNCTIONS and DATA; AT is the object, or 0 */
void far pascal listClass(int class, list *functions, list *data, address *at)
{
	int slot;

	basesSeen = newList(0);
	virtualList = newList(0);
	if (virtualList && basesSeen) {
		slot = 0;
		offsetOfBase = at ? at->offset : 0;
		classListed = class;
		memoryRemains = 1;
#ifdef BC30
		anyVirtuals = 0;
#endif
		listWithParents(class, functions, data, at, &slot, 0);
		disposeList(basesSeen);
		disposeListAndItems(virtualList);
		if (!memoryRemains)
			outOfMemory();
	}
}

/* the same for the class that TYPE is or points to */
void far pascal listObjectMembersInProgram(int type, list *functions, list *data, address *at)
{
	listClass(classByType(typePointerClass(type)), functions, data, at);
}
#endif

/* is TYPE that of a member function? */
int far pascal isMemberFunction(typeRecord far *type)
{
	return type && type->id == TID_SPECIAL && (((functionType far *)type)->kind & MF_MEMBER);
}

/* the same for the number of a type */
int far pascal isMethod(int type)
{
	return isMemberFunction(typeNumbered(type));
}

/* is PARENT a parent of CLASS, or CLASS itself? */
int far pascal parentWithin(int parent, int class)
{
	int result = 0;

	if (parent && class) {
		if (parent == class)
			result = 1;
		else {
			list *l;
			int i;

			l = allParents(class);
			for (i = 1; listCount(l) >= i; i++)
				if (((int)listItem(l, i) & CLASS_NUMBER) == parent) {
					result = 1;
					break;
				}
			disposeList(l);
		}
	}
	return result;
}

/* the same for two types that are classes */
int far pascal isParentType(int parent, int type)
{
	if (parent && type)
		return parentWithin(classByType(parent), classByType(type));
	return 0;
}

/* the record of a place where an overloaded function is used */
overload far * far pascal overloadRecordNumber(int number)
{
	return recordAt(number, T_OVERLOADS);
}

/* the name of the overloaded function that is used at OFFSET of the line P, or 0 */
int far overloadNameHere(sourcePlace *p, int offset)
{
	moduleClasses far *m;

	m = moduleClassExtent(p->module);
	if (m && m->overloads) {
		int count;
		overload far *o;
		int number;

		number = m->overloads;
		count = m->overloadCount;
		o = overloadRecordNumber(number);
		while (count--) {
			if (o->file == p->file && o->line == p->line && o->lineOffset == offset)
				return o->name;
			o = tablesInFile ? overloadRecordNumber(++number) : o + 1;
		}
	}
	return 0;
}

/* was CLASS declared as a struct? */
int far pascal isStructKeyword(int class)
{
	int page;
	int result;

	page = holdPageOrMark();
	result = classRecordAt(class)->info & CI_STRUCT;
	switchToPage(page);
	return result;
}

/* the order of the first charsToCompare characters, as strcmp() has it. NAME is equal only when it ends there, or when the $
   comes with which a mangled name's arguments begin */
int far differsPrefixes(char *prefix, char *name)
{
	int order;

	order = memcmp(prefix, name, charsToCompare);
	if (!order) {
		char next = name[charsToCompare];

		if (next && next != '$')
			order = -1;
	}
	return order;
}

#ifndef PROFILER
/* the number of TYPE's class, or of the parent of it, that is called NAME; or 0. When it is there twice, an error */
int far parentNamed(int type, char *name)
{
	typeRecord far *t;
	int result;

	t = typeNumbered(type);
	result = 0;
	if (t->id == TID_CLASS) {
		list *l;
		int i;

		l = allParents(t->to);
		for (i = 1; listCount(l) >= i; i++) {
			int class;

			class = (int)listItem(l, i);
			if (!result) {
				storedClassName(class, spelledName);
				if (!strcmp(name, spelledName)) {
					result = class & CLASS_NUMBER;
					if (headerOfSymbols.flags & DF_CPP)
						break;
				}
			} else if ((class & CLASS_NUMBER) == result)
				nameIsAmbiguous();
		}
		disposeList(l);
	}
	return result;
}
#endif

#if defined(TDW) || defined(TD286)
#define BASE_PART	3
#include "VIRTBASE.C"
#undef BASE_PART
#endif

/* has CLASS a far virtual table? */
int far hasFarVirtualTable(int class)
{
	return classRecordAt(class)->info & CI_FAR_TABLE;
}

#ifndef PROFILER
/* add the words that Pascal has in front of a method to TO, which has to be empty. The result is 1 for a constructor or
   destructor, where "function" and "procedure" are superfluous */
int far keywordsKind(register char *to, int bits, int type)	/* match: register */
{
	int result = 0;

	if (has(bits, MB_VIRTUAL)) {
#ifndef TD286
		if (isDynamic(type))
			strcpy(to, dynamicText);
		else
#endif
			strcpy(to, virtualText);
	}
	if (has(bits, MB_CONSTRUCTOR)) {
		result = 1;
		strcat(to, constructorText);
	} else if (has(bits, MB_DESTRUCTOR)) {
		strcat(to, destructorText);
		result = 1;
	}
	return result;
}
#endif

#if defined(BC30) && !defined(PROFILER)
#if !defined(TDW) && !defined(TD286)
#pragma codeseg VIRTBASE_TEXT			/* match: nothing is put here; but TLINK sets the overlay of VIRTBASE.C before the next */
#pragma codeseg POINTERS_TEXT
#endif
/* ---- pointers to members as text: from here on another overlay */
/* more code of thunks, see passThunk() */
#define MOV_REGISTER	0x8B
#define LES		0xC4
#define ES_PREFIX	0x26
#define BX_FROM_BX	0x1F		/* mov bx,[bx] or les bx,[bx]: the second byte */
#define BX_FROM_BX_BYTE	0x5F		/* with a byte to add */
#define BX_FROM_BX_WORD	0x9F		/* with a word */
#define INDIRECT	0xFF
#define JMP_BX		0x27		/* the second byte of the jump */
#define JMP_FAR_BX	0x2F
#define JMP_BX_BYTE	0x67
#define JMP_FAR_BX_BYTE	0x6F
#define JMP_BX_WORD	0xA7
#define JMP_FAR_BX_WORD	0xAF

/* a function that calls a virtual one through a pointer to a member gets the object on the stack. PLACE is its address: when the code there
   is such a thunk of Borland C++, SLOT gets the offset in the virtual table and TABLE the offset in the object that has the address
   of the table, both with 1 added; otherwise they are 0. PLACE is moved on */
void far pascal readVirtualThunk(address *place, int *slot, int *table)
{
	int tableOffset;
	int itsSlot;
	int code;

	*slot = *table = 0;
	if (readWord(place) != MOV_BX_SP)
		return;
	place->offset += 2;
	code = (unsigned char)readByte(place);
	if (code == SS_PREFIX) {
		place->offset++;
		code = (unsigned char)readByte(place);
	}
	if (code != MOV_REGISTER && code != LES)
		return;
	place->offset++;		/* the address of the object */
	code = (unsigned char)readByte(place);
	if (code == BX_FROM_BX_BYTE)
		place->offset++;
	else if (code == BX_FROM_BX_WORD)
		place->offset += 2;
	else if (code != BX_FROM_BX)
		return;
	place->offset++;
	code = (unsigned char)readByte(place);
	if (code == ES_PREFIX) {
		place->offset++;
		code = (unsigned char)readByte(place);
	}
	if (code != MOV_REGISTER && code != LES)
		return;
	place->offset++;		/* the address of the virtual table */
	code = (unsigned char)readByte(place);
	place->offset++;
	if (code == BX_FROM_BX_BYTE) {
		tableOffset = (unsigned char)readByte(place);
		place->offset++;
	} else if (code == BX_FROM_BX_WORD) {
		tableOffset = readWord(place);
		place->offset += 2;
	} else if (code == BX_FROM_BX)
		tableOffset = 0;
	else
		return;
	code = (unsigned char)readByte(place);
	if (code == ES_PREFIX) {
		place->offset++;
		code = (unsigned char)readByte(place);
	}
	if (code != INDIRECT)
		return;
	place->offset++;		/* the jump */
	code = (unsigned char)readByte(place);
	place->offset++;
	if (code == JMP_BX_BYTE || code == JMP_FAR_BX_BYTE)
		itsSlot = (unsigned char)readByte(place);
	else if (code == JMP_BX_WORD || code == JMP_FAR_BX_WORD)
		itsSlot = readWord(place);
	else if (code == JMP_BX || code == JMP_FAR_BX)
		itsSlot = 0;
	else
		return;
	*slot = itsSlot + 1;
	*table = tableOffset + 1;
}

/* put the pointer to a member at AT, whose type is T, into TO as text */
void far pascal writePointerValue(address *at, typeRecord far *t, char *to)
{
	struct {
		int added;		/* to `this` */
		int slot;		/* its place in the virtual table and 1, or 0 */
		address function;	/* or offset is that of the virtual table's address in the object */
	} m;

	if (isMethod(t->to)) {
		readBlock(&m, at, sizeof(m));
		if (m.slot) {
			if (hasFarVirtualTable(CLASS_OF(t)))
				sprintf(to, farPointerFormat, m.added, m.slot, m.function.segment, m.function.offset);
			else
				sprintf(to, pointerFormat, m.added, m.slot, m.function.offset);
		} else {
			int result;

			at->segment = returnKind(t->to, &result) ? m.function.segment : programAt.segment;
			at->offset = m.function.offset;
			nameAddress(at, to, NAME_ANY);
		}
	} else
		sprintf(to, offsetFormat, readWord(at));
}

/* the same for a pointer of Borland C++ 3.0. How much it has besides the function depends on the inheritance that it allows for */
void far pascal writeMemberPointer(address *at, typeRecord far *t, char *to)
{
	struct functionPointer {
		address function;	/* or the place in the object and 1, for data */
		int added;		/* to `this` */
		int base;		/* where the object has the pointer to the virtual parent, and 1; or 0 */
	};
	struct dataPointer {
		int offset;		/* in the object, and 1 */
		int base;
	};
#if defined(BC30) && !defined(TD286)
	int isNull = 0;
	struct dataPointer d;
	char kind;
	char convention;
	char id;
	address code;
	struct functionPointer m;
	int slot;
	int table;
	char *end;
#else
	address code;
	struct functionPointer m;
	int slot;
	int table;
	struct dataPointer d;
	char kind;
	char convention;
	char id;
	int isNull = 0;
	char *end;
#endif

	*to = 0;
	if (t) {
		kind = t->info;
		t = typeNumbered(t->to);
		id = t->id;
		strcpy(to, "{");
		if (id == TID_SPECIAL || id == TID_FUNCTION) {
			convention = t->info & CONVENTION;
			readBlock(&m, at, sizeof(m));
			code = m.function;
			readVirtualThunk(&code, &slot, &table);
			if (convention <= NEAR_PASCAL) {
				m.function.segment = programAt.segment;
				if (!m.function.offset)
					isNull = 1;
			} else if (!m.function.segment)
				isNull = 1;
			if (!isNull) {
				nameAddress(&m.function, to + 1, NAME_ANY);
				if (slot) {
					end = to + strlen(to);
					sprintf(end, "(%x, %x)", slot, table);
				}
				end = to + strlen(to);
				if (!m.added)
					m.base = 0;
				if (kind == MP_SINGLE)
					strcpy(end, "}");
				else if (kind == MP_MULTIPLE)
					sprintf(end, ", %x}", m.added);
				else
					sprintf(end, ", %x, %x}", m.added, m.base);
			}
		} else {
			readBlock(&d, at, sizeof(d));
			if (!d.offset)
				isNull = 1;
			else {
				end = to + 1;
				if (kind == MP_VIRTUAL)
					sprintf(end, "%x, %x}", d.offset, d.base);
				else
					sprintf(end, "%x}", d.offset);
			}
		}
	}
	if (isNull)
		strcpy(to, "NULL");
}
#endif
