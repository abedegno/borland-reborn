/* target: ovr083 */
/* opts: -mm -O -d -Y -Z */
/* FUNCNODE.C: function calls, ? : and the checks of ranges in the tree of an expression */
#include <dos.h>
#include "RUN.H"
#include "EXPRPAS.H"
#include "OVERLAYS.H"
#include "BREAKS.H"
#include "TOOLS.H"

#define STACK_ROOM	0x100		/* under the stack of a Windows program: its own functions may need it (inferred) */
#define LONGEST_STRING	0x100		/* of Pascal */
#define MOST_ARGUMENTS	124		/* bytes */

/* writes a set, which is at FROM, where P says. Only the bytes that its type has are in the program */
void far pascal putSetBack(register node *p, register char *from)
{
	long first, count;
	typeRecord far *t;

	if (rangeValues((t = typeNumbered(p->type))->to, &first, &count))
		writeBlock(from + (unsigned char)first / 8, &p->at, t->size);
}

/* ? : in node NUMBER. The condition, on its left, has been worked out; on its right is the node with both values */
void far pascal chooseOperator(char number)
{
	register node *p, *values;

	p = &nodeList[number];
	values = &nodeList[p->right];
	if (nodeTrueHere(&nodeList[p->left])) {
		evaluateNode(values->left);
		*p = nodeList[values->left];
	} else {
		evaluateNode(values->right);
		*p = nodeList[values->right];
	}
}

/* checks that the value on the right of node NUMBER fits: its type is that of the node on the left, or without that the
   node's scope. In the second case, an index, the value is counted from the first one of the type */
void far pascal checkRange(char number)
{
	register node *p, *q;
	int type, class;

	p = &nodeList[number];
	q = &nodeList[p->right];
	evaluateNode(p->right);
	type = p->scope;
	if (p->left != NO_NODE)
		type = nodeList[p->left].type;
	class = getClassKind(type);
	switch (p->op) {
	case OP_SUBTRACT:
		if (class == TC_INTEGER || class == TC_CHOICE) {
			if (!isInRange(type, q->v.n))
				noteMistakeOnce(ERROR_RANGE);
			else if (p->left == NO_NODE) {
				long first, count;

				rangeValues(type, &first, &count);
				q->v.n -= first;
			}
		}
		break;
	}
	*p = *q;
}

/* the next argument of CALL in the order in which they are pushed, after P, or the first one when P is 0. 0 at the end.
   The nodes of the arguments hang on each other's right; for C they are taken from the last one on */
static node * near pascal nextArgument(char forC, register node *p, register node *call)
{
	if (forC) {
		register int n;
		register node *next;

		for (n = 0; call->right != NO_NODE; n++) {
			if ((next = &nodeList[call->right]) != p)
				call = next;
			else
				break;
		}
		p = n ? call : 0;
	} else {
		if (!p)
			p = call;
		if (p->right != NO_NODE)
			p = &nodeList[p->right];
		else
			p = 0;
	}
	return p;
}

/* calls the function of the program that node NUMBER names, with its arguments, and puts what it gives back there */
void far pascal callNode(char number)
{
	node *call;
	int size;
	int pascalOrder;
	int n;				/* of the argument */
	int total;			/* bytes pushed */
	int isPascal;			/* the parser of Pascal puts 2 into OP, that of C 1: the arguments are converted here */
	char *to;			/* in arguments */
	char state;
	int parameter;			/* the type that the function has declared */
	address *function;
	char arguments[128];
	typeBuffer type;
	struct regs registers;
	fpuState fpu;
	register node *p, *q;
	static char toggle = 0;

	call = &nodeList[number];
	p = &nodeList[call->left];
	pascalOrder = isPascalType(p->type);
	n = 0;
	total = 0;
	isPascal = 0;
	to = arguments;
	state = programState;
	type = *(typeBuffer far *)typeNumbered(p->type);
	function = &p->at;
	if (!isSubroutine(typeKind(p->type))) {
		noteMistakeOnce(ERROR_NOT_FUNCTION);
		return;
	}
	if (isAtStart() || programState == PS_ENDED) {
		noteMistakeOnce(ERROR_NO_START);
		return;
	}
	if (inStub(function->segment) || inStub(programAt.segment) || function->segment == 0) {
		noteMistakeOnce(ERROR_CALL);
		return;
	}
	if (getClassKind(type.type.to) == TC_STRUCT
	    || headerOfSymbols.flags & DF_CPP && typeKind(type.type.to) == TID_TO_MEMBER && typeSize(type.type.to) != 2) {
		noteMistakeOnce(ERROR_CALL);
		return;
	}
	p = 0;
	isPascal = call->op == 2;
	while ((p = nextArgument(pascalOrder, p, call)) != 0 && expressionError == NO_ERROR) {
		address object;
		int objectType, fits, class, parameterClass;

		object = currentObject;
		objectType = currentClass;
		fits = 0;
		parameter = argumentType(function, ++n);
		evaluateNode(p->left);
		currentObject = object;
		currentClass = objectType;
		q = &nodeList[p->left];
		class = getClassKind(q->type);
		if (class == TC_FUNCTION) {
			int result;

			size = returnKind(q->type, &result) ? 4 : 2;
			q->v.at = q->at;
		} else
			size = typeSize(q->type);
		if (isPascal && parameter != -1)
			fits = typeMatchesType(q->type, parameter);
		if (class == TC_ARRAY && fits != 2 && (!isPascal || size > 4)) {
			arrayToPointer(q);
			size = typeSize(q->type);
			class = TC_POINTER;
		} else
			fits = 0;
		if (parameter != -1) {
			parameterClass = getClassKind(parameter);
			if (parameterClass == TC_REAL) {
				if (class == TC_INTEGER)
					realValue(q);
				if (class == TC_INTEGER || class == TC_REAL) {
					q->type = parameter;
					size = typeSize(parameter);
					narrowReal(p->left);
					q->flags &= ~(NF_MEMORY | NF_REGISTER);
				}
			} else if (parameterClass == TC_INTEGER && class == TC_INTEGER && isPascal) {
				q->type = parameter;
				size = typeSize(parameter);
				widenValue(q);
			}
		} else if (class == TC_REAL)
			narrowReal(p->left);
		if (parameter == -1 || parameter == 0 && checkTopBit(p->type))
			fits = 1;
		else if (!fits && (fits = typeMatchesType(q->type, parameter)) == 0)
			noteMistakeOnce(ERROR_PARAMETER);
		if (class != TC_FUNCTION) {
			if (fits == 1) {
				if (class == TC_STRUCT || class == TC_SET)
					noteMistakeOnce(ERROR_PARAMETER);
				else {
					if (q->flags & (NF_MEMORY | NF_REGISTER))
						loadNodeHere(q, 0);
					if (size == 1)
						size++;
				}
			} else if (q->flags & NF_MEMORY) {
				int kind;

				kind = typeKind(parameter);
				q->v.at = q->at;
				if (kind == TID_NEAR_REF)
					size = 2;
				else
					size = 4;
			} else
				noteMistakeOnce(ERROR_PARAMETER);
		}
		if (expressionError == NO_ERROR) {
			if ((total += size) <= MOST_ARGUMENTS) {
				movmem(&q->v, to, size);
				to += size;
			} else
				noteMistakeOnce(ERROR_PARAMETER);
		}
	}
	if ((parameter = argumentType(function, ++n)) != -1 && parameter != 0)
		noteMistakeOnce(ERROR_PARAMETER);
	if (expressionError == NO_ERROR && isMemberFunction((typeRecord far *)&type) && !(nodeList[call->left].flags & NF_STATIC)) {
		if (currentClass == -1)
			noteMistakeOnce(ERROR_CALL);
		else {
			size = programModelType() == 0 ? 2 : 4;
			if ((total += size) <= MOST_ARGUMENTS) {
				address object;

				object = currentObject;
				object.offset += selfOffset;
				if (pascalOrder && headerOfSymbols.flags & DF_CPP)
					movmem(&object, arguments + total, size);
				else {
					movmem(arguments, arguments + size, total - size);
					movmem(&object, arguments, size);
				}
				to += size;
			} else
				noteMistakeOnce(ERROR_PARAMETER);
			if (!isParentType(type.type.more[0], currentClass))
				noteMistakeOnce(ERROR_PARAMETER);
		}
	}
	if (expressionError == NO_ERROR) {
		int resultAt;
		address stack, oldPlace;

		q = 0;
		registers = regsOfDebuggee;
		fpu = savedFpu;
		oldPlace = programAt;
		if (isWindows())
			REG16(esp) -= (toggle = 1 - toggle) != 0 ? 0x80 : 0x100;
		p = &nodeList[nodeList[number].left];
		if (typeKind(typeNumbered(p->type)->to) == TID_PSTR) {
			q = (node *)1;
			resultAt = ((address *)to)->offset = REG16(esp) - LONGEST_STRING;
			((address *)to)->segment = programStack;
			to += sizeof(address);
		}
		size = to - arguments;
		REG16(esp) -= size + (q ? LONGEST_STRING : 0);
		stack.segment = programStack;
		stack.offset = REG16(esp);
		writeBlock(arguments, &stack, size);
		callProgram(&p->at, returnKind(p->type, &p->type), 1);
		if (programState != PS_BREAKPOINT)
			callProgram(&p->at, returnKind(p->type, &p->type), 1);
		if (q) {
			p->at.segment = programStack;
			p->at.offset = resultAt;
			p->v = call->v;
			readBlock(p->v.space, &p->at, LONGEST_STRING);
		} else if (functionResultValue((char *)&p->v, p->type)) {
			extended x;

			x = p->v.real;
			toLongDouble(&x, &p->v.real, typeKind(p->type));
			p->at.segment = p->v.i[1];
		}
		if (programState != PS_ENDED) {
			regsOfDebuggee = registers;
			savedFpu = fpu;
			programAt = oldPlace;
			programState = state;
		} else {
			findPlaceOnce();
			showBreakpoints();
		}
		p->flags = 0;
		programChanged();
		*call = *p;
	}
}
