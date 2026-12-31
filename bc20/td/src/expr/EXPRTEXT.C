/* target: ovr081 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg036_0130 */
/* td bc30: ovr083 */
/* EXPRTEXT.C: expressions that are given as text, with a format behind the last comma, and their results as text.
   In Turbo Debugger for Windows EVALUATE.C takes this file in, in five parts, where its functions stood: TEXT_PART is the number
   of the part */
#if !defined(TEXT_PART) || TEXT_PART == 1
#include <dos.h>
#include "PRIVATE.H"
#include "EXPRC.H"
#include "EXPRPAS.H"
#include "EXPRASM.H"
#include "INSPECT.H"
#include "TOOLS.H"
#include "TEXTS.H"
#include "ASK.H"
#endif

/* variables that the headers declare */
message shownResult;
ONLY_HERE char resultBuffer[LONGEST_TEXT];		/* its text */
#if defined(BC30) && !defined(TD286)
char keepAddress;		/* EVALUATE.C uses it */
#endif

#define ROOM		78		/* for one value */
#define HELP_RESULT	BY_VERSION(172, 174)

#if !defined(TEXT_PART) || TEXT_PART == 1
/* puts the value P, of the class CLASS, behind TO as FORMAT says: a count, a letter, and the digits behind the point.
   The letters: c characters, d decimal, x or h hexadecimal, f real, m bytes of memory (behind it c, d, s or nothing for
   hexadecimal), p pointer, s string, r as always. WHERE is what the values of VALUETXT.H have */
static void near pascal formatValue(node *p, char *to, char *format, int class, int where)
{
	char text[LONGEST_TEXT];
	char *s;
	char letter;
	char *start;
	unsigned char oldFormat;
	int repeated, count, room, n, precision;
	int typeKept;			/* one value of its type is shown, only in another way */
	int characters;
	address oldAt;
	typeRecord far *t;
	node copy;

	start = to;
	oldFormat = integerFormat;
	s = text;
	repeated = 0;
	count = 0;
	room = ROOM;
	n = 0;
	precision = 0;
	typeKept = 0;
	characters = 0;
	oldAt = p->at;
	t = typeNumbered(p->type);
	if (*(format = passBlanks(format)) == 0) {
		noteMistakeOnce(ERROR_FORMAT);
		return;
	}
	while (isDigit(*format)) {
		count = count * 10 + (*format - '0');
		format++;
	}
	if (count == 0 || !(p->flags & (NF_MEMORY | NF_REGISTER)) || p->flags & NF_OWN)
		count = 1;
	if (count > 1)
		repeated = 1;
	letter = *format++;
	while (isDigit(*format)) {
		precision = precision * 10 + (*format - '0');
		format++;
	}
	if (letter >= 'A' && letter <= 'Z')
		letter += 'a' - 'A';
	if ((t->id == TID_SCHAR || t->id == TID_UCHAR || t->id == TID_PCHAR) && letter == 'c') {
		characters = 1;
		room -= 2;
	}
	if (letter == 'p' && class == TC_INTEGER && t->size == 4)
		useVoidPointer(p);
	while (count-- > 0 && room > 1 && expressionError == NO_ERROR) {
		switch (letter) {
			char c;
			address at;

		case 'c':
			if (characters) {
				typeKept = 1;
				at = p->at;
				count++;
quoted:
				*s++ = '\'';
				while (count-- > 0 && ++n < room) {
					readMemoryOrRegisters(&p->v, &at, p->flags & NF_OWN, 1);
					if ((c = p->v.c[0]) == 0)
						c = ' ';
					*s++ = c;
					if (!characters)
						break;
					at.offset++;
				}
closing:
				*s++ = '\'';
				*s = 0;
				break;
			}
			if (class == TC_INTEGER && p->v.u <= 0xFF) {
				*s++ = '\'';
				if ((c = p->v.c[0]) == 0)
					c = ' ';
				*s++ = c;
				goto closing;
			} else
				goto plain;
			break;
		case 'm':
			repeated = 0;
			at = p->at;
			if (++count == 1)
				count = larger(t->size, 1);
			if (*format == 'c' || *format == 'C') {
				characters = 1;
				goto quoted;
			}
			if (*format == 's' || *format == 'S') {
				charactersText(&at, text, ROOM, 0, where, 0);
				count = 0;
			} else
				while (count-- > 0 && ++n * 3 < room) {
					readMemoryOrRegisters(&p->v, &at, p->flags & NF_OWN, 1);
					c = p->v.c[0];
					if (*format == 'd' || *format == 'D') {
						sprintf(s, "%d ", c);
						s += strlen(s);
					} else {
						hexByte(s, c);
						s[2] = ' ';
						s += 3;
					}
					at.offset++;
				}
			/* bug (read, not run): with the format ms S is still at the start of the text, so this writes in front
			   of it: into COPY, which only the format s uses */
			*--s = 0;
			break;
		case 'f':
			typeKept = 1;
			if (class == TC_REAL) {
				numberToDoubleValue(&p->v.real, t->id);
				if (precision)
					sprintf(text, "%.*g", precision, p->v.real);
				else
					sprintf(text, "%g", p->v.real);
				break;
			} else
				goto plain;
			break;
		case 's':
			copy = *p;
			if (class == TC_POINTER && (t->to == TYPE_CHAR || t->to == TYPE_UCHAR || t->to == TYPE_VOID)) {
				followPointer(&copy);
				where = !(copy.flags & NF_MEMORY);
			} else if (t->id != TID_SCHAR && t->id != TID_UCHAR && t->id != TID_VOID)
				goto plain;
			charactersText(&copy.at, text, ROOM, 0, where, 0);
			break;
		case 'x':
		case 'h':
			typeKept = 1;
			integerFormat = SHOW_HEX;
			goto plain;
		case 'd':
			typeKept = 1;
			integerFormat = SHOW_DECIMAL;
			goto plain;
		case 'p':
			if (class == TC_ARRAY) {
				arrayToPointer(p);
				p->at.segment = _DS;
				p->at.offset = (unsigned)&p->v;
				where = 1;
			}
			goto plain;
		case 'r':
		case 0:
plain:
			if (class == TC_INTEGER || repeated)
				shortValueText(p->type, text, &p->at, where);
			else
				valueText(p->type, text, &p->at, where);
			break;
		default:
			noteMistakeOnce(ERROR_FORMAT);
		}
		if ((room = larger(0, LONGEST_TEXT - strlen(start) - 3)) > 0) {
			strncat(to, text, room);
			to += strlen(to);
			if (count > 0 && room > 1 && !characters) {
				*to++ = ',';
				*to = 0;
			}
		}
		p->at.offset += t->size;
		readMemoryOrRegisters(&p->v, &p->at, p->flags & NF_OWN, sizeof(p->v));
	}
	if (repeated || !typeKept) {
		p->flags &= ~(NF_MEMORY | NF_REGISTER);
		p->type = 0;
	}
	integerFormat = oldFormat;
	p->at = oldAt;
}

/* puts the value at AT, which has TYPE, into TO with its type: Pascal has the type behind it, the others in front of it */
static void near pascal typeAndValue(int type, address *at, char *to, int where)
{
	char text[LONGEST_TEXT + 1];

	valueText(type, text, at, where);
	if (language == LANGUAGE_PASCAL)
		typeText(type, to, text, 80);
	else {
		typeText(type, to, "", 79);
		strcat(to, blankText);
		strncat(to, text, 80 - strlen(to));
	}
}

/* the value of node NUMBER as text, with its type when FORMAT is 0 */
static int far pascal nodeText(char number, char *to, char *format)
{
	node *p;

	if (!onlyParse) {
		if (nodeList[number].type == 0)
			noteMistakeOnce(ERROR_NO_TYPE);
		if (expressionError == NO_ERROR) {
			int class, where;
			address at;

			p = &nodeList[number];
			class = classOfType(p->type);
			where = !(p->flags & NF_MEMORY);
			at = p->at;
			*to = 0;
			if (!(p->flags & (NF_MEMORY | NF_REGISTER)) && (isNumber(class) || class == TC_POINTER)) {
				p->at.segment = _DS;
				p->at.offset = (unsigned)&p->v;
				where = 1;
			}
			if (format)
				formatValue(p, to, format, class, where);
			else if (p->type == TYPE_VOID && !(p->flags & NF_MEMORY) && language == LANGUAGE_PASCAL)
				strcpy(to, "Procedure evaluated");
			else
				typeAndValue(p->type, &p->at, to, where);
			p->at = at;
		}
		if (expressionError != NO_ERROR) {
			strcpy(to, "????");
			return expressionError;
		}
	}
	return NO_ERROR;
}

/* the value of a tree that keepExpression() has kept, as text */
int far pascal savedAsString(node *from, char count, typeBuffer *types, char typeCount, char *to,
	char *format)
{
	forgetFrameAddress();
	runCompiledExpression(from, count, types, typeCount);
	return nodeText(count - 1, to, format);
}

#endif

#if !defined(TEXT_PART) || TEXT_PART == 2
/* works out TEXT and puts the result into TO as its format says. The names are those that are visible at the cursor when
   INWINDOW is not 0, and otherwise where the program stands. Gives NO_ERROR or the number of a message */
int far pascal evaluateAs(char *text, char *to, char inWindow)
{
	char number;

	if (*text) {
		char *format;

		format = lastComma(text);
		if (inWindow)
			scopeOfNames(&evalAddress);
		else
			evalAddress = programAt;
		forgetFrameAddress();
		everywhere = 0;
		treeSize = number = translateWholeTree(text);
		if (!onlyParse) {
			evaluateTree(number);
			narrowReal(number);
		}
		everywhere = 1;
		return nodeText(number, to, format);
	}
	*to = 0;
	return NO_ERROR;
}

/* works out TEXT for the Evaluate dialog and leaves the result, or the message about an error, in shownResult. When
   COMPLETE is 0 the text is only parsed, and a message is shown at once. 0 after an error, 1 when there is a
   result, RESULT_IS_VARIABLE when it can be changed */
int far pascal evaluateText(char *text, int complete)
{
	node *p;

	changesForbidden = onlyParse = !complete;
	mayShowList = complete;
	evaluateAs(text, resultBuffer, 1);
	onlyParse = changesForbidden = 0;
	mayShowList = 1;
	if (complete || tellError()) {
		p = &nodeList[treeSize];
		if (complete && expressionError != NO_ERROR) {
			if (expressionError == ERROR_SILENT)
				expressionError = ERROR_AMBIGUOUS;
			shownResult = errors[expressionError];
		} else {
			shownResult.text = resultBuffer;
			shownResult.help = HELP_RESULT;
			if (p->flags & (NF_MEMORY | NF_REGISTER | NF_BITS))
				return RESULT_IS_VARIABLE;
			return 1;
		}
	}
	return 0;
}

#endif

#if !defined(TEXT_PART) || TEXT_PART == 3
/* works out TEXT and assigns it to what is AT there, which has TYPE: a register when REGISTER_NUMBER is not 0 (one more
   than its number), a bit field when MASK is not 0. 0 after a message */
int far pascal assignValueText(address *at, int type, char *text, int registerNumber, unsigned mask)
{
	node *p;
	char number, target;
	int kind;

	if (!scopeOfNames(&evalAddress))
		evalAddress = programAt;
	forgetFrameAddress();
	number = translateWholeTree(text);
	if (expressionError == NO_ERROR) {
		kind = typeKind(type);
		target = treeSize++;
		p = &nodeList[target];
		p->kind = NK_OPERAND;
		if (mask) {
			p->flags = NF_BITS;
			p->v.bits[1] = mask;
		} else if (registerNumber) {
			p->flags = NF_REGISTER | NF_OWN;
			p->op = registerNumber - 1;
		} else
			p->flags = NF_MEMORY;
		p->at = *at;
		p->type = type;
		p->scope = 0;
		if (kind == TID_SET)
			takeRoomFor(p, SET_BYTES);
		else if (kind == TID_PSTR)
			takeRoomFor(p, STRING_BYTES);
		switch (language) {
		case LANGUAGE_PASCAL:
			checkAssignment(target, &number);
			number = makeNode(NK_CHECK, OP_SUBTRACT, nodeList[number].type, target, number, 0);
			break;
		case LANGUAGE_ASM:
			adaptAsmValue(target, &number);
			break;
		default:
			convertAssigned(target, &number);
			break;
		}
		number = makeNode(NK_OPERATOR, OP_ASSIGN, type, target, number, 0);
		evaluateTree(number);
	}
	return tellError();
}

#endif

#if !defined(TEXT_PART) || TEXT_PART == 4
/* parses TEXT, with the names that are visible at CONTEXT, and gives a copy of the tree and of the types that were made
   for it. savedAsString(), testIsTrue() and runCompiledExpression() take them. 0 after a message */
node * far pascal keepExpression(char *text, char *count, typeBuffer **types, char *typeCount,
	address *context)
{
	char number;

	if (context && (context->segment || context->offset))
		evalAddress = *context;
	else
		evalAddress = programAt;
	forgetFrameAddress();
	number = translateWholeTree(text);
	if (tellError()) {
		node *kept;

#if defined(BC30) && !defined(TD286)
		kept = newZeroed((*count = number + 1) * sizeof(node));
#else
		*count = number + 1;
		kept = newZeroed(*count * sizeof(node));
#endif
		if (kept) {
			movmem(nodeList, kept, *count * sizeof(node));
			*typeCount = nextOwnType - parserTypes;
			if (*typeCount) {
				*types = newZeroed(*typeCount * sizeof(typeBuffer));
				if (*types)
					movmem(parserTypes, *types, *typeCount * sizeof(typeBuffer));
				else
					dispose(kept);
			}
			if (!*typeCount || *types)
				return kept;
		}
		outOfMemory();
	}
	return 0;
}

#endif

#if !defined(TEXT_PART) || TEXT_PART == 5
/* TEXT is a list of numbers, characters and strings: puts their bytes into its place and gives their number. 0 after a
   message */
int far pascal textToBytes(register char *text)	/* match: register */
{
#if !defined(BC30) || defined(TD286)
	register int kind;	/* match: register */
#endif
	char *start;
	tokenReader next;
#if defined(BC30) && !defined(TD286)
	int kind;
#endif

	start = exprText = text;
	switch (language) {
	case LANGUAGE_PASCAL:
		caretIsControl = 1;
		next = tokenReaderOfPascal();
		break;
	case LANGUAGE_ASM:
		next = assemblerTokenReader();
		break;
	default:
		next = cTokenReader();
		break;
	}
	commaIsOperator = 1;
	expressionError = NO_ERROR;
	while (expressionError == NO_ERROR) {
		kind = next();
		if (expressionError == NO_ERROR)
			switch (kind) {
			case TK_LONG:
dword:
				*(long *)text = tokenNumber.n;
				text += 4;
				break;
			case TK_CHARACTER:
				*text++ = tokenNumber.w[0];
				break;
			case TK_INTEGER:
				if (tokenNumber.w[0] < 0x100)
					*text++ = tokenNumber.w[0];
				else if (tokenNumber.u < 0xFFFF) {
					*(int *)text = tokenNumber.w[0];
					text += 2;
				} else
					goto dword;
				break;
			case TK_STRING:
				movmem(nameOfToken, text, tokenLength);
				text += tokenLength;
				break;
			case TK_END:
				commaIsOperator = 0;
				return text - start;
			case TK_OPERATOR:
				if (operatorOfToken == OP_COMMA)
					break;
				/* fall through */
			default:
				expressionError = ERROR_SYNTAX;
			}
	}
	commaIsOperator = 0;
	showMessage(&errors[expressionError]);
	return 0;
}

/* the number of the type that TEXT names. 0 after a message */
int far pascal typeNamed(char *text)
{
	int type;

	nextOwnType = parserTypes;
	exprText = text;
	expressionError = NO_ERROR;
	switch (language) {
	case LANGUAGE_PASCAL:
		type = pascalTypeNamed();
		break;
	case LANGUAGE_ASM:
		type = typeInAssembler();
		break;
	default:
		type = typeInC();
		break;
	}
	if (type == UNKNOWN_TYPE)
		noteMistakeOnce(ERROR_NOT_FOUND);
	if (currentKind != TK_END)
		noteMistakeOnce(ERROR_EXTRA);
	return tellError() ? type : 0;
}

#endif
