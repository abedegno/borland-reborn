/* target: ovr083 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg037_003E */
/* td bc30: ovr085 */
/* CALLNODE.C: function calls, ? : and the checks of ranges in the tree of an expression.
   In Turbo Debugger for Windows and Turbo Debugger 286 OPERATE.C takes this file in, in two parts, where its functions stood:
   CALL_PART is the number of the part */
#if !defined(CALL_PART) || CALL_PART == 1
#include <dos.h>
#include "RUN.H"
#include "EXPRPAS.H"
#include "OVERLAYS.H"
#include "BREAKS.H"
#include "TOOLS.H"
#endif

#define STACK_ROOM	0x100		/* under the stack of a Windows program: its own functions may need it (inferred) */
#define MOST_ARGUMENTS	124		/* bytes */

#if !defined(CALL_PART) || CALL_PART == 1
/* writes a set, which is at FROM, where P says. Only the bytes that its type has are in the program */
void far pascal putSetBack(node *p, char *from)
{
	long first, count;
	typeRecord far *t;

	if (rangeValues((t = typeNumbered(p->type))->to, &first, &count))
		writeBlock(from + (unsigned char)first / 8, &p->at, t->size);
}

#endif

#if !defined(CALL_PART) || CALL_PART == 2
/* ? : in node NUMBER. The condition, on its left, has been worked out; on its right is the node with both values */
void far pascal chooseOperator(char number)
{
	node *p, *values;

	p = &nodeList[number];
	values = &nodeList[p->right];
	if (nodeIsTrue(&nodeList[p->left])) {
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
	node *p, *q;
	int type, class;

	p = &nodeList[number];
	q = &nodeList[p->right];
	evaluateNode(p->right);
	type = p->scope;
	if (p->left != NO_NODE)
		type = nodeList[p->left].type;
	class = classOfType(type);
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
static node * near pascal nextArgument(char forC, node *p, node *call)
{
	if (forC) {
		int n;

#ifdef BC30
		for (n = 0; call->right != NO_NODE;) {
			node *next = &nodeList[call->right];

			if (next != p) {
				call = next;
				n++;
			} else
				break;
		}
#else
		for (n = 0; call->right != NO_NODE; n++) {
			node *next = &nodeList[call->right];

			if (next != p)
				call = next;
			else
				break;
		}
#endif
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
	int total;			/* bytes to push */
	int isPascal;			/* a PASCAL_CALL: the arguments are converted here */
#ifdef BC30
	int kind;
#endif
	char arguments[128];
	char *to;			/* in arguments */
	char state;
	int parameter;			/* the type that the function has declared */
	typeBuffer type;
	address *function;
	node *p;
#ifndef TD286
	static char toggle = 0;
#endif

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
	if (classOfType(type.type.to) == TC_STRUCT
#ifdef BC30
	    || headerOfSymbols.flags & DF_CPP && ((kind = typeKind(type.type.to)) == TID_TO_MEMBER || kind == TID_MEMBER_POINTER)
	    && typeSize(type.type.to) != 2) {
#else
	    || headerOfSymbols.flags & DF_CPP && typeKind(type.type.to) == TID_TO_MEMBER && typeSize(type.type.to) != 2) {
#endif
		noteMistakeOnce(ERROR_CALL);
		return;
	}
	p = 0;
	isPascal = call->op == PASCAL_CALL;
	while ((p = nextArgument(pascalOrder, p, call)) != 0 && expressionError == NO_ERROR) {
		address object;
		int objectType, fits, class, parameterClass;
		node *q;

		object = currentObject;
		objectType = currentClass;
		fits = 0;
		parameter = argumentType(function, ++n);
		evaluateNode(p->left);
		currentObject = object;
		currentClass = objectType;
		q = &nodeList[p->left];
		if ((class = classOfType(q->type)) == TC_FUNCTION) {
			int result;

			size = returnKind(q->type, &result) ? 4 : 2;
			q->v.at = q->at;
		} else
			size = typeSize(q->type);
		if (isPascal && parameter != UNKNOWN_TYPE)
			fits = typeMatchesType(q->type, parameter);
		if (class == TC_ARRAY && fits != FITS_BY_ADDRESS && (!isPascal || size > 4)) {
			arrayToPointer(q);
			size = typeSize(q->type);
			class = TC_POINTER;
		} else
			fits = 0;
		if (parameter != UNKNOWN_TYPE) {
			if ((parameterClass = classOfType(parameter)) == TC_REAL) {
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
		if (parameter == UNKNOWN_TYPE || parameter == 0 && checkTopBit(p->type))
			fits = FITS_AS_VALUE;
		else if (!fits && (fits = typeMatchesType(q->type, parameter)) == 0)
			noteMistakeOnce(ERROR_PARAMETER);
		if (class != TC_FUNCTION) {
			if (fits == FITS_AS_VALUE) {
				if (class == TC_STRUCT || class == TC_SET)
					noteMistakeOnce(ERROR_PARAMETER);
				else {
					if (q->flags & (NF_MEMORY | NF_REGISTER))
						loadNodeValue(q, 0);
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
	if ((parameter = argumentType(function, ++n)) != UNKNOWN_TYPE && parameter != 0)
		noteMistakeOnce(ERROR_PARAMETER);
	if (expressionError == NO_ERROR && isMemberFunction((typeRecord far *)&type) && !(nodeList[call->left].flags & NF_STATIC)) {
		if (currentClass == UNKNOWN_TYPE)
			noteMistakeOnce(ERROR_CALL);
		else {
			size = programModelType() == DATA_NEAR ? 2 : 4;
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
		int hasString = 0;
		int resultAt;
		struct regs registers;
		fpuState fpu;
		address stack, oldPlace;

		registers = regsOfDebuggee;
		fpu = savedFpu;
		oldPlace = programAt;
#ifndef TD286
		/* under Windows the call does not begin at the program's stack pointer but 128 bytes below it, and the next time
		   256; why the two take turns is not known */
		if (isWindows()) {
#ifdef BC30
			toggle = 1 - toggle;
			REG16(esp) -= toggle ? 0x80 : 0x100;
#else
			REG16(esp) -= (toggle = 1 - toggle) != 0 ? 0x80 : 0x100;
#endif
		}
#endif
		p = &nodeList[nodeList[number].left];
		if (typeKind(typeNumbered(p->type)->to) == TID_PSTR) {
			hasString = 1;
			resultAt = ((address *)to)->offset = REG16(esp) - STRING_BYTES;
			((address *)to)->segment = programStack;
			to += sizeof(address);
		}
		size = to - arguments;
		REG16(esp) -= size + (hasString ? STRING_BYTES : 0);
		stack.segment = programStack;
		stack.offset = REG16(esp);
		writeBlock(arguments, &stack, size);
		callProgram(&p->at, returnKind(p->type, &p->type), 1);
#ifndef TD286
		/* the call did not end at the INT 3 to which the function returns, but in another way, by the break key for example. Then it
		   is made once more; why is not known.
		   bug (read, not run): p->type is the type of the result by now, and not that of the function any more, so
		   returnKind() looks at the wrong type */
		if (programState != PS_BREAKPOINT)
			callProgram(&p->at, returnKind(p->type, &p->type), 1);
#endif
		if (hasString) {
			p->at.segment = programStack;
			p->at.offset = resultAt;
			p->v = call->v;
			readBlock(p->v.space, &p->at, STRING_BYTES);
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

#endif
