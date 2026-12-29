/* target: ovr078 */
/* opts: -mm -O -d -Y -Z */
/* MEMBNODE.C: members of structures and classes, and pointers, in the tree of an expression */
#include <dos.h>
#include "TD.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "E8.H"
#include "E3.H"
#include "E2.H"

/* makes the type of a pointer to TYPE, as the context has them, but never a near one when IS_FAR. Gives its number */
int far pascal makePointerTo(int type, register int isFar)
{
	register int kind;
	typeBuffer t;

	kind = programModelType();
	if (isFar && kind == 0)
		kind = 1;
	setmem(&t, sizeof(t), 0);
	chooseModel(&t, kind);
	t.type.to = type;
	return addType(&t);
}

/* P points to a reference: follows the pointer and gives the number of a node that follows the other one. It is above
   node NUMBER */
char far pascal derefPointer(register node *p, char number)
{
	followPointer(p);
	number = useNextEntry(NK_OPERATOR, OP_MULTIPLY, p->type, NO_NODE, number, 0);
	nodes[number].flags &= ~NF_OWN;
	nodes[number].flags |= NF_MEMORY;
	return number;
}

/* 1 when TYPE is a pointer to a function */
int far pascal isPointerToFunction(register int type)
{
	register int kind;
	typeRecord far *t;

	t = typeNumbered(type);
	if (t && (t->id == TID_NEAR || t->id == TID_FAR)) {
		kind = typeKind(t->to);
		return isSubroutine(kind);
	}
	return 0;
}

/* behind the name of a class there may be :: (or a dot in Pascal) and the name of a member: gives the type of that and its
   address in TO, or -1. Without them the token behind the class is the next one again */
int far pascal addressOfMember(int member, address *to, register int *flags)
{
	register int type = 0;
	parserMark mark;

	holdParserPlace(&mark);
	readsScope = 1;
	nextToken();
	readsScope = 0;
	if (tokenKind == TK_OPERATOR && (language == LANGUAGE_PASCAL && tokenOperator == OP_DOT || tokenOperator == OP_SCOPE)) {
		nextToken();
		if (tokenKind == TK_NAME)
			type = staticInClass(member, tokenText, (unsigned *)to);
	}
	if (type == 0) {
		if (expressionError != ERROR_SILENT) {
			returnParser(&mark);
			nextToken();
		}
		type = -1;
	}
	if (type != -1)
		*flags |= NF_MEMBER | NF_MEMORY;
	return type;
}

/* builds the node for a member of the object that a member function works on: OFFSET is its place in the object, whose
   address (of the type CLASS_TYPE) is in the last node */
void far pascal memberNode(unsigned offset, int classType, int type, int scope, unsigned mask, char bits)
{
	register int number = nodeCount - 1;
	register node *p = &nodes[number];
	int new;
	node room;

	p->scope = scope;
	if (isOrdinaryKindPointer(classType) || isReference(classType))
		number = useNextEntry(NK_OPERATOR, OP_MULTIPLY, typeNumbered(classType)->to, NO_NODE, number, 0);
	takeSpaceBy(&room, typeKind(type));
	new = useNextEntry(NK_OPERATOR, OP_DOT, type, number, NO_NODE, 0);
	p = &nodes[new];
	p->v.at = room.v.at;
	p->at.offset = offset;
	p->at.segment = 0;
	if ((p->v.bits[1] = mask) != 0)
		p->flags |= NF_BITS;
	else
		p->flags |= NF_MEMORY;
	setMemberFlags(p, bits);
}

/* puts a node above the active one that takes the class STEP bytes into it (inferred), for a pointer to a member */
void far putStepNode(register int step)
{
	register node *p;

	p = &nodes[*activeNode = useNextEntry(NK_OPERATOR, OP_THROUGH, 0, *activeNode, NO_NODE, 0)];
	p->v.i[0] = step;
}

/* behind a name there may be :: and the name of a member of CLASS: gives its type, where it is in the object, and what lookAmong()
   finds out about it. 0 when there is none, and then the token
   behind the first name is the next one again */
int far pascal memberName(int class, unsigned *offset, unsigned *mask, register char *bits)
{
	register int found = 0;
	parserMark mark;

	holdParserPlace(&mark);
	readsScope = 1;
	nextToken();
	readsScope = 0;
	if (tokenKind == TK_OPERATOR && tokenOperator == OP_SCOPE) {
		nextToken();
		if (tokenKind == TK_NAME)
			found = findClassMember(class, tokenText, offset, mask, bits);
	}
	if (found == 0) {
		returnParser(&mark);
		nextToken();
	}
	return found;
}
