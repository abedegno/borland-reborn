/* target: ovr080 */
/* opts: -mm -O -d -Y -Z */
/* EVALUATE.C: what the rest of the program calls to work out an expression */
#include "TD.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "E8.H"
#include "E3.H"
#include "E2.H"

#define ERROR_INVALID_VALUE	80

/* while an expression is worked out its reals are long doubles: brings the one in node NUMBER into its own format */
void far pascal narrowReal(char number)
{
	register node *p;
	extended x;

	if (expressionError == NO_ERROR) {
		p = &nodes[number];
		x = p->v.real;
		storeFrom(&x, &p->v, typeKind(p->type));
	}
}

/* works out TEXT and gives the node with the result, which always has a type */
static node * near pascal evaluateHere(register char *text)
{
	register node *p;
	char number;

	number = translateWholeTree(text);
	evaluateTree(number);
	narrowReal(number);
	if ((p = &nodes[number])->type == 0) {
		if (keepAddress) {
			useVoidPointer(p);
			p->v.at = p->at;
		} else
			p->type = 4;
	}
	return p;
}

/* the frame of a function is looked for again */
void far resetFrame(void)
{
	frameScope = 0;
	frameBase = 0;
}

/* works out a tree that was kept: COUNT nodes from FROM on, the last one of them its top, and TYPE_COUNT types */
void far pascal runCompiledExpression(register node *from, char count, register typeBuffer *types, char typeCount)
{
	movmem(from, nodes, count * sizeof(node));
	movmem(types, firstTypes, typeCount * sizeof(typeBuffer));
	nextOwnType = &firstTypes[typeCount];
	expressionError = NO_ERROR;
	evaluateTree(count - 1);
	narrowReal(count - 1);
}

/* shows the message for expressionError. 1 when there was no error */
int far tellError(void)
{
	if (expressionError != NO_ERROR) {
		if (expressionError != ERROR_SILENT)
			showMessage(&errors[expressionError]);
		return 0;
	}
	return 1;
}

/* the text behind the last comma of TEXT, a format or a count, or 0. A comma inside of brackets does not count */
char * far lastComma(register char *text)
{
	register char *s;

	if ((s = strrchr(text, ',')) != 0)
		s++;
	if (s && (strchr(s, ')') || strchr(s, ']')))
		s = 0;
	return s;
}

/* where the last node is: OWN gets NF_OWN when that is the debugger's memory, MASK the one of a bit field or 0 */
void far pascal placeOfResult(address *at, int *type, register int *own, register unsigned *mask)
{
	register node *p;

	p = &nodes[nodeCount];
	*type = p->type;
	*at = p->at;
	*own = p->flags & NF_OWN;
	*mask = p->flags & NF_BITS ? p->v.w[2] : 0;
}

/* works out TEXT for the names that are visible at CONTEXT, or where the program stands when that is 0. Gives what AT is */
static int near pascal evaluateAt(char *text, address *context, register address *at, int *type, unsigned *mask, char report)
{
	register node *p;

	resetFrame();
	if (context)
		contextAt = *context;
	else
		contextAt = programAt;
	noChanges = 1;
	p = evaluateHere(text);
	noChanges = 0;
	if (expressionError != NO_ERROR) {
		if (report)
			tellError();
	} else {
		*mask = 0;
		*type = p->type;
		if (p->flags & (NF_MEMORY | NF_REGISTER | NF_BITS)) {
			*at = p->at;
			if (p->flags & NF_BITS) {
				*mask = p->v.w[2];
				return AT_BITS;
			}
			return p->flags & NF_OWN ? AT_REGISTER : AT_MEMORY;
		}
		if (p->flags & NF_LONG_VALUE && getClassKind(p->type) == TC_ARRAY)
			*at = p->at;
		else
			*(void far **)at = &p->v;
		return AT_CONSTANT;
	}
	return AT_NOWHERE;
}

/* the same for other files */
int far pascal valueAtPlace(char *text, address *context, address *at, register int *type, register unsigned *mask, char report)
{
	return evaluateAt(text, context, at, type, mask, report);
}

/* works out the address or number that *TEXT begins with, and leaves *TEXT behind it and a comma. TO gets it: the address
   of something in memory, or where a pointer leads, when WHAT is not 0; with 2 also a register's; with 0 the number.
   SCOPE gets 1 when the address depends on a frame. Gives the size of what is there, or 0 after an error */
int far pascal parseRange(char **text, register address *to, int what, int *scope)
{
	register node *p;
	int class, size;

	resetFrame();
	if (!ovr182_01F3(&contextAt))
		contextAt = programAt;
	keepAddress = what;
	p = evaluateHere(*text);
	if (tellError()) {
		class = getClassKind(p->type);
		size = typeSize(p->type);
		if (*textAt == ',')
			textAt++;
		*text = textAt;
		if (what) {
			if (p->flags & NF_OWN && what == 2) {
				*to = p->at;
				*scope = p->scope + 2;
				return size;
			}
			if (scope && frameBase)
				*scope = 1;
			if (p->flags & (NF_MEMORY | NF_REGISTER) && !(p->flags & NF_OWN) && !(p->flags & NF_UNKNOWN)) {
				*to = p->at;
				return size ? size : 1;
			}
			if (class == TC_POINTER) {
				*to = p->v.at;
				return (size = unitForPointer(p)) != 0 ? size : 1;
			}
		}
		if (class == TC_INTEGER || class == TC_CHOICE) {
			if (size != 4 || p->v.w[1] == 0) {
				if (!what)
					to->segment = 0;
				to->offset = p->v.w[0];
				return 1;
			}
			if (!what || language == LANGUAGE_ASM) {
				if (what) {
					to->segment = p->v.n >> 4;
					to->offset = p->v.w[0] & 0x0F;
				} else
					*to = p->v.at;
				return 1;
			}
		}
		showMessage(&errors[ERROR_INVALID_VALUE]);
	}
	return 0;
}

/* 1 when the kept condition (see runCompiledExpression()) is true. 0 after an error, too */
int far pascal testIsTrue(register node *from, char count, register typeBuffer *types, char typeCount)
{
	resetFrame();
	runCompiledExpression(from, count, types, typeCount);
	if (expressionError != NO_ERROR)
		return 0;
	return nodeTrueHere(&nodes[count - 1]);
}

/* asks for an expression, which only knows the names visible in the current window, and works it out. Gives the text, a
   block of its own, or 0 */
char * far pascal askForValue(char *title, int history, int help, int *type, address *to, register char *where)
{
	register char *text;
	unsigned mask;

	if (!ovr182_01F3(&contextAt))
		contextAt = programAt;
	text = ovr067_02F9(currentWindow, title, history, help);
	if (text) {
		everywhere = 0;
		*where = evaluateAt(text, &contextAt, to, type, &mask, 1);
		everywhere = 1;
		if (*where != AT_NOWHERE)
			return text;
		dispose(text);
	}
	return 0;
}

void far lookEverywhere(void)
{
	everywhere = 1;
}

void far lookInVisibleOnly(void)
{
	everywhere = 0;
}
