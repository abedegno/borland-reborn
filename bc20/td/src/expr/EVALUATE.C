/* target: ovr080 */
/* tdw: seg028_0000 */
/* td286: seg096 */
/* td286 bc30: seg100 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg036_0000 */
/* td bc30: ovr082 */
/* EVALUATE.C: what the rest of the program calls to work out an expression */
#include "EXPR.H"
#include "WATCHES.H"
#include "INSPECT.H"

/* variables that the headers declare */
#if !defined(BC30) || defined(TD286) || defined(TDW)
static char keepAddress;
#endif

/* while an expression is worked out its reals are long doubles: brings the one in node NUMBER into its own format */
void far pascal narrowReal(char number)
{
	node *p;
	extended x;

	if (expressionError == NO_ERROR) {
		p = &nodeList[number];
		x = p->v.real;
		storeReal(&x, &p->v, typeKind(p->type));
	}
}

/* works out TEXT and gives the node with the result, which always has a type: without one it is an address when keepAddress is set, and an int
   otherwise */
static node * near pascal evaluateHere(char *text)
{
	node *p;
	char number;

	evaluateTree(number = translateWholeTree(text));
	narrowReal(number);
	if ((p = &nodeList[number])->type == 0) {
		if (keepAddress) {
			useVoidPointer(p);
			p->v.at = p->at;
		} else
			p->type = TYPE_INT;
	}
	return p;
}

/* the kept address of a function's frame is not used any more: the next local variable looks for it again */
void far forgetFrameAddress(void)
{
	localsOfFrame = 0;
	frameAddress = 0;
}

/* works out a tree that was kept: COUNT nodes from FROM on, the last one of them its top, and TYPE_COUNT types */
void far pascal runCompiledExpression(node *from, char count, typeBuffer *types, char typeCount)
{
	movmem(from, nodeList, count * sizeof(node));
	movmem(types, parserTypes, typeCount * sizeof(typeBuffer));
	nextOwnType = &parserTypes[typeCount];
	expressionError = NO_ERROR;
	evaluateTree(count - 1);
	narrowReal(count - 1);
}

#if defined(TDW) || defined(TD286)
#define TEXT_PART	1
#include "EXPRTEXT.C"
#undef TEXT_PART
#endif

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
char * far lastComma(char *text)
{
	char *s;

	s = strrchr(text, ',');
	if (s)
		s++;
	if (s && (strchr(s, ')') || strchr(s, ']')))
		s = 0;
	return s;
}

#if defined(TDW) || defined(TD286)
#define TEXT_PART	2
#include "EXPRTEXT.C"
#undef TEXT_PART
#endif

/* where the result is that evaluateText() has left, and its type. OWN gets NF_OWN when that is the debugger's memory, MASK the one of a bit field or 0 */
void far pascal placeOfResult(address *at, int *type, int *own, unsigned *mask)
{
	node *p;

	p = &nodeList[treeSize];
	*type = p->type;
	*at = p->at;
	*own = p->flags & NF_OWN;
	*mask = p->flags & NF_BITS ? p->v.w[2] : 0;
}

#if defined(TDW) || defined(TD286)
#define TEXT_PART	3
#include "EXPRTEXT.C"
#undef TEXT_PART
#endif

/* works out TEXT for the names that are visible at CONTEXT, or where the program stands when that is 0. Gives what AT is:
   AT_. It is AT_NOWHERE after an error, whose message is shown when REPORT is not 0 */
static int near pascal evaluateAt(char *text, address *context, address *at, int *type, unsigned *mask, char report)
{
	node *p;

	forgetFrameAddress();
	if (context)
		evalAddress = *context;
	else
		evalAddress = programAt;
	changesForbidden = 1;
	p = evaluateHere(text);
	changesForbidden = 0;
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
		if (p->flags & NF_LONG_VALUE && classOfType(p->type) == TC_ARRAY)
			*at = p->at;
		else
			*(void far **)at = &p->v;
		return AT_CONSTANT;
	}
	return AT_NOWHERE;
}

/* the same for other files */
int far pascal valueAtPlace(char *text, address *context, address *at, int *type, unsigned *mask, char report)
{
	return evaluateAt(text, context, at, type, mask, report);
}

/* works out the address or number that *TEXT begins with, and leaves *TEXT behind it and a comma. TO gets it: with
   AN_ADDRESS the address of something in memory, or where a pointer leads; with A_PLACE also a register's; with A_NUMBER
   the number.
   SCOPE gets 1 when the address depends on a frame. Gives the size of what is there, or 0 after an error */
int far pascal parseTypedAddressOrValue(char **text, address *to, int what, int *scope)
{
	node *p;
	int class;

	forgetFrameAddress();
	if (!scopeOfNames(&evalAddress))
		evalAddress = programAt;
	keepAddress = what;
	p = evaluateHere(*text);
	if (tellError()) {
		int size;

		class = classOfType(p->type);
		size = typeSize(p->type);
		if (*exprText == ',')
			exprText++;
		*text = exprText;
		if (what) {
			if (p->flags & NF_OWN && what == A_PLACE) {
				*to = p->at;
				*scope = p->scope + 2;
				return size;
			}
			if (scope && frameAddress)
				*scope = 1;
			if (p->flags & (NF_MEMORY | NF_REGISTER) && !(p->flags & NF_OWN) && !(p->flags & NF_UNKNOWN)) {
				*to = p->at;
				return size ? size : 1;
			}
			if (class == TC_POINTER) {
				*to = p->v.at;
				size = unitForPointer(p);
				return size ? size : 1;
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
int far pascal testIsTrue(node *from, char count, typeBuffer *types, char typeCount)
{
	forgetFrameAddress();
	runCompiledExpression(from, count, types, typeCount);
	if (expressionError != NO_ERROR)
		return 0;
	return nodeIsTrue(nodeList + count - 1);
}

/* asks for an expression, which only knows the names visible in the current window, and works it out. Gives the text, a
   block of its own, or 0 */
char * far pascal askForValue(message TEXT_FAR *title, list **history, int *type, address *to, char *where)
{
	char *text;
	unsigned mask;

	if (!scopeOfNames(&evalAddress))
		evalAddress = programAt;
	text = askExpressionAt(frontWindow, title, history);
	if (text) {
		everywhere = 0;
		*where = evaluateAt(text, &evalAddress, to, type, &mask, 1);
		everywhere = 1;
		if (*where != AT_NOWHERE)
			return text;
		dispose(text);
	}
	return 0;
}

#if defined(TDW) || defined(TD286)
#define TEXT_PART	4
#include "EXPRTEXT.C"
#undef TEXT_PART
#endif

/* from now on names are looked for in all scopes */
void far lookEverywhere(void)
{
	everywhere = 1;
}

/* or only where they are visible */
void far lookInVisibleOnly(void)
{
	everywhere = 0;
}

#if defined(TDW) || defined(TD286)
#define TEXT_PART	5
#include "EXPRTEXT.C"
#undef TEXT_PART
#endif
