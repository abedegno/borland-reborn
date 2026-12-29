/* target: ovr136 */
/* opts: -mm -O -d -Y -Z */
/* PASPARTS.C: parts of the parser for Pascal: constants of sets, names of types, arguments, and what may be assigned */
#include "TD.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "E8.H"
#include "E3.H"
#include "E2.H"
#include "E4.H"
#include "E5.H"

#define SET_BYTES	32
#define NO_ELEMENT	0xFFFF
#define PASCAL_CALL	2		/* node.op of the call. C has CALL_OP; with 2 callNode() adapts the arguments */

char inSetConstant;

/* puts the elements from *FIRST to LAST into the set, and forgets the first one */
static void near pascal addRange(register unsigned *first, register unsigned last)
{
	unsigned n;

	for (n = *first; n <= last; n++)
		setBits[n >> 3] = setBits[n >> 3] | 1 << (n & 7);
	*first = NO_ELEMENT;
}

/* P becomes the set whose [ is the current token: [1, 3..5] or ['a'..'z']. The ] is the current one afterwards */
void far pascal constantSet(register node *p)
{
	register int elements = 0;		/* the type of the elements */
	unsigned first = NO_ELEMENT;		/* of a range, or the last one that was read */
	char done = 0;
	char isRange = 0;			/* two dots were read */
	char oldList = listOfBytes;
	char any = 0;
	typeBuffer t;

	inSetConstant = listOfBytes = 1;
	getRoomIn(p, SET_BYTES);
	setBits = p->v.space;
	while (expressionError == NO_ERROR && !done) {
		scanPascalToken();
		switch (tokenKind) {
		case TK_INTEGER:
			if (tokenNumber.n < 0 || tokenNumber.n > 255 || elements == TYPE_PCHAR)
				syntaxError();
			else {
				elements = TYPE_UCHAR;
				if (first == NO_ELEMENT) {
					first = (unsigned char)tokenNumber.w[0];
					any = 1;
				} else {
					addRange(&first, (unsigned char)tokenNumber.w[0]);
					first = NO_ELEMENT;
					any = 1;
					isRange = 0;
				}
			}
			break;
		case TK_STRING:
			if (tokenLength != 1 || elements == TYPE_UCHAR)
				syntaxError();
			else {
				elements = TYPE_PCHAR;
				if (first == NO_ELEMENT) {
					first = (unsigned char)tokenText[0];
					any = 1;
				} else {
					addRange(&first, (unsigned char)tokenText[0]);
					first = NO_ELEMENT;
					any = 1;
					isRange = 0;
				}
			}
			break;
		case TK_OPERATOR:
			if (isRange)
				syntaxError();
			else
				switch (tokenOperator) {
				case OP_COMMA:
					if (!any)
						syntaxError();
					else if (first != NO_ELEMENT)
						addRange(&first, first);
					first = NO_ELEMENT;
					break;
				case OP_INDEX_END:
					if (first != NO_ELEMENT)
						addRange(&first, first);
					done = 1;
					break;
				case OP_DOT:
					scanPascalToken();
					if (tokenKind == TK_OPERATOR && tokenOperator == OP_DOT) {
						isRange = 1;
						break;
					}
					/* fall through */
				default:
					syntaxError();
				}
			break;
		default:
			syntaxError();
		}
	}
	if (expressionError == NO_ERROR) {
		t.type.id = TID_SET;
		t.type.name = 0;
		t.type.size = SET_BYTES;
		t.type.to = elements == TYPE_PCHAR ? TYPE_PCHAR : 0;
		p->type = addType(&t);
		p->at = p->v.at;
	}
	inSetConstant = 0;
	listOfBytes = oldList;
}

/* the token may be the name of a type, with ^ behind it: TYPE gets its number, or UNKNOWN_TYPE. 0 when it is not one, and
   then it is the next token again */
int far pascal readTypeName(register int *type)
{
	typeRecord far *p;
	parserMark mark;
	typeBuffer t;
	register int isOther = 0;

	holdParserPlace(&mark);
	if (tokenKind == TK_NAME) {
		if ((*type = lookForTypeName(tokenText, &contextAt)) == 0)
			*type = lookByTagName(tokenText, &contextAt);
		if (*type == 0 && (*type = isHandleCast(tokenText)) == 0) {
			isOther = 1;
			*type = UNKNOWN_TYPE;
		}
	} else if (tokenKind == TK_KEYWORD)
		switch (tokenOperator) {
		case PK_SHORTINT:
			*type = TYPE_CHAR;
			break;
		case PK_BYTE:
			*type = TYPE_UCHAR;
			break;
		case PK_INTEGER:
			*type = TYPE_INT;
			break;
		case PK_WORD:
			*type = TYPE_UINT;
			break;
		case PK_LONGINT:
			*type = TYPE_LONG;
			break;
		case PK_CHAR:
			*type = TYPE_PCHAR;
			break;
		case PK_PCHAR:
			p = typeNumbered(*type = farPointerType(TYPE_PCHAR));
			p->info |= TO_CHARACTERS;
			break;
		case PK_COMP:
			*type = TYPE_COMP;
			break;
		case PK_SINGLE:
			*type = TYPE_FLOAT;
			break;
		case PK_REAL:
			*type = TYPE_REAL;
			break;
		case PK_DOUBLE:
			*type = TYPE_DOUBLE;
			break;
		case PK_EXTENDED:
			*type = TYPE_LONG_DOUBLE;
			break;
		case PK_BOOLEAN:
			*type = TYPE_BOOLEAN;
			break;
		case PK_STRING:
			setmem(&t, sizeof(t), 0);
			t.type.id = TID_PSTR;
			t.type.size = 256;
			t.type.info = 255;
			*type = addType(&t);
			break;
		default:
			isOther = 1;
		}
	else
		noteMistakeOnce(ERROR_CAST);
	if (!isOther && expressionError == NO_ERROR)
		for (;;) {
			scanPascalToken();
			if (tokenKind != TK_OPERATOR || tokenOperator != OP_POINT)
				break;
			*type = farPointerType(*type);
		}
	if (isOther) {
		returnParser(&mark);
		scanPascalToken();
		return 0;
	}
	return 1;
}

/* reads the arguments of a call, whose ( was the last token, and the ). Gives the number of the node for the call of
   FUNCTION, or 0 */
char far pascal callArguments(char function)
{
	char first = NO_NODE;
	char number;
	char count = 0;
	char oldList = listOfBytes;
	char value;
	register node *p, *last;

	listOfBytes = 1;
	while (!(tokenKind == TK_OPERATOR && tokenOperator == OP_CLOSE) && expressionError == NO_ERROR) {
		value = pascalExpression();
		last = &nodes[number];
		number = useNextEntry(NK_CALL, CALL_OP, 1, value, NO_NODE, 0);
		if (first == NO_NODE)
			first = number;
		else
			last->right = number;
		if (tokenOperator == OP_COMMA)
			scanPascalToken();
		else if (tokenKind != TK_OPERATOR || tokenOperator != OP_CLOSE) {
			noteMistakeOnce(ERROR_ARGUMENTS);
			listOfBytes = oldList;
			return 0;
		}
		count++;
	}
	listOfBytes = oldList;
	number = useNextEntry(NK_CALL, PASCAL_CALL, 0, function, first, 0);
	p = &nodes[number];
	returnKind(nodes[function].type, &p->type);
	takeSpaceBy(p, typeKind(p->type));
	scanPascalToken();
	return number;
}

static int near isTruthValue(register int kind)
{
	return kind == TID_BOOL || kind == TID_WORD_BOOL || kind == TID_LONG_BOOL;
}

/* checks that node *NUMBER can be assigned to node TARGET, and puts a cast to the target's type above it where it needs one.
   bug: behind a cast, and for two sets, the function goes on to the end, which is an error for most types: so a real cannot
   be given a whole number (read, not run) */
void far pascal checkAssignment(char target, char *number)
{
	int kind, valueKind;
	node *q;
	int valueClass;
	int type, valueType;
	register node *p;
	register int class;

	p = &nodes[target];
	if (isMemory(p) && !onlyParse) {
		q = &nodes[*number];
		class = getClassKind(p->type);
		valueClass = getClassKind(q->type);
		type = p->type;
		valueType = q->type;
		if (class == TC_CHOICE && valueClass == TC_CHOICE
		    && plainType(typeNumbered(type))->id == plainType(typeNumbered(valueType))->id)
			return;
		if (type != valueType && (class != TC_INTEGER || valueClass != TC_INTEGER)) {
			if (class == TC_REAL && (valueClass == TC_REAL || valueClass == TC_INTEGER)
			    /* bug: 1Ah is meant as the kind TID_ARRAY, as in the function for C, but a type's number is
			       compared with it */
			    || class == TC_POINTER && (valueClass == TC_POINTER || q->type == TID_ARRAY)
			    || class == TC_SET && valueClass == TC_SET) {
				if (class == TC_SET) {
					char elements, valueElements;
					int valueTo;

					valueTo = typeNumbered(valueType)->to;
					elements = typeKind(typeNumbered(type)->to);
					valueElements = typeKind(valueTo);
					if (elements != valueElements && valueTo != 0)
						wrongOperandType();
				} else
					*number = useNextEntry(NK_CAST, 0, p->type, NO_NODE, *number, 0);
			}
			kind = typeKind(p->type);
			valueKind = typeKind(q->type);
			if (isTruthValue(kind) && isTruthValue(valueKind))
				return;
			if (kind == TID_PSTR && (valueKind == TID_PSTR || valueKind == TID_PCHAR))
				return;
			wrongOperandType();
		} else if ((class == TC_ARRAY || class == TC_STRUCT || class == TC_OTHER) && typeKind(p->type) != TID_PSTR)
			wrongOperandType();
	}
}
