/* target: ovr079 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg035_11CC */
/* td bc30: ovr080 ovr081 */
/* CASTS.C: values in the tree of an expression: changes their types, compares them, and finds local variables on the stack.
   In Turbo Debugger for Windows PARSER.C takes this file in, where its functions stood. In TD.EXE of 3.0 the two
   functions that get the value of a node are in an overlay of this source; PARSER.C has them */
#include <dos.h>
#include "EXPR.H"
#include "WINPROG.H"
#include "LISTPANE.H"
#include "STACKWIN.H"

/* makes the value of P a long: until now it has only the byte or word of its type */
void far pascal widenValue(node *p)
{
	int size;

	size = typeSize(p->type);
	if (isUnsignedType(p->type)) {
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
static int near pascal areRelated(int a, int b)
{
	int classA, classB;

	if (isPointerType(a) && isPointerType(b) && typeKind(classA = typeNumbered(a)->to) == TID_CLASS
	    && typeKind(classB = typeNumbered(b)->to) == TID_CLASS) {
		if (headerOfSymbols.flags & DF_CPP || isParentType(classA, classB))
			return 1;
		noteMistakeOnce(ERROR_CAST);
	}
	return 0;
}

/* makes the value of P, which is a long, a long double */
void far pascal realValue(node *p)
{
	if (isUnsignedType(p->type))
		unsignedToExtended(p->v.n, &p->v.real);
	else
		longToExtended(p->v.n, &p->v.real);
}

/* works out the cast in node NUMBER: the value of the node on its right with its own type */
void far pascal castValue(char number)
{
	node *to, *p;
	int class, size, oldClass, oldSize;
	int changed;			/* it is not what the program has in memory any more */
#ifndef TD286
	char kind;
#endif

	to = &nodeList[number];
	p = &nodeList[to->right];
	class = classOfType(to->type);
	size = typeSize(to->type);
	oldClass = classOfType(p->type);
	oldSize = typeSize(p->type);
	changed = 0;
#ifndef TD286
	if ((kind = typeKind(to->type)) == TID_LOCAL_HANDLE || kind == TID_GLOBAL_HANDLE) {
		if (oldClass == TC_INTEGER && oldSize == 2) {
			typeRecord far *t;

			loadNodeValue(p, 0);
			p->v.pointer = lockedHandle(p->v.i[0], kind == TID_GLOBAL_HANDLE);
			p->flags &= ~(NF_MEMORY | NF_REGISTER | NF_BITS);
			t = typeNumbered(to->type);
			t->id = TID_FAR;
			t->size = 4;
			t->info = 0;
			t->to = TYPE_CHAR;
			p->type = to->type;
			goto done;
		}
		noteMistakeOnce(ERROR_CAST);
	}
#endif
	if (oldClass == TC_NONE) {
		p->type = to->type;
		loadNodeValue(p, 1);
		oldClass = class;
	}
	if (class == TC_REAL) {
		if (oldClass != TC_REAL && p->type != TYPE_TBYTE) {
			realValue(p);
			changed = 1;
		} else if (oldClass == TC_REAL) {
			extended x;

			storeReal(&p->v.real, &x, to->type);
			toLongDouble(&x, &p->v.real, to->type);
		}
	} else if (oldClass == TC_REAL) {
		if (class != TC_REAL) {
			p->v.n = extendedToLong(&p->v.real);
			changed = 1;
		}
	} else if (oldClass == TC_POINTER) {
		int segment;

		if ((segment = pointerSegmentOfType(p->type)) != SEGMENT_IN_POINTER)
			p->v.i[1] = segment;
		if (debugExtra.classes && headerOfSymbols.flags & DF_CPP && areRelated(to->type, p->type)) {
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
#ifndef TD286
done:
#endif
	*to = *p;
}

/* for a cast of a pointer from the type FROM to TO: OFFSET gets what has to be added to the pointer, 0 between unrelated types.
   The result is 0 when the cast is an error; its message has been shown then */
int far pascal castOffset(int to, int from, int *offset)
{
	expressionError = NO_ERROR;
	if (headerOfSymbols.flags & DF_CPP && areRelated(to, from))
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
void far pascal addFrame(node *p)
{
	if (p->scope && !onlyParse) {
		if (p->flags & NF_OWN) {
			if (!inCurrentScope(p->scope))
				noteMistakeOnce(ERROR_NO_FRAME);
		} else {
			if (p->scope == -1)
				frameAddress = programBp;
			else if (p->scope != localsOfFrame) {
				int isCurrent = 0;

				if (staleStack && !(isCurrent = inCurrentScope(p->scope))) {
					if (enoughMemory(0x800))
						updateCalls();
					else
						noteMistakeOnce(ERROR_NO_MEMORY);
				}
				localsOfFrame = p->scope;
				if (isCurrent)
					frameAddress = frameNow(&programAt);
				else
					frameAddress = frameForScope(localsOfFrame);
			}
			if (frameAddress != NO_FRAME)
				p->at.offset += frameAddress;
			else
				noteMistakeOnce(ERROR_NO_FRAME);
		}
	}
}

/* A gets the result of the comparison OP of A and B: -1 for true, as the assembler's EQ and LT and as BASIC have it
   (inferred), or 0. All languages come here */
void far pascal compareLongs(node *a, node *b, int op, char isUnsigned)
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
	a->type = TYPE_INT;
}

/* A and B are what classAndRecord() gives for two operands: 1 when both have types. Otherwise notes the error */
int far pascal bothKnownTypes(int a, int b)
{
	if (a == TC_NONE || b == TC_NONE)
		noteMistakeOnce(ERROR_NO_TYPE);
	else if (a == TC_OTHER || b == TC_OTHER)
		noteMistakeOnce(ERROR_NO_TYPE);
	else
		return 1;
	return 0;
}

#ifdef VALUES_WITH_CASTS
#pragma codeseg CASTS2_TEXT
#define ONLY_VALUES
#define VALUE_FUNCTIONS	"PARSER.C"	/* a name for it: check286.py follows the names of files, and PARSER.C includes this one there */
#include VALUE_FUNCTIONS
#endif
