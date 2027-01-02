/* target: ovr198 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* in 3.0: 182 at 0000 */
/* cc in 3.0: BC30 */
/* opts in 3.0: -K -d -b- */
/* EVALUATE.C: the debugger: works out the text of an expression for the Evaluate, Watch, Inspector and breakpoint windows. The compiler
   part parses it and makes the tree; what it asks here is what the names in it are: symbols, types and members of the debugged
   program become the compiler's own. SHOWVAL.C then works out the tree */
/* shared with bcc/src: the capitals and small letters matter for the place in _BSS, not for the public name */
#define CALLER_OWNER_TAG	caller_owner_tAg
#include "NAMES30.H"
#ifdef BC30
#define BCC			/* the compiler's records are those of the whole compiler */
#include "TREES.H"
#include "CPP.H"
#include "DECL.H"
#include "EXPRPARS.H"
#include "INPUT.H"
#include "OPTIONS.H"
#include "DEBUGEXP.H"
#else
#include "RTL.H"
#include "DATA.H"
#include "IDE.H"
#include "POOL.H"
#include "EXPROP.H"
#include "KIND.H"
#include "TOKEN.H"
#include "MSG.H"
#endif
#include "HEAPPOOL.H"
#include "LOADPROG.H"
#include "DEBUGTAB.H"
#ifdef BC30
/* ---- the variables: 3.0 places them by the order in which they are declared, the last one first */
#include "SHOWVAL.H"
#define classesMade		madeClassesChain
#define resultType		resultTypeStore
#define resultShift		ownResultShift

typedef struct TypeCell {
	struct TypeCell far *next;
	TYPE type;
} typeCell;

char far *resultText;
int resultIsError;
char digitsWanted;
unsigned numberOfValues;
typeCell far *classesMade;	/* a list of the structs, unions and classes that compilerType() has made */
unsigned CALLER_JOB;
unsigned char EVALUATION_DEPTH;
unsigned char resultFieldWidth;	/* of a bit field, or 0 */
unsigned char resultShift;
TYPE resultType;
void far *resultAt;
TYPE FAR_FUNCTION_TYPE, NEAR_FUNCTION_TYPE;	/* EVALBEG.C makes them */
long HEAP_RESERVE_BYTES;		/* for the window that shows how far a compilation is; nothing sets it */
int hasVirtualBases;		/* copyBases() has found one */
#endif
#include "EVALUATE.H"
#include "SHOWVAL.H"
#include "INSPITEM.H"
#ifdef BC30
#define JOB	COMPILER_USE
#define EVALUATE_JOB	3
#else
#include "IDEMAIN.H"
#endif
#include "VERSION.H"

/* ---- the compiler part */
#ifdef BC30
#define JOB			COMPILER_USE
#define OPTION_FLAGS		CPP_OPTION
#define CPP_MODE		CPLUSPLUS
#define LINES_COMPILED		LINES_DONE
#define SESSION_OWNER_TAG	FILE_JOB
#undef CALLER_OWNER_TAG
#define CALLER_OWNER_TAG	CALLER_JOB
#define INPUT_INDEX		((unsigned)INPUT_POINTER)
#define CURRENT_TOKEN		TOKEN.kind
#define RTL_ATOI(text)		RTL_ATOL(text)
#define MAKE_CAST_NODE(type, node)	CONVERT_EXPR_TO_TYPE(node, type)
#define EXPR_FLAGS		KIND_FLAGS
#define POINTER_KIND		KF_POINTER
#define NUMBER_KIND		(KF_INTEGER | KF_REAL | KF_MEMBER_PTR)
#define IS_TO_MEMBER(node)	((node)->kind == TK_MEMBER_PTR)
#define TEXT_POINTER		far
#define PARSE_ITS_TYPE()	parseTypeName()
#define GET_TYPE_DEBUG_ID(type)	((type)->debug_id)
#define THIS_NAME		KEYWORDS[TOK_THIS]
extern unsigned char FILE_JOB;
extern int LINES_DONE;
extern EXPR far pascal FOLLOW_REFERENCE(EXPR reference);
extern void RTL_STRLWR(char far *text);
extern long RTL_ATOL(char far *text);
extern unsigned char GET_DEFAULT_OWNER_TAG(void);
extern void SET_DEFAULT_OWNER_TAG(unsigned char owner);
extern void BEGIN_EXPRESSION_TEXT(char far *text);
extern EXPR PARSE_EXPRESSION_TEXT(char far *text, int oneExpression);
extern unsigned char CPP_OPTION;
#define LOCAL_SYMBOL_SIZE	0x20	/* of the record of a symbol: without more_flags */
typedef enum { NO_CLASS } storageClass;	/* ST_; a byte */
#define FULL_NAME_ROOM		54	/* (inferred) */

/* the functions that the compiler part calls have its names (bc30/cpp/src/include/DEBUGEXP.H) */
#define parseTypeName		PARSE_DEBUG_TYPE_NAME
#define moduleSymbolNode	MAKE_MODULE_NAME_NODE
#define nodeForName		MAKE_DEBUG_NAME_NODE
#define nodeOfStatic		FIND_DEBUG_STATIC
#define findProgramType		FIND_DEBUG_TYPE
#define parseQualifiedName	PARSE_DEBUG_QUALIFIED_NAME
#define localOfFunction		MAKE_FUNCTION_LOCAL_NODE
#define getMember		SELECT_DEBUG_MEMBER
#define getClassMember		SELECT_DEBUG_CLASS_MEMBER
#define functionThroughPointer	FIND_MEMBER_POINTER_FUNCTION
#define memberThroughPointer	SELECT_MEMBER_BY_POINTER
#else
#define TEXT_POINTER
#define PARSE_ITS_TYPE()	PARSE_TYPE_NAME(3)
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


#endif

#define SS_POINTER	3
#define REFERENCE	0x20		/* in TYPE_ATTRS: the pointer stands for a reference */
#define HUGE_ARRAY	0x40		/* the same of an array (inferred) */
#define IS_CLASS	1		/* in TAG_CLASS_FLAGS */


#define TAG_OF(type)	CLASS_BODY(type)
#define NAME_AT(name)	MK_FP(*(unsigned *)NAME_W(name, NAME_TEXT_BANK), NAME_W(name, NAME_TEXT_OFFSET))
#define NAME_ROOM	64
#ifndef BC30
#define IS_TO_MEMBER(node) \
	(KIND_OF(TYPE_OF(node)) == TK_NEAR_PTR && POINTER_MODE_OF(TYPE_OF(node)) == TO_MEMBER)
#endif

/* the compiler's storage classes, in SYM_STORAGE_CLASS */
#define STORAGE(entry, n)	(SYM_B(entry, SYM_STORAGE_CLASS) = SYM_B(entry, SYM_STORAGE_CLASS) & 7 | (n) << 3)
#define ST_STATIC	1
#define ST_AUTO		5
#define ST_REGISTER	7
#define ST_TYPEDEF	8
#define ST_ENUMERATOR	9
#define ST_TAG		0x0B
#define ST_MEMBER	0x0E

/* and its name spaces, for ALLOC_SYMBOL_ENTRY() */
#define SPACE_TAG	1
#define SPACE_CONSTANT	3
#define SPACE_VARIABLE	5
#define SPACE_FUNCTION	6

#define AS_THE_SYMBOL	0xFFFF		/* nodeForSymbol(): it has its own storage class */
#define NOTHING_WRONG	(-1)		/* resultIsError: nothing has gone wrong yet */


/* messages that only the IDE has; for 3.0 see EVALTREE.H */
#ifdef BC30
#elif defined(TC101)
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

#ifndef BC30				/* there they are in front of the headers */
unsigned newValueSegment;
unsigned classesMade;		/* a list of the structs, unions and classes that compilerType() has made */
unsigned resultType;
unsigned char evalDepth;
unsigned char resultFieldWidth;	/* of a bit field, or 0 */
void far *resultAt;
unsigned char resultShift;
char digitsWanted;
int resultIsError;
char far *resultText;
unsigned CALLER_OWNER_TAG;
#endif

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
#ifdef BC30
	if (!currentScope) return;
#endif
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
	(OP_OF(node) == EOP_SYMBOL || OP_OF(node) == EOP_5 || OP_OF(node) == EOP_6 \
	|| OP_OF(node) == EOP_DEREF \
	|| OP_OF(node) == EOP_ADDR && VALUE_KIND_OF(LEFT_OF(node)) == TK_ARRAY)

#ifdef BC30
#define IS_REFERENCE(type)	(KIND_FLAGS[KIND_OF(type)] & KF_POINTER && ATTRIBUTES_OF(type) & TA_REFERENCE)

/* NODE worked out as far as the compiler can, with the type that it had */
static EXPR near simplified(EXPR node)
{
	TYPE type;

	type = TYPE_OF(node);
	node = SIMPLIFY_EXPRESSION(node);
	if (OP_OF(node) == EOP_MEMBER_PTR_CONST) return node;
	if (KIND_OF(type) == TK_ENUM) {
		TYPE_OF(node) = type;
		VALUE_KIND_OF(node) = TK_ENUM;
	}
	type = TYPE_OF(node);
	node = SIMPLIFY_HOOK(node);
	TYPE_OF(node) = type;
	VALUE_KIND_OF(node) = KIND_OF(type);
	return node;
}
#endif

/* Works out TEXT, with a format behind a comma, for the Evaluate and Watch windows. RESULT: the value or a message; *ISCHANGEABLE: it can
   have a new value. Gives 0, or how far the text was read when an error was found;
   -1: no memory */
#ifdef BC30
#undef CAN_BE_REPEATED
#define CAN_BE_REPEATED(operator, node) \
	((operator) == EOP_SYMBOL || (operator) == EOP_5 || (operator) == EOP_6 || (operator) == EOP_DEREF \
	|| (operator) == EOP_ADDR && (node)->flags & EF_IMPLICIT)

int expressionAsText(char far *text, char far *result, int far *isChangeable, int sideEffects, textPlace place, int unused)
{
	EXPR node;
	int flag;
	char far *p;
	char options;
	int operator;
	register unsigned lowered;		/* match: of version 2.0, not used any more; they keep the others out of the registers */
	register char near *q;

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
	node = PARSE_EXPRESSION_TEXT(text, 1);
	if (!sideEffects && HAS_SIDE_EFFECTS(node)) _REPORT_ERROR(MSG_SIDE_EFFECTS);
	showFlags = 0;
	if (CURRENT_TOKEN == TOK_COMMA) {
		operator = OP_OF(node);
		p = INPUT_POINTER;
		while (IS_BLANK(*p)) p++;
		numberOfValues = RTL_ATOI(p);
		if (numberOfValues != 0) {
			*isChangeable = 0;
			if (CAN_BE_REPEATED(operator, node))
				;
			else {
				INPUT_POINTER = p;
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
				INPUT_POINTER = p;
				_REPORT_ERROR(MSG_BAD_FORMAT);
			}
			if (flag & showFlags) {
				INPUT_POINTER = p;
				_REPORT_ERROR(MSG_BAD_FORMAT);
			}
			showFlags |= flag;
			if (showFlags & SHOW_MEMORY)
				if (CAN_BE_REPEATED(operator, node))
					;
				else {
					INPUT_POINTER = p;
					_REPORT_ERROR(MSG_LVALUE_REQUIRED);
				}
		}
	} else
		numberOfValues = 0;
	if (OP_OF(node) == EOP_ADDR && node->flags & EF_IMPLICIT && numberOfValues && VALUE_KIND_OF(LEFT_OF(node)) == TK_ARRAY)
		node = LEFT_OF(node);
	if (IS_REFERENCE(TYPE_OF(node))) node = FOLLOW_REFERENCE(node);
	node = simplified(node);
	if (IS_TO_MEMBER(node))
		*isChangeable = 0;
	else {
		*isChangeable = IS_LVALUE(node);
		if (*isChangeable) {
			resultType = TYPE_OF(node);
			if (OP_OF(node) == EOP_BITS) {
				resultAt = findAddress(LEFT_OF(node));
				resultFieldWidth = BIT_WIDTH_OF(node);
				resultShift = BIT_SHIFT_OF(node);
			} else {
				resultFieldWidth = 0;
				resultAt = findAddress(node);
			}
		}
	}
	showExpression(node, result, isChangeable);
	JOB = 0;
	OPTION_FLAGS = options;
	SET_DEFAULT_OWNER_TAG(CALLER_OWNER_TAG);
	return 0;
}
#else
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
		VALUE_KIND_OF(lowered) = KIND_OF(toMember);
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
		if (OP_OF(lowered) == EOP_BITS) {
			resultAt = findAddress(LEFT_OF(lowered));
			resultFieldWidth = BIT_WIDTH_OF(lowered);
			resultShift = BIT_SHIFT_OF(lowered);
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
#endif

#ifdef BC30
/* A variable in a register: looks for the part of its function where the program stands, and changes S into what it is there. Optimized code
   has other variables in the same register elsewhere. bug (read, not run): the numbers of the later parts are not used, the first part is
   read again and again when the program does not stand in it and there is another */
static void near findPart(symbol far *s)
{
	variableRange far *part;
	unsigned number;

	for (number = s->offset; number; number = part->next) {
		part = readEntry(T_RANGES, s->offset - (FIRST_RANGE - 1), 0);
		if (part->start <= frameIp && part->end >= frameIp) {
			s->flags.class = part->flags;
			s->offset = part->offset;
			return;
		}
	}
	_REPORT_ERROR(MSG_OPTIMIZED_AWAY, loadName(s->name));
}

/* a type, as in a cast, that is all of the text */
TYPE parseTypeName(void)
{
	TYPE type;
	DECLARATOR declarator;

	type = PARSE_DECL_SPECIFIERS();
	if (DECL_STORAGE) _REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *)STORAGE_TEXTS[DECL_STORAGE]);
	declarator = PARSE_TYPE_NAME_DECLARATOR();
	if (!declarator) ;		/* match: the result is tested for nothing */
	if (CURRENT_TOKEN) _REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
	return BIND_DECLARATOR(declarator, type);
}
#endif

/* Finds what an Inspector window is to show: TEXT is an expression, or else a type; *SEGMENT is where it lies. *REGISTERNUMBER: of a
   variable in a register, or -1; *HASADDRESS is 0 only with a type. Gives 0, or the place of the error, not 0; the message is in
   resultText */
int itemFromExpression(
#ifdef BC30
	char far *text,
#else
	unsigned *segment, char *text,
#endif
	void far * far *at, bitPlace far *bits, unsigned far *type,
	unsigned far *registerNumber, int far *isPlace, int far *hasAddress)
{
#ifndef BC30
	unsigned place;
#endif
	REGISTER_20 EXPR lowered;
	REGISTER_20 EXPR node;
	TYPE toMember;
	char options;
	int isFunction;
	int triedType;
	static unsigned char numberValue[10];	/* of an expression that has no address */

	options = OPTION_FLAGS;
	isFunction = 0;
	triedType = 0;
	CALLER_OWNER_TAG = GET_DEFAULT_OWNER_TAG();
	SET_DEFAULT_OWNER_TAG(SESSION_OWNER_TAG);
	OPTION_FLAGS = CPP_MODE ? 3 : 0;
	resultIsError = NOTHING_WRONG;
	if (SET_JUMP(ERROR_JUMP_BUFFER)) {
		TYPE itsType;

		itsType = 0;
		if (!triedType) {
			char TEXT_POINTER *begin;
			char message[128];

			triedType = 1;
			RTL_STRNCPY(message, resultText, sizeof(message));
			begin = text;
#ifdef BC30
			BEGIN_EXPRESSION_TEXT(text);
			if (TOKEN_IS_TYPE_START(CURRENT_TOKEN))
#else
			BEGIN_EXPRESSION_TEXT(segment, (unsigned)text);
			if (TOKEN_IS_TYPE_START(&CURRENT_TOKEN_RECORD))
#endif
				if (SET_JUMP(ERROR_JUMP_BUFFER)) {
					itsType = 0;
					RTL_STRNCPY(resultText, message, sizeof(message));
					text = begin;
				} else {
					itsType = PARSE_ITS_TYPE();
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

#ifdef BC30
			start = text;
#else
			start = MK_FP(*segment, text);
#endif
			n = INPUT_INDEX - (unsigned)start;
			if (n == 0) n++;
			if (STRING_LENGTH(start) >= n) return n;
			return STRING_LENGTH(start);
		}
	}
	LINES_COMPILED = 0;
#ifdef BC30
	node = PARSE_EXPRESSION_TEXT(text, 1);
	if (OP_OF(node) == EOP_DEREF && IS_REFERENCE(TYPE_OF(LEFT_OF(node)))) node = LEFT_OF(node);
	if (OP_OF(node) == EOP_ADDR && node->flags & EF_IMPLICIT)
		if (KIND_OF(TARGET_OF(TYPE_OF(node))) == TK_FUNCTION) {
			node = valueNode(node);
			TYPE_OF(node) = TARGET_OF(TYPE_OF(node));
			VALUE_KIND_OF(node) = KIND_OF(TYPE_OF(node));
			isFunction = 1;
		} else
			node = LEFT_OF(node);
	node = simplified(node);
	*type = GET_TYPE_DEBUG_ID(TYPE_OF(node));
	*isPlace = VALUE_KIND_OF(node) == TK_ARRAY ? 1 : IS_LVALUE(node);
#else
	node = PARSE_EXPRESSION_TEXT(segment, (unsigned)text, 1);
	node = SIMPLIFY_EXPRESSION(ANALYZE_EXPRESSION(node, 0, 0), 0);
	if (OP_OF(node) == EOP_DEREF && EXPR_FLAGS[KIND_OF(TYPE_OF(LEFT_OF(node)))] & POINTER_KIND
		&& ATTRIBUTES_OF(TYPE_OF(LEFT_OF(node))) & REFERENCE)
		node = LEFT_OF(node);
	if (OP_OF(node) == EOP_ADDR && KIND_OF(TYPE_OF(LEFT_OF(node))) == TK_ARRAY)
		node = LEFT_OF(node);
	place = OP_OF(node) == EOP_DEREF ? LEFT_OF(node) : node;
	if (OP_OF(place) == EOP_CONST && EXPR_FLAGS[KIND_OF(TYPE_OF(place))] & POINTER_KIND
		&& KIND_OF(TARGET_OF(TYPE_OF(place))) == TK_FUNCTION) {
		node = place;
		TYPE_OF(node) = TARGET_OF(TYPE_OF(node));
		isFunction = 1;
	}
	*type = GET_TYPE_DEBUG_ID(TYPE_OF(node));
	*isPlace = IS_LVALUE(node);
#endif
	toMember = IS_TO_MEMBER(node) ? TYPE_OF(node) : 0;
	bits->width = 0;
	bits->shift = 0;
#ifdef BC30
	lowered = node;
#else
	lowered = LOWER_EXPRESSION(node);
#endif
	if (toMember) {
		TYPE_OF(lowered) = toMember;
		VALUE_KIND_OF(lowered) = KIND_OF(toMember);
	}
	*hasAddress = 1;
	*registerNumber = -1;
	if (*isPlace || toMember && OP_OF(lowered) == EOP_SYMBOL) {
		resultType = TYPE_OF(lowered);
		if (OP_OF(lowered) == EOP_SYMBOL) {
			symbol far *s;

			s = readEntry(T_SYMBOLS, SYMBOL_OF(lowered), 0);
			if (s->flags.class == SC_REGISTER) *registerNumber = s->segment;	/* everywhere else the register is
				s->offset; but an Inspector of a variable in DI shows the right register and value when run */
		} else if (OP_OF(lowered) == EOP_BITS) {
			bits->width = BIT_WIDTH_OF(lowered);
			bits->shift = BIT_SHIFT_OF(lowered);
			lowered = LEFT_OF(lowered);
		} else if (OP_OF(lowered) == EOP_REGISTER)
			*registerNumber = DISTANCE_OF(lowered);
		*at = findAddress(lowered);
	} else if (isFunction)
		*at = (void far *)NUMBER_OF(lowered);
	else {
		lowered = valueNode(lowered);
		if (OP_OF(lowered) == EOP_CONST)
			RTL_MEMMOVE(numberValue, VALUE_AT(lowered), sizeof(long));
		else if (OP_OF(lowered) == EOP_REAL) {
			extended real;

			RTL_MEMMOVE(&real, VALUE_AT(lowered), sizeof(real));
			if (VALUE_KIND_OF(lowered) == TK_DOUBLE) RTL_LDOUBLE_TO_DOUBLE(&real, (double far *)numberValue);
			else if (VALUE_KIND_OF(lowered) == TK_FLOAT) RTL_LDOUBLE_TO_FLOAT(&real, (float far *)numberValue);
			else if (VALUE_KIND_OF(lowered) == TK_LDOUBLE) RTL_MEMMOVE(numberValue, &real, sizeof(real));
			else _REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
		} else
			_REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
#ifdef REAL_MODE_PROGRAM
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
#ifndef BC30
	static unsigned conditionSegment;	/* as textSegment */
#endif
	REGISTER_20 EXPR node;
	REGISTER_20 EXPR lowered;
	char options;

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
#ifdef BC30
	node = PARSE_EXPRESSION_TEXT(text, 1);
	node = simplified(node);
	lowered = node;
#else
	conditionSegment = FP_SEG(text);
	node = PARSE_EXPRESSION_TEXT(&conditionSegment, (unsigned)text, 1);
	node = SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(node, 0), 0);
	lowered = LOWER_EXPRESSION(node);
#endif
	if (EXPR_FLAGS[VALUE_KIND_OF(lowered)] & (POINTER_KIND | NUMBER_KIND)) {
		lowered = valueNode(lowered);
		JOB = 0;
		OPTION_FLAGS = options;
		SET_DEFAULT_OWNER_TAG(CALLER_OWNER_TAG);
		if (OP_OF(lowered) == EOP_CONST)
			return NUMBER_OF(lowered) != 0;
		else if (OP_OF(lowered) == EOP_REAL) {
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
static int near assignExpression(char far *text, char far *message, EXPR far *value)
{
	EXPR result;
	REGISTER_20 EXPR node;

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
#ifdef BC30
	node = PARSE_EXPRESSION_TEXT(text, 0);
	node = MAKE_CAST_NODE(resultType, node);
	node = simplified(node);
	result = valueNode(node);
#else
	newValueSegment = FP_SEG(text);
	node = PARSE_EXPRESSION_TEXT(&newValueSegment, (unsigned)text, 0);
	node = MAKE_CAST_NODE(resultType, node);
	node = SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(node, 0), 0);
	result = valueNode(LOWER_EXPRESSION(node));
#endif
	if (resultFieldWidth) {
		unsigned bits;
		unsigned mask;
#ifdef REAL_MODE_PROGRAM
		unsigned word;

		mask = (1 << resultFieldWidth) - 1;
		bits = LOW_NUMBER_OF(result) & mask;
		word = loadWord(resultAt);
		word &= ~(mask << resultShift);
		word |= bits << resultShift;
		storeWord(resultAt, word);
#else
		unsigned far *at;

		mask = (1 << resultFieldWidth) - 1;
		bits = LOW_NUMBER_OF(result) & mask;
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
	EXPR value;
	int simple;
	register int error;

	error = assignExpression(text, result, &value);
	if (!error) showExpression(value, result, &simple);
	return error;
}

/* gives a part that an Inspector window shows a new value */
int assignThePart(void far *at, bitPlace bits, unsigned type, char far *text, char far *message)
{
	EXPR value;

	resultAt = at;
	resultFieldWidth = bits.width;
	resultShift = bits.shift;
	resultType = compilerType(type);
	return assignExpression(text, message, &value);
}

#ifdef BC30
/* Makes the compiler's type for a struct, union or class of the program, without members: findMember() looks for them in the symbol table.
   NUMBER: of a class in T_CLASSES */
static TYPE near newClass(int kind, unsigned size, unsigned number)
{
	TYPE type;
	typeCell far *cell;

	type = NEW_STRUCT_TYPE(kind == TID_UNION ? STF_UNION : kind == TID_CLASS ? STF_CLASS : 0);
	if (CPP_MODE && kind == TID_CLASS) {
		classRecord far *class;

		AS_CLASS(type)->debug_class = number;
		class = readEntry(T_CLASSES, number, 0);
		if (class->flags & CLASS_FAR_THIS) AS_CLASS(type)->flags |= STF_FAR_THIS;
		if (class->flags & CLASS_FAR_TABLES) AS_CLASS(type)->flags |= STF_FAR_OBJECT;
	}
	AS_CLASS(type)->size = size;
	cell = EXPRESSION_ALLOC(sizeof(typeCell));
	cell->type = type;
	cell->next = classesMade;
	classesMade = cell;
	return type;
}

/* the same, but each only once. NUMBERINTYPES: in T_TYPES, or 0 when only the class is known */
static TYPE near classType(unsigned numberInTypes, unsigned number, unsigned size, int kind)
{
	typeCell far *cell;
	TYPE type;
	int hadVirtualBases;

	for (cell = classesMade; cell; cell = cell->next) {
		type = cell->type;
		if (numberInTypes && type->debug_id == numberInTypes) return type;
		if ((!numberInTypes || !type->debug_id) && kind == TID_CLASS
			&& AS_CLASS(type)->flags & STF_CLASS && AS_CLASS(type)->debug_class == number) {
			if (numberInTypes) type->debug_id = numberInTypes;
			AS_CLASS(type)->size = AS_CLASS(type)->own_size = size;
			return type;
		}
	}
	type = newClass(kind, size, number);
	type->debug_id = numberInTypes;
	if (kind == TID_CLASS) {
		hadVirtualBases = hasVirtualBases;
		hasVirtualBases = 0;
		copyBases(number, type);
		if (hasVirtualBases) {
			AS_CLASS(type)->flags |= STF_VIRTUAL_BASES;
			LIST_VIRTUAL_BASES(type);
		}
		hasVirtualBases = hadVirtualBases;
	}
	return type;
}

/* gives TYPE the base class with the number CLASS, whose part lies at OFFSET; returns that one's type */
TYPE addBaseClass(TYPE type, unsigned class, unsigned offset, int isVirtual)
{
	typeCell far *cell;
	TYPE base;
	struct BaseClass far *item;
	struct BaseClass far *last;

	hasVirtualBases |= isVirtual;
	cell = classesMade;
	while (cell) {
		base = cell->type;
		if (!base) break;
		if (AS_CLASS(base)->debug_class == class) {
			for (item = AS_CLASS(type)->bases; item; item = item->next)
				if (item->type == base) return base;
			goto add;
		}
		cell = cell->next;
	}
	base = classType(0, class, 0, TID_CLASS);
add:
	item = EXPRESSION_ALLOC(sizeof(struct BaseClass));
	item->type = base;
	item->offset = offset;
	item->next = 0;
	item->flags = BASE_PUBLIC;
	if (isVirtual) item->flags |= BASE_VIRTUAL;
	last = AS_CLASS(type)->bases;
	if (last) {
		while (last->next) last = last->next;
		last->next = item;
	} else
		AS_CLASS(type)->bases = item;
	return base;
}
#else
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
#endif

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

#ifdef BC30
/* the compiler's type for type TYPE of the program */
TYPE compilerType(unsigned type)
{
	TYPE result;
	TYPE target;
	wholeType t;
	int kind;

	if (!type) _REPORT_ERROR(MSG_NO_TYPE);
	readEntry(T_TYPES, type, &t);
	switch (t.id) {
	default:
		kind = plainKinds[t.id];
		if (!kind) _REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
		result = BASIC_TYPES[kind];
		break;
	case TID_NEAR:
	case TID_NEAR_REF:
	case TID_NAMED_SEG:
		result = NEW_POINTER_TYPE(compilerType(t.to), TK_NEAR_PTR, 0, 0, 0);
		if (t.id == TID_NEAR_REF) ATTRIBUTES_OF(result) |= TA_REFERENCE;
		POINTER_MODE_OF(result) = pointerModes[t.info];
		break;
	case TID_TO_MEMBER:
		result = NEW_MEMBER_PTR_TYPE(compilerType(t.to), classType(0, t.more[0], 0, TID_CLASS), t.info & 7, 0);
		break;
	case TID_FAR:
	case TID_FAR_REF:
		result = NEW_POINTER_TYPE(compilerType(t.to), t.info ? TK_HUGE_PTR : TK_FAR_PTR, 0, 0, 0);
		if (t.id == TID_FAR_REF) ATTRIBUTES_OF(result) |= TA_REFERENCE;
		break;
	case TID_SEG:
		result = NEW_POINTER_TYPE(compilerType(t.to), TK_SEG_PTR, 0, 0, 0);
		break;
	case TID_ARRAY:
		target = compilerType(t.to);
		result = NEW_ARRAY_TYPE(t.size / TYPE_SIZE(target), target, 0);
		break;
	case TID_HUGE_ARRAY:
		target = compilerType(((hugeArray _ss *)&t)->to);
		result = NEW_ARRAY_TYPE(((hugeArray _ss *)&t)->size / TYPE_SIZE(target), target, TA_HUGE_ARRAY);
		break;
	case TID_STRUCT:
	case TID_UNION:
		result = classType(type, 0, t.size, t.id);
		break;
	case TID_CLASS:
		result = classType(type, t.to, t.size, t.id);
		break;
	case TID_ENUM:
		result = NEW_ENUM_TYPE();
		if (KIND_SIZES[TK_INT].size == t.size) AS_ENUM(result)->base = BASIC_TYPES[TK_INT];
		else if (KIND_SIZES[TK_CHAR].size == t.size) AS_ENUM(result)->base = BASIC_TYPES[TK_CHAR];
		else AS_ENUM(result)->base = BASIC_TYPES[TK_LONG];
		ENUM_CONSTANTS(result) = (SYMBOL)MK_FP(0, type);	/* not a symbol: showValueAt() looks for the names in the symbol table */
		ENUM_TAG(result) = 0;
		break;
	case TID_FUNCTION:
	case TID_SPECIAL:
		result = ((typeRecord _ss *)&t)->info & FAR_CALL ? FAR_FUNCTION_TYPE : NEAR_FUNCTION_TYPE;
		break;
	}
	result->debug_id = type;
	return result;
}

#define NEW_ENTRY(class)	EXPRESSION_ALLOC(SYMBOL_SIZES[class])

/* the node for symbol S of the program, whose number is foundNumber */
static EXPR near nodeForSymbol(symbol far *s, TYPE type, NAME name, int class)
{
	SYMBOL entry;
	EXPR node;
	TYPE pointer;

	if (class == AS_THE_SYMBOL) class = s->flags.class;
again:
	switch (class) {
	case SC_CONSTANT:
		entry = NEW_ENTRY(ST_ENUMERATOR);
		entry->type = type;
		entry->name = name;
		entry->storage = ST_ENUMERATOR;
		*(long far *)&entry->value = (long)FAR_POINTER(s->segment, s->offset);
		break;
	case SC_REGISTER:
		if (s->offset >= FIRST_RANGE) {
			findPart(s);
			goto again;
		}
		entry = NEW_ENTRY(ST_REGISTER);
		entry->type = type;
		entry->name = name;
		entry->storage = ST_REGISTER;
		entry->flags = SYMF_REGISTER;
		entry->value = registerPlaces[(unsigned char)s->offset];
		break;
	case SC_STATIC:
	case SC_ABSOLUTE:
		if (KIND_OF(type) == TK_FUNCTION && CPP_MODE) entry = EXPRESSION_ALLOC(sizeof(struct FunctionSymbol));
		else entry = NEW_ENTRY(ST_STATIC);
		entry->type = type;
		entry->name = name;
		entry->storage = ST_STATIC;
		if (KIND_OF(type) == TK_FUNCTION) {
			if (CPP_MODE) {
				FUNCTION_SYMBOL(entry)->flags = 0;
				FUNCTION_SYMBOL(entry)->kind = 0;
				FUNCTION_SYMBOL(entry)->overloaded = 0;
			}
		} else if (s->segment != errnoIsIn)
			entry->flags |= SYMF_FAR;
		break;
	case SC_AUTO:
		entry = NEW_ENTRY(ST_AUTO);
		entry->type = type;
		entry->name = name;
		entry->flags = SYMF_WARNED;
		if (scopeFunction != DEBUG_PLACE.function) {	/* of a caller: BP is not that function's */
			pointer = NEW_POINTER_TYPE(type, TK_NEAR_PTR, 0, 0, 0);
			POINTER_MODE_OF(pointer) = SS_POINTER;
			return MAKE_NODE(EOP_DEREF, type, MAKE_INT_CONSTANT(pointer, (long)MK_FP(savedRegisters.ss, frameBp + s->offset)), 0);
		} else
			entry->storage = ST_AUTO;
		break;
	default:
		_REPORT_NAME_ERROR(MSG_IMPROPER_USE_TYPEDEF, name);
	}
	node = MAKE_SYMBOL_NODE(entry);
	SYMBOL_OF(node) = foundNumber;		/* SHOWVAL.C and localOfFunction() take the symbol's number from there */
	return node;
}

/* module.name (the compiler part asks) */
EXPR moduleSymbolNode(char far *module, NAME name)
{
	symbol far *s;
	TYPE type;
	moduleRecord near *p;
	unsigned n;

	for (p = 0, n = 0; n < tableHeader.modules; n++, p++)
		if (STRING_COMPARE_NOCASE(loadName(FIELD(allModules, p, name)), module) == 0) break;
	if (n >= tableHeader.modules) _REPORT_ERROR(MSG_UNDEFINED_SYMBOL, module);
	s = searchScope(FIELD(allModules, p, symbols), FIELD(allModules, p, symbolCount), name->text, 0, 0, 0);
	if (!s) _REPORT_NAME_ERROR(foundNumber ? MSG_AMBIGUITY_BETWEEN : MSG_UNDEFINED_SYMBOL, name);
	type = compilerType(s->type);
	return nodeForSymbol(s, type, name, SC_STATIC);
}

/* this->name; THISSYMBOL: the program's `this'; CLASS: 0, or the base class that name is a member of */
static EXPR near memberOfThis(TYPE class, symbol far *thisSymbol, NAME name)
{
	EXPR node;

	node = nodeForSymbol(thisSymbol, compilerType(thisSymbol->type), THIS_NAME, AS_THE_SYMBOL);
	return getClassMember(node, name, class, 1);
}

/* a name without a class: LOCALS, OTHERS: whether to look among the local names and among the others */
static EXPR near nodeForVariable(NAME name, int locals, int others)
{
	symbol far *s;
	EXPR node;
	symbol thisSymbol;
	char text[NAME_ROOM];
	int message;

	STRING_COPY(text, name->text);
	if (namesAreRepeated) s = foundBefore();
	else s = findSymbol(text, locals, others, 0, 0);
	if (!s) {
		if (outOfScope) {			/* a member of the object whose function this is */
			if (namesAreSaved) noteFound();
			readEntry(T_SYMBOLS, foundNumber, &thisSymbol);
			return memberOfThis(0, &thisSymbol, name);
		}
		if (foundNumber) message = (unsigned)foundNumber + 1 ? MSG_NO_OVERLOADED_FUNCTIONS : MSG_INACTIVE_SCOPE;
		else message = MSG_UNDEFINED_SYMBOL;
		_REPORT_ERROR(message, (char far *)text);
	} else {
		if (namesAreSaved) noteFound();
		if (!s->type) _REPORT_ERROR(MSG_NO_TYPE);
		node = nodeForSymbol(s, compilerType(s->type), name, AS_THE_SYMBOL);
	}
	return node;
}

/* the program's symbol for a static member or a function of a class: by the name that the compiler makes of both */
static symbol far * near findClassSymbol(NAME name, TYPE class)
{
	SYMBOL entry;

	entry = NEW_ENTRY(ST_MEMBER);
	entry->name = name;
	entry->type = BASIC_TYPES[TK_INT];
	MEMBER_OWNER(entry) = class;
	entry->flags |= SYMF_CLASS_MEMBER;
	return findSymbol(LINKER_NAME(entry), 0, 1, 0, 0);
}

/* a name in the expression, CLASS::name when CLASS is not 0, or ::name (the compiler part asks) */
EXPR nodeForName(NAME name, TYPE class, int global)
{
	EXPR node;
	TYPE type;
	int number;

	if (global)
		node = nodeForVariable(name, 0, 1);
	else if (!class) {
		SYMBOL entry;

		number = FIND_PSEUDO_REGISTER(name, &type);
		if (number >= 0) {
			if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) _REPORT_ERROR(MSG_UNDEFINED_SYMBOL, name->text);
			entry = EXPRESSION_ALLOC(LOCAL_SYMBOL_SIZE);
			entry->name = name;
			entry->type = type;
			entry->storage = ST_REGISTER;
			entry->value = number;
			node = MAKE_SYMBOL_NODE(entry);
		} else
			node = nodeForVariable(name, 1, 1);
	} else {
		symbol far *s;

		s = findClassSymbol(name, class);
		if (s) {
			if (s->type) {
				type = compilerType(s->type);
				node = nodeForSymbol(s, type, name, AS_THE_SYMBOL);
			} else
				node = nodeForSymbol(s, BASIC_TYPES[TK_INT], name, AS_THE_SYMBOL);
		} else {
			s = getInstance(0);
			if (!s) _REPORT_ERROR(outOfScope ? MSG_INACTIVE_SCOPE : MSG_EXPRESSION_SYNTAX);
			node = memberOfThis(class, s, name);
		}
	}
	return node;
}

/* Takes the static NAME, which has no type in the program, as one of TYPE; 0: there is none (the compiler part asks) */
EXPR nodeOfStatic(NAME name, TYPE type)
{
	symbol far *s;
	EXPR node;
	char text[NAME_ROOM];

	STRING_COPY(text, name->text);
	s = findSymbol(text, 1, 1, 0, 0);
	if (!s) return 0;
	if (s->type) return 0;
	if (s->flags.class != SC_STATIC) return 0;
	node = nodeForSymbol(s, type, name, SC_STATIC);
	TYPE_OF(node) = type;
	VALUE_KIND_OF(node) = KIND_OF(type);
	return node;
}

/* the compiler's symbol for the name of a type: of a typedef or a tag */
static void near nameType(TYPE type, int isTypedef, NAME name)
{
	storageClass storage;
	SYMBOL entry;

	storage = isTypedef ? ST_TYPEDEF : ST_TAG;
	entry = NEW_ENTRY(storage);
	entry->name = name;
	entry->type = type;
	entry->flags = 0;
	entry->storage = storage;
	AS_CLASS(type)->tag = entry;
}

/* the compiler's type for a typedef of the program or, with ISTAG or in C++, for a struct, union, class or enum; or 0 (the compiler part
   asks). QUALIFIED: `::' may follow */
TYPE findProgramType(int isTag, int qualified)
{
	TYPE type;
	int tags;

	type = 0;
	if (qualified && CPP_MODE && PEEK_TOKEN() == TOK_SCOPE) {
		SYMBOL entry;

		parseQualifiedName(0);
		if (TOKEN.value.qualified.kind != TOK_IDENT) return type;
		entry = TOKEN.value.qualified.symbol;
		if (entry && (entry->storage == ST_TYPEDEF || entry->storage == ST_TAG)) type = entry->type;
	} else {
		symbol far *s;

		tags = isTag ? 1 : CPP_MODE ? 2 : 0;
		s = findSymbol(TOKEN.value.name->text, 1, 1, tags, 0);
		if (s && (s->flags.class == SC_TYPEDEF || s->flags.class == SC_TAG && tags)) {
			type = compilerType(s->type);
			if (tags && KIND_OF(type) == TK_STRUCT) nameType(type, s->flags.class == SC_TYPEDEF, TOKEN.value.name);
		}
	}
	return type;
}

/* the number of the member NAME of TYPE in the symbol table, and its place: *OFFSET and, of a bit field, *BIT. Only of a struct or union;
   of a class it finds the types that are declared in it, and for its other members memberOfClass() works out the place */
static unsigned near findMember(TYPE type, NAME name, unsigned _ss *offset, unsigned _ss *bit)
{
	memberRecord m;
	unsigned number;
	typeRecord far *itsType;
	wholeType t;
	classRecord class;
	char text[FULL_NAME_ROOM];
	unsigned place;
	unsigned shift;

	STRING_COPY(TOKEN_TEXT_BUFFER, name->text);
	if (!(tableHeader.flags & DF_CASE)) RTL_STRLWR(TOKEN_TEXT_BUFFER);
	readEntry(T_TYPES, type->debug_id, &t);
	if (t.id != TID_CLASS)
		number = t.to;
	else {
		readEntry(T_CLASSES, t.to, &class);
		number = class.members;
	}
	place = shift = 0;
	do {
		readEntry(T_MEMBERS, number, &m);
		if (m.flags.isPlace) {
			if (m.flags.last) break;
			if (m.flags.width == (MEMBER_STATIC & 0x3F) || m.flags.width == (MEMBER_TAG & 0x3F)
				|| m.flags.width == (MEMBER_TYPEDEF & 0x3F)) {
				unmangleName(loadName(m.name), 0, 0, text, 0, 0);
				if (STRING_COMPARE(TOKEN_TEXT_BUFFER, text) == 0) return number;
				continue;
			}
			shift = 0;
			place = m.name;
		} else if (m.name && STRING_COMPARE(TOKEN_TEXT_BUFFER, loadName(m.name)) == 0) {
			*offset = place;
			*bit = shift;
			return number;
		} else
		if (t.id == TID_STRUCT) {
			if (m.flags.width) {
				shift += m.flags.width;
				while (shift >= 8) {
					shift -= 8;
					place++;
				}
			} else {
				itsType = readEntry(T_TYPES, m.type, 0);
				place += itsType->size;
			}
		}
	} while (number++, !m.flags.last);
	_REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, name);
	return number;
}

/* A name with `::', from its first class on, as one token. New in 3.0: a class can have types of its own, and these members, too (the
   compiler part asks) */
void parseQualifiedName(int global)
{
	TYPE type;
	unsigned offset, bit;
	unsigned number;
	memberEntry m;
	TYPE memberType;
	int kind;

	type = findProgramType(0, 0);
	for (;;) {
		if (PEEK_TOKEN() != TOK_SCOPE) {
			TOKEN.value.qualified.symbol = 0;
			TOKEN.value.qualified.kind = TOKEN.kind;
			TOKEN.kind = TOK_QUALIFIED_IDENT;
			TOKEN.value.qualified.owner = type;
			TOKEN.value.qualified.global = global;
			return;
		}
		if (!type || KIND_OF(type) != TK_STRUCT) break;
		global = 0;
		NEXT_TOKEN();
		NEXT_TOKEN();
		TOKEN.value.qualified.kind = TOKEN.kind;
		if (TOKEN.kind != TOK_IDENT) _REPORT_ERROR(MSG_IDENTIFIER_EXPECTED);
		number = findMember(type, TOKEN.value.name, &offset, &bit);
		readEntry(T_MEMBERS, number, &m);
		kind = m.flags;
		if (kind == MEMBER_TAG || kind == MEMBER_TYPEDEF) {
			memberType = compilerType(m.type);
			nameType(memberType, kind == MEMBER_TYPEDEF, TOKEN.value.name);
			if (PEEK_TOKEN() == TOK_SCOPE) {
				CLASS_INSIDE(memberType) = type;
				type = memberType;
				continue;
			}
			TOKEN.value.qualified.symbol = AS_CLASS(memberType)->tag;
		} else {
			if (PEEK_TOKEN() == TOK_SCOPE) {
				TOKEN.value.name = AS_CLASS(type)->tag->name;
				break;
			}
			TOKEN.value.qualified.symbol = 0;
		}
		TOKEN.value.qualified.kind = TOKEN.kind;
		TOKEN.kind = TOK_QUALIFIED_IDENT;
		TOKEN.value.qualified.owner = type;
		return;
	}
	_REPORT_NAME_ERROR(MSG_TYPE_QUALIFIER_MUST, TOKEN.value.name);
}

/* function.name: a local variable (the compiler part asks) */
EXPR localOfFunction(EXPR functionNode, NAME name)
{
	symbol far *s;
	symbol far *found;
	segmentRecord far *where;
	unsigned end;
	unsigned scopesEnd;
	EXPR result;
	debugPlace place;
	segmentRecord far *segment;
	symbol thisSymbol;
	scope block;
	unsigned function;
	unsigned number;

	result = 0;
	function = SYMBOL_OF(LEFT_OF(functionNode));
	firstFrame();
	while (nextFrame())			/* the outermost call of the function wins */
		if (functionNumber == function) {
			place = inspectedPlace;
			segment = findSegment(frameCs, frameIp);
			placeFlags.hasModule = placeFlags.inFrame = 1;
			scopeFunction = function;
			currentModule = NEAR_RECORD(moduleRecord, segment->module);
			currentScope = blockWithOffset(segment, frameIp, 0);
			s = findSymbol(name->text, 1, 0, 0, 0);
			if (!s) {
				if (outOfScope) {
					readEntry(T_SYMBOLS, foundNumber, &thisSymbol);
					result = memberOfThis(0, &thisSymbol, name);
				} else
					_REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, name);
			} else
				result = nodeForSymbol(s, compilerType(s->type), name, AS_THE_SYMBOL);
			inspectedPlace = place;
		}
	if (!result) {				/* the function does not run: only its statics have a value */
		s = findSymbol(LEFT_OF(functionNode)->left.symbol->name->text, 0, 1, 0, 0);
		where = findSegment(s->segment, s->offset);
		if (!where) _REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, name);
		number = blockWithOffset(where, s->offset, &block);
		if (!number) _REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, name);
		scopesEnd = where->scopes + where->scopeCount;
		end = block.offset + block.length;
		while (number < scopesEnd && block.offset < end) {
			readEntry(T_SCOPES, number, &block);
			found = searchScope(block.symbols, block.symbolCount, name->text, 0, 0, 0);
			if (found) {
				if (found->flags.class != SC_STATIC && found->flags.class != SC_ABSOLUTE)
					_REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, name);
				result = nodeForSymbol(found, compilerType(found->type), name, AS_THE_SYMBOL);
				break;
			}
			number++;
		}
	}
	if (!result) _REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, name);
	return result;
}

/* pointer->name of a struct or union: finds the member in the program's symbol table (the compiler part asks) */
EXPR getMember(EXPR pointer, NAME name)
{
	unsigned number;
	memberRecord m;
	unsigned offset, bit;
	TYPE pointerType;
	TYPE type;
	EXPR distance;
	int kind;

	number = findMember(TARGET_OF(TYPE_OF(pointer)), name, &offset, &bit);
	readEntry(T_MEMBERS, number, &m);
	type = compilerType(m.type);
	pointerType = TYPE_OF(pointer);
	kind = VALUE_KIND_OF(pointer);
	if (kind == TK_HUGE_PTR) kind = TK_FAR_PTR;
	pointerType = NEW_POINTER_TYPE(type, kind, ATTRIBUTES_OF(pointerType), pointerType->more.base, POINTER_MODE_OF(pointerType));
	pointer = CONVERT_EXPR_TO_TYPE(pointer, pointerType);
	if (offset) {
		distance = MAKE_INT_CONSTANT(BASIC_TYPES[TK_INT], offset);
		if (kind == TK_SEG_PTR) {
			pointerType = NEW_POINTER_TYPE(type, TK_FAR_PTR, ATTRIBUTES_OF(pointerType), 0, 0);
			pointer = MAKE_NODE(EOP_FAR_ADDR, pointerType, pointer, distance);
		} else
			pointer = MAKE_NODE(EOP_ADD, pointerType, pointer, distance);
		pointer = SIMPLIFY_EXPRESSION(pointer);
	}
	pointer = MAKE_CHECKED_NODE(EOP_DEREF, pointer, 0);
	if (m.flags.width) pointer = MAKE_BITFIELD_NODE(pointer, type, m.flags.width, bit);
	return pointer;
}

/* the same in C++, where the type may be a class; QUALIFIER: of pointer->class::name, or 0 (the compiler part asks) */
EXPR getClassMember(EXPR pointer, NAME name, TYPE qualifier, int unchecked)
{
	TYPE type;
	TYPE given;
	void far *at;
	TYPE memberType;
	unsigned number;
	bitPlace bits;
	TYPE pointerType;
	int kind;
	TYPE castType;
	wholeType t;
	int class;
	int message;

	type = TARGET_OF(TYPE_OF(pointer));
	readEntry(T_TYPES, type->debug_id, &t);
	if (t.id != TID_CLASS) return getMember(pointer, name);
	class = t.to;
	given = qualifier;
	if (!qualifier) qualifier = type;
	if (given) {
		readEntry(T_TYPES, qualifier->debug_id, &t);
		class = -t.to;
		castType = NEW_POINTER_TYPE(qualifier, VALUE_KIND_OF(pointer), 0, 0, 0);
		pointer = CONVERT_FOR_ASSIGNMENT(pointer, castType, 1);
	}
	pointer = valueNode(simplified(pointer));
	if (OP_OF(pointer) != EOP_CONST) _REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
	message = MSG_MEMBER_AMBIGUOUS;
	switch (memberOfClass(class, name->text, (void far *)NUMBER_OF(pointer), &at, &number, &bits)) {
	case 0:
		break;
	case 1:
		message = MSG_NOT_MEMBER;
	default:
		_REPORT_ERROR(message, name->text, loadName(t.name));
		break;
	}
	NUMBER_OF(pointer) = (long)at;
	memberType = compilerType(number);
	pointerType = TYPE_OF(pointer);
	kind = TK_FAR_PTR;
	pointerType = NEW_POINTER_TYPE(memberType, kind, ATTRIBUTES_OF(pointerType), pointerType->more.base, POINTER_MODE_OF(pointerType));
	pointer = CONVERT_EXPR_TO_TYPE(pointer, pointerType);
	pointer = SIMPLIFY_EXPRESSION(pointer);
	pointer = MAKE_CHECKED_NODE(EOP_DEREF, pointer, 0);
	if (bits.width) pointer = MAKE_BITFIELD_NODE(pointer, memberType, bits.width, bits.shift);
	return pointer;
}

/* object->*pointer for a function: the function (the compiler part asks). For the record that a pointer to a member is see CLASSES.C */
EXPR functionThroughPointer(EXPR object, EXPR pointer)
{
	TYPE memberType;
	memberPointerKind bases;
	TYPE functionType;
	EXPR result;
	int farTable;
	char far *at;
	char far *value;
	char far *code;
	unsigned slot, table;
	unsigned offset;
	int isFar;
	unsigned virtualBase;

	memberType = TYPE_OF(pointer);
	bases = AS_MEMBER_PTR(memberType)->bases;
	farTable = AS_STRUCT(AS_MEMBER_PTR(memberType)->owner)->flags & STF_FAR_OBJECT ? 1 : 0;
	functionType = AS_MEMBER_PTR(memberType)->target;
	isFar = ATTRIBUTES_OF(functionType) & FF_FAR ? 1 : 0;
	at = findAddress(simplified(MAKE_CHECKED_NODE(EOP_DEREF, object, 0)));
	value = findAddress(simplified(pointer));
	if (isFar) {
		code = (char far *)loadLong(value);
		OFFSET_OF(value) += 4;
	} else {
		code = FAR_POINTER(codeOfMain, loadWord(value));
		OFFSET_OF(value) += 2;
	}
	slotOfCode(code, &slot, &table);
	if (slot | table) {			/* a virtual function */
		if (bases >= 2) {
			offset = loadWord(value);
			if (bases == 3) {
				virtualBase = loadWord(value + 2);
				if (virtualBase) OFFSET_OF(at) = loadWord(at + virtualBase - 1);
			}
			OFFSET_OF(at) += offset;
		}
		OFFSET_OF(at) += table - 1;
		if (farTable) at = (char far *)loadLong(at);
		else at = FAR_POINTER(errnoIsIn, loadWord(at));
		OFFSET_OF(at) += slot - 1;
		if (isFar) code = (char far *)loadLong(at);
		else code = FAR_POINTER(codeOfMain, loadWord(at));
	}
	functionType = NEW_POINTER_TYPE(functionType, isFar ? TK_FAR_PTR : TK_NEAR_PTR, 0, 0, isFar ? 0 : PM_CODE);
	result = MAKE_INT_CONSTANT(functionType, (long)code);
	return MAKE_CHECKED_NODE(EOP_DEREF, result, 0);
}

/* object->*pointer for data of a class with virtual bases; without them the compiler part does it itself */
EXPR memberThroughPointer(EXPR object, EXPR pointer)
{
	char far *at;
	char far *value;
	TYPE type;
	unsigned offset;
	unsigned virtualBase;

	type = AS_MEMBER_PTR(TYPE_OF(pointer))->target;
	at = findAddress(simplified(MAKE_CHECKED_NODE(EOP_DEREF, object, 0)));
	value = findAddress(simplified(pointer));
	offset = loadWord(value);
	virtualBase = loadWord(value + 2);
	if (virtualBase) OFFSET_OF(at) = loadWord(at + virtualBase - 1);
	OFFSET_OF(at) += offset - 1;
	type = NEW_POINTER_TYPE(type, TK_FAR_PTR, 0, 0, 0);
	pointer = MAKE_INT_CONSTANT(type, (long)at);
	return MAKE_CHECKED_NODE(EOP_DEREF, pointer, 0);
}
#else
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
		if (t.id == TID_NEAR_REF) ATTRIBUTES_OF(result) |= REFERENCE;
		POINTER_MODE_OF(result) = pointerModes[t.info];
		break;
	case TID_TO_MEMBER:
		result = MAKE_POINTER_TYPE(compilerType(t.to), TK_NEAR_PTR, 0);
		POINTER_MODE_OF(result) = TO_MEMBER;
		TYPE_W(TARGET_OF(result), TYPE_MEMBER_CLASS) = classType(0, t.more[0], 0, TID_CLASS);
		break;
	case TID_FAR:
	case TID_FAR_REF:
		result = MAKE_POINTER_TYPE(compilerType(t.to), t.info ? TK_HUGE_PTR : TK_FAR_PTR, 0);
		if (t.id == TID_FAR_REF) ATTRIBUTES_OF(result) |= REFERENCE;
		break;
	case TID_SEG:
		result = MAKE_POINTER_TYPE(compilerType(t.to), TK_SEG_PTR, 0);
		break;
	case TID_ARRAY:
		result = CREATE_TYPE(TK_ARRAY);
		TARGET_OF(result) = compilerType(t.to);
		TYPE_L(result, TYPE_ARRAY_COUNT) = (long)t.size / TYPE_SIZE(TARGET_OF(result));
		if (CPP_MODE) TYPE_W(result, TYPE_DIM_EXPR) = 0;
		break;
#ifndef TC101
	case TID_HUGE_ARRAY:
		result = CREATE_TYPE(TK_ARRAY);
		TARGET_OF(result) = compilerType(((hugeArray _ss *)&t)->to);
		TYPE_L(result, TYPE_ARRAY_COUNT) = ((hugeArray _ss *)&t)->size / TYPE_SIZE(TARGET_OF(result));
		ATTRIBUTES_OF(result) |= HUGE_ARRAY;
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
	else if (KIND_OF(type) == TK_FUNCTION) space = SPACE_FUNCTION;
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
		if (KIND_OF(type) == TK_FUNCTION) {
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
			POINTER_MODE_OF(pointer) = SS_POINTER;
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
			RIGHT_OF(node) = 0;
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
				RIGHT_OF(node) = class;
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
		if (tags && EXPR_FLAGS[KIND_OF(type)] & TAG_KIND) {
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
	if (!type || !(EXPR_FLAGS[KIND_OF(type)] & TAG_KIND) || !(CLASS_FLAGS_OF(type) & IS_CLASS))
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

	name = LEFT_OF(RIGHT_OF(node));
	result = 0;
	STRING_COPY(text, NAME_AT(name));
	function = EXPR_W(LEFT_OF(node), EXPR_QUAL_FLAGS);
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
		STRING_COPY(text, NAME_AT(SYM_W(LEFT_OF(LEFT_OF(node)), SYM_NAME)));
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

	STRING_COPY(text, NAME_AT(LEFT_OF(RIGHT_OF(node))));
	readEntry(T_TYPES, GET_TYPE_DEBUG_ID(TYPE_OF(LEFT_OF(node))), &t);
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
		object = LEFT_OF(node);
		type = RIGHT_OF(RIGHT_OF(node));
		if (type) {			/* object.class::name */
			unsigned kind;

			readEntry(T_TYPES, GET_TYPE_DEBUG_ID(type), &t);
			class = -t.to;
			kind = OP_OF(object) == EOP_DEREF ? KIND_OF(TYPE_OF(LEFT_OF(object))) : 0;
			object = MAKE_UNARY_NODE(TOK_AMPERSAND, object);
			object = MAKE_CAST_NODE(MAKE_POINTER_TYPE(type, kind, 0), object);
			object = MAKE_UNARY_NODE(TOK_STAR, object);
			object = ANALYZE_AND_DECAY(object, 0);
		}
		object = SIMPLIFY_EXPRESSION(object, 0);
		value = valueNode(LOWER_EXPRESSION(object));
		if (OP_OF(value) != EOP_CONST) _REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
		message = MSG_FIELD_AMBIGUOUS;
		switch (memberOfClass(class, text, (void far *)NUMBER_OF(value), &at, &number, &bits)) {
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
			OP_OF(member) = EOP_MEMBER;
			EXPR_B(member, EXPR_NODE_FLAGS) = 6;
			TYPE_OF(member) = type;
			LEFT_OF(member) = 0;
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
		if (!(tableHeader.flags & DF_CASE)) STRING_TO_UPPER(TOKEN_TEXT_BUFFER);	/* bug (read, not run): then loadName()
				gives the names in small letters. 3.0 has them here, too */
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
				OP_OF(member) = EOP_MEMBER;
				TYPE_OF(member) = compilerType(m.type);
				LEFT_OF(member) = offset;
				EXPR_B(member, EXPR_MEMB_BIT_SHIFT) = bit;
				EXPR_B(member, EXPR_MEMB_BIT_WIDTH) = m.flags.width;
				if (m.flags.width != 0) EXPR_B(member, EXPR_NODE_FLAGS) = 6;
				RIGHT_OF(node) = member;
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
	return MAKE_INT_CONSTANT(type, NUMBER_OF(value));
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

	type = TARGET_OF(TYPE_OF(RIGHT_OF(node)));
	isFar = TYPE_B(type, TYPE_FUNC_FLAGS) & 1 ? 1 : 0;
	pointerType = MAKE_POINTER_TYPE(type, isFar ? TK_FAR_PTR : TK_NEAR_PTR, 0);
	slot = wordOfPointer(RIGHT_OF(node), 2, 0, BCC_TYPE_PTR[TK_UINT]);
	if (!NUMBER_OF(slot))
		result = wordOfPointer(RIGHT_OF(node), 4, isFar, pointerType);
	else {
		offset = wordOfPointer(RIGHT_OF(node), 0, 0, BCC_TYPE_PTR[TK_UINT]);
		table = wordOfPointer(RIGHT_OF(node), 4, 0, BCC_TYPE_PTR[TK_UINT]);
		NUMBER_OF(table) += NUMBER_OF(offset);
		NUMBER_OF(slot) += 1;
		result = MAKE_CAST_NODE(CHAR_POINTER_TYPE, MAKE_UNARY_NODE(TOK_AMPERSAND, LEFT_OF(node)));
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
	return KIND_OF(type) == TK_NEAR_PTR && POINTER_MODE_OF(type) == TO_MEMBER;
}
#endif

int isFunctionPointer(REGISTER_20 TYPE type)
{
#ifdef BC30
	int kind;

	kind = KIND_OF(type);
	return KIND_FLAGS[kind] & KF_POINTER && KIND_OF(TARGET_OF(type)) == TK_FUNCTION;
#else
	return EXPR_FLAGS[KIND_OF(type)] & POINTER_KIND && KIND_OF(TARGET_OF(type)) == TK_FUNCTION;
#endif
}
