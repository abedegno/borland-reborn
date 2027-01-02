/* EVALTREE.H: the expressions, types and names of the compiler part, as the debugger's evaluator sees them. In version 2.0 they are offsets in
   segments of their own (bcc/src/include/POOL.H); the compiler of 3.0 has far pointers to records (bc30/cpp/src/include/TREES.H). A source that
   looks into the records includes TREES.H or POOL.H before this file */
#ifndef EVALTREE_H
#define EVALTREE_H
#ifdef BC30
void far *far pascal EXPRESSION_ALLOC(unsigned size);	/* given back when the debugger has its value */
#ifndef TREES_H
typedef struct Name far *NAME;
typedef struct Type far *TYPE;
typedef struct Symbol far *SYMBOL;
typedef struct Expr far *EXPR;
#else
/* as in its RTL.H, which has the records of <dos.h> too and cannot be included with that */
unsigned far pascal STRING_LENGTH(char far *text);
char far *far pascal STRING_COPY(char far *to, char far *from);
int far pascal TOLOWER(int c);

#define _REPORT_NAME_ERROR REPORT_NAME_ERROR
#define _REPORT_ERROR	REPORT_ERROR	/* the same one; the older name has the line that cdecl puts in front */

/* messages that only the IDE has, or that only the evaluator gives by these numbers */
#define MSG_IRREDUCIBLE_EXPRESSION	0x05	/* Irreducible expression tree */
#define MSG_MEMBER_AMBIGUOUS	0x14	/* Member is ambiguous: '%s' and '%s' */
#define MSG_AMBIGUITY_BETWEEN	0x15	/* Ambiguity between '%s' and '%s' */
#define MSG_FIELD_AMBIGUOUS	0x16	/* Ambiguous member name '%s' */
#define MSG_TYPE_QUALIFIER_MUST	0x50	/* Type qualifier '%s' must be a struct or class name */
#define MSG_NOT_ALLOWED_TYPE	0x55	/* Not an allowed type */
#define MSG_IMPROPER_USE_TYPEDEF 0x56	/* Improper use of typedef '%s' */
#define MSG_BAD_FORMAT		0x9D	/* Not a valid expression format type */
#define MSG_INACTIVE_SCOPE	0xA4	/* Cannot access an inactive scope */
#define MSG_NO_OVERLOADED_FUNCTIONS 0xE0 /* Overloaded function resolution not supported */
#define MSG_NOT_MEMBER		0xED	/* '%s' is not a member of '%s' */
#define MSG_EXPRESSION_SCALAR_TYPE 0xF1	/* Expression of scalar type expected */
#define MSG_NO_TYPE		0xF2	/* No type information */
#define MSG_OPTIMIZED_AWAY	0xFC	/* Variable '%s' has been optimized and is not available */
#define MSG_REPEAT_NEEDS_LVALUE	0x110	/* Repeat count needs an lvalue */
#define MSG_SIDE_EFFECTS	0x11E	/* Side effects are not allowed */
#endif

#ifndef CLASSES_H
/* struct ClassType and struct VirtualBase of the whole compiler (bc30/bcc/src/include/CLASSES.H), as far as the evaluator uses them */
struct BaseClass {
	struct BaseClass far *next;
	TYPE type;
	int offset;			/* of a virtual base in the list of the class: where the pointer to it is */
	unsigned char flags;
};
struct ClassType {
	int kind;
	int debug_id;
	unsigned size;			/* with the virtual bases */
	SYMBOL members;
	SYMBOL tag;
	unsigned flags;			/* STF_... of TREES.H */
	struct BaseClass far *bases;
	unsigned debug_class;		/* its number for the debugger */
	char w16[0x0E];
	unsigned own_size;		/* without the virtual bases */
	char w26[0x0C];
	struct BaseClass far *virtual_bases;
};
#define AS_CLASS(type)		((struct ClassType far *)(type))
#define CLASS_INSIDE(type)	(*(TYPE far *)((char far *)(type) + 0x1C))	/* the class that it is declared in */
#define BASE_PUBLIC		0x02		/* BaseClass.flags */
#define BASE_VIRTUAL		0x04
struct FunctionSymbol {
	char common[0x20];
	unsigned flags;
	unsigned char language;
	SYMBOL overloaded;
	unsigned long body;
	unsigned char kind;
	char w2C[4];
};
#define FUNCTION_SYMBOL(symbol)	((struct FunctionSymbol far *)(symbol))
#define SYMF_CLASS_MEMBER	0x200		/* Symbol.flags: a static member or a function of a class */
extern unsigned char near *SYMBOL_SIZES;	/* how long the records of symbols are, by storage class */
char far *far pascal LINKER_NAME(SYMBOL symbol);
void far pascal LIST_VIRTUAL_BASES(TYPE type);
extern EXPR (far pascal *SIMPLIFY_HOOK)(EXPR value);
#define HAS_VIRTUAL_BASES	0x80		/* STF_VIRTUAL_BASES */
#endif

/* of a node */
#define OP_OF(node)		((node)->op)
#define VALUE_KIND_OF(node)	((node)->kind)
#define TYPE_OF(node)		((node)->type)
#define LEFT_OF(node)		((node)->left.expr)
#define RIGHT_OF(node)		((node)->right.expr)
#define SYMBOL_OF(node)		(((unsigned far *)&(node)->right)[1])	/* its number in the program's table */
#define DISTANCE_OF(node)	((node)->right.offset)			/* from that symbol */
#define REGISTER_OF(node)	((node)->left.symbol->value)		/* the place of a pseudo-register in `registers' */
#define NUMBER_OF(node)		((node)->left.number)
#define LOW_NUMBER_OF(node)	((node)->left.words.low)
#define VALUE_AT(node)		((void far *)&(node)->left)
#define BIT_WIDTH_OF(node)	((node)->right.field.width)
#define BIT_SHIFT_OF(node)	((node)->right.field.shift)

/* of a type */
#define KIND_OF(type)		((type)->kind)
#define TARGET_OF(type)		((type)->target)
#define POINTER_MODE_OF(type)	((type)->mode)
#define ATTRIBUTES_OF(type)	((type)->attributes)
#else
typedef unsigned EXPR, TYPE, NAME, SYMBOL;

#define OP_OF(node)		EXPR_W(node, EXPR_OP)
#define VALUE_KIND_OF(node)	EXPR_W(node, EXPR_KIND)
#define TYPE_OF(node)		EXPR_W(node, EXPR_TYPE)
#define LEFT_OF(node)		EXPR_W(node, EXPR_LEFT)
#define RIGHT_OF(node)		EXPR_W(node, EXPR_RIGHT)
#define SYMBOL_OF(node)		EXPR_W(node, EXPR_LEFT)
#define DISTANCE_OF(node)	EXPR_W(node, EXPR_RIGHT)
#define REGISTER_OF(node)	EXPR_W(node, EXPR_RIGHT)
#define NUMBER_OF(node)		EXPR_L(node, EXPR_VALUE)
#define LOW_NUMBER_OF(node)	EXPR_W(node, EXPR_VALUE)
#define VALUE_AT(node)		MK_FP(EXPR_POOL_SEG, (node) + EXPR_VALUE)
#define BIT_WIDTH_OF(node)	EXPR_B(node, EXPR_BIT_WIDTH)
#define BIT_SHIFT_OF(node)	EXPR_B(node, EXPR_BIT_SHIFT)

#define KIND_OF(type)		TYPE_W(type, TYPE_KIND)
#define TARGET_OF(type)		TYPE_W(type, TYPE_TARGET)
#define POINTER_MODE_OF(type)	TYPE_B(type, TYPE_PTR_MODE)
#define ATTRIBUTES_OF(type)	TYPE_B(type, TYPE_ATTRS)
#endif
#endif
