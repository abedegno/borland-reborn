/* target: ovr115 */
/* tprof: ovr093 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr119 */
/* VIRTBASE.C: where the part for a parent is in an object of C++, also for virtual parents; pointers to members as text.
   visitInParent() is one step of every walk through an object, here and in CLASSES.C.
   In Turbo Debugger for Windows and in TD286.EXE CLASSES.C takes this file in, in three parts, where its functions stood:
   BASE_PART is the number of the part */
#if !defined(BASE_PART) || BASE_PART == 1
#include "EXPR.H"
#endif

#if !defined(BASE_PART) || BASE_PART == 1
/* the number of the module that has CLASS, or 0 */
int far pascal moduleOfClass(unsigned class)
{
	moduleClasses far *m;
	unsigned i;

	for (i = 1, m = moduleClassExtent(1); i <= debugExtra.moduleClasses; i++,
			m = tablesInFile ? moduleClassExtent(i) : m + 1)
		if (m->classes <= class && m->classes + m->classCount > class)
			return i;
	return 0;
}

#endif

#if !defined(BASE_PART) || BASE_PART == 2
/* a walk through an object comes to CLASS, or a parent's number with VIRTUAL_PARENT. Was that virtual parent visited
   already? A new one is noted in virtualList, and AT goes to it: the object has only a pointer there. When the walk has
   left the parents of the last one, it goes back behind that pointer */
#ifdef BC30
int far pascal visitInParent(address *at, unsigned *offset, int class, unsigned parentsSize)
#else
int far pascal visitInParent(register address *at, unsigned *offset, int class)	/* match: register */
#endif
{
	int last;
#ifdef BC30
	int info;
	int pointerSize;

	info = classRecordAt(class)->info;
	pointerSize = (info & (CI_FAR_TABLE | CI_FAR_BASES)) && !(info & CI_NEAR_BASES) ? sizeof(address) : 2;
#endif

	if ((last = listCount(virtualList)) != 0) {
		virtualParent *p;

		p = listItem(virtualList, last);
		if (lacksParent(class, p->classes)) {
			if (at) {
				*at = p->at;
#ifdef BC30
				offsetOfBase = p->base - parentsSize;
				*offset = at->offset - offsetOfBase;
				at->offset += pointerSize;
#else
				offsetOfBase = p->base;
				at->offset += 2;
				*offset = at->offset - offsetOfBase;
#endif
			}
			disposeList(p->classes);
			dispose(p);
			virtualList->count--;
		}
	}
	if (class & VIRTUAL_PARENT) {
#ifdef BC30
		anyVirtuals = 1;
#endif
		class &= CLASS_NUMBER;
		if (!findItem(basesSeen, (void *)class)) {
			addItem(basesSeen, (void *)class);
			if (at) {
				virtualParent *p;

				p = newZeroed(sizeof(virtualParent));
				if (p) {
					p->at = *at;
					p->base = offsetOfBase;
					p->class = class;
					if (!symbolTable->units)
						p->classes = allParents(class);
					addItem(virtualList, p);
				}
				if (offsetOfBase)
#ifdef BC30
					if (pointerSize == 2)
						at->offset = offsetOfBase = readWord(at);
					else {
						readBlock(at, at, sizeof(address));
						offsetOfBase = at->offset;
					}
#else
					at->offset = offsetOfBase = readWord(at);
#endif
				else
					at->offset = 0;
				*offset = 0;
			}
		} else {
#ifndef BC30
			if (at) {
				at->offset += 2;
				*offset += 2;
			}
#endif
			return 1;
		}
	}
	return 0;
}

#ifndef PROFILER
/* a visitor of virtualList: puts a node into the expression that goes to this virtual parent */
int far noteParentOffset(virtualParent *p)
{
	putStepNode(p->at.offset);
	return 1;
}

#endif
#endif

#if !defined(BASE_PART) || BASE_PART == 3
#ifndef PROFILER
#ifndef BC30					/* there it is the last part */
/* put the pointer to a member at AT, whose type is T, into TO as text */
void far pascal writePointerValue(register address *at, typeRecord far *t, char *to)	/* match: register */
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
#endif

/* how many bytes the members of CLASS itself take; START is where they begin */
static int near pascal ownSize(int class, int start)
{
	classRecord far *c;
	int number;
	int first;
	int bits;
	int end;

	c = classRecordAt(class);
	number = c->members;
	end = 0;
	first = 0;
	if (number) {
		member far *m;

		m = memberAt(number);
		bits = m->bits;
		if ((bits & ~LAST_MEMBER) == IS_FLAGGED) {
			end = m->name;
			if (!(bits & LAST_MEMBER))
				first = end;
			else
				first = start;
		}
		for (;;) {
			if (bits & LAST_MEMBER) {
				if ((bits & ~LAST_MEMBER) == IS_FLAGGED)
					end = m->name;
				break;
			}
			m = tablesInFile ? memberAt(++number) : m + 1;
			bits = m->bits;
		}
	}
	return end - first;
}

/* the place of CLASS in L, from 1 on, or 0 */
static int near pascal placeInList(list *l, int class)
{
	register int *p;	/* match: register */
	register int i;	/* match: register */
	int found = 0;

	p = (int *)l->items;
	for (i = 1; l->count >= i; i++, p++)
		if (*p == class) {
			found = i;
			break;
		}
	return found;
}

/* go through CLASS and its parents up to the class WANTED, whose place is added to OFFSET. Was it there? */
static int near pascal walkTo(list *l, int class, int wanted, unsigned *offset, address *at)
{
	classRecord far *c;
	int count;
	unsigned n;
	unsigned saved;
	int found;

	c = classRecordAt(class);
	count = c->parentCount;
	n = c->parents;
	saved = offsetOfBase;
	found = 0;
	while (count-- && !found) {
		unsigned far *p;
		int parent;

		p = getParentClassFromTable(n++);
		parent = *p;
		if (!visitedAlready(at, offset, parent, 0))
			found = walkTo(l, parent & CLASS_NUMBER, wanted, offset, at);
		if (count && !found) {
			offsetOfBase += *offset;
			*offset = 0;
		}
	}
	*offset += offsetOfBase - saved;
	offsetOfBase = saved;
	if (!found && !visitedAlready(at, offset, class, 0)) {
		found = class == wanted;
		if (!found)
			*offset += ownSize(class, *offset);
	}
	return found;
}

/* what to add to the address of an object of TYPE to get to its part for PARENT. When TYPE is a parent of PARENT instead,
   the two are exchanged and the result is negative.
   bug (read, not run): CLASS is not exchanged with them, so the walk begins in the smaller class and not in the larger one. It
   finds the part at once and the result is 0, also when the part does not lie at the beginning */
int far offsetOfParent(int parent, int type, address *at)
{
	int class;
	int swapped;
	int offset;
	address where;
	register list *l;	/* match: register */
	int n;

	n = 0;
	swapped = 0;
	offset = 0;
	where = *at;
	if (parent == type)
		return 0;
	class = classByType(type);
	l = allParents(class);
	if ((n = placeInList(l, classByType(parent))) == 0) {
		swapped = type;
		type = parent;
		parent = swapped;
		disposeList(l);
		l = allParents(classByType(type));
		n = placeInList(l, classByType(parent));
	}
	if (n) {
		list *own;

		own = allParents((int)listItem(l, n));
		n += listCount(own) - 1;
		disposeList(own);
		basesSeen = newList(0);
		virtualList = newList(0);
		if (virtualList && basesSeen) {
			offsetOfBase = 0;
			walkTo(l, class, (int)listItem(l, n), (unsigned *)&offset, &where);
			disposeList(basesSeen);
			disposeListAndItems(virtualList);
		}
	}
	disposeList(l);
	return swapped ? -offset : offset;
}

/* the same for the types of pointers to objects */
int far pointedOffset(int parent, int type, address *at)
{
	return offsetOfParent(typeNumbered(parent)->to, typeNumbered(type)->to, at);
}
#endif

#endif

#ifdef BC30
#if BASE_PART == 4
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
	address code;
	struct {
		address function;	/* or the place in the object and 1, for data */
		int added;		/* to `this` */
		int base;		/* where the object has the pointer to the virtual parent, and 1; or 0 */
	} m;
	int slot;
	int table;
	struct {
		int offset;		/* in the object, and 1 */
		int base;
	} d;
	char kind;
	char convention;
	char id;
	int isNull = 0;
	char *end;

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
#endif
