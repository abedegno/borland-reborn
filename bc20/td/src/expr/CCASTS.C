/* target: ovr134 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg007_08FF */
/* td bc30: ovr140 */
/* CCASTS.C: expressions of C: the types in casts, the arguments of calls, and what an assignment converts.
   In Turbo Debugger for Windows and Turbo Debugger 286 CPARSE.C takes this file in, in three parts, where its functions stood:
   CASTS_PART is the number of the part */
#if !defined(CASTS_PART) || CASTS_PART == 1
#include "EXPRC.H"
#endif

#if !defined(CASTS_PART) || CASTS_PART == 1
/* makes T a reference, near, far or huge as KIND has it: DATA_ */
void far pascal chooseReference(typeBuffer *t, int kind)
{
	if (kind >= DATA_FAR) {
		if (kind == DATA_HUGE)
			t->type.info = HUGE_POINTER;
		t->type.size = 4;
		t->type.id = TID_FAR_REF;
	} else {
		t->type.size = 2;
		t->type.id = TID_NEAR_REF;
	}
}

/* the current token is a ( and may begin a cast: reads the type behind it, up to the ), and goes on behind that. When no type
   follows, TYPE stays as it is or gets UNKNOWN_TYPE, and the token behind the ( is the current one. Pointers and references
   are all that can stand behind the name: no arrays, and no functions */
void far pascal readCType(int *type)
{
	parserMark mark;
	int isNone = 0;

	holdParserPlace(&mark);
	scanCToken();
	if (currentKind == TK_KEYWORD || currentKind == TK_NAME) {
		char sign = 0;			/* 1 behind unsigned, 2 behind signed */

		if (currentKind == TK_NAME) {
			if ((*type = lookForTypeName(nameOfToken, &evalAddress)) == 0
			    && (*type = lookByTagName(nameOfToken, &evalAddress)) == 0
#ifndef TD286
			    && (*type = isHandleCast(nameOfToken)) == 0
#endif
			   ) {
				isNone = 1;
				*type = UNKNOWN_TYPE;
			}
			if (!isNone)
				scanCToken();
		} else {
			if (operatorOfToken == CK_UNSIGNED) {
				sign++;
				scanCToken();
			} else if (operatorOfToken == CK_SIGNED) {
				sign = 2;
				scanCToken();
			}
			if (currentKind == TK_KEYWORD) {
				parserMark behind;
				int isAlone = 1;	/* no int behind short or long */

				switch (operatorOfToken) {
				case CK_STRUCT:
				case CK_UNION:
				case CK_CLASS:
				case CK_ENUM:
					scanCToken();
					if (currentKind == TK_NAME) {
						if ((*type = lookByTagName(nameOfToken, &evalAddress)) == 0) {
							noteMistakeOnce(ERROR_NO_STRUCT);
							*type = UNKNOWN_TYPE;
						}
					} else
						noteMistakeOnce(ERROR_CAST);
					break;
				case CK_CHAR:
					*type = integerTypeForSize(1, sign);
					break;
				case CK_SHORT:
					holdParserPlace(&behind);
					scanCToken();
					if (currentKind == TK_KEYWORD && operatorOfToken == CK_INT)
						isAlone = 0;
					if (isAlone) {
						rewindParser(&behind);
						scanCToken();
					}
					/* fall through */
				case CK_INT:
					*type = integerTypeForSize(2, sign);
					break;
				case CK_LONG:
					holdParserPlace(&behind);
					scanCToken();
					if (currentKind == TK_KEYWORD) {
						if (!sign && operatorOfToken == CK_DOUBLE) {
							*type = TYPE_LONG_DOUBLE;
							break;
						}
						if (operatorOfToken == CK_INT)
							isAlone = 0;
					}
					if (isAlone) {
						rewindParser(&behind);
						scanCToken();
					}
					*type = integerTypeForSize(4, sign);
					break;
				case CK_FLOAT:
					*type = TYPE_FLOAT;
					if (sign)
						noteMistakeOnce(ERROR_CAST);
					break;
				case CK_DOUBLE:
					*type = TYPE_DOUBLE;
					if (sign)
						noteMistakeOnce(ERROR_CAST);
					break;
				case CK_VOID:
					*type = TYPE_VOID;
					if (sign)
						noteMistakeOnce(ERROR_CAST);
					break;
				case CK_SIZEOF:
					isNone = 1;
					break;
				default:
					noteMistakeOnce(ERROR_CAST);
				}
				scanCToken();
			} else if (sign == 0 || currentKind != TK_OPERATOR || operatorOfToken != OP_CLOSE && operatorOfToken != OP_MULTIPLY)
				noteMistakeOnce(ERROR_CAST);
			else
				*type = integerTypeForSize(2, sign);
		}
		if (!isNone && expressionError == NO_ERROR)
			for (;;) {
				int kind;
				char hasKind;

				kind = programModelType();
				hasKind = 0;
				if (currentKind == TK_KEYWORD && operatorOfToken >= CK_NEAR && operatorOfToken <= CK_HUGE) {
					kind = operatorOfToken - CK_NEAR;
					hasKind = 1;
					scanCToken();
				}
				if (currentKind == TK_OPERATOR && (operatorOfToken == OP_MULTIPLY || operatorOfToken == OP_AND)) {
					typeBuffer t;

					setmem(&t, sizeof(t), 0);
					if (operatorOfToken == OP_AND)
						chooseReference(&t, kind);
					else
						chooseModel(&t, kind);
					t.type.to = *type;
					*type = addType(&t);
				} else if (!hasKind && currentKind == TK_OPERATOR && operatorOfToken == OP_CLOSE) {
					scanCToken();
					break;
				} else {
					noteMistakeOnce(ERROR_CAST);
					break;
				}
				scanCToken();
			}
	} else
		isNone = 1;
	if (isNone) {
		rewindParser(&mark);
		scanCToken();
	}
}

/* the token is a name behind ::, which is looked for outside of the function and its class: makes it the node P and gives its
   type */
int far pascal globalName(node *p)
{
	int type;

	p->at = evalAddress;
	type = findAnywhereName(&p->at, &p->flags, nameOfToken, &p->scope, 1);
	if (type == UNKNOWN_TYPE)
		noteMistakeOnce(ERROR_NOT_FOUND);
	return type;
}

#endif

#if !defined(CASTS_PART) || CASTS_PART == 2
/* reads the arguments of a call of node FUNCTION. Each gets a node of its own, which has the argument on the left and the
   node of the next one on the right. Gives the number of the node for the call, or 0 after an error */
char far pascal readArguments(char function)
{
	char first = NO_NODE, number, count = 0;
	node *p;

	commaIsOperator = 1;		/* a comma is an operator now */
	while (!(currentKind == TK_OPERATOR && operatorOfToken == OP_CLOSE) && expressionError == NO_ERROR) {
		node *last;
		char argument;

		argument = readCExpression();
		last = &nodeList[number];		/* before the first argument that is not set, and not used */
		number = makeNode(NK_CALL, CALL_OP, TYPE_VOID, argument, NO_NODE, 0);
		if (first == NO_NODE)
			first = number;
		else
			last->right = number;
		if (operatorOfToken == OP_COMMA)
			scanCToken();
		else if (!(currentKind == TK_OPERATOR && operatorOfToken == OP_CLOSE)) {
			noteMistakeOnce(ERROR_ARGUMENTS);
			return commaIsOperator = 0;
		}
		count++;
	}
	commaIsOperator = 0;
	number = makeNode(NK_CALL, CALL_OP, 0, function, first, 0);
	p = &nodeList[number];
	returnKind(nodeList[function].type, &p->type);
	takeRoomForKind(p, typeKind(p->type));
	scanCToken();
	return number;
}

#endif

#if !defined(CASTS_PART) || CASTS_PART == 3
/* node *NUMBER is to be assigned to node TARGET: numbers and pointers of another type get a cast. Whole structures and arrays
   cannot be assigned */
void far pascal convertAssigned(char target, char *number)
{
	node *to = &nodeList[target];
	node *from;
	int toClass;
	int class;

	if (isMemory(to) && !onlyParse) {
		from = &nodeList[*number];
		toClass = classOfType(to->type);
		class = classOfType(from->type);
		if (to->type != from->type) {
			if ((toClass == TC_REAL || toClass == TC_INTEGER || toClass == TC_POINTER)
			    && (class == TC_REAL || class == TC_INTEGER || class == TC_POINTER
				|| typeKind(from->type) == TID_ARRAY))
				*number = makeNode(NK_CAST, 0, to->type, NO_NODE, *number, 0);
			else
				wrongOperandType();
		} else if (toClass == TC_ARRAY || toClass == TC_STRUCT || toClass == TC_OTHER)
			wrongOperandType();
	}
}

/* copies node NUMBER with all below it and gives the number of the copy.
   bug (read, not run): without a free node it gives the number of one that it has not filled, and no message */
char far pascal copyTree(char number)
{
#ifdef BC30
	node *from;
#endif
	char copy = NO_NODE;
	node *to;

	if (number != NO_NODE && (copy = treeSize++) < NODES - 1) {
#ifdef BC30
		from = &nodeList[number];
#else
		node *from = &nodeList[number];
#endif

		to = &nodeList[copy];
		*to = *from;
		to->left = copyTree(from->left);
		to->right = copyTree(from->right);
	}
	return copy;
}

#endif
