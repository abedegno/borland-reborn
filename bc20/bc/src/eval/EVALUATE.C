/* target: ovr198 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* in 3.0: 182 at 0000 */
/* cc in 3.0: BC30 */
/* EVALUATE.C: the debugger: works out the text of an expression for the Evaluate, Watch, Inspector and breakpoint windows. The compiler
   part parses it and makes the tree; what it asks here is what the names in it are: symbols, types and members of the debugged
   program become the compiler's own. SHOWVAL.C then works out the tree */
/* shared with bcc/src: the capitals and small letters matter for the place in _BSS, not for the public name */
#define CALLER_OWNER_TAG	caller_owner_tAg
#include "RTL.H"
#include "DATA.H"
#include "IDE.H"
#include "POOL.H"
#include "EXPROP.H"
#include "KIND.H"
#include "TOKEN.H"
#include "MSG.H"
#include "HEAPPOOL.H"
#include "LOADPROG.H"
#include "DEBUGTAB.H"
#include "EVALUATE.H"
#include "SHOWVAL.H"
#include "INSPITEM.H"
#include "IDEMAIN.H"
#include "VERSION.H"

/* ---- the compiler part */
struct TokenRecord;
extern struct TokenRecord CURRENT_TOKEN_RECORD;
extern unsigned CURRENT_TOKEN_VALUE;			/* of a name: its record in NAME_POOL_SEG */
extern unsigned INPUT_INDEX;				/* the offset of the next character in the text */
extern unsigned char OPTION_FLAGS;
extern unsigned NAME_POOL_SEG, EXPR_POOL_SEG;
extern unsigned far *BCC_TYPE_PTR;			/* the plain types, by TK_ */
extern void (far pascal *SET_SYMBOL_SEGMENT_HOOK)(unsigned prepared, unsigned number);
extern unsigned char GET_DEFAULT_OWNER_TAG(void);
extern void SET_DEFAULT_OWNER_TAG(char owner);
extern void BEGIN_EXPRESSION_TEXT(unsigned *segment, unsigned text);
extern unsigned PARSE_EXPRESSION_TEXT(unsigned *segment, unsigned text, int oneExpression);
extern unsigned char TOKEN_IS_TYPE_START(struct TokenRecord far *token);
extern unsigned PARSE_TYPE_NAME(unsigned how);
extern unsigned ANALYZE_EXPRESSION(unsigned node, unsigned a, unsigned b);
extern unsigned ANALYZE_AND_DECAY(unsigned node, unsigned a);
extern unsigned SIMPLIFY_EXPRESSION(unsigned node, unsigned char a);
extern unsigned LOWER_EXPRESSION(unsigned node);
extern unsigned char IS_LVALUE(unsigned node);
extern unsigned char IS_SIDE_EFFECT_FREE(unsigned node);
extern unsigned COPY_EXPR_TREE(unsigned node);
extern unsigned ALLOC_EXPR_NODE(void);
extern unsigned MAKE_BINARY_NODE(unsigned token, unsigned left, unsigned right);
extern unsigned MAKE_UNARY_NODE(unsigned token, unsigned node);
extern unsigned MAKE_CAST_NODE(unsigned type, unsigned node);
extern unsigned MAKE_INT_CONSTANT(unsigned type, long value);
extern unsigned MAKE_SYMBOL_NODE(unsigned entry);
extern unsigned MAKE_MEMBER_NAME_NODE(unsigned name, unsigned kind);
extern unsigned CREATE_TYPE(unsigned kind);
extern unsigned MAKE_POINTER_TYPE(unsigned to, unsigned kind, unsigned char attributes);
extern long TYPE_SIZE(unsigned type);
#ifdef TC101
#define GET_TYPE_DEBUG_ID(type)		TYPE_W(type, TYPE_DEBUG_ID)
#define SET_TYPE_DEBUG_ID(type, number)	(TYPE_W(type, TYPE_DEBUG_ID) = (number))
#else
extern unsigned GET_TYPE_DEBUG_ID(unsigned type);
extern void SET_TYPE_DEBUG_ID(unsigned type, unsigned number);
#endif
extern unsigned ALLOC_SYMBOL_ENTRY(unsigned name, unsigned space);
extern unsigned PREPARE_SYMBOL(unsigned entry);
extern void SET_PREPARED_FLAGS(unsigned prepared, unsigned flags);
extern char far *MANGLE_SYMBOL_NAME(unsigned entry);
extern char far *NAME_TEXT_COPY(unsigned name);
extern int FIND_PSEUDO_REGISTER(unsigned name, int far *type);
extern unsigned LIST_CONS(unsigned list, unsigned value);
extern unsigned POOL_ALLOC_REUSE(unsigned far *segment, unsigned size);
extern int RTL_ATOI(char far *text);
extern void RTL_LDOUBLE_TO_FLOAT(extended far *from, float far *to);
extern void RTL_LDOUBLE_TO_DOUBLE(extended far *from, double far *to);


#define SS_POINTER	3
#define REFERENCE	0x20		/* in TYPE_ATTRS: the pointer stands for a reference */
#define HUGE_ARRAY	0x40		/* the same of an array (inferred) */
#define IS_CLASS	1		/* in TAG_CLASS_FLAGS */

#define TYPE_OF(node)	EXPR_W(node, EXPR_TYPE)
#define TAG_OF(type)	CLASS_BODY(type)
#define NAME_AT(name)	MK_FP(*(unsigned *)NAME_W(name, NAME_TEXT_BANK), NAME_W(name, NAME_TEXT_OFFSET))
#define NAME_ROOM	64
#define IS_TO_MEMBER(node) \
	(TYPE_W(TYPE_OF(node), TYPE_KIND) == TK_NEAR_PTR && TYPE_B(TYPE_OF(node), TYPE_PTR_MODE) == TO_MEMBER)

/* the compiler's storage classes, in SYM_STORAGE_CLASS */
#define STORAGE(entry, n)	(SYM_B(entry, SYM_STORAGE_CLASS) = SYM_B(entry, SYM_STORAGE_CLASS) & 7 | (n) << 3)
#define ST_STATIC	1
#define ST_AUTO		5
#define ST_REGISTER	7
#define ST_TYPEDEF	8
#define ST_ENUMERATOR	9
#define ST_TAG		0x0B

/* and its name spaces, for ALLOC_SYMBOL_ENTRY() */
#define SPACE_TAG	1
#define SPACE_CONSTANT	3
#define SPACE_VARIABLE	5
#define SPACE_FUNCTION	6

#define AS_THE_SYMBOL	0xFFFF		/* nodeForSymbol(): it has its own storage class */
#define NOTHING_WRONG	(-1)		/* resultIsError: nothing has gone wrong yet */


/* messages that only the IDE has */
#ifdef TC101
#define MSG_BAD_FORMAT		49
#define MSG_NO_TYPE		71
#define MSG_REPEAT_NEEDS_LVALUE	92
#define MSG_SIDE_EFFECTS	94
#define MSG_INACTIVE_SCOPE	182
#else
#define MSG_BAD_FORMAT		50	/* Not a valid expression format type */
#define MSG_NO_TYPE		72	/* No type information */
#define MSG_REPEAT_NEEDS_LVALUE	93	/* Repeat count needs an lvalue */
#define MSG_SIDE_EFFECTS	95	/* Side effects are not allowed */
#define MSG_INACTIVE_SCOPE	183	/* Cannot access an inactive scope */
#endif


/* ---- the variables, in the order in which they lie in _BSS. DEBUGTAB.H says why some names stand for longer ones. result...: of the last expression that
   expressionAsText() or assignThePart() has worked on, for a new value */
#define classesMade		madeClassesChain
#define resultType		resultTypeStore
#define resultShift		ownResultShift

unsigned newValueSegment;
unsigned classesMade;		/* a list of the structs, unions and classes that compilerType() has made */
unsigned resultType;
unsigned char evalDepth;
unsigned char resultFieldWidth;	/* of a bit field, or 0 */
void far *resultAt;
unsigned char resultShift;
signed char digitsWanted;
int resultIsError;
char far *resultText;
unsigned CALLER_OWNER_TAG;

/* the names of a place in the source are to be looked up, or those of the place where the program stands */
void setEvaluationPlace(textPlace place)
{
	void far *start;
	symbol found;
	scope far *block;
	sourceLine line;
	void far *startOfLine;
	unsigned length;

	if (!((unsigned)place.line.file | place.line.line)) {
		inspectedPlace = DEBUG_PLACE;
		return;
	}
	placeFlags.hasModule = 0;
	placeFlags.inFrame = 0;
	scopeFunction = 0;
	start = 0;
	moduleOfLine = 0;
	segmentOfLine = 0;
	addressOfStart(place.line, &start);
	if (moduleOfLine) {
		placeFlags.hasModule = 1;
		currentModule = (moduleRecord near *)moduleOfLine;
		currentScope = 0;
	}
	if (!start) return;
	currentScope = blockWithOffset(segmentOfLine, (unsigned)start, 0);
	block = readEntry(T_SCOPES, currentScope, 0);
	line = lookUpLine(FAR_POINTER(segmentOfLine->segment, block->offset + block->length - 1), &startOfLine, &length);
	if (line.file != place.line.file || (unsigned)line.line < place.line.line) {
		currentScope = 0;		/* behind the block */
		return;
	}
	if (currentScope) {
		scope far *s;

		s = readEntry(T_SCOPES, currentScope, 0);
		if (s->parent == 0) {
			s = readEntry(T_SCOPES, currentScope + 1, 0);
			if (s->parent == currentScope) currentScope++;
		}
	}
	scopeFunction = whichFunction(FP_SEG(start), FP_OFF(start), 1, &found);
	if (scopeFunction) {
		firstFrame();
		while (nextFrame())
			if (functionNumber == scopeFunction) {
				placeFlags.inFrame = 1;
				break;
			}
	}
}

#define CAN_BE_REPEATED(node) \
	(EXPR_W(node, EXPR_OP) == EOP_SYMBOL || EXPR_W(node, EXPR_OP) == EOP_5 || EXPR_W(node, EXPR_OP) == EOP_6 \
	|| EXPR_W(node, EXPR_OP) == EOP_DEREF \
	|| EXPR_W(node, EXPR_OP) == EOP_ADDR && EXPR_W(EXPR_W(node, EXPR_LEFT), EXPR_KIND) == TK_ARRAY)

/* Works out TEXT, with a format behind a comma, for the Evaluate and Watch windows. RESULT: the value or a message; *ISCHANGEABLE: it can
   have a new value. Gives 0, or how far the text was read when an error was found;
   -1: no memory */
int expressionAsText(char far *text, char far *result, int far *isChangeable, int sideEffects, textPlace place, int unused)
{
	static unsigned textSegment;	/* the compiler part keeps its address */
	unsigned node;
	int flag;
	unsigned toMember;
	char options;
	register unsigned lowered;
	register char *p;

	options = OPTION_FLAGS;
	JOB = EVALUATE_JOB;
	USE_STATE = 3;
	CALLER_OWNER_TAG = GET_DEFAULT_OWNER_TAG();
	SET_DEFAULT_OWNER_TAG(SESSION_OWNER_TAG);
	if (SET_JUMP(EVALUATION_JUMP_BUFFER)) {
		JOB = 0;
		USE_STATE = 0;
		return -1;
	}
	setEvaluationPlace(place);
	OPTION_FLAGS = CPP_MODE ? 3 : 0;
	resultIsError = NOTHING_WRONG;
	if (SET_JUMP(ERROR_JUMP_BUFFER)) {
		JOB = 0;
		OPTION_FLAGS = options;
		SET_DEFAULT_OWNER_TAG(CALLER_OWNER_TAG);
		if (resultIsError == NOTHING_WRONG) return 0;
		if (INPUT_INDEX >= (unsigned)text && (unsigned)text + STRING_LENGTH(text) >= INPUT_INDEX)
			return INPUT_INDEX - (unsigned)text;
		else
			return STRING_LENGTH(text);
	}
	*isChangeable = 0;
	resultText = result;
	LINES_COMPILED = 0;
	textSegment = FP_SEG(text);
	node = PARSE_EXPRESSION_TEXT(&textSegment, (unsigned)text, 1);
	node = SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(node, 0), 0);
	if (IS_TO_MEMBER(node)) {
		*isChangeable = 0;
		toMember = TYPE_OF(node);
	} else {
		*isChangeable = IS_LVALUE(node);
		toMember = 0;
	}
	if (!sideEffects && !IS_SIDE_EFFECT_FREE(node)) _REPORT_ERROR(MSG_SIDE_EFFECTS);
	showFlags = 0;
	lowered = LOWER_EXPRESSION(node);
	if (toMember) {
		TYPE_OF(lowered) = toMember;
		EXPR_W(lowered, EXPR_KIND) = TYPE_W(toMember, TYPE_KIND);
	}
	if (CURRENT_TOKEN == TOK_COMMA) {
		p = (char *)INPUT_INDEX;
		while (IS_BLANK(*p)) p++;
		numberOfValues = RTL_ATOI(p);
		if (numberOfValues != 0) {
			*isChangeable = 0;
			if (CAN_BE_REPEATED(lowered))
				;
			else {
				INPUT_INDEX = (unsigned)p;
				_REPORT_ERROR(MSG_REPEAT_NEEDS_LVALUE);
			}
		}
		while (IS_DIGIT(*p)) p++;
		digitsWanted = 0;
		for (; *p; p++) {
			switch (TOLOWER(*p)) {
			case 'c':
				flag = SHOW_CHARS;
				break;
			case 'd':
				flag = SHOW_DECIMAL;
				break;
			case 'f':
				flag = 0;
				digitsWanted = RTL_ATOI(p + 1);
				while (IS_DIGIT(p[1])) p++;
				break;
			case 'm':
				flag = SHOW_MEMORY;
				break;
			case 'p':
				flag = SHOW_AREA;
				break;
			case 'r':
				flag = SHOW_NAMES;
				break;
			case 's':
				flag = SHOW_TEXT;
				break;
			case 'h':
			case 'x':
				flag = SHOW_HEX;
				break;
			default:
				INPUT_INDEX = (unsigned)p;
				_REPORT_ERROR(MSG_BAD_FORMAT);
			}
			if (flag & showFlags) {
				INPUT_INDEX = (unsigned)p;
				_REPORT_ERROR(MSG_BAD_FORMAT);
			}
			showFlags |= flag;
			if (showFlags & SHOW_MEMORY)
				if (CAN_BE_REPEATED(lowered))
					;
				else {
					INPUT_INDEX = (unsigned)p;
					_REPORT_ERROR(MSG_LVALUE_REQUIRED);
				}
		}
	} else
		numberOfValues = 0;
	if (*isChangeable) {
		resultType = TYPE_OF(lowered);
		if (EXPR_W(lowered, EXPR_OP) == EOP_BITS) {
			resultAt = findAddress(EXPR_W(lowered, EXPR_LEFT));
			resultFieldWidth = EXPR_B(lowered, EXPR_BIT_WIDTH);
			resultShift = EXPR_B(lowered, EXPR_BIT_SHIFT);
		} else {
			resultFieldWidth = 0;
			resultAt = findAddress(lowered);
		}
	}
	showExpression(lowered, result, isChangeable);
	JOB = 0;
	OPTION_FLAGS = options;
	SET_DEFAULT_OWNER_TAG(CALLER_OWNER_TAG);
	return 0;
}

/* Finds what an Inspector window is to show: TEXT is an expression, or else a type; *SEGMENT is where it lies. *REGISTERNUMBER: of a
   variable in a register, or -1; *HASADDRESS is 0 only with a type. Gives 0, or the place of the error, not 0; the message is in
   resultText */
int itemFromExpression(unsigned *segment, char *text, void far * far *at, bitPlace far *bits, unsigned far *type,
	unsigned far *registerNumber, int far *isPlace, int far *hasAddress)
{
	unsigned place;
	unsigned toMember;
	char options;
	int isFunction;
	int triedType;
	register unsigned lowered;
	register unsigned node;
	static unsigned char numberValue[10];	/* of an expression that has no address */

	options = OPTION_FLAGS;
	isFunction = 0;
	triedType = 0;
	CALLER_OWNER_TAG = GET_DEFAULT_OWNER_TAG();
	SET_DEFAULT_OWNER_TAG(SESSION_OWNER_TAG);
	OPTION_FLAGS = CPP_MODE ? 3 : 0;
	resultIsError = NOTHING_WRONG;
	if (SET_JUMP(ERROR_JUMP_BUFFER)) {
		unsigned itsType;

		itsType = 0;
		if (!triedType) {
			char *begin;
			char message[128];

			triedType = 1;
			RTL_STRNCPY(message, resultText, sizeof(message));
			begin = text;
			BEGIN_EXPRESSION_TEXT(segment, (unsigned)text);
			if (TOKEN_IS_TYPE_START(&CURRENT_TOKEN_RECORD))
				if (SET_JUMP(ERROR_JUMP_BUFFER)) {
					itsType = 0;
					RTL_STRNCPY(resultText, message, sizeof(message));
					text = begin;
				} else {
					itsType = PARSE_TYPE_NAME(3);
					if (CURRENT_TOKEN) itsType = 0;
				}
		}
		JOB = 0;
		OPTION_FLAGS = options;
		SET_DEFAULT_OWNER_TAG(CALLER_OWNER_TAG);
		if (itsType) {
			*hasAddress = 0;
			*isPlace = 0;
			*type = GET_TYPE_DEBUG_ID(itsType);
			return 0;
		} else {
			char far *start;
			unsigned n;

			start = MK_FP(*segment, text);
			n = INPUT_INDEX - (unsigned)start;
			if (n == 0) n++;
			if (STRING_LENGTH(start) >= n) return n;
			return STRING_LENGTH(start);
		}
	}
	LINES_COMPILED = 0;
	node = PARSE_EXPRESSION_TEXT(segment, (unsigned)text, 1);
	node = SIMPLIFY_EXPRESSION(ANALYZE_EXPRESSION(node, 0, 0), 0);
	if (EXPR_W(node, EXPR_OP) == EOP_DEREF && EXPR_FLAGS[TYPE_W(TYPE_OF(EXPR_W(node, EXPR_LEFT)), TYPE_KIND)] & POINTER_KIND
		&& TYPE_B(TYPE_OF(EXPR_W(node, EXPR_LEFT)), TYPE_ATTRS) & REFERENCE)
		node = EXPR_W(node, EXPR_LEFT);
	if (EXPR_W(node, EXPR_OP) == EOP_ADDR && TYPE_W(TYPE_OF(EXPR_W(node, EXPR_LEFT)), TYPE_KIND) == TK_ARRAY)
		node = EXPR_W(node, EXPR_LEFT);
	place = EXPR_W(node, EXPR_OP) == EOP_DEREF ? EXPR_W(node, EXPR_LEFT) : node;
	if (EXPR_W(place, EXPR_OP) == EOP_CONST && EXPR_FLAGS[TYPE_W(TYPE_OF(place), TYPE_KIND)] & POINTER_KIND
		&& TYPE_W(TYPE_W(TYPE_OF(place), TYPE_TARGET), TYPE_KIND) == TK_FUNCTION) {
		node = place;
		TYPE_OF(node) = TYPE_W(TYPE_OF(node), TYPE_TARGET);
		isFunction = 1;
	}
	*type = GET_TYPE_DEBUG_ID(TYPE_OF(node));
	*isPlace = IS_LVALUE(node);
	toMember = IS_TO_MEMBER(node) ? TYPE_OF(node) : 0;
	bits->width = 0;
	bits->shift = 0;
	lowered = LOWER_EXPRESSION(node);
	if (toMember) {
		TYPE_OF(lowered) = toMember;
		EXPR_W(lowered, EXPR_KIND) = TYPE_W(toMember, TYPE_KIND);
	}
	*hasAddress = 1;
	*registerNumber = -1;
	if (*isPlace || toMember && EXPR_W(lowered, EXPR_OP) == EOP_SYMBOL) {
		resultType = TYPE_OF(lowered);
		if (EXPR_W(lowered, EXPR_OP) == EOP_SYMBOL) {
			symbol far *s;

			s = readEntry(T_SYMBOLS, EXPR_W(lowered, EXPR_LEFT), 0);
			if (s->flags.class == SC_REGISTER) *registerNumber = s->segment;	/* everywhere else the register is
				s->offset; but an Inspector of a variable in DI shows the right register and value when run */
		} else if (EXPR_W(lowered, EXPR_OP) == EOP_BITS) {
			bits->width = EXPR_B(lowered, EXPR_BIT_WIDTH);
			bits->shift = EXPR_B(lowered, EXPR_BIT_SHIFT);
			lowered = EXPR_W(lowered, EXPR_LEFT);
		} else if (EXPR_W(lowered, EXPR_OP) == EOP_REGISTER)
			*registerNumber = EXPR_W(lowered, EXPR_RIGHT);
		*at = findAddress(lowered);
	} else if (isFunction)
		*at = (void far *)EXPR_L(lowered, EXPR_VALUE);
	else {
		lowered = valueNode(lowered);
		if (EXPR_W(lowered, EXPR_OP) == EOP_CONST)
			RTL_MEMMOVE(numberValue, VALUE_AT(lowered), sizeof(long));
		else if (EXPR_W(lowered, EXPR_OP) == EOP_REAL) {
			extended real;

			RTL_MEMMOVE(&real, VALUE_AT(lowered), sizeof(real));
			if (EXPR_W(lowered, EXPR_KIND) == TK_DOUBLE) RTL_LDOUBLE_TO_DOUBLE(&real, (double far *)numberValue);
			else if (EXPR_W(lowered, EXPR_KIND) == TK_FLOAT) RTL_LDOUBLE_TO_FLOAT(&real, (float far *)numberValue);
			else if (EXPR_W(lowered, EXPR_KIND) == TK_LDOUBLE) RTL_MEMMOVE(numberValue, &real, sizeof(real));
			else _REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
		} else
			_REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
#ifdef BCX
		if (haveExtended) {		/* it is read like a value of the program */
			storeInProgram(serverBlock, numberValue, sizeof(numberValue));
			*at = serverBlock;
		} else
#endif
		*at = numberValue;
	}
	JOB = 0;
	OPTION_FLAGS = options;
	SET_DEFAULT_OWNER_TAG(CALLER_OWNER_TAG);
	return 0;
}

/* whether the condition of a breakpoint is not 0: 1 or 0; or how far the text was read when an error was found, plus 1 */
int conditionMet(char far *text, char far *message)
{
	static unsigned conditionSegment;	/* as textSegment */
	char options;
	register unsigned lowered;
	register unsigned node;

	options = OPTION_FLAGS;
	CALLER_OWNER_TAG = GET_DEFAULT_OWNER_TAG();
	SET_DEFAULT_OWNER_TAG(SESSION_OWNER_TAG);
	inspectedPlace = DEBUG_PLACE;
	OPTION_FLAGS = CPP_MODE ? 3 : 0;
	resultIsError = NOTHING_WRONG;
	if (SET_JUMP(ERROR_JUMP_BUFFER)) {
		JOB = 0;
		OPTION_FLAGS = options;
		SET_DEFAULT_OWNER_TAG(CALLER_OWNER_TAG);
		if (INPUT_INDEX >= (unsigned)text && (unsigned)text + STRING_LENGTH(text) >= INPUT_INDEX)
			return INPUT_INDEX - (unsigned)text + 1;
		else
			return STRING_LENGTH(text) + 1;
	}
	resultText = message;
	LINES_COMPILED = 0;
	conditionSegment = FP_SEG(text);
	node = PARSE_EXPRESSION_TEXT(&conditionSegment, (unsigned)text, 1);
	node = SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(node, 0), 0);
	lowered = LOWER_EXPRESSION(node);
	if (EXPR_FLAGS[EXPR_W(lowered, EXPR_KIND)] & (POINTER_KIND | NUMBER_KIND)) {
		lowered = valueNode(lowered);
		JOB = 0;
		OPTION_FLAGS = options;
		SET_DEFAULT_OWNER_TAG(CALLER_OWNER_TAG);
		if (EXPR_W(lowered, EXPR_OP) == EOP_CONST)
			return EXPR_L(lowered, EXPR_VALUE) != 0;
		else if (EXPR_W(lowered, EXPR_OP) == EOP_REAL) {
			char far *p;
			char n;

			p = VALUE_AT(lowered);
			for (n = 9; n; --n)		/* without the last byte, sign and exponent */
				if (*p++) return 1;
		} else
			_REPORT_ERROR(MSG_EXPRESSION_SCALAR_TYPE);
	} else
		_REPORT_ERROR(MSG_EXPRESSION_SCALAR_TYPE);
	SET_DEFAULT_OWNER_TAG(CALLER_OWNER_TAG);
	return 0;
}

/* Works out TEXT as a value of resultType and puts it where `result...' say; *VALUE: its node. Gives 0 or the place of the error */
static int near assignExpression(char far *text, char far *message, unsigned far *value)
{
	register unsigned node;
	unsigned result;

	resultIsError = NOTHING_WRONG;
	if (SET_JUMP(ERROR_JUMP_BUFFER)) {
		JOB = 0;
		if (resultIsError == NOTHING_WRONG) return 0;
		if (INPUT_INDEX >= (unsigned)text && (unsigned)text + STRING_LENGTH(text) >= INPUT_INDEX)
			return INPUT_INDEX - (unsigned)text;
		else
			return STRING_LENGTH(text);
	}
	resultText = message;
	LINES_COMPILED = 0;
	newValueSegment = FP_SEG(text);
	node = PARSE_EXPRESSION_TEXT(&newValueSegment, (unsigned)text, 0);
	node = MAKE_CAST_NODE(resultType, node);
	node = SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(node, 0), 0);
	result = valueNode(LOWER_EXPRESSION(node));
	if (resultFieldWidth) {
		unsigned bits;
		unsigned mask;
#ifdef BCX
		unsigned word;

		mask = (1 << resultFieldWidth) - 1;
		bits = EXPR_W(result, EXPR_VALUE) & mask;
		word = loadWord(resultAt);
		word &= ~(mask << resultShift);
		word |= bits << resultShift;
		storeWord(resultAt, word);
#else
		unsigned far *at;

		mask = (1 << resultFieldWidth) - 1;
		bits = EXPR_W(result, EXPR_VALUE) & mask;
		at = resultAt;
		*at &= ~(mask << resultShift);
		*at |= bits << resultShift;
#endif
	} else
		storeValue(resultAt, result);
	JOB = 0;
	*value = result;
	return 0;
}

/* gives what expressionAsText() has shown last a new value; RESULT: the value as text, or a message */
int modifyExpressionValue(char far *text, char far *result)
{
	unsigned value;
	int simple;
	register int error;

	error = assignExpression(text, result, &value);
	if (!error) showExpression(value, result, &simple);
	return error;
}

/* gives a part that an Inspector window shows a new value */
int assignThePart(void far *at, bitPlace bits, unsigned type, char far *text, char far *message)
{
	unsigned value;

	resultAt = at;
	resultFieldWidth = bits.width;
	resultShift = bits.shift;
	resultType = compilerType(type);
	return assignExpression(text, message, &value);
}

/* Makes the compiler's type for a struct, union or class of the program, without members: getMember() asks for them in the symbol table.
   NUMBER: of a class in T_CLASSES; the compiler has it as its index for debug information */
static unsigned near newClass(unsigned kind, unsigned size, unsigned number)
{
	register unsigned type;

	type = CREATE_TYPE(kind == TID_UNION ? TK_UNION : TK_STRUCT);
	TAG_W(TAG_OF(type), TAG_MEMBERS) = 0;
#ifdef TC101
	TYPE_W(type, TYPE_TAG_BODY) = type;
#endif
	TAG_W(TAG_OF(type), TAG_SYMBOL) = 0;
	if (kind == TID_CLASS) {
		TAG_W(TAG_OF(type), TAG_DEBUG_CLASS_INDEX) = number;
		CLASS_FLAGS_OF(type) = IS_CLASS | (MODEL_FAR_DATA ? TAGF_FAR_CLASS : TAGF_NEAR_CLASS);
#ifndef TC101
		if (farTables(number)) TAG_W(TAG_OF(type), TAG_CLASS_FLAGS) |= TAGF_HUGE_CLASS;
#endif
	} else {
		TAG_W(TAG_OF(type), TAG_DEBUG_CLASS_INDEX) = 0;
		CLASS_FLAGS_OF(type) = 0;
	}
	TAG_W(TAG_OF(type), TAG_FRIEND_OF) = 0;
	TAG_W(TAG_OF(type), TAG_BASES) = 0;
	TAG_W(TAG_OF(type), TAG_ACCESS_DECLS) = 0;
	TAG_W(TAG_OF(type), TAG_VTABLE_SIZE) = 0;
	TAG_W(TAG_OF(type), TAG_VTABLE_SYMBOL) = 0;
	TAG_W(TAG_OF(type), TAG_SIZE) = TAG_W(TAG_OF(type), TAG_OWN_SIZE) = size;
	classesMade = LIST_CONS(classesMade, type);
	return type;
}

/* the same, but each only once. NUMBERINTYPES: in T_TYPES, or 0 when only the class is known */
static unsigned near classType(unsigned numberInTypes, unsigned number, unsigned size, unsigned kind)
{
#ifdef TC101
	unsigned char found = 0;
	register unsigned type;
	register unsigned cell;

	cell = classesMade;
	CONS_W(0, CONS_VALUE) = 0;		/* the end of the list */
	while ((type = CONS_W(cell, CONS_VALUE)) != 0 && !found)
		if (numberInTypes && GET_TYPE_DEBUG_ID(type) == numberInTypes)
			found = 1;
		else if ((!numberInTypes || !GET_TYPE_DEBUG_ID(type)) && kind == TID_CLASS
			&& CLASS_FLAGS_OF(type) & IS_CLASS && TAG_W(TAG_OF(type), TAG_DEBUG_CLASS_INDEX) == number) {
			if (numberInTypes) SET_TYPE_DEBUG_ID(type, numberInTypes);
			TAG_W(TAG_OF(type), TAG_SIZE) = TAG_W(TAG_OF(type), TAG_OWN_SIZE) = size;
			found = 1;
		} else
			cell = CONS_W(cell, CONS_NEXT);
	if (!type) {
		type = newClass(kind, size, number);
		SET_TYPE_DEBUG_ID(type, numberInTypes);
		if (kind == TID_CLASS) copyBases(number, type);
	}
	return type;
#else
	register unsigned cell;
	register unsigned type;

	cell = classesMade;
	while (CONS_W(cell, CONS_VALUE) != 0) {
		type = CONS_W(cell, CONS_VALUE);
		if (numberInTypes && GET_TYPE_DEBUG_ID(type) == numberInTypes)
			return type;
		else if ((!numberInTypes || !GET_TYPE_DEBUG_ID(type)) && kind == TID_CLASS
			&& TAG_W(TAG_OF(type), TAG_CLASS_FLAGS) & IS_CLASS && TAG_W(TAG_OF(type), TAG_DEBUG_CLASS_INDEX) == number) {
			if (numberInTypes) SET_TYPE_DEBUG_ID(type, numberInTypes);
			TAG_W(TAG_OF(type), TAG_SIZE) = TAG_W(TAG_OF(type), TAG_OWN_SIZE) = size;
			return type;
		} else
			cell = CONS_W(cell, CONS_NEXT);
	}
	type = newClass(kind, size, number);
	SET_TYPE_DEBUG_ID(type, numberInTypes);
	if (kind == TID_CLASS) copyBases(number, type);
	return type;
#endif
}

/* gives TYPE the base class with the number CLASS, whose part lies at OFFSET; returns that one's type */
unsigned addBaseClass(unsigned type, unsigned class, unsigned offset, int isVirtual)
{
	unsigned derived;
	register unsigned item;
#ifdef TC101
	register unsigned base;
	unsigned cell;

	derived = type;
	cell = classesMade;
	CONS_W(0, CONS_VALUE) = 0;		/* the end of the list */
	while ((base = CONS_W(cell, CONS_VALUE)) != 0 && TAG_W(TAG_OF(base), TAG_DEBUG_CLASS_INDEX) != class)
		cell = CONS_W(cell, CONS_NEXT);
#else
	unsigned base;
	register unsigned cell;

	derived = type;
	cell = classesMade;
	while (CONS_W(cell, CONS_VALUE) && TAG_W(TAG_OF(CONS_W(cell, CONS_VALUE)), TAG_DEBUG_CLASS_INDEX) != class)
		cell = CONS_W(cell, CONS_NEXT);
	base = CONS_W(cell, CONS_VALUE);
#endif
	if (base) {
		for (item = TAG_W(TAG_OF(derived), TAG_BASES); item; item = BASE_W(item, BASE_NEXT))
			if (BASE_W(item, BASE_TYPE) == base) return base;
	} else
		base = newClass(TID_CLASS, 0, class);
	item = POOL_ALLOC_REUSE(&BASE_LIST_SEG, 9);
	BASE_W(item, BASE_TYPE) = base;
	BASE_W(item, BASE_OFFSET) = offset;
	BASE_B(item, BASE_PUBLIC) = 1;
	BASE_B(item, BASE_VIRTUAL) = isVirtual;
	BASE_B(item, BASE_USED) = 0;
	BASE_W(item, BASE_NEXT) = TAG_W(TAG_OF(derived), TAG_BASES);
	TAG_W(TAG_OF(derived), TAG_BASES) = item;
	return base;
}

/* of a symbol in a register, by its number: the register's place in `registers'; a high half is 1 more than its word */
char registerPlaces[] = {
	0, 4, 6, 2, 24, 8, 10, 12,	/* AX CX DX BX SP BP SI DI */
	0, 4, 6, 2, 1, 5, 7, 3,		/* AL CL DL BL AH CH DH BH */
	16, 20, 26, 14			/* ES CS SS DS */
};
/* the compiler's plain type for a TID_, or 0: none */
static char plainKinds[] = {
	TK_VOID, 0, 0, 0, TK_CHAR, TK_SHORT, TK_LONG, 0,
	TK_UCHAR, TK_USHORT, TK_ULONG, 0, TK_CHAR, TK_FLOAT, 0, TK_DOUBLE,
	TK_LDOUBLE, 0, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, 0, 0,
	0, 0, TK_SHORT, 0, TK_VOID, 0, 0, 0,
	TK_UCHAR, TK_UCHAR, TK_UCHAR, TK_USHORT, 0, 0, 0, TK_LDOUBLE,
	0, 0, 0, 0, 0
};
/* TYPE_PTR_MODE of a near pointer, by its info: the segment register it belongs to */
static char pointerModes[] = { 0, 1, 2, 3, 4, 0, 0 };

typedef struct { unsigned char id; unsigned name; long size; unsigned to; } hugeArray;
#define TID_HUGE_ARRAY	0x1B

/* the compiler's type for type TYPE of the program */
unsigned compilerType(unsigned type)
{
	int kind;
	wholeType t;
	register unsigned result;

	if (!type) _REPORT_ERROR(MSG_NO_TYPE);
	readEntry(T_TYPES, type, &t);
	switch (t.id) {
	default:
		kind = plainKinds[t.id];
		if (kind == 0) _REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
		result = BCC_TYPE_PTR[kind];
		break;
	case TID_NEAR:
	case TID_NEAR_REF:
	case TID_NAMED_SEG:
		result = MAKE_POINTER_TYPE(compilerType(t.to), TK_NEAR_PTR, 0);
		if (t.id == TID_NEAR_REF) TYPE_B(result, TYPE_ATTRS) |= REFERENCE;
		TYPE_B(result, TYPE_PTR_MODE) = pointerModes[t.info];
		break;
	case TID_TO_MEMBER:
		result = MAKE_POINTER_TYPE(compilerType(t.to), TK_NEAR_PTR, 0);
		TYPE_B(result, TYPE_PTR_MODE) = TO_MEMBER;
		TYPE_W(TYPE_W(result, TYPE_TARGET), TYPE_MEMBER_CLASS) = classType(0, t.more[0], 0, TID_CLASS);
		break;
	case TID_FAR:
	case TID_FAR_REF:
		result = MAKE_POINTER_TYPE(compilerType(t.to), t.info ? TK_HUGE_PTR : TK_FAR_PTR, 0);
		if (t.id == TID_FAR_REF) TYPE_B(result, TYPE_ATTRS) |= REFERENCE;
		break;
	case TID_SEG:
		result = MAKE_POINTER_TYPE(compilerType(t.to), TK_SEG_PTR, 0);
		break;
	case TID_ARRAY:
		result = CREATE_TYPE(TK_ARRAY);
		TYPE_W(result, TYPE_TARGET) = compilerType(t.to);
		TYPE_L(result, TYPE_ARRAY_COUNT) = (long)t.size / TYPE_SIZE(TYPE_W(result, TYPE_TARGET));
		if (CPP_MODE) TYPE_W(result, TYPE_DIM_EXPR) = 0;
		break;
#ifndef TC101
	case TID_HUGE_ARRAY:
		result = CREATE_TYPE(TK_ARRAY);
		TYPE_W(result, TYPE_TARGET) = compilerType(((hugeArray _ss *)&t)->to);
		TYPE_L(result, TYPE_ARRAY_COUNT) = ((hugeArray _ss *)&t)->size / TYPE_SIZE(TYPE_W(result, TYPE_TARGET));
		TYPE_B(result, TYPE_ATTRS) |= HUGE_ARRAY;
		if (CPP_MODE) TYPE_W(result, TYPE_DIM_EXPR) = 0;
		break;
#endif
	case TID_STRUCT:
	case TID_UNION:
		result = classType(type, 0, t.size, t.id);
		break;
	case TID_CLASS:
		result = classType(type, t.to, t.size, TID_CLASS);
		break;
	case TID_ENUM:
		result = CREATE_TYPE(TK_ENUM);
		ENUM_BASE_TYPE(result) = DEBUG_INT_SIZE == t.size ? INT_TYPE : t.size == 1 ? BCC_TYPE_PTR[TK_CHAR] : LONG_TYPE;
		TAG_W(TAG_OF(result), TAG_MEMBERS) = type;
		TAG_W(TAG_OF(result), TAG_SYMBOL) = 0;
		break;
	case TID_FUNCTION:
	case TID_SPECIAL:
		result = IMPLICIT_FUNC_TYPE;
		break;
	}
	SET_TYPE_DEBUG_ID(result, type);
	return result;
}

/* the node for symbol S of the program, whose number is foundNumber; NAME: a record in NAME_POOL_SEG */
static unsigned near nodeForSymbol(symbol far *s, REGISTER_20 unsigned type, unsigned name, unsigned class)
{
	unsigned prepared;
	register unsigned entry;
	REGISTER_101 unsigned node;
	unsigned space;
	unsigned pointer;

	if (class == AS_THE_SYMBOL) class = s->flags.class;
	if (class == SC_CONSTANT) space = SPACE_CONSTANT;
	else if (TYPE_W(type, TYPE_KIND) == TK_FUNCTION) space = SPACE_FUNCTION;
	else space = SPACE_VARIABLE;
	entry = ALLOC_SYMBOL_ENTRY(name, space);
	SYM_W(entry, SYM_STORAGE) = 0;
	SYM_W(entry, SYM_TYPE) = type;
	switch (class) {
	case SC_CONSTANT:
		STORAGE(entry, ST_ENUMERATOR);
		SYM_L(entry, SYM_CONST_VALUE) = (long)FAR_POINTER(s->segment, s->offset);
		break;
	case SC_REGISTER:
		STORAGE(entry, ST_REGISTER);
		SYM_B(entry, SYM_FLAGS) = 8;
		prepared = PREPARE_SYMBOL(entry);
		SET_SYMBOL_SEGMENT_HOOK(prepared, registerPlaces[(unsigned char)s->offset]);
		SET_PREPARED_FLAGS(prepared, 8);
		break;
	case SC_STATIC:
	case SC_ABSOLUTE:
		STORAGE(entry, ST_STATIC);
		if (TYPE_W(type, TYPE_KIND) == TK_FUNCTION) {
			FUNC_FLAGS_OF(entry) = 0;
			SYM_B(entry, SYM_INLINE_ACCESS) = SYM_B(entry, SYM_INLINE_ACCESS) & 0xFC;
			if (CPP_MODE) {
				SYM_W(entry, SYM_NEXT_OVERLOAD) = 0;
				SYM_W(entry, SYM_VIRTUAL_INDEX) = 0;
			}
		}
		break;
	case SC_AUTO:
		SYM_B(entry, SYM_FLAGS) = 2;
		if (scopeFunction != DEBUG_PLACE.function) {	/* of a caller: BP is not that function's */
			pointer = MAKE_POINTER_TYPE(type, TK_NEAR_PTR, 0);
			TYPE_B(pointer, TYPE_PTR_MODE) = SS_POINTER;
			return MAKE_UNARY_NODE(TOK_STAR, MAKE_INT_CONSTANT(pointer, (long)FAR_POINTER(savedRegisters.ss, frameBp + s->offset)));
		} else
			STORAGE(entry, ST_AUTO);
		break;
	default:
		_REPORT_ERROR(MSG_IMPROPER_USE_TYPEDEF);
	}
	node = MAKE_SYMBOL_NODE(entry);
	EXPR_W(node, EXPR_SCOPE_CLASS) = 0;
	EXPR_W(node, EXPR_QUAL_FLAGS) = foundNumber;	/* SHOWVAL.C and localOfFunction() take the symbol's number from there */
	return node;
}

/* module.name (the compiler part asks) */
unsigned moduleSymbolNode(REGISTER_20 unsigned module, unsigned name)
{
	register moduleRecord near *p;
	symbol near *s;
	REGISTER_101 unsigned n;
	unsigned type;
	char text[NAME_ROOM];

	p = 0;
	for (n = 0; n < tableHeader.modules; n++, p++)
		if (STRING_COMPARE_NOCASE(loadName(FIELD(allModules, p, name)), NAME_AT(module)) == 0) break;
	if (n >= tableHeader.modules) _REPORT_ERROR(MSG_UNDEFINED_SYMBOL, NAME_TEXT_COPY(module));
	STRING_COPY(text, NAME_AT(name));
	s = searchScope(FIELD(allModules, p, symbols), FIELD(allModules, p, symbolCount), text, 0, 0, 0);
	if (!s) _REPORT_ERROR(foundNumber ? MSG_AMBIGUITY_BETWEEN : MSG_UNDEFINED_SYMBOL, (char far *)text);
	type = compilerType(s->type);
	return nodeForSymbol(s, type, name, SC_STATIC);
}

/* this->name; THISSYMBOL: the program's `this'; CLASS: 0, or the base class that name is a member of */
static unsigned near memberOfThis(REGISTER_20 unsigned class, symbol far *thisSymbol, unsigned name)
{
	register unsigned node;

	node = nodeForSymbol(thisSymbol, compilerType(thisSymbol->type), THIS_NAME, AS_THE_SYMBOL);
	if (class) node = MAKE_CAST_NODE(MAKE_POINTER_TYPE(class, 0, 0), node);
	node = MAKE_UNARY_NODE(TOK_STAR, node);
	return MAKE_BINARY_NODE(TOK_DOT, node, MAKE_MEMBER_NAME_NODE(name, 0));
}

/* a name without a class: LOCALS, OTHERS: whether to look among the local names and among the others */
static unsigned near nodeForVariable(unsigned name, int locals, int others)
{
	unsigned node;
	char text[NAME_ROOM];
	register symbol near *s;

	STRING_COPY(text, NAME_AT(name));
	if (namesAreRepeated) s = foundBefore();
	else s = findSymbol(text, locals, others, 0, 0);
	if (!s) {
		if (outOfScope) {			/* a member of the object whose function this is */
			symbol thisSymbol;

			if (namesAreSaved) noteFound();
			readEntry(T_SYMBOLS, foundNumber, &thisSymbol);
			return memberOfThis(0, &thisSymbol, name);
		}
		_REPORT_ERROR(foundNumber ? (unsigned)foundNumber + 1 ? MSG_NO_OVERLOADED_FUNCTIONS : MSG_INACTIVE_SCOPE : MSG_UNDEFINED_SYMBOL,
			(char far *)text);
	} else {
		if (namesAreSaved) noteFound();
		if (s->type)
			node = nodeForSymbol(s, compilerType(s->type), name, AS_THE_SYMBOL);
		else {
			node = MAKE_MEMBER_NAME_NODE(name, 0);
			EXPR_W(node, EXPR_RIGHT) = 0;
		}
	}
	return node;
}

/* the program's symbol for a static member or a function of a class: by the name that the compiler makes of both */
static symbol near * near findClassSymbol(unsigned name, REGISTER_20 unsigned class)
{
	register unsigned entry;

	entry = ALLOC_SYMBOL_ENTRY(name, SPACE_VARIABLE);
	SYM_W(entry, SYM_TYPE) = INT_TYPE;
	SYM_W(entry, SYM_OWNER_CLASS) = TAG_W(TAG_OF(class), TAG_SYMBOL);
	SYM_B(entry, SYM_FLAGS) |= 0x10;
	return findSymbol(MANGLE_SYMBOL_NAME(entry), 0, 1, 0, 0);
}

/* a name in the expression, CLASS::name when CLASS is not 0 (the compiler part asks) */
unsigned nodeForName(REGISTER_20 unsigned name, unsigned class, char isDestructor)
{
	REGISTER_101 unsigned node;
	int type;
	int number;

	if (isDestructor)
		node = nodeForVariable(name, 0, 1);
	else if (!class) {
		register unsigned entry;

		number = FIND_PSEUDO_REGISTER(name, &type);
		if (number >= 0) {
			if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) _REPORT_ERROR(MSG_UNDEFINED_SYMBOL, NAME_TEXT_COPY(name));
			entry = ALLOC_SYMBOL_ENTRY(name, SPACE_VARIABLE);
			SYM_W(entry, SYM_TYPE) = type;
			STORAGE(entry, ST_REGISTER);
			SYM_W(entry, SYM_STORAGE) = 0;
			SET_SYMBOL_SEGMENT_HOOK(PREPARE_SYMBOL(entry), number);
			node = MAKE_SYMBOL_NODE(entry);
		} else
			node = nodeForVariable(name, 1, 1);
	} else {
		register symbol near *s;

		s = findClassSymbol(name, class);
		if (s) {
			if (s->type) {
				type = compilerType(s->type);
				node = nodeForSymbol(s, type, name, AS_THE_SYMBOL);
				EXPR_W(node, EXPR_SCOPE_CLASS) = class;
			} else {
				node = MAKE_MEMBER_NAME_NODE(name, 0);
				EXPR_W(node, EXPR_RIGHT) = class;
			}
		} else {
			s = getInstance(0);
			if (s) node = memberOfThis(class, s, name);
			else _REPORT_ERROR(outOfScope ? MSG_INACTIVE_SCOPE : MSG_EXPRESSION_SYNTAX);
		}
	}
	return node;
}

/* Takes the static NAME, which has no type in the program, as one of TYPE; 0: there is none (the compiler part asks) */
unsigned nodeOfStatic(unsigned name, unsigned type)
{
	char text[NAME_ROOM];
	register symbol near *s;
	register unsigned node;

	STRING_COPY(text, NAME_AT(name));
	s = findSymbol(text, 1, 1, 0, 0);
	if (!s) return 0;
	if (s->type) return 0;
	if (s->flags.class != SC_STATIC) return 0;
	node = nodeForSymbol(s, type, name, SC_STATIC);
	TYPE_OF(node) = type;
	EXPR_B(node, EXPR_NODE_FLAGS) = 1;
	return node;
}

/* the compiler's type for a typedef of the program or, with ISTAG or in C++, for a struct, union, class or enum; or 0 (the compiler part
   asks) */
unsigned findProgramType(unsigned name, int isTag)
{
	unsigned type;
	int tags;
	char text[NAME_ROOM];
	register symbol near *s;
	register unsigned entry;

	type = 0;
	tags = isTag ? 1 : CPP_MODE ? 2 : 0;
	STRING_COPY(text, NAME_AT(name));
	s = findSymbol(text, 1, 1, tags, 0);
	if (s && (s->flags.class == SC_TYPEDEF || tags && s->flags.class == SC_TAG)) {
		type = compilerType(s->type);
		if (tags && EXPR_FLAGS[TYPE_W(type, TYPE_KIND)] & TAG_KIND) {
			entry = ALLOC_SYMBOL_ENTRY(name, SPACE_TAG);
			SYM_W(entry, SYM_TYPE) = type;
			SYM_B(entry, SYM_FLAGS) = 0;
			SYM_B(entry, SYM_STORAGE_CLASS) = SYM_B(entry, SYM_STORAGE_CLASS) & 7
				| ((s->flags.class == SC_TYPEDEF ? ST_TYPEDEF : ST_TAG) & 0x1F) << 3;
			TAG_W(TAG_OF(type), TAG_SYMBOL) = entry;
		}
	}
	return type;
}

/* the class that the current token names, in front of `::' (the compiler part asks) */
unsigned needProgramClass(void)
{
	register unsigned type;

	type = findProgramType(CURRENT_TOKEN_VALUE, 0);
	if (!type || !(EXPR_FLAGS[TYPE_W(type, TYPE_KIND)] & TAG_KIND) || !(CLASS_FLAGS_OF(type) & IS_CLASS))
		_REPORT_ERROR(MSG_TYPE_QUALIFIER_MUST, NAME_TEXT_COPY(CURRENT_TOKEN_VALUE));
	return type;
}

/* function.name: a local variable (the compiler part asks) */
unsigned localOfFunction(unsigned node)
{
	symbol near *found;
	segmentRecord far *where;
	unsigned end;
	unsigned function;
	unsigned number;
	unsigned scopesEnd;
	unsigned result;
	scope block;
	char text[NAME_ROOM];
	register symbol near *s;
	REGISTER_20 unsigned name;

	name = EXPR_W(EXPR_W(node, EXPR_RIGHT), EXPR_LEFT);
	result = 0;
	STRING_COPY(text, NAME_AT(name));
	function = EXPR_W(EXPR_W(node, EXPR_LEFT), EXPR_QUAL_FLAGS);
	firstFrame();
	while (nextFrame())			/* the outermost call of the function wins */
		if (functionNumber == function) {
			debugPlace place;
			segmentRecord far *segment;

			place = inspectedPlace;
			segment = findSegment(frameCs, frameIp);
			placeFlags.hasModule = placeFlags.inFrame = 1;
			scopeFunction = function;
			currentModule = NEAR_RECORD(moduleRecord, segment->module);
			currentScope = blockWithOffset(segment, frameIp, 0);
			s = findSymbol(text, 1, 0, 0, 0);
			if (!s) {
				if (outOfScope) {
					symbol thisSymbol;

					readEntry(T_SYMBOLS, foundNumber, &thisSymbol);
					result = memberOfThis(0, &thisSymbol, name);
				} else
					_REPORT_ERROR(MSG_UNDEFINED_SYMBOL, (char far *)text);
			} else
				result = nodeForSymbol(s, compilerType(s->type), name, AS_THE_SYMBOL);
			inspectedPlace = place;
		}
	if (!result) {				/* the function does not run: only its statics have a value */
		STRING_COPY(text, NAME_AT(SYM_W(EXPR_W(EXPR_W(node, EXPR_LEFT), EXPR_LEFT), SYM_NAME)));
		s = findSymbol(text, 0, 1, 0, 0);
		where = findSegment(s->segment, s->offset);
		STRING_COPY(text, NAME_AT(name));
		if (!where) _REPORT_ERROR(MSG_UNDEFINED_SYMBOL, (char far *)text);
		number = blockWithOffset(where, s->offset, &block);
		if (!number) _REPORT_ERROR(MSG_UNDEFINED_SYMBOL, (char far *)text);
		scopesEnd = where->scopes + where->scopeCount;
		end = block.offset + block.length;
		while (number < scopesEnd && block.offset < end) {
			readEntry(T_SCOPES, number, &block);
			found = searchScope(block.symbols, block.symbolCount, text, 0, 0, 0);
			if (found) {
				if (found->flags.class != SC_STATIC && found->flags.class != SC_ABSOLUTE)
					_REPORT_ERROR(MSG_UNDEFINED_SYMBOL, (char far *)text);
				result = nodeForSymbol(found, compilerType(found->type), name, AS_THE_SYMBOL);
				break;
			}
			number++;
		}
	}
	if (!result) _REPORT_ERROR(MSG_UNDEFINED_SYMBOL, (char far *)text);
	return ANALYZE_AND_DECAY(result, 0);
}

/* object.name: finds the member in the program's symbol table (the compiler part asks) */
unsigned getMember(unsigned node)
{
	wholeType t;
	char text[NAME_ROOM];
	register unsigned member;

	STRING_COPY(text, NAME_AT(EXPR_W(EXPR_W(node, EXPR_RIGHT), EXPR_LEFT)));
	readEntry(T_TYPES, GET_TYPE_DEBUG_ID(TYPE_OF(EXPR_W(node, EXPR_LEFT))), &t);
	if (CPP_MODE && t.id == TID_CLASS) {
		unsigned value;
		void far *at;
		unsigned number;
		bitPlace bits;
		int message;
		int class;
		unsigned object;
		unsigned type;

		class = t.to;
		object = EXPR_W(node, EXPR_LEFT);
		type = EXPR_W(EXPR_W(node, EXPR_RIGHT), EXPR_RIGHT);
		if (type) {			/* object.class::name */
			unsigned kind;

			readEntry(T_TYPES, GET_TYPE_DEBUG_ID(type), &t);
			class = -t.to;
			kind = EXPR_W(object, EXPR_OP) == EOP_DEREF ? TYPE_W(TYPE_OF(EXPR_W(object, EXPR_LEFT)), TYPE_KIND) : 0;
			object = MAKE_UNARY_NODE(TOK_AMPERSAND, object);
			object = MAKE_CAST_NODE(MAKE_POINTER_TYPE(type, kind, 0), object);
			object = MAKE_UNARY_NODE(TOK_STAR, object);
			object = ANALYZE_AND_DECAY(object, 0);
		}
		object = SIMPLIFY_EXPRESSION(object, 0);
		value = valueNode(LOWER_EXPRESSION(object));
		if (EXPR_W(value, EXPR_OP) != EOP_CONST) _REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
		message = MSG_FIELD_AMBIGUOUS;
		switch (memberOfClass(class, text, (void far *)EXPR_L(value, EXPR_VALUE), &at, &number, &bits)) {
		case 0:
			break;
		case 1:
			message = MSG_NOT_MEMBER;
		default:
			STRING_COPY(TOKEN_TEXT_BUFFER, loadName(t.name));
			_REPORT_ERROR(message, (char far *)text, (char far *)TOKEN_TEXT_BUFFER);
			break;
		}
		type = compilerType(number);
		node = MAKE_UNARY_NODE(TOK_STAR, MAKE_INT_CONSTANT(MAKE_POINTER_TYPE(type, 0, 0), (long)at));
		if (bits.width) {
			member = ALLOC_EXPR_NODE();
			EXPR_W(member, EXPR_OP) = EOP_MEMBER;
			EXPR_B(member, EXPR_NODE_FLAGS) = 6;
			TYPE_OF(member) = type;
			EXPR_W(member, EXPR_LEFT) = 0;
			EXPR_B(member, EXPR_MEMB_BIT_SHIFT) = bits.shift;
			EXPR_B(member, EXPR_MEMB_BIT_WIDTH) = bits.width;
			node = MAKE_BINARY_NODE(TOK_DOT, node, member);
		}
		TYPE_OF(node) = type;
		EXPR_B(node, EXPR_NODE_FLAGS) = 1;
	} else {
		memberRecord m;
		unsigned offset;
		int bit;
		unsigned number;
		wholeType far *itsType;
		char found;

		found = 0;
		number = t.to;
		offset = 0;
		bit = 0;
		STRING_COPY(TOKEN_TEXT_BUFFER, text);
		if (!(tableHeader.flags & DF_CASE)) STRING_TO_UPPER(TOKEN_TEXT_BUFFER);
		do {
			readEntry(T_MEMBERS, number, &m);
			if (m.flags.isPlace != 0) {
				bit = 0;
				offset = m.name;
#ifdef TC101
			} else if (STRING_COMPARE(TOKEN_TEXT_BUFFER, loadName(m.name)) == 0) {
#else
			} else if (m.name && STRING_COMPARE(TOKEN_TEXT_BUFFER, loadName(m.name)) == 0) {
#endif
				member = ALLOC_EXPR_NODE();
				EXPR_W(member, EXPR_OP) = EOP_MEMBER;
				TYPE_OF(member) = compilerType(m.type);
				EXPR_W(member, EXPR_LEFT) = offset;
				EXPR_B(member, EXPR_MEMB_BIT_SHIFT) = bit;
				EXPR_B(member, EXPR_MEMB_BIT_WIDTH) = m.flags.width;
				if (m.flags.width != 0) EXPR_B(member, EXPR_NODE_FLAGS) = 6;
				EXPR_W(node, EXPR_RIGHT) = member;
				TYPE_OF(node) = TYPE_OF(member);
				EXPR_B(node, EXPR_NODE_FLAGS) |= 1;
				found = 1;
			} else if (t.id == TID_STRUCT) {
				if (m.flags.width != 0) {
					bit = bit + m.flags.width;
					while (bit >= 8) {
						bit -= 8;
						offset++;
					}
				} else {
					itsType = readEntry(T_TYPES, m.type, 0);
					offset += itsType->size;
				}
			}
			number++;
		} while (!found && m.flags.last == 0);
		if (!found) _REPORT_ERROR(MSG_UNDEFINED_SYMBOL, (char far *)text);
	}
	return node;
}

/* a word, or two, of the pointer to a member that NODE is, as a constant of TYPE */
static unsigned near wordOfPointer(unsigned node, int offset, int isLong, unsigned type)
{
	unsigned wordType;
	register unsigned place;
	register unsigned value;

	place = COPY_EXPR_TREE(node);
	TYPE_OF(place) = CHAR_TYPE;
	place = MAKE_BINARY_NODE(TOK_PLUS, MAKE_UNARY_NODE(TOK_AMPERSAND, place), MAKE_INT_CONSTANT(INT_TYPE, (long)offset));
	wordType = isLong ? BCC_TYPE_PTR[TK_ULONG] : BCC_TYPE_PTR[TK_UINT];
	place = MAKE_UNARY_NODE(TOK_STAR, MAKE_CAST_NODE(MAKE_POINTER_TYPE(wordType, 0, 0), place));
	place = SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(place, 0), 0);
	value = valueNode(LOWER_EXPRESSION(place));
	return MAKE_INT_CONSTANT(type, EXPR_L(value, EXPR_VALUE));
}

/* (object.*pointer) for a function: a pointer to the function (the compiler part asks). For the record see `pointedMember' in CLASSES.C.
   bug (seen by running): that one's `slot' is the place in the virtual table plus 1, as the compiler part makes it, and here 1 is added
   and not taken away: with a pointer to the first virtual function the second is shown, with one to the second the third */
unsigned functionThroughPointer(unsigned node)
{
	unsigned offset;
	REGISTER_101 unsigned slot;
	unsigned table;
	unsigned type;
	unsigned pointerType;
	int isFar;
	register unsigned result;

	type = TYPE_W(TYPE_OF(EXPR_W(node, EXPR_RIGHT)), TYPE_TARGET);
	isFar = TYPE_B(type, TYPE_FUNC_FLAGS) & 1 ? 1 : 0;
	pointerType = MAKE_POINTER_TYPE(type, isFar ? TK_FAR_PTR : TK_NEAR_PTR, 0);
	slot = wordOfPointer(EXPR_W(node, EXPR_RIGHT), 2, 0, BCC_TYPE_PTR[TK_UINT]);
	if (!EXPR_L(slot, EXPR_VALUE))
		result = wordOfPointer(EXPR_W(node, EXPR_RIGHT), 4, isFar, pointerType);
	else {
		offset = wordOfPointer(EXPR_W(node, EXPR_RIGHT), 0, 0, BCC_TYPE_PTR[TK_UINT]);
		table = wordOfPointer(EXPR_W(node, EXPR_RIGHT), 4, 0, BCC_TYPE_PTR[TK_UINT]);
		EXPR_L(table, EXPR_VALUE) += EXPR_L(offset, EXPR_VALUE);
		EXPR_L(slot, EXPR_VALUE) += 1;
		result = MAKE_CAST_NODE(CHAR_POINTER_TYPE, MAKE_UNARY_NODE(TOK_AMPERSAND, EXPR_W(node, EXPR_LEFT)));
		result = MAKE_UNARY_NODE(TOK_STAR, MAKE_CAST_NODE(MAKE_POINTER_TYPE(CHAR_POINTER_TYPE, 0, 0),
			MAKE_BINARY_NODE(TOK_PLUS, result, table)));
		result = MAKE_CAST_NODE(MAKE_POINTER_TYPE(pointerType, 0, 0), MAKE_BINARY_NODE(TOK_PLUS, result, slot));
		result = ANALYZE_AND_DECAY(MAKE_UNARY_NODE(TOK_STAR, result), 0);
	}
	return result;
}

/* the number of a type of the compiler in the program's symbol table */
unsigned debugType(unsigned type)
{
	return GET_TYPE_DEBUG_ID(type);
}

int isMemberPointer(register unsigned type)
{
	return TYPE_W(type, TYPE_KIND) == TK_NEAR_PTR && TYPE_B(type, TYPE_PTR_MODE) == TO_MEMBER;
}

int isFunctionPointer(register unsigned type)
{
	return EXPR_FLAGS[TYPE_W(type, TYPE_KIND)] & POINTER_KIND && TYPE_W(TYPE_W(type, TYPE_TARGET), TYPE_KIND) == TK_FUNCTION;
}
