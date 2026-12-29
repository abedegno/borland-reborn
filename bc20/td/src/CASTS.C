/* target: ovr079 */
/* opts: -mm -O -d -Y -Z */
/* CASTS.C: changes the types of values in the tree of an expression */
#include <dos.h>
#include "TD.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "E8.H"
#include "E3.H"
#include "E2.H"

extern char staleStack;		/* 9EB2h: the list of the active functions is old */

/* fills the long in P from the byte or word that its type has */
void far pascal widenValue(register node *p)
{
	register int size;

	size = typeSize(p->type);
	if (unsignedTypeHere(p->type)) {
		if (size == 1)
			p->v.n = (unsigned char)p->v.c[0];
		else if (size == 2)
			p->v.n = p->v.w[0];
	} else {
		if (size == 1)
			p->v.n = p->v.c[0];
		else if (size == 2)
			p->v.n = p->v.i[0];
	}
}

/* 1 when A and B are pointers to classes that are related. In a program with C++ all are taken for that (inferred: the
   distance is asked for next). For two others notes the error */
static int near pascal areRelated(register int a, register int b)
{
	int classA, classB;

	if (isOrdinaryKindPointer(a) && isOrdinaryKindPointer(b) && typeKind(classA = typeNumbered(a)->to) == TID_CLASS
	    && typeKind(classB = typeNumbered(b)->to) == TID_CLASS) {
		if (debugInfo.flags & DF_CPP || isParentType(classA, classB))
			return 1;
		noteMistakeOnce(ERROR_CAST);
	}
	return 0;
}

/* makes a long double of the long in P */
void far pascal realValue(register node *p)
{
	if (unsignedTypeHere(p->type))
		unsignedToExtended(p->v.n, &p->v.real);
	else
		longToExtended(p->v.n, &p->v.real);
}

/* works out the cast in node NUMBER: the value of the node on its right with its own type */
void far pascal castValue(char number)
{
	register node *to, *p;
	int class, size, oldClass, oldSize;
	int changed;			/* it is not what the program has in memory any more */
	char kind;

	to = &nodes[number];
	p = &nodes[to->right];
	class = getClassKind(to->type);
	size = typeSize(to->type);
	oldClass = getClassKind(p->type);
	oldSize = typeSize(p->type);
	changed = 0;
	kind = typeKind(to->type);
	if (kind == TID_LOCAL_HANDLE || kind == TID_GLOBAL_HANDLE) {
		if (oldClass == TC_INTEGER && oldSize == 2) {
			typeRecord far *t;

			loadNodeHere(p, 0);
			p->v.pointer = lockedHandle(p->v.i[0], kind == TID_GLOBAL_HANDLE);
			p->flags &= ~(NF_MEMORY | NF_REGISTER | NF_BITS);
			t = typeNumbered(to->type);
			t->id = TID_FAR;
			t->size = 4;
			t->info = 0;
			t->to = 2;
			p->type = to->type;
			goto done;
		}
		noteMistakeOnce(ERROR_CAST);
	}
	if (oldClass == TC_NONE) {
		p->type = to->type;
		loadNodeHere(p, 1);
		oldClass = class;
	}
	if (class == TC_REAL) {
		if (oldClass != TC_REAL && p->type != 0x17) {
			realValue(p);
			changed = 1;
		} else if (oldClass == TC_REAL) {
			extended x;

			storeFrom(&p->v.real, &x, to->type);
			toLongDouble(&x, &p->v.real, to->type);
		}
	} else if (oldClass == TC_REAL) {
		if (class != TC_REAL) {
			p->v.n = extendedToLong(&p->v.real);
			changed = 1;
		}
	} else if (oldClass == TC_POINTER) {
		int segment;

		segment = pointerSegmentOfType(p->type);
		if (segment != -1)
			p->v.i[1] = segment;
		if (debugMore.classes && debugInfo.flags & DF_CPP && areRelated(to->type, p->type)) {
			p->v.i[0] += pointedOffset(to->type, p->type, &p->v.at);
			changed = 1;
		}
	} else if (oldClass == TC_ARRAY)
		arrayToPointer(p);
	else if (oldClass == TC_FUNCTION) {
		p->v.at = p->at;
		p->flags &= ~NF_REGISTER;
	}
	if (class == TC_INTEGER) {
		p->type = to->type;
		widenValue(p);
	}
	if (size > oldSize)
		changed = 1;
	if (changed)
		p->flags &= ~(NF_MEMORY | NF_REGISTER | NF_BITS);
	if (to->flags & NF_UNSCALED)
		p->flags |= NF_UNSCALED;
	p->type = to->type;
	if (class == TC_POINTER && !(p->flags & (NF_MEMORY | NF_REGISTER | NF_BITS))) {
		p->at.offset = (unsigned)&p->v;
		p->at.segment = _DS;
	}
done:
	*to = *p;
}

/* for a cast of a pointer from the type FROM to TO: puts into OFFSET what has to be added, 0 between unrelated types.
   0 when that is an error, whose message has been shown */
int far pascal castOffset(int to, register int from, register int *offset)
{
	expressionError = NO_ERROR;
	if (debugInfo.flags & DF_CPP && areRelated(to, from))
		*offset = pointedOffset(to, from, 0);
	else {
		*offset = 0;
		if (expressionError != NO_ERROR && expressionError != ERROR_SILENT) {
			showMessage(&errors[expressionError]);
			return 0;
		}
	}
	return 1;
}

/* P is a local variable: adds BP of its function's innermost call to the offset */
void far pascal addFrame(register node *p)
{
	if (p->scope && !onlyParse) {
		if (p->flags & NF_OWN) {
			if (!inCurrentScope(p->scope))
				noteMistakeOnce(ERROR_NO_FRAME);
		} else {
			if (p->scope == -1)
				frameBase = programBp;
			else if (p->scope != frameScope) {
				register int isCurrent = 0;

				if (staleStack && !(isCurrent = inCurrentScope(p->scope))) {
					if (enoughMemory(0x800))
						updateCalls();
					else
						noteMistakeOnce(ERROR_NO_MEMORY);
				}
				frameScope = p->scope;
				frameBase = isCurrent ? frameNow(&programAt) : frameForScope(frameScope);
			}
			if (frameBase)
				p->at.offset += frameBase;
			else
				noteMistakeOnce(ERROR_NO_FRAME);
		}
	}
}

/* A gets the result of the comparison OP of A and B: -1 for true, as BASIC has it (inferred), or 0 */
void far pascal compareLongs(register node *a, register node *b, int op, register char isUnsigned)
{
	switch (op) {
	case OP_UNEQUAL:
		a->v.n = a->v.n != b->v.n;
		break;
	case OP_EQUAL:
		a->v.n = a->v.n == b->v.n;
		break;
	case OP_LESS:
		if (isUnsigned)
			a->v.n = a->v.u < b->v.u;
		else
			a->v.n = a->v.n < b->v.n;
		break;
	case OP_GREATER:
		if (isUnsigned)
			a->v.n = a->v.u > b->v.u;
		else
			a->v.n = a->v.n > b->v.n;
		break;
	case OP_NOT_LESS:
		if (isUnsigned)
			a->v.n = a->v.u >= b->v.u;
		else
			a->v.n = a->v.n >= b->v.n;
		break;
	case OP_NOT_GREATER:
		if (isUnsigned)
			a->v.n = a->v.u <= b->v.u;
		else
			a->v.n = a->v.n <= b->v.n;
		break;
	}
	a->v.n = a->v.n ? -1 : 0;
	a->kind = NK_OPERAND;
	a->type = 4;
}

/* A and B are what lookRecordType() gives for two operands: 1 when both have types. Otherwise notes the error */
int far pascal bothKnownTypes(register int a, register int b)
{
	if (a == TC_NONE || b == TC_NONE)
		noteMistakeOnce(ERROR_NO_TYPE);
	else if (a == TC_OTHER || b == TC_OTHER)
		noteMistakeOnce(ERROR_NO_TYPE);
	else
		return 1;
	return 0;
}
