/* target: ovr078 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr079 */
/* MEMBNODE.C: members of structures and classes, and pointers, in the tree of an expression. In Turbo Debugger for
   Windows PARSER.C takes this file in, in two parts, where its functions stood: MEMBER_PART is the number of the part */
#ifndef MEMBER_PART
#include <dos.h>
#include "EXPR.H"
#endif

#if !defined(MEMBER_PART) || MEMBER_PART == 1
/* makes the type of a pointer to TYPE, as the context has them, but never a near one when IS_FAR. Gives its number */
int far pascal makePointerTo(int type, int isFar)
{
	int kind;
	typeBuffer t;

	kind = programModelType();
	if (isFar && kind == 0)
		kind = 1;
	setmem(&t, sizeof(t), 0);
	chooseModel(&t, kind);
	t.type.to = type;
	return addType(&t);
}

/* P is a pointer to a reference: follows the pointer, and puts a node above node NUMBER that follows the reference. Gives the
   number of the new node */
char far pascal derefPointer(node *p, char number)
{
	followPointer(p);
	number = makeNode(NK_OPERATOR, OP_MULTIPLY, p->type, NO_NODE, number, 0);
	nodeList[number].flags &= ~NF_OWN;
	nodeList[number].flags |= NF_MEMORY;
	return number;
}

/* 1 when TYPE is a pointer to a function */
int far pascal isPointerToFunction(int type)
{
	typeRecord far *t;
	int kind;

	t = typeNumbered(type);
	if (t && (t->id == TID_NEAR || t->id == TID_FAR)) {
		kind = typeKind(t->to);
		return isSubroutine(kind);
	}
	return 0;
}

#endif

#if !defined(MEMBER_PART) || MEMBER_PART == 2
/* behind the name of a class there may be :: (or a dot in Pascal) and the name of a member: gives the type of that, and TO gets
   its address. Without them the result is UNKNOWN_TYPE, and the token behind the class is the next one again. CLASS is
   the number of the class */
int far pascal addressOfMember(int class, address *to, int *flags)
{
	int type = 0;
	parserMark mark;

	holdParserPlace(&mark);
	tokenIsScope = 1;
	nextToken();
	tokenIsScope = 0;
	if (currentKind == TK_OPERATOR && (language == LANGUAGE_PASCAL && operatorOfToken == OP_DOT || operatorOfToken == OP_SCOPE)) {
		nextToken();
		if (currentKind == TK_NAME)
			type = staticInClass(class, nameOfToken, (unsigned *)to);
	}
#ifdef BC30
	if (type == 0) {
		int inner;

		if ((inner = classInClass(class, nameOfToken)) != 0)
			type = addressOfMember(inner, to, flags);
	}
#endif
	if (type == 0) {
		if (expressionError != ERROR_SILENT) {
			rewindParser(&mark);
			nextToken();
		}
		type = UNKNOWN_TYPE;
	}
	if (type != UNKNOWN_TYPE)
		*flags |= NF_MEMBER | NF_MEMORY;
	return type;
}

/* builds the node for a member of the object that a member function works on: OFFSET is its place in the object, whose
   address (of the type CLASS_TYPE) is in the last node */
void far pascal memberNode(unsigned offset, int classType, int type, int scope, unsigned mask, char bits)
{
	int number = treeSize - 1;
	node *p = &nodeList[number];
	int new;
	node room;

	p->scope = scope;
	if (isPointerType(classType) || isReference(classType))
		number = makeNode(NK_OPERATOR, OP_MULTIPLY, typeNumbered(classType)->to, NO_NODE, number, 0);
	takeRoomForKind(&room, typeKind(type));
	new = makeNode(NK_OPERATOR, OP_DOT, type, number, NO_NODE, 0);
	p = &nodeList[new];
	p->v.at = room.v.at;
	p->at.offset = offset;
	p->at.segment = 0;
	if ((p->v.bits[1] = mask) != 0)
		p->flags |= NF_BITS;
	else
		p->flags |= NF_MEMORY;
	setMemberFlags(p, bits);
}

/* puts a node above the active one that goes from the object to a virtual parent: STEP bytes from the object's start is a word
   with the parent's offset */
void far putStepNode(int step)
{
	node *p;

	p = &nodeList[*activeNode = makeNode(NK_OPERATOR, OP_THROUGH, 0, *activeNode, NO_NODE, 0)];
	p->v.i[0] = step;
}

/* behind a name there may be :: and the name of a member of CLASS: gives the type of that, and OFFSET, MASK and BITS get what
   findClassMember() finds out about it. The result is 0 when there is none, and then the token behind the first name is the
   next one again */
int far pascal memberName(int class, unsigned *offset, unsigned *mask, char *bits)
{
	int found = 0;
	parserMark mark;

	holdParserPlace(&mark);
	tokenIsScope = 1;
	nextToken();
	tokenIsScope = 0;
	if (currentKind == TK_OPERATOR && operatorOfToken == OP_SCOPE) {
		nextToken();
		if (currentKind == TK_NAME)
			found = findClassMember(class, nameOfToken, offset, mask, bits);
	}
#ifdef BC30
	if (found == 0) {
		int inner;

		if ((inner = classInClass(class, nameOfToken)) != 0)
			found = memberName(inner, offset, mask, bits);
	}
#endif
	if (found == 0) {
		rewindParser(&mark);
		nextToken();
	}
	return found;
}

#endif
